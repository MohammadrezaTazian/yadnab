using System.Collections.Generic;
using Microsoft.AspNetCore.Http;

namespace DigitalStore.Application.DTOs
{
    public class ContentManagementFormDto
    {
        public required string Data { get; set; }

        public List<IFormFile> Files { get; set; } = new();

        public List<string> FileKeys { get; set; } = new();
    }
}
