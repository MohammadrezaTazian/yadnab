using System.Collections.Generic;

namespace DigitalStore.Domain.Entities
{
    public class EducationContentGridResult
    {
        public List<EducationContentGridItem> Items { get; set; } = new();
        public int TotalCount { get; set; }
    }
}
