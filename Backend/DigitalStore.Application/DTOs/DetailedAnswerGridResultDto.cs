using System.Collections.Generic;

namespace DigitalStore.Application.DTOs
{
    public class DetailedAnswerGridResultDto
    {
        public List<DetailedAnswerGridItemDto> Items { get; set; } = new();
        public int TotalCount { get; set; }
        public int Page { get; set; }
        public int PageSize { get; set; }
    }
}