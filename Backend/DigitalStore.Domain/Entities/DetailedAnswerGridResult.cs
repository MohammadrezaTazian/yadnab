using System.Collections.Generic;

namespace DigitalStore.Domain.Entities
{
    public class DetailedAnswerGridResult
    {
        public List<DetailedAnswerGridItem> Items { get; set; } = new();
        public int TotalCount { get; set; }
    }
}