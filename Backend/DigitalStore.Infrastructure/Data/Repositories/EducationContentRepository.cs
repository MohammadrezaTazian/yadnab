using System.Collections.Generic;
using System.Data;
using System.Data.Common;
using System.Threading.Tasks;
using DigitalStore.Domain.Entities;
using DigitalStore.Domain.Interfaces;
using Microsoft.EntityFrameworkCore;

namespace DigitalStore.Infrastructure.Data.Repositories
{
    public class EducationContentRepository : IEducationContentRepository
    {
        private readonly ApplicationDbContext _context;

        public EducationContentRepository(ApplicationDbContext context)
        {
            _context = context;
        }

        private static ContentBlock MapReaderToContentBlock(DbDataReader reader)
        {
            return new ContentBlock
            {
                Id = reader.GetInt32(reader.GetOrdinal("Id")),
                EntityTypeId = reader.GetInt32(reader.GetOrdinal("EntityTypeId")),
                EntityId = reader.GetInt32(reader.GetOrdinal("EntityId")),
                BlockType = reader.GetString(reader.GetOrdinal("BlockType")),
                DisplayOrder = reader.GetInt32(reader.GetOrdinal("DisplayOrder")),
                TextContent = reader.IsDBNull(reader.GetOrdinal("TextContent"))
                    ? null
                    : reader.GetString(reader.GetOrdinal("TextContent")),
                ContentImageId = reader.IsDBNull(reader.GetOrdinal("ContentImageId"))
                    ? null
                    : reader.GetInt32(reader.GetOrdinal("ContentImageId")),
                MediaUrl = reader.IsDBNull(reader.GetOrdinal("MediaUrl"))
                    ? null
                    : reader.GetString(reader.GetOrdinal("MediaUrl")),
                CreatedAt = reader.GetDateTime(reader.GetOrdinal("CreatedAt")),
            };
        }

        public async Task<IEnumerable<EducationContent>> GetByTopicIdAsync(
            int topicId,
            int? currentUserId = null
        )
        {
            var contentsMap = new Dictionary<int, EducationContent>();
            var connection = _context.Database.GetDbConnection();
            bool wasOpen = connection.State == ConnectionState.Open;
            if (!wasOpen)
                await connection.OpenAsync();

            try
            {
                using (var command = connection.CreateCommand())
                {
                    command.CommandText = "sp_GetEducationContentsByTopicId";
                    command.CommandType = CommandType.StoredProcedure;

                    var param = command.CreateParameter();
                    param.ParameterName = "@TopicId";
                    param.Value = topicId;
                    command.Parameters.Add(param);

                    var userParam = command.CreateParameter();
                    userParam.ParameterName = "@CurrentUserId";
                    userParam.Value = currentUserId ?? (object)DBNull.Value;
                    command.Parameters.Add(userParam);

                    using (var reader = await command.ExecuteReaderAsync())
                    {
                        // 1. Read Contents
                        while (await reader.ReadAsync())
                        {
                            var ec = MapReaderToEntity(reader);
                            contentsMap[ec.Id] = ec;
                        }

                        // 2. Read Images
                        if (await reader.NextResultAsync())
                        {
                            while (await reader.ReadAsync())
                            {
                                var image = new ContentImage
                                {
                                    Id = reader.GetInt32(reader.GetOrdinal("Id")),
                                    ImageUrl = reader.IsDBNull(reader.GetOrdinal("ImageUrl"))
                                        ? ""
                                        : reader.GetString(reader.GetOrdinal("ImageUrl")),
                                    DisplayOrder = reader.IsDBNull(
                                        reader.GetOrdinal("DisplayOrder")
                                    )
                                        ? 0
                                        : reader.GetInt32(reader.GetOrdinal("DisplayOrder")),
                                    AltText = reader.IsDBNull(reader.GetOrdinal("AltText"))
                                        ? null
                                        : reader.GetString(reader.GetOrdinal("AltText")),
                                    EntityTypeId = reader.GetInt32(
                                        reader.GetOrdinal("EntityTypeId")
                                    ),
                                    EntityId = reader.GetInt32(reader.GetOrdinal("EntityId")),
                                };

                                if (contentsMap.TryGetValue(image.EntityId, out var ec))
                                {
                                    ec.Images.Add(image);
                                }
                            }
                        }
                        // 3. Read Content Blocks
                        if (await reader.NextResultAsync())
                        {
                            while (await reader.ReadAsync())
                            {
                                var block = MapReaderToContentBlock(reader);

                                if (
                                    block.EntityTypeId == 3
                                    && contentsMap.TryGetValue(block.EntityId, out var content)
                                )
                                {
                                    content.Blocks.Add(block);
                                }
                            }
                        }
                    }
                }
            }
            finally
            {
                if (!wasOpen)
                    await connection.CloseAsync();
            }

            return contentsMap.Values;
        }

        public async Task<EducationContent?> GetByIdAsync(int id, int? currentUserId = null)
        {
            EducationContent? content = null;
            var connection = _context.Database.GetDbConnection();
            bool wasOpen = connection.State == ConnectionState.Open;
            if (!wasOpen)
                await connection.OpenAsync();

            try
            {
                using (var command = connection.CreateCommand())
                {
                    command.CommandText = "sp_GetEducationContentById";
                    command.CommandType = CommandType.StoredProcedure;

                    var param = command.CreateParameter();
                    param.ParameterName = "@Id";
                    param.Value = id;
                    command.Parameters.Add(param);

                    var userParam = command.CreateParameter();
                    userParam.ParameterName = "@CurrentUserId";
                    userParam.Value = currentUserId ?? (object)DBNull.Value;
                    command.Parameters.Add(userParam);

                    using (var reader = await command.ExecuteReaderAsync())
                    {
                        // 1. Read Content
                        if (await reader.ReadAsync())
                        {
                            content = MapReaderToEntity(reader);
                        }

                        // 2. Read Images
                        if (content != null && await reader.NextResultAsync())
                        {
                            while (await reader.ReadAsync())
                            {
                                var image = new ContentImage
                                {
                                    Id = reader.GetInt32(reader.GetOrdinal("Id")),
                                    ImageUrl = reader.IsDBNull(reader.GetOrdinal("ImageUrl"))
                                        ? ""
                                        : reader.GetString(reader.GetOrdinal("ImageUrl")),
                                    DisplayOrder = reader.IsDBNull(
                                        reader.GetOrdinal("DisplayOrder")
                                    )
                                        ? 0
                                        : reader.GetInt32(reader.GetOrdinal("DisplayOrder")),
                                    AltText = reader.IsDBNull(reader.GetOrdinal("AltText"))
                                        ? null
                                        : reader.GetString(reader.GetOrdinal("AltText")),
                                    EntityTypeId = reader.GetInt32(
                                        reader.GetOrdinal("EntityTypeId")
                                    ),
                                    EntityId = reader.GetInt32(reader.GetOrdinal("EntityId")),
                                    ImageTypeId = reader.GetInt32(reader.GetOrdinal("ImageTypeId")),
                                };
                                content.Images.Add(image);
                            }
                        }
                        // 3. Read Content Blocks
                        if (content != null && await reader.NextResultAsync())
                        {
                            while (await reader.ReadAsync())
                            {
                                var block = MapReaderToContentBlock(reader);

                                if (block.EntityTypeId == 3 && block.EntityId == content.Id)
                                {
                                    content.Blocks.Add(block);
                                }
                            }
                        }
                    }
                }
            }
            finally
            {
                if (!wasOpen)
                    await connection.CloseAsync();
            }

            return content;
        }

        private EducationContent MapReaderToEntity(System.Data.Common.DbDataReader reader)
        {
            return new EducationContent
            {
                Id = reader.GetInt32(reader.GetOrdinal("Id")),
                TopicId = reader.GetInt32(reader.GetOrdinal("TopicId")),
                Title = reader.IsDBNull(reader.GetOrdinal("Title"))
                    ? ""
                    : reader.GetString(reader.GetOrdinal("Title")),
                ContentText = reader.IsDBNull(reader.GetOrdinal("ContentText"))
                    ? ""
                    : reader.GetString(reader.GetOrdinal("ContentText")),
                MediaUrl = reader.IsDBNull(reader.GetOrdinal("MediaUrl"))
                    ? null
                    : reader.GetString(reader.GetOrdinal("MediaUrl")),
                MediaType = reader.IsDBNull(reader.GetOrdinal("MediaType"))
                    ? "Text"
                    : reader.GetString(reader.GetOrdinal("MediaType")),
                TeacherName = reader.IsDBNull(reader.GetOrdinal("TeacherName"))
                    ? null
                    : reader.GetString(reader.GetOrdinal("TeacherName")),
                CreatedAt = reader.IsDBNull(reader.GetOrdinal("CreatedAt"))
                    ? System.DateTime.UtcNow
                    : reader.GetDateTime(reader.GetOrdinal("CreatedAt")),
                IsLiked =
                    !reader.IsDBNull(reader.GetOrdinal("IsLiked"))
                    && reader.GetBoolean(reader.GetOrdinal("IsLiked")),
            };
        }
    }
}
