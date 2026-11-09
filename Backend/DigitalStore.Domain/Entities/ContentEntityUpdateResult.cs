using System.Collections.Generic;

namespace DigitalStore.Domain.Entities
{
    public class ContentEntityUpdateResult
    {
        public int EntityId { get; set; }

        public List<string> RemovedImageUrls { get; set; } = new();
    }
}