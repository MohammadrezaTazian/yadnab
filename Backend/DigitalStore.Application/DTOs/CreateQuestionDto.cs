using System.Collections.Generic;

namespace DigitalStore.Application.DTOs
{
    public class CreateQuestionDto
    {
        public int TopicId { get; set; }
        public required string QuestionText { get; set; }
        public required string Option1 { get; set; }
        public required string Option2 { get; set; }
        public required string Option3 { get; set; }
        public required string Option4 { get; set; }
        public int CorrectOption { get; set; }
        public int DifficultyLevelId { get; set; }
        public string? QuestionDesigner { get; set; }
        public int? QuestionYear { get; set; }

        public List<ContentImageInputDto> Images { get; set; } = new();
        public List<CreateContentBlockInputDto> Blocks { get; set; } = new();
    }
}
