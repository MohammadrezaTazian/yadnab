namespace DigitalStore.Application.DTOs
{
    public class UpdateContentBlockInputDto
    {
        public required string BlockType { get; set; }
        public int DisplayOrder { get; set; }
        public string? TextContent { get; set; }
        public int? ContentImageId { get; set; }
        public string? FileKey { get; set; }
        public string? MediaUrl { get; set; }
    }
}