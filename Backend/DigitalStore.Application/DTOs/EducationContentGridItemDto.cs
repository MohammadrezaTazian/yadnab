using System;

namespace DigitalStore.Application.DTOs
{
    public class EducationContentGridItemDto
    {
        public int EducationContentId { get; set; }
        public int PackageId { get; set; }
        public int TopicId { get; set; }

        public string PackageName { get; set; } = string.Empty;
        public string TopicTitle { get; set; } = string.Empty;
        public string Title { get; set; } = string.Empty;

        public string? TeacherName { get; set; }
        public string? ContentSummary { get; set; }
        public string? CreatedByName { get; set; }
        public DateTime? CreatedAt { get; set; }
        public string ContentCode { get; set; } = string.Empty;
        public byte ReviewStatusId { get; set; }
        public string? ReviewNote { get; set; }
    }
}
