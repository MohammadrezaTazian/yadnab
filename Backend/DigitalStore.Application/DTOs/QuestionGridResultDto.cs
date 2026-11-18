using System.Collections.Generic;

namespace DigitalStore.Application.DTOs
{
    public class QuestionGridResultDto
    {
        public List<QuestionGridItemDto> Items { get; set; } = new();
        public int TotalCount { get; set; }
        public int Page { get; set; }
        public int PageSize { get; set; }
    }
}