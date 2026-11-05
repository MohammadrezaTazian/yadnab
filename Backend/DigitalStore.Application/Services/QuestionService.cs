using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using DigitalStore.Application.DTOs;
using DigitalStore.Application.Interfaces;
using DigitalStore.Domain.Entities;
using DigitalStore.Domain.Interfaces;

namespace DigitalStore.Application.Services
{
    public class QuestionService : IQuestionService
    {
        private readonly IQuestionRepository _questionRepository;

        public QuestionService(IQuestionRepository questionRepository)
        {
            _questionRepository = questionRepository;
        }

        public async Task<IEnumerable<QuestionDto>> GetQuestionsByTopicIdAsync(
            int topicId,
            int? currentUserId = null
        )
        {
            var questions = await _questionRepository.GetQuestionsByTopicIdAsync(
                topicId,
                currentUserId
            );
            return questions.Select(q => MapToQuestionDto(q));
        }

        public async Task<QuestionDto?> GetQuestionByIdAsync(int id, int? currentUserId = null)
        {
            var q = await _questionRepository.GetQuestionByIdAsync(id, currentUserId);
            if (q == null)
                return null;

            return MapToQuestionDto(q);
        }

        private static QuestionDto MapToQuestionDto(Question q)
        {
            return new QuestionDto
            {
                Id = q.Id,
                TopicId = q.TopicId,
                QuestionText = q.QuestionText,
                Option1 = q.Option1,
                Option2 = q.Option2,
                Option3 = q.Option3,
                Option4 = q.Option4,
                CorrectOption = q.CorrectOption,
                QuestionFullImage = q
                    .QuestionImages.FirstOrDefault(i => i.ImageTypeId == 1)
                    ?.ImageUrl,
                QuestionImages = q
                    .QuestionImages.Select(i => new ContentImageDto
                    {
                        Id = i.Id,
                        ImageUrl = i.ImageUrl,
                        DisplayOrder = i.DisplayOrder,
                        AltText = i.AltText,
                        EntityTypeId = i.EntityTypeId,
                        EntityId = i.EntityId,
                        ImageTypeId = i.ImageTypeId,
                    })
                    .ToList(),
                Blocks = q
                    .Blocks.Select(b => new ContentBlockDto
                    {
                        Id = b.Id,
                        EntityTypeId = b.EntityTypeId,
                        EntityId = b.EntityId,
                        BlockType = b.BlockType,
                        DisplayOrder = b.DisplayOrder,
                        TextContent = b.TextContent,
                        ContentImageId = b.ContentImageId,
                        MediaUrl = b.MediaUrl,
                    })
                    .ToList(),
                QuestionDesigner = q.QuestionDesigner,
                QuestionYear = q.QuestionYear,
                DifficultyLevelId = q.DifficultyLevelId,
                DifficultyLevelName = q.DifficultyLevel?.Name,
                IsLiked = q.IsLiked,
                DetailedAnswers = q
                    .DetailedAnswers.Select(answer => new DetailedAnswerDto
                    {
                        Id = answer.Id,
                        QuestionId = answer.QuestionId,
                        AnswerText = answer.AnswerText,

                        FullAnswerImage = answer
                            .AnswerImages.FirstOrDefault(i => i.ImageTypeId == 1)
                            ?.ImageUrl,

                        AnswerImages = answer
                            .AnswerImages.Select(i => new ContentImageDto
                            {
                                Id = i.Id,
                                ImageUrl = i.ImageUrl,
                                DisplayOrder = i.DisplayOrder,
                                AltText = i.AltText,
                                EntityTypeId = i.EntityTypeId,
                                EntityId = i.EntityId,
                                ImageTypeId = i.ImageTypeId,
                            })
                            .ToList(),

                        Blocks = answer
                            .Blocks.Select(b => new ContentBlockDto
                            {
                                Id = b.Id,
                                EntityTypeId = b.EntityTypeId,
                                EntityId = b.EntityId,
                                BlockType = b.BlockType,
                                DisplayOrder = b.DisplayOrder,
                                TextContent = b.TextContent,
                                ContentImageId = b.ContentImageId,
                                MediaUrl = b.MediaUrl,
                            })
                            .ToList(),

                        AnswerAuthor = answer.AnswerAuthor,
                        AnswerYear = answer.AnswerYear,
                        IsLiked = answer.IsLiked,
                    })
                    .ToList(),
            };
        }
    }
}
