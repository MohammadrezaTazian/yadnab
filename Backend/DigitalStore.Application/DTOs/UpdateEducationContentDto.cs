using System.Collections.Generic;

namespace DigitalStore.Application.DTOs
{
    public class UpdateEducationContentDto
    {
        public int TopicId { get; set; }
        public required string Title { get; set; }
        public string? ContentText { get; set; }
        public string? MediaUrl { get; set; }
        public string? MediaType { get; set; }
        public string? TeacherName { get; set; }

        public List<UpdateContentImageInputDto> Images { get; set; } = new();
        public List<UpdateContentBlockInputDto> Blocks { get; set; } = new();
    }
}