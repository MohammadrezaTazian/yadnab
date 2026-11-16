using System.Collections.Generic;

namespace DigitalStore.Application.DTOs
{
    public class EducationContentGridResultDto
    {
        public List<EducationContentGridItemDto> Items { get; set; } = new();
        public int TotalCount { get; set; }
        public int Page { get; set; }
        public int PageSize { get; set; }
    }
}
