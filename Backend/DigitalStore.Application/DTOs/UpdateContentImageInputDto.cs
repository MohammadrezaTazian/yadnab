namespace DigitalStore.Application.DTOs
{
    public class UpdateContentImageInputDto
    {
        public int? ContentImageId { get; set; }
        public string? FileKey { get; set; }
        public string? AltText { get; set; }
        public int DisplayOrder { get; set; }
        public int ImageTypeId { get; set; } = 6;
    }
}