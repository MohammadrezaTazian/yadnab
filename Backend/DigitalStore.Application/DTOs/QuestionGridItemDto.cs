using System;

namespace DigitalStore.Application.DTOs
{
    public class QuestionGridItemDto
    {
        public int QuestionId { get; set; }
        public int PackageId { get; set; }
        public int TopicId { get; set; }

        public string PackageName { get; set; } = string.Empty;
        public string TopicTitle { get; set; } = string.Empty;
        public string QuestionText { get; set; } = string.Empty;

        public string? QuestionDesigner { get; set; }
        public int? QuestionYear { get; set; }

        public int DifficultyLevelId { get; set; }
        public string DifficultyLevelName { get; set; } = string.Empty;
        public string DifficultyLevelNameEn { get; set; } = string.Empty;

        public int DetailedAnswerCount { get; set; }

        public DateTime? CreatedAt { get; set; }
        public string ContentCode { get; set; } = string.Empty;
        public byte ReviewStatusId { get; set; }
        public string? ReviewNote { get; set; }
    }
}
