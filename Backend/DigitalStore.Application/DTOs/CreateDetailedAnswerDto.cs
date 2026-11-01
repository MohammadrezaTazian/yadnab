using System.Collections.Generic;

namespace DigitalStore.Application.DTOs
{
    public class CreateDetailedAnswerDto
    {
        public int QuestionId { get; set; }
        public string? AnswerText { get; set; }
        public string? AnswerAuthor { get; set; }
        public int? AnswerYear { get; set; }

        public List<ContentImageInputDto> Images { get; set; } = new();
        public List<CreateContentBlockInputDto> Blocks { get; set; } = new();
    }
}
