using System.Collections.Generic;
using System.Threading.Tasks;
using DigitalStore.Domain.Entities;

namespace DigitalStore.Domain.Interfaces
{
    public interface IContentManagementRepository
    {
        Task<List<EntitySearchResult>> SearchEntitiesAsync(int entityTypeId, string? searchText);
        Task<List<DifficultyLevel>> GetDifficultyLevelsAsync();
        Task<ContentImage?> AddContentImageAsync(
            int entityTypeId,
            int entityId,
            string imageUrl,
            string? altText,
            int displayOrder,
            int imageTypeId = 6
        );

        Task<int> CreateQuestionAsync(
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
        );

        Task<int> CreateDetailedAnswerAsync(
            int questionId,
            string? answerText,
            string? answerAuthor,
            int? answerYear,
            string imagesJson,
            string blocksJson
        );

        Task<int> CreateEducationContentAsync(
            int topicId,
            string title,
            string? contentText,
            string? mediaUrl,
            string? mediaType,
            string? teacherName,
            string imagesJson,
            string blocksJson
        );
        Task<EducationContentUpdateResult> UpdateEducationContentAsync(
            int educationContentId,
            int topicId,
            string title,
            string? contentText,
            string? mediaUrl,
            string? mediaType,
            string? teacherName,
            string imagesJson,
            string blocksJson
        );
        Task<ContentEntityUpdateResult> UpdateQuestionAsync(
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
        );

        Task<ContentEntityUpdateResult> UpdateDetailedAnswerAsync(
            int detailedAnswerId,
            string? answerText,
            string? answerAuthor,
            int? answerYear,
            string imagesJson,
            string blocksJson
        );
        Task<EducationContentGridResult> GetEducationContentsGridAsync(
            EducationContentGridFilter filter
        );
        Task<QuestionGridResult> GetQuestionsGridAsync(QuestionGridFilter filter);
        Task<DetailedAnswerGridResult> GetDetailedAnswersGridAsync(DetailedAnswerGridFilter filter);
        Task UpdateContentReviewStatusAsync(
            byte entityTypeId,
            int entityId,
            byte reviewStatusId,
            string? reviewNote
        );
    }
}
