namespace DigitalStore.Application.DTOs
{
    public class EducationContentDto
    {
        public int Id { get; set; }
        public int TopicId { get; set; }
        public required string Title { get; set; }
        public required string ContentText { get; set; }
        public string? MediaUrl { get; set; }
        public required string MediaType { get; set; } // "Text", "Image", "Video"
        public string? TeacherName { get; set; }
        public required string CreatedAt { get; set; } // Formatted Date
        public bool IsLiked { get; set; }
        public List<ContentImageDto> Images { get; set; } = new List<ContentImageDto>();
        public List<ContentBlockDto> Blocks { get; set; } = new List<ContentBlockDto>();
    }
}
