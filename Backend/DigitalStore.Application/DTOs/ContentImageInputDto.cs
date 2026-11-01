namespace DigitalStore.Application.DTOs
{
    public class ContentImageInputDto
    {
        public required string FileKey { get; set; }
        public string? AltText { get; set; }
        public int DisplayOrder { get; set; }
        public int ImageTypeId { get; set; } = 6;
    }
}
