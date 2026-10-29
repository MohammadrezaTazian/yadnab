using System;

namespace DigitalStore.Domain.Entities
{
    public class ContentBlock
    {
        public int Id { get; set; }
        public int EntityTypeId { get; set; }
        public int EntityId { get; set; }
        public required string BlockType { get; set; }
        public int DisplayOrder { get; set; }
        public string? TextContent { get; set; }
        public int? ContentImageId { get; set; }
        public string? MediaUrl { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}