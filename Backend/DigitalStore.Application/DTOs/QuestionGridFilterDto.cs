using System;

namespace DigitalStore.Application.DTOs
{
    public class QuestionGridFilterDto
    {
        public int Page { get; set; } = 1;
        public int PageSize { get; set; } = 20;

        public string? Search { get; set; }
        public string? PackageName { get; set; }
        public string? TopicTitle { get; set; }
        public string? QuestionText { get; set; }
        public string? QuestionDesigner { get; set; }

        public int? DifficultyLevelId { get; set; }
        public int? QuestionYear { get; set; }

        public DateTime? CreatedFrom { get; set; }
        public DateTime? CreatedTo { get; set; }

        public int ReviewStatusId { get; set; } = 0;

        public string SortBy { get; set; } = "createdAt";
        public string SortDirection { get; set; } = "DESC";
    }
}
