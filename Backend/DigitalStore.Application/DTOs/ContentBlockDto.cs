namespace DigitalStore.Application.DTOs
{
    public class ContentBlockDto
    {
        public int Id { get; set; }
        public int EntityTypeId { get; set; }
        public int EntityId { get; set; }
        public required string BlockType { get; set; }
        public int DisplayOrder { get; set; }
        public string? TextContent { get; set; }
        public int? ContentImageId { get; set; }
        public string? MediaUrl { get; set; }
    }
}