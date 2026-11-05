using System.Collections.Generic;

namespace DigitalStore.Application.DTOs
{
    public class QuestionDto
    {
        public int Id { get; set; }
        public int TopicId { get; set; }
        public required string QuestionText { get; set; }
        public required string Option1 { get; set; }
        public required string Option2 { get; set; }
        public required string Option3 { get; set; }
        public required string Option4 { get; set; }
        public int CorrectOption { get; set; }
        public string? QuestionFullImage { get; set; }
        public List<ContentImageDto> QuestionImages { get; set; } = new List<ContentImageDto>();
        public List<ContentBlockDto> Blocks { get; set; } = new List<ContentBlockDto>();
        public string? QuestionDesigner { get; set; }
        public int QuestionYear { get; set; }
        public int DifficultyLevelId { get; set; }
        public string? DifficultyLevelName { get; set; }
        
        public List<DetailedAnswerDto> DetailedAnswers { get; set; } = new();
        public bool IsLiked { get; set; }
    }

    public class DetailedAnswerDto
    {
        public int Id { get; set; }
        public int QuestionId { get; set; }
        public required string AnswerText { get; set; }
        public string? FullAnswerImage { get; set; }
        public List<ContentImageDto> AnswerImages { get; set; } = new List<ContentImageDto>();
        public List<ContentBlockDto> Blocks { get; set; } = new List<ContentBlockDto>();
        public string? AnswerAuthor { get; set; }
        public int AnswerYear { get; set; }
        public bool IsLiked { get; set; }
    }
}
