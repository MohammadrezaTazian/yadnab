using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using DigitalStore.Domain.Entities;
using DigitalStore.Domain.Interfaces;
using DigitalStore.Infrastructure.Data;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;

namespace DigitalStore.Infrastructure.Data.Repositories
{
    public class ContentManagementRepository : IContentManagementRepository
    {
        private readonly ApplicationDbContext _context;

        public ContentManagementRepository(ApplicationDbContext context)
        {
            _context = context;
        }

        public async Task<List<DifficultyLevel>> GetDifficultyLevelsAsync()
        {
            return await _context
                .DifficultyLevels.AsNoTracking()
                .OrderBy(level => level.Id)
                .ToListAsync();
        }

        public async Task<List<EntitySearchResult>> SearchEntitiesAsync(
            int entityTypeId,
            string? searchText
        )
        {
            var typeParam = new SqlParameter("@EntityTypeId", entityTypeId);
            var searchParam = new SqlParameter("@SearchText", (object?)searchText ?? DBNull.Value);

            // Using FromSqlRaw to map to keyless entity EntitySearchResult
            // Ensure EntitySearchResult is registered in DbContext as keyless if needed or simply use raw mapping
            // EF Core requires keyless entities to be defined in OnModelCreating to use FromSqlRaw on DbSet
            // Alternatively, we can use _context.Database.SqlQuery if available in this version, or map manually.
            // For now, I'll rely on a Set<EntitySearchResult>() matching the result.
            // I need to add DbSet<EntitySearchResult> to AppDbContext or use Set<>()?

            // To be safe without modifying AppDbContext too much, I will assume I can use Set<EntitySearchResult>().FromSqlRaw
            // BUT EntitySearchResult must be registered as Keyless Entity.

            // Wait, to avoid modifying AppDbContext (which might be complex/risky to parse),
            // I can use `_context.Set<EntitySearchResult>()` IF I modify DbContext.
            // If I can't modify DbContext easily, I might use ADO.NET style for this specific query inside the repo.
            // For simplicity and robustness given previous "MainScript.sql" focus, I will use ADO.NET here to avoid EF mapping issues if I don't see AppDbContext.

            // Let's stick to ADO.NET for the search to ensure it works without DbContext changes.
            var results = new List<EntitySearchResult>();
            var connection = _context.Database.GetDbConnection();
            bool wasOpen = connection.State == System.Data.ConnectionState.Open;
            if (!wasOpen)
                await connection.OpenAsync();

            try
            {
                using (var command = connection.CreateCommand())
                {
                    command.CommandText = "EXEC sp_SearchEntities @EntityTypeId, @SearchText";
                    command.Parameters.Add(typeParam);
                    command.Parameters.Add(searchParam);

                    using (var reader = await command.ExecuteReaderAsync())
                    {
                        while (await reader.ReadAsync())
                        {
                            results.Add(
                                new EntitySearchResult
                                {
                                    Id = reader.GetInt32(0),
                                    Title = reader.IsDBNull(1) ? "" : reader.GetString(1),
                                    ExistingImageUrl = reader.IsDBNull(2)
                                        ? null
                                        : reader.GetString(2),
                                }
                            );
                        }
                    }
                }
            }
            finally
            {
                if (!wasOpen)
                    await connection.CloseAsync();
            }

            return results;
        }

        public async Task<ContentImage?> AddContentImageAsync(
            int entityTypeId,
            int entityId,
            string imageUrl,
            string? altText,
            int displayOrder,
            int imageTypeId = 6
        )
        {
            var typeParam = new SqlParameter("@EntityTypeId", entityTypeId);
            var idParam = new SqlParameter("@EntityId", entityId);
            var urlParam = new SqlParameter("@ImageUrl", imageUrl);
            var altParam = new SqlParameter("@AltText", (object?)altText ?? DBNull.Value);
            var orderParam = new SqlParameter("@DisplayOrder", displayOrder);
            var imageTypeParam = new SqlParameter("@ImageTypeId", imageTypeId);

            ContentImage? newImage = null;
            var connection = _context.Database.GetDbConnection();
            bool wasOpen = connection.State == System.Data.ConnectionState.Open;
            if (!wasOpen)
                await connection.OpenAsync();

            try
            {
                using (var command = connection.CreateCommand())
                {
                    command.CommandText =
                        "EXEC sp_AddContentImage @EntityTypeId, @EntityId, @ImageUrl, @AltText, @DisplayOrder, @ImageTypeId";
                    command.Parameters.Add(typeParam);
                    command.Parameters.Add(idParam);
                    command.Parameters.Add(urlParam);
                    command.Parameters.Add(altParam);
                    command.Parameters.Add(orderParam);
                    command.Parameters.Add(imageTypeParam);

                    using (var reader = await command.ExecuteReaderAsync())
                    {
                        if (await reader.ReadAsync())
                        {
                            newImage = new ContentImage
                            {
                                Id = reader.GetInt32(reader.GetOrdinal("Id")),
                                ImageUrl = reader.GetString(reader.GetOrdinal("ImageUrl")),
                                DisplayOrder = reader.GetInt32(reader.GetOrdinal("DisplayOrder")),
                                AltText = reader.IsDBNull(reader.GetOrdinal("AltText"))
                                    ? null
                                    : reader.GetString(reader.GetOrdinal("AltText")),
                                EntityTypeId = reader.GetInt32(reader.GetOrdinal("EntityTypeId")),
                                EntityId = reader.GetInt32(reader.GetOrdinal("EntityId")),
                                ImageTypeId = reader.GetInt32(reader.GetOrdinal("ImageTypeId")),
                                CreatedAt = reader.GetDateTime(reader.GetOrdinal("CreatedAt")),
                            };
                        }
                    }
                }
            }
            finally
            {
                if (!wasOpen)
                    await connection.CloseAsync();
            }

            return newImage;
        }

        public async Task<int> CreateQuestionAsync(
            int topicId,
            string questionText,
            string option1,
            string option2,
            string option3,
            string option4,
            int correctOption,
            int difficultyLevelId,
            string? questionDesigner,
            int? questionYear,
            string imagesJson,
            string blocksJson
        )
        {
            return await ExecuteCreateProcedureAsync(
                "dbo.sp_CreateQuestionWithBlocks",
                new SqlParameter("@TopicId", topicId),
                new SqlParameter("@QuestionText", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = questionText,
                },
                new SqlParameter("@Option1", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = option1,
                },
                new SqlParameter("@Option2", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = option2,
                },
                new SqlParameter("@Option3", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = option3,
                },
                new SqlParameter("@Option4", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = option4,
                },
                new SqlParameter("@CorrectOption", correctOption),
                new SqlParameter("@DifficultyLevelId", difficultyLevelId),
                new SqlParameter("@QuestionDesigner", System.Data.SqlDbType.NVarChar, 100)
                {
                    Value = (object?)questionDesigner ?? DBNull.Value,
                },
                new SqlParameter("@QuestionYear", System.Data.SqlDbType.Int)
                {
                    Value = (object?)questionYear ?? DBNull.Value,
                },
                new SqlParameter("@ImagesJson", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = imagesJson,
                },
                new SqlParameter("@BlocksJson", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = blocksJson,
                }
            );
        }

        public async Task<int> CreateDetailedAnswerAsync(
            int questionId,
            string? answerText,
            string? answerAuthor,
            int? answerYear,
            string imagesJson,
            string blocksJson
        )
        {
            return await ExecuteCreateProcedureAsync(
                "dbo.sp_CreateDetailedAnswerWithBlocks",
                new SqlParameter("@QuestionId", questionId),
                new SqlParameter("@AnswerText", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = (object?)answerText ?? DBNull.Value,
                },
                new SqlParameter("@AnswerAuthor", System.Data.SqlDbType.NVarChar, 100)
                {
                    Value = (object?)answerAuthor ?? DBNull.Value,
                },
                new SqlParameter("@AnswerYear", System.Data.SqlDbType.Int)
                {
                    Value = (object?)answerYear ?? DBNull.Value,
                },
                new SqlParameter("@ImagesJson", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = imagesJson,
                },
                new SqlParameter("@BlocksJson", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = blocksJson,
                }
            );
        }

        public async Task<int> CreateEducationContentAsync(
            int topicId,
            string title,
            string? contentText,
            string? mediaUrl,
            string? mediaType,
            string? teacherName,
            string imagesJson,
            string blocksJson
        )
        {
            return await ExecuteCreateProcedureAsync(
                "dbo.sp_CreateEducationContentWithBlocks",
                new SqlParameter("@TopicId", topicId),
                new SqlParameter("@Title", System.Data.SqlDbType.NVarChar, 200) { Value = title },
                new SqlParameter("@ContentText", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = (object?)contentText ?? DBNull.Value,
                },
                new SqlParameter("@MediaUrl", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = (object?)mediaUrl ?? DBNull.Value,
                },
                new SqlParameter("@MediaType", System.Data.SqlDbType.NVarChar, 50)
                {
                    Value = (object?)mediaType ?? DBNull.Value,
                },
                new SqlParameter("@TeacherName", System.Data.SqlDbType.NVarChar, 100)
                {
                    Value = (object?)teacherName ?? DBNull.Value,
                },
                new SqlParameter("@ImagesJson", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = imagesJson,
                },
                new SqlParameter("@BlocksJson", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = blocksJson,
                }
            );
        }

        public async Task<EducationContentUpdateResult> UpdateEducationContentAsync(
            int educationContentId,
            int topicId,
            string title,
            string? contentText,
            string? mediaUrl,
            string? mediaType,
            string? teacherName,
            string imagesJson,
            string blocksJson
        )
        {
            var connection = _context.Database.GetDbConnection();
            bool wasOpen = connection.State == System.Data.ConnectionState.Open;

            if (!wasOpen)
                await connection.OpenAsync();

            try
            {
                using var command = connection.CreateCommand();

                command.CommandText = "dbo.sp_UpdateEducationContentWithBlocks";
                command.CommandType = System.Data.CommandType.StoredProcedure;

                command.Parameters.Add(
                    new SqlParameter("@EducationContentId", System.Data.SqlDbType.Int)
                    {
                        Value = educationContentId,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@TopicId", System.Data.SqlDbType.Int) { Value = topicId }
                );

                command.Parameters.Add(
                    new SqlParameter("@Title", System.Data.SqlDbType.NVarChar, 200)
                    {
                        Value = title,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@ContentText", System.Data.SqlDbType.NVarChar, -1)
                    {
                        Value = (object?)contentText ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@MediaUrl", System.Data.SqlDbType.NVarChar, -1)
                    {
                        Value = (object?)mediaUrl ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@MediaType", System.Data.SqlDbType.NVarChar, 50)
                    {
                        Value = (object?)mediaType ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@TeacherName", System.Data.SqlDbType.NVarChar, 100)
                    {
                        Value = (object?)teacherName ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@ImagesJson", System.Data.SqlDbType.NVarChar, -1)
                    {
                        Value = imagesJson,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@BlocksJson", System.Data.SqlDbType.NVarChar, -1)
                    {
                        Value = blocksJson,
                    }
                );

                using var reader = await command.ExecuteReaderAsync();

                if (!await reader.ReadAsync() || reader.IsDBNull(0))
                {
                    throw new InvalidOperationException(
                        "Stored procedure 'sp_UpdateEducationContentWithBlocks' did not return the updated content ID."
                    );
                }

                var result = new EducationContentUpdateResult
                {
                    EducationContentId = reader.GetInt32(0),
                };

                if (await reader.NextResultAsync())
                {
                    while (await reader.ReadAsync())
                    {
                        if (!reader.IsDBNull(0))
                            result.RemovedImageUrls.Add(reader.GetString(0));
                    }
                }

                return result;
            }
            finally
            {
                if (!wasOpen)
                    await connection.CloseAsync();
            }
        }

        public async Task<ContentEntityUpdateResult> UpdateQuestionAsync(
            int questionId,
            int topicId,
            string questionText,
            string option1,
            string option2,
            string option3,
            string option4,
            int correctOption,
            int difficultyLevelId,
            string? questionDesigner,
            int? questionYear,
            string imagesJson,
            string blocksJson
        )
        {
            return await ExecuteContentEntityUpdateProcedureAsync(
                "dbo.sp_UpdateQuestionWithBlocks",
                new SqlParameter("@QuestionId", System.Data.SqlDbType.Int) { Value = questionId },
                new SqlParameter("@TopicId", System.Data.SqlDbType.Int) { Value = topicId },
                new SqlParameter("@QuestionText", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = questionText,
                },
                new SqlParameter("@Option1", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = option1,
                },
                new SqlParameter("@Option2", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = option2,
                },
                new SqlParameter("@Option3", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = option3,
                },
                new SqlParameter("@Option4", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = option4,
                },
                new SqlParameter("@CorrectOption", System.Data.SqlDbType.Int)
                {
                    Value = correctOption,
                },
                new SqlParameter("@DifficultyLevelId", System.Data.SqlDbType.Int)
                {
                    Value = difficultyLevelId,
                },
                new SqlParameter("@QuestionDesigner", System.Data.SqlDbType.NVarChar, 100)
                {
                    Value = (object?)questionDesigner ?? DBNull.Value,
                },
                new SqlParameter("@QuestionYear", System.Data.SqlDbType.Int)
                {
                    Value = (object?)questionYear ?? DBNull.Value,
                },
                new SqlParameter("@ImagesJson", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = imagesJson,
                },
                new SqlParameter("@BlocksJson", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = blocksJson,
                }
            );
        }

        public async Task<ContentEntityUpdateResult> UpdateDetailedAnswerAsync(
            int detailedAnswerId,
            string? answerText,
            string? answerAuthor,
            int? answerYear,
            string imagesJson,
            string blocksJson
        )
        {
            return await ExecuteContentEntityUpdateProcedureAsync(
                "dbo.sp_UpdateDetailedAnswerWithBlocks",
                new SqlParameter("@DetailedAnswerId", System.Data.SqlDbType.Int)
                {
                    Value = detailedAnswerId,
                },
                new SqlParameter("@AnswerText", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = (object?)answerText ?? DBNull.Value,
                },
                new SqlParameter("@AnswerAuthor", System.Data.SqlDbType.NVarChar, 100)
                {
                    Value = (object?)answerAuthor ?? DBNull.Value,
                },
                new SqlParameter("@AnswerYear", System.Data.SqlDbType.Int)
                {
                    Value = (object?)answerYear ?? DBNull.Value,
                },
                new SqlParameter("@ImagesJson", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = imagesJson,
                },
                new SqlParameter("@BlocksJson", System.Data.SqlDbType.NVarChar, -1)
                {
                    Value = blocksJson,
                }
            );
        }

        public async Task<EducationContentGridResult> GetEducationContentsGridAsync(
            EducationContentGridFilter filter
        )
        {
            var connection = _context.Database.GetDbConnection();
            bool wasOpen = connection.State == System.Data.ConnectionState.Open;

            if (!wasOpen)
            {
                await connection.OpenAsync();
            }

            try
            {
                using var command = connection.CreateCommand();

                command.CommandText = "dbo.sp_GetEducationContentsGrid";
                command.CommandType = System.Data.CommandType.StoredProcedure;

                command.Parameters.Add(
                    new SqlParameter("@Page", System.Data.SqlDbType.Int) { Value = filter.Page }
                );

                command.Parameters.Add(
                    new SqlParameter("@PageSize", System.Data.SqlDbType.Int)
                    {
                        Value = filter.PageSize,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@Search", System.Data.SqlDbType.NVarChar, 200)
                    {
                        Value = (object?)filter.Search ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@PackageName", System.Data.SqlDbType.NVarChar, 400)
                    {
                        Value = (object?)filter.PackageName ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@TopicTitle", System.Data.SqlDbType.NVarChar, 400)
                    {
                        Value = (object?)filter.TopicTitle ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@Title", System.Data.SqlDbType.NVarChar, 400)
                    {
                        Value = (object?)filter.Title ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@TeacherName", System.Data.SqlDbType.NVarChar, 200)
                    {
                        Value = (object?)filter.TeacherName ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@CreatedFrom", System.Data.SqlDbType.DateTime2)
                    {
                        Value = (object?)filter.CreatedFrom ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@CreatedTo", System.Data.SqlDbType.DateTime2)
                    {
                        Value = (object?)filter.CreatedTo ?? DBNull.Value,
                    }
                );
                command.Parameters.Add(
                    new SqlParameter("@ReviewStatusId", System.Data.SqlDbType.TinyInt)
                    {
                        Value = filter.ReviewStatusId,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@SortBy", System.Data.SqlDbType.NVarChar, 50)
                    {
                        Value = filter.SortBy,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@SortDirection", System.Data.SqlDbType.NVarChar, 4)
                    {
                        Value = filter.SortDirection,
                    }
                );

                await using var reader = await command.ExecuteReaderAsync();

                // Result Set اول: تعداد کل رکوردهای فیلترشده
                if (!await reader.ReadAsync())
                {
                    throw new InvalidOperationException(
                        "Stored Procedure did not return TotalCount."
                    );
                }

                var result = new EducationContentGridResult
                {
                    TotalCount = reader.GetInt32(reader.GetOrdinal("TotalCount")),
                };

                // Result Set دوم: اطلاعات ردیف‌های گرید
                if (!await reader.NextResultAsync())
                {
                    throw new InvalidOperationException(
                        "Stored Procedure did not return grid items."
                    );
                }

                int educationContentIdOrdinal = reader.GetOrdinal("EducationContentId");
                int packageIdOrdinal = reader.GetOrdinal("PackageId");
                int topicIdOrdinal = reader.GetOrdinal("TopicId");
                int packageNameOrdinal = reader.GetOrdinal("PackageName");
                int topicTitleOrdinal = reader.GetOrdinal("TopicTitle");
                int titleOrdinal = reader.GetOrdinal("Title");
                int teacherNameOrdinal = reader.GetOrdinal("TeacherName");
                int contentSummaryOrdinal = reader.GetOrdinal("ContentSummary");
                int createdByNameOrdinal = reader.GetOrdinal("CreatedByName");
                int createdAtOrdinal = reader.GetOrdinal("CreatedAt");
                int contentCodeOrdinal = reader.GetOrdinal("ContentCode");
                int reviewStatusIdOrdinal = reader.GetOrdinal("ReviewStatusId");
                int reviewNoteOrdinal = reader.GetOrdinal("ReviewNote");

                while (await reader.ReadAsync())
                {
                    result.Items.Add(
                        new EducationContentGridItem
                        {
                            EducationContentId = reader.GetInt32(educationContentIdOrdinal),
                            PackageId = reader.GetInt32(packageIdOrdinal),
                            TopicId = reader.GetInt32(topicIdOrdinal),

                            PackageName = reader.GetString(packageNameOrdinal),
                            TopicTitle = reader.GetString(topicTitleOrdinal),
                            Title = reader.GetString(titleOrdinal),

                            TeacherName = reader.IsDBNull(teacherNameOrdinal)
                                ? null
                                : reader.GetString(teacherNameOrdinal),

                            ContentSummary = reader.IsDBNull(contentSummaryOrdinal)
                                ? null
                                : reader.GetString(contentSummaryOrdinal),

                            CreatedByName = reader.IsDBNull(createdByNameOrdinal)
                                ? null
                                : reader.GetString(createdByNameOrdinal),

                            CreatedAt = reader.IsDBNull(createdAtOrdinal)
                                ? null
                                : reader.GetDateTime(createdAtOrdinal),
                            ContentCode = reader.GetString(contentCodeOrdinal),
                            ReviewStatusId = reader.GetByte(reviewStatusIdOrdinal),
                            ReviewNote = reader.IsDBNull(reviewNoteOrdinal)
                                ? null
                                : reader.GetString(reviewNoteOrdinal),
                        }
                    );
                }

                return result;
            }
            finally
            {
                if (!wasOpen)
                {
                    await connection.CloseAsync();
                }
            }
        }

        public async Task<QuestionGridResult> GetQuestionsGridAsync(QuestionGridFilter filter)
        {
            var connection = _context.Database.GetDbConnection();
            bool wasOpen = connection.State == System.Data.ConnectionState.Open;

            if (!wasOpen)
            {
                await connection.OpenAsync();
            }

            try
            {
                using var command = connection.CreateCommand();

                command.CommandText = "dbo.sp_GetQuestionsGrid";
                command.CommandType = System.Data.CommandType.StoredProcedure;

                command.Parameters.Add(
                    new SqlParameter("@Page", System.Data.SqlDbType.Int) { Value = filter.Page }
                );

                command.Parameters.Add(
                    new SqlParameter("@PageSize", System.Data.SqlDbType.Int)
                    {
                        Value = filter.PageSize,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@Search", System.Data.SqlDbType.NVarChar, 200)
                    {
                        Value = (object?)filter.Search ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@PackageName", System.Data.SqlDbType.NVarChar, 400)
                    {
                        Value = (object?)filter.PackageName ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@TopicTitle", System.Data.SqlDbType.NVarChar, 400)
                    {
                        Value = (object?)filter.TopicTitle ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@QuestionText", System.Data.SqlDbType.NVarChar, 400)
                    {
                        Value = (object?)filter.QuestionText ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@QuestionDesigner", System.Data.SqlDbType.NVarChar, 200)
                    {
                        Value = (object?)filter.QuestionDesigner ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@DifficultyLevelId", System.Data.SqlDbType.Int)
                    {
                        Value = (object?)filter.DifficultyLevelId ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@QuestionYear", System.Data.SqlDbType.Int)
                    {
                        Value = (object?)filter.QuestionYear ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@CreatedFrom", System.Data.SqlDbType.DateTime2)
                    {
                        Value = (object?)filter.CreatedFrom ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@CreatedTo", System.Data.SqlDbType.DateTime2)
                    {
                        Value = (object?)filter.CreatedTo ?? DBNull.Value,
                    }
                );
                command.Parameters.Add(
                    new SqlParameter("@ReviewStatusId", System.Data.SqlDbType.TinyInt)
                    {
                        Value = filter.ReviewStatusId,
                    }
                );
                command.Parameters.Add(
                    new SqlParameter("@SortBy", System.Data.SqlDbType.NVarChar, 50)
                    {
                        Value = filter.SortBy,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@SortDirection", System.Data.SqlDbType.NVarChar, 4)
                    {
                        Value = filter.SortDirection,
                    }
                );

                await using var reader = await command.ExecuteReaderAsync();

                if (!await reader.ReadAsync())
                {
                    throw new InvalidOperationException(
                        "Stored Procedure did not return TotalCount."
                    );
                }

                var result = new QuestionGridResult
                {
                    TotalCount = reader.GetInt32(reader.GetOrdinal("TotalCount")),
                };

                if (!await reader.NextResultAsync())
                {
                    throw new InvalidOperationException(
                        "Stored Procedure did not return grid items."
                    );
                }

                int questionIdOrdinal = reader.GetOrdinal("QuestionId");
                int packageIdOrdinal = reader.GetOrdinal("PackageId");
                int topicIdOrdinal = reader.GetOrdinal("TopicId");
                int packageNameOrdinal = reader.GetOrdinal("PackageName");
                int topicTitleOrdinal = reader.GetOrdinal("TopicTitle");
                int questionTextOrdinal = reader.GetOrdinal("QuestionText");
                int questionDesignerOrdinal = reader.GetOrdinal("QuestionDesigner");
                int questionYearOrdinal = reader.GetOrdinal("QuestionYear");
                int difficultyLevelIdOrdinal = reader.GetOrdinal("DifficultyLevelId");
                int difficultyLevelNameOrdinal = reader.GetOrdinal("DifficultyLevelName");
                int difficultyLevelNameEnOrdinal = reader.GetOrdinal("DifficultyLevelNameEn");
                int detailedAnswerCountOrdinal = reader.GetOrdinal("DetailedAnswerCount");
                int createdAtOrdinal = reader.GetOrdinal("CreatedAt");
                int contentCodeOrdinal = reader.GetOrdinal("ContentCode");
                int reviewStatusIdOrdinal = reader.GetOrdinal("ReviewStatusId");
                int reviewNoteOrdinal = reader.GetOrdinal("ReviewNote");

                while (await reader.ReadAsync())
                {
                    result.Items.Add(
                        new QuestionGridItem
                        {
                            QuestionId = reader.GetInt32(questionIdOrdinal),
                            PackageId = reader.GetInt32(packageIdOrdinal),
                            TopicId = reader.GetInt32(topicIdOrdinal),

                            PackageName = reader.GetString(packageNameOrdinal),
                            TopicTitle = reader.GetString(topicTitleOrdinal),
                            QuestionText = reader.GetString(questionTextOrdinal),

                            QuestionDesigner = reader.IsDBNull(questionDesignerOrdinal)
                                ? null
                                : reader.GetString(questionDesignerOrdinal),

                            QuestionYear = reader.IsDBNull(questionYearOrdinal)
                                ? null
                                : reader.GetInt32(questionYearOrdinal),

                            DifficultyLevelId = reader.GetInt32(difficultyLevelIdOrdinal),
                            DifficultyLevelName = reader.GetString(difficultyLevelNameOrdinal),
                            DifficultyLevelNameEn = reader.GetString(difficultyLevelNameEnOrdinal),

                            DetailedAnswerCount = reader.GetInt32(detailedAnswerCountOrdinal),

                            CreatedAt = reader.IsDBNull(createdAtOrdinal)
                                ? null
                                : reader.GetDateTime(createdAtOrdinal),
                            ContentCode = reader.GetString(contentCodeOrdinal),
                            ReviewStatusId = reader.GetByte(reviewStatusIdOrdinal),
                            ReviewNote = reader.IsDBNull(reviewNoteOrdinal)
                                ? null
                                : reader.GetString(reviewNoteOrdinal),
                        }
                    );
                }

                return result;
            }
            finally
            {
                if (!wasOpen)
                {
                    await connection.CloseAsync();
                }
            }
        }

        public async Task<DetailedAnswerGridResult> GetDetailedAnswersGridAsync(
            DetailedAnswerGridFilter filter
        )
        {
            var connection = _context.Database.GetDbConnection();
            bool wasOpen = connection.State == System.Data.ConnectionState.Open;

            if (!wasOpen)
            {
                await connection.OpenAsync();
            }

            try
            {
                using var command = connection.CreateCommand();

                command.CommandText = "dbo.sp_GetDetailedAnswersGrid";
                command.CommandType = System.Data.CommandType.StoredProcedure;

                command.Parameters.Add(
                    new SqlParameter("@Page", System.Data.SqlDbType.Int) { Value = filter.Page }
                );

                command.Parameters.Add(
                    new SqlParameter("@PageSize", System.Data.SqlDbType.Int)
                    {
                        Value = filter.PageSize,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@Search", System.Data.SqlDbType.NVarChar, 200)
                    {
                        Value = (object?)filter.Search ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@PackageName", System.Data.SqlDbType.NVarChar, 400)
                    {
                        Value = (object?)filter.PackageName ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@TopicTitle", System.Data.SqlDbType.NVarChar, 400)
                    {
                        Value = (object?)filter.TopicTitle ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@QuestionText", System.Data.SqlDbType.NVarChar, 400)
                    {
                        Value = (object?)filter.QuestionText ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@AnswerText", System.Data.SqlDbType.NVarChar, 400)
                    {
                        Value = (object?)filter.AnswerText ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@AnswerAuthor", System.Data.SqlDbType.NVarChar, 200)
                    {
                        Value = (object?)filter.AnswerAuthor ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@AnswerYear", System.Data.SqlDbType.Int)
                    {
                        Value = (object?)filter.AnswerYear ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@CreatedFrom", System.Data.SqlDbType.DateTime2)
                    {
                        Value = (object?)filter.CreatedFrom ?? DBNull.Value,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@CreatedTo", System.Data.SqlDbType.DateTime2)
                    {
                        Value = (object?)filter.CreatedTo ?? DBNull.Value,
                    }
                );
                command.Parameters.Add(
                    new SqlParameter("@ReviewStatusId", System.Data.SqlDbType.TinyInt)
                    {
                        Value = filter.ReviewStatusId,
                    }
                );
                command.Parameters.Add(
                    new SqlParameter("@SortBy", System.Data.SqlDbType.NVarChar, 50)
                    {
                        Value = filter.SortBy,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@SortDirection", System.Data.SqlDbType.NVarChar, 4)
                    {
                        Value = filter.SortDirection,
                    }
                );

                await using var reader = await command.ExecuteReaderAsync();

                if (!await reader.ReadAsync())
                {
                    throw new InvalidOperationException(
                        "Stored Procedure did not return TotalCount."
                    );
                }

                var result = new DetailedAnswerGridResult
                {
                    TotalCount = reader.GetInt32(reader.GetOrdinal("TotalCount")),
                };

                if (!await reader.NextResultAsync())
                {
                    throw new InvalidOperationException(
                        "Stored Procedure did not return grid items."
                    );
                }

                int detailedAnswerIdOrdinal = reader.GetOrdinal("DetailedAnswerId");
                int questionIdOrdinal = reader.GetOrdinal("QuestionId");
                int packageIdOrdinal = reader.GetOrdinal("PackageId");
                int topicIdOrdinal = reader.GetOrdinal("TopicId");
                int packageNameOrdinal = reader.GetOrdinal("PackageName");
                int topicTitleOrdinal = reader.GetOrdinal("TopicTitle");
                int questionTextOrdinal = reader.GetOrdinal("QuestionText");
                int answerTextOrdinal = reader.GetOrdinal("AnswerText");
                int answerAuthorOrdinal = reader.GetOrdinal("AnswerAuthor");
                int answerYearOrdinal = reader.GetOrdinal("AnswerYear");
                int sourceCodeOrdinal = reader.GetOrdinal("SourceCode");
                int createdAtOrdinal = reader.GetOrdinal("CreatedAt");
                int contentCodeOrdinal = reader.GetOrdinal("ContentCode");
                int questionContentCodeOrdinal = reader.GetOrdinal("QuestionContentCode");
                int reviewStatusIdOrdinal = reader.GetOrdinal("ReviewStatusId");
                int reviewNoteOrdinal = reader.GetOrdinal("ReviewNote");

                while (await reader.ReadAsync())
                {
                    result.Items.Add(
                        new DetailedAnswerGridItem
                        {
                            DetailedAnswerId = reader.GetInt32(detailedAnswerIdOrdinal),
                            QuestionId = reader.GetInt32(questionIdOrdinal),
                            PackageId = reader.GetInt32(packageIdOrdinal),
                            TopicId = reader.GetInt32(topicIdOrdinal),

                            PackageName = reader.GetString(packageNameOrdinal),
                            TopicTitle = reader.GetString(topicTitleOrdinal),
                            QuestionText = reader.GetString(questionTextOrdinal),

                            AnswerText = reader.IsDBNull(answerTextOrdinal)
                                ? null
                                : reader.GetString(answerTextOrdinal),

                            AnswerAuthor = reader.IsDBNull(answerAuthorOrdinal)
                                ? null
                                : reader.GetString(answerAuthorOrdinal),

                            AnswerYear = reader.IsDBNull(answerYearOrdinal)
                                ? null
                                : reader.GetInt32(answerYearOrdinal),

                            SourceCode = reader.IsDBNull(sourceCodeOrdinal)
                                ? null
                                : reader.GetString(sourceCodeOrdinal),

                            CreatedAt = reader.IsDBNull(createdAtOrdinal)
                                ? null
                                : reader.GetDateTime(createdAtOrdinal),
                            ContentCode = reader.GetString(contentCodeOrdinal),
                            QuestionContentCode = reader.GetString(questionContentCodeOrdinal),
                            ReviewStatusId = reader.GetByte(reviewStatusIdOrdinal),
                            ReviewNote = reader.IsDBNull(reviewNoteOrdinal)
                                ? null
                                : reader.GetString(reviewNoteOrdinal),
                        }
                    );
                }

                return result;
            }
            finally
            {
                if (!wasOpen)
                {
                    await connection.CloseAsync();
                }
            }
        }

        public async Task UpdateContentReviewStatusAsync(
            byte entityTypeId,
            int entityId,
            byte reviewStatusId,
            string? reviewNote
        )
        {
            var connection = _context.Database.GetDbConnection();
            bool wasOpen = connection.State == System.Data.ConnectionState.Open;

            if (!wasOpen)
                await connection.OpenAsync();

            try
            {
                using var command = connection.CreateCommand();

                command.CommandText = "dbo.sp_UpdateContentReviewStatus";
                command.CommandType = System.Data.CommandType.StoredProcedure;

                command.Parameters.Add(
                    new SqlParameter("@EntityTypeId", System.Data.SqlDbType.TinyInt)
                    {
                        Value = entityTypeId,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@EntityId", System.Data.SqlDbType.Int) { Value = entityId }
                );

                command.Parameters.Add(
                    new SqlParameter("@ReviewStatusId", System.Data.SqlDbType.TinyInt)
                    {
                        Value = reviewStatusId,
                    }
                );

                command.Parameters.Add(
                    new SqlParameter("@ReviewNote", System.Data.SqlDbType.NVarChar, 1000)
                    {
                        Value = (object?)reviewNote ?? DBNull.Value,
                    }
                );

                await command.ExecuteNonQueryAsync();
            }
            catch (SqlException ex) when (ex.Number == 50404)
            {
                throw new KeyNotFoundException("Content not found.", ex);
            }
            finally
            {
                if (!wasOpen)
                    await connection.CloseAsync();
            }
        }

        private async Task<int> ExecuteCreateProcedureAsync(
            string procedureName,
            params SqlParameter[] parameters
        )
        {
            var connection = _context.Database.GetDbConnection();
            bool wasOpen = connection.State == System.Data.ConnectionState.Open;

            if (!wasOpen)
                await connection.OpenAsync();

            try
            {
                using var command = connection.CreateCommand();

                command.CommandText = procedureName;
                command.CommandType = System.Data.CommandType.StoredProcedure;

                command.Parameters.AddRange(parameters);

                var result = await command.ExecuteScalarAsync();

                if (result == null || result == DBNull.Value)
                    throw new InvalidOperationException(
                        $"Stored procedure '{procedureName}' did not return a record ID."
                    );

                return Convert.ToInt32(result);
            }
            finally
            {
                if (!wasOpen)
                    await connection.CloseAsync();
            }
        }

        private async Task<ContentEntityUpdateResult> ExecuteContentEntityUpdateProcedureAsync(
            string procedureName,
            params SqlParameter[] parameters
        )
        {
            var connection = _context.Database.GetDbConnection();
            bool wasOpen = connection.State == System.Data.ConnectionState.Open;

            if (!wasOpen)
                await connection.OpenAsync();

            try
            {
                using var command = connection.CreateCommand();

                command.CommandText = procedureName;
                command.CommandType = System.Data.CommandType.StoredProcedure;
                command.Parameters.AddRange(parameters);

                using var reader = await command.ExecuteReaderAsync();

                if (!await reader.ReadAsync() || reader.IsDBNull(0))
                {
                    throw new InvalidOperationException(
                        $"Stored procedure '{procedureName}' did not return the updated entity ID."
                    );
                }

                var result = new ContentEntityUpdateResult { EntityId = reader.GetInt32(0) };

                if (await reader.NextResultAsync())
                {
                    while (await reader.ReadAsync())
                    {
                        if (!reader.IsDBNull(0))
                            result.RemovedImageUrls.Add(reader.GetString(0));
                    }
                }

                return result;
            }
            finally
            {
                if (!wasOpen)
                    await connection.CloseAsync();
            }
        }
    }
}
