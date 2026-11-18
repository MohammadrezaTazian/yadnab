using System.Collections.Generic;

namespace DigitalStore.Domain.Entities
{
    public class QuestionGridResult
    {
        public List<QuestionGridItem> Items { get; set; } = new();
        public int TotalCount { get; set; }
    }
}