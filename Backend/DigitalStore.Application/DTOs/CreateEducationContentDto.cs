using System.Collections.Generic;

namespace DigitalStore.Application.DTOs
{
    public class CreateEducationContentDto
    {
        public int TopicId { get; set; }
        public required string Title { get; set; }
        public string? ContentText { get; set; }
        public string? MediaUrl { get; set; }
        public string? MediaType { get; set; }
        public string? TeacherName { get; set; }

        public List<ContentImageInputDto> Images { get; set; } = new();
        public List<CreateContentBlockInputDto> Blocks { get; set; } = new();
    }
}
