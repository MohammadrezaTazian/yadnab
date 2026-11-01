using System;

namespace DigitalStore.Application.DTOs
{
    public class CreateContentBlockInputDto
    {
        public required string BlockType { get; set; }
        public int DisplayOrder { get; set; }
        public string? TextContent { get; set; }
        public string? FileKey { get; set; }
        public string? MediaUrl { get; set; }
    }
}
