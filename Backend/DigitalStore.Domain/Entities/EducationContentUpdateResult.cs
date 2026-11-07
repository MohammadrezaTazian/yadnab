using System.Collections.Generic;

namespace DigitalStore.Domain.Entities
{
    public class EducationContentUpdateResult
    {
        public int EducationContentId { get; set; }
        public List<string> RemovedImageUrls { get; set; } = new();
    }
}