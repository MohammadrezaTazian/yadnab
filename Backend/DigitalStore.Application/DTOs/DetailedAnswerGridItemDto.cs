using System;

namespace DigitalStore.Application.DTOs
{
    public class DetailedAnswerGridItemDto
    {
        public int DetailedAnswerId { get; set; }
        public int QuestionId { get; set; }
        public int PackageId { get; set; }
        public int TopicId { get; set; }

        public string PackageName { get; set; } = string.Empty;
        public string TopicTitle { get; set; } = string.Empty;
        public string QuestionText { get; set; } = string.Empty;

        public string? AnswerText { get; set; }
        public string? AnswerAuthor { get; set; }
        public int? AnswerYear { get; set; }
        public string? SourceCode { get; set; }

        public DateTime? CreatedAt { get; set; }
        public string ContentCode { get; set; } = string.Empty;
        public string QuestionContentCode { get; set; } = string.Empty;
        public byte ReviewStatusId { get; set; }
        public string? ReviewNote { get; set; }
    }
}
