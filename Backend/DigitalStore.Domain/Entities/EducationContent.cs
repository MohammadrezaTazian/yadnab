using DigitalStore.Domain.Common;

namespace DigitalStore.Domain.Entities
{
    public class EducationContent : BaseEntity
    {
        public int TopicId { get; set; }
        public required string Title { get; set; }
        public required string ContentText { get; set; }
        public string? MediaUrl { get; set; }
        public required string MediaType { get; set; } // "Text", "Image", "Video"
        public string? TeacherName { get; set; }
        
        // Navigation Property
        public Topic Topic { get; set; } = null!;
        public List<ContentImage> Images { get; set; } = new List<ContentImage>();
        public List<ContentBlock> Blocks { get; set; } = new List<ContentBlock>();
        
        public bool IsLiked { get; set; }
    }
}
