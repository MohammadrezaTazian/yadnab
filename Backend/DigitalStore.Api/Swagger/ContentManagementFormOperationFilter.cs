
using System.Collections.Generic;
using Microsoft.OpenApi.Models;
using Swashbuckle.AspNetCore.SwaggerGen;

namespace DigitalStore.Api.Swagger
{
    public class ContentManagementFormOperationFilter : IOperationFilter
    {
        public void Apply(OpenApiOperation operation, OperationFilterContext context)
        {
            var path = context.ApiDescription.RelativePath?.Trim('/');
            var method = context.ApiDescription.HttpMethod;

            if (!string.Equals(method, "POST", System.StringComparison.OrdinalIgnoreCase))
                return;

            var targetPaths = new HashSet<string>(
                System.StringComparer.OrdinalIgnoreCase)
            {
                "api/ContentManagement/questions",
                "api/ContentManagement/questions/{questionId}/detailed-answer",
                "api/ContentManagement/education-contents"
            };

            if (path == null || !targetPaths.Contains(path))
                return;

            operation.RequestBody = new OpenApiRequestBody
            {
                Required = true,
                Content =
                {
                    ["multipart/form-data"] = new OpenApiMediaType
                    {
                        Schema = new OpenApiSchema
                        {
                            Type = "object",
                            Required = new HashSet<string> { "Data" },
                            Properties =
                            {
                                ["Data"] = new OpenApiSchema
                                {
                                    Type = "string",
                                    Description = "JSON payload"
                                },
                                ["Files"] = new OpenApiSchema
                                {
                                    Type = "array",
                                    Items = new OpenApiSchema
                                    {
                                        Type = "string",
                                        Format = "binary"
                                    }
                                },
                                ["FileKeys"] = new OpenApiSchema
                                {
                                    Type = "array",
                                    Items = new OpenApiSchema
                                    {
                                        Type = "string"
                                    }
                                }
                            }
                        },
                        Encoding =
                        {
                            ["FileKeys"] = new OpenApiEncoding
                            {
                                Style = ParameterStyle.Form,
                                Explode = true
                            }
                        }
                    }
                }
            };
        }
    }
}
