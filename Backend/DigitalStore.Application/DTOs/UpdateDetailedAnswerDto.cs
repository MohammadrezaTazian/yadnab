
using System.Collections.Generic;

namespace DigitalStore.Application.DTOs
{
    public class UpdateDetailedAnswerDto
    {
        public string? AnswerText { get; set; }

        public string? AnswerAuthor { get; set; }

        public int? AnswerYear { get; set; }

        public List<UpdateContentImageInputDto> Images { get; set; } = new();

        public List<UpdateContentBlockInputDto> Blocks { get; set; } = new();
    }
}
