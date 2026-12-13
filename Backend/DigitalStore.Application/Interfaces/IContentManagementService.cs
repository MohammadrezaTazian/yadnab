using System.Collections.Generic;
using System.Threading.Tasks;
using DigitalStore.Application.DTOs;

namespace DigitalStore.Application.Interfaces
{
    public interface IContentManagementService
    {
        Task<List<EntitySearchResultDto>> SearchEntitiesAsync(int entityTypeId, string? searchText);
        Task<List<DifficultyLevelDto>> GetDifficultyLevelsAsync();
        Task<ContentImageDto?> UploadImageAsync(
            UploadContentImageDto uploadDto,
            string? webRootPath = null
        );

        Task<int> CreateQuestionAsync(ContentManagementFormDto form);

        Task<int> CreateDetailedAnswerAsync(int questionId, ContentManagementFormDto form);

        Task<int> CreateEducationContentAsync(ContentManagementFormDto form);

        Task<int> UpdateEducationContentAsync(
            int educationContentId,
            ContentManagementFormDto form
        );

        Task<int> UpdateQuestionAsync(int questionId, ContentManagementFormDto form);

        Task<int> UpdateDetailedAnswerAsync(int detailedAnswerId, ContentManagementFormDto form);
        Task<EducationContentGridResultDto> GetEducationContentsGridAsync(
            EducationContentGridFilterDto filter
        );
        Task<QuestionGridResultDto> GetQuestionsGridAsync(QuestionGridFilterDto filter);
        Task<DetailedAnswerGridResultDto> GetDetailedAnswersGridAsync(
            DetailedAnswerGridFilterDto filter
        );
        Task UpdateContentReviewStatusAsync(
            string contentType,
            int contentId,
            ReviewContentRequestDto request
        );
    }
}
