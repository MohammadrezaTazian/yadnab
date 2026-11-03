using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.Json;
using System.Text.Json.Serialization;
using System.Threading.Tasks;
using DigitalStore.Application.DTOs;
using DigitalStore.Application.Interfaces;
using DigitalStore.Domain.Interfaces;
using Microsoft.Extensions.Logging;

namespace DigitalStore.Application.Services
{
    public class ContentManagementService : IContentManagementService
    {
        private readonly IContentManagementRepository _repository;
        private readonly IFileStorageService _fileStorageService;
        private readonly ILogger<ContentManagementService> _logger;

        private static readonly JsonSerializerOptions JsonOptions = new()
        {
            PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
            PropertyNameCaseInsensitive = true
        };

        public ContentManagementService(
            IContentManagementRepository repository,
            IFileStorageService fileStorageService,
            ILogger<ContentManagementService> logger)
        {
            _repository = repository;
            _fileStorageService = fileStorageService;
            _logger = logger;
        }

        public async Task<List<DifficultyLevelDto>> GetDifficultyLevelsAsync()
        {
            var levels = await _repository.GetDifficultyLevelsAsync();

            return levels.Select(level => new DifficultyLevelDto
            {
                Id = level.Id,
                Name = level.Name,
                NameEn = level.NameEn
            }).ToList();
        }
        public async Task<List<EntitySearchResultDto>> SearchEntitiesAsync(
            int entityTypeId,
            string? searchText)
        {
            var entities = await _repository.SearchEntitiesAsync(entityTypeId, searchText);

            return entities.Select(e => new EntitySearchResultDto
            {
                Id = e.Id,
                Title = e.Title,
                ExistingImageUrl = e.ExistingImageUrl
            }).ToList();
        }

        public async Task<ContentImageDto?> UploadImageAsync(
            UploadContentImageDto uploadDto,
            string? webRootPath = null)
        {
            if (uploadDto.ImageFile == null || uploadDto.ImageFile.Length == 0)
                return null;

            string subFolder = uploadDto.EntityTypeId switch
            {
                1 => "questions",
                2 => "answers",
                3 => "edu",
                _ => "others"
            };

            string? relativeUrl = null;

            try
            {
                relativeUrl = await _fileStorageService.SaveFileAsync(
                    uploadDto.ImageFile,
                    subFolder);

                var contentImage = await _repository.AddContentImageAsync(
                    uploadDto.EntityTypeId,
                    uploadDto.EntityId,
                    relativeUrl,
                    uploadDto.AltText,
                    uploadDto.DisplayOrder,
                    uploadDto.ImageTypeId);

                if (contentImage == null)
                {
                    await CleanupFilesAsync(new[] { relativeUrl });
                    return null;
                }

                return new ContentImageDto
                {
                    Id = contentImage.Id,
                    ImageUrl = contentImage.ImageUrl,
                    AltText = contentImage.AltText,
                    DisplayOrder = contentImage.DisplayOrder,
                    EntityTypeId = contentImage.EntityTypeId,
                    EntityId = contentImage.EntityId,
                    ImageTypeId = contentImage.ImageTypeId
                };
            }
            catch
            {
                if (relativeUrl != null)
                    await CleanupFilesAsync(new[] { relativeUrl });

                throw;
            }
        }

        public async Task<int> CreateQuestionAsync(ContentManagementFormDto form)
        {
            return await CreateContentAsync<CreateQuestionDto>(
                form,
                "questions",
                data => data.Images,
                data => data.Blocks,
                (data, imagesJson, blocksJson) =>
                    _repository.CreateQuestionAsync(
                        data.TopicId,
                        data.QuestionText,
                        data.Option1,
                        data.Option2,
                        data.Option3,
                        data.Option4,
                        data.CorrectOption,
                        data.DifficultyLevelId,
                        data.QuestionDesigner,
                        data.QuestionYear,
                        imagesJson,
                        blocksJson));
        }

        public async Task<int> CreateDetailedAnswerAsync(
            int questionId,
            ContentManagementFormDto form)
        {
            return await CreateContentAsync<CreateDetailedAnswerDto>(
                form,
                "answers",
                data => data.Images,
                data => data.Blocks,
                (data, imagesJson, blocksJson) =>
                    _repository.CreateDetailedAnswerAsync(
                        questionId,
                        data.AnswerText,
                        data.AnswerAuthor,
                        data.AnswerYear,
                        imagesJson,
                        blocksJson));
        }

        public async Task<int> CreateEducationContentAsync(ContentManagementFormDto form)
        {
            return await CreateContentAsync<CreateEducationContentDto>(
                form,
                "edu",
                data => data.Images,
                data => data.Blocks,
                (data, imagesJson, blocksJson) =>
                    _repository.CreateEducationContentAsync(
                        data.TopicId,
                        data.Title,
                        data.ContentText,
                        data.MediaUrl,
                        data.MediaType,
                        data.TeacherName,
                        imagesJson,
                        blocksJson));
        }

        private async Task<int> CreateContentAsync<T>(
            ContentManagementFormDto form,
            string subFolder,
            Func<T, List<ContentImageInputDto>> getImages,
            Func<T, List<CreateContentBlockInputDto>> getBlocks,
            Func<T, string, string, Task<int>> createAction)
        {
            if (form == null)
                throw new ArgumentNullException(nameof(form));

            if (string.IsNullOrWhiteSpace(form.Data))
                throw new ArgumentException("Form data is required.");

            T? data;

            try
            {
                data = JsonSerializer.Deserialize<T>(form.Data, JsonOptions);
            }
            catch (JsonException ex)
            {
                throw new ArgumentException("Form data contains invalid JSON.", ex);
            }

            if (data == null)
                throw new ArgumentException("Form data could not be parsed.");

            var images = getImages(data) ?? new List<ContentImageInputDto>();
            var blocks = getBlocks(data) ?? new List<CreateContentBlockInputDto>();

            var files = form.Files ?? new List<Microsoft.AspNetCore.Http.IFormFile>();
            var fileKeys = form.FileKeys ?? new List<string>();

            if (files.Count != fileKeys.Count)
                throw new ArgumentException(
                    "The number of uploaded files must match the number of file keys.");

            if (fileKeys.Any(string.IsNullOrWhiteSpace))
                throw new ArgumentException("File keys cannot be empty.");

            if (fileKeys.Distinct(StringComparer.Ordinal).Count() != fileKeys.Count)
                throw new ArgumentException("Duplicate file keys are not allowed.");

            if (images.Any(image => image == null ||
                string.IsNullOrWhiteSpace(image.FileKey)))
                throw new ArgumentException("Every image must have a valid file key.");

            if (images.Select(image => image.FileKey)
                .Distinct(StringComparer.Ordinal).Count() != images.Count)
                throw new ArgumentException("Duplicate image file keys are not allowed.");

            if (images.Any(image => image.DisplayOrder < 0 ||
                image.ImageTypeId < 1 || image.ImageTypeId > 6))
                throw new ArgumentException("Invalid image display order or image type.");

            var uploadedKeys = new HashSet<string>(
                fileKeys,
                StringComparer.Ordinal);

            var imageKeys = new HashSet<string>(
                images.Select(image => image.FileKey),
                StringComparer.Ordinal);

            if (!uploadedKeys.SetEquals(imageKeys))
                throw new ArgumentException(
                    "Every uploaded file must have exactly one matching image entry.");

            ValidateBlocks(blocks, imageKeys);

            var savedFiles = new Dictionary<string, string>(
                StringComparer.Ordinal);

            try
            {
                for (int i = 0; i < files.Count; i++)
                {
                    var file = files[i];
                    var fileKey = fileKeys[i];

                    if (file == null || file.Length == 0)
                        throw new ArgumentException(
                            $"Uploaded file '{fileKey}' is empty.");

                    if (!_fileStorageService.IsValidImageFile(file))
                        throw new ArgumentException(
                            $"Uploaded file '{fileKey}' is not a valid image.");

                    string relativeUrl = await _fileStorageService.SaveFileAsync(
                        file,
                        subFolder);

                    savedFiles.Add(fileKey, relativeUrl);
                }

                var imagesJson = JsonSerializer.Serialize(
                    images.Select(image => new
                    {
                        fileKey = image.FileKey,
                        imageUrl = savedFiles[image.FileKey],
                        altText = image.AltText,
                        displayOrder = image.DisplayOrder,
                        imageTypeId = image.ImageTypeId
                    }),
                    JsonOptions);

                var blocksJson = JsonSerializer.Serialize(
                    blocks.Select(block => new
                    {
                        blockType = block.BlockType.Trim().ToLowerInvariant(),
                        displayOrder = block.DisplayOrder,
                        textContent = block.TextContent,
                        fileKey = block.FileKey,
                        mediaUrl = block.MediaUrl
                    }),
                    JsonOptions);

                return await createAction(data, imagesJson, blocksJson);
            }
            catch
            {
                await CleanupFilesAsync(savedFiles.Values);
                throw;
            }
        }

        private static void ValidateBlocks(
            List<CreateContentBlockInputDto> blocks,
            HashSet<string> imageKeys)
        {
            foreach (var block in blocks)
            {
                if (block == null)
                    throw new ArgumentException("Content blocks cannot be null.");

                if (block.DisplayOrder < 0)
                    throw new ArgumentException(
                        "Block display order cannot be negative.");

                if (string.IsNullOrWhiteSpace(block.BlockType))
                    throw new ArgumentException("Block type is required.");

                string blockType = block.BlockType.Trim().ToLowerInvariant();

                switch (blockType)
                {
                    case "text":
                    case "latex":
                        if (string.IsNullOrWhiteSpace(block.TextContent) ||
                            !string.IsNullOrWhiteSpace(block.FileKey) ||
                            !string.IsNullOrWhiteSpace(block.MediaUrl))
                        {
                            throw new ArgumentException(
                                $"Invalid content for '{blockType}' block.");
                        }
                        break;

                    case "image":
                        if (string.IsNullOrWhiteSpace(block.FileKey) ||
                            !imageKeys.Contains(block.FileKey) ||
                            !string.IsNullOrWhiteSpace(block.TextContent) ||
                            !string.IsNullOrWhiteSpace(block.MediaUrl))
                        {
                            throw new ArgumentException(
                                "Image blocks must reference an uploaded image.");
                        }
                        break;

                    case "video":
                        if (string.IsNullOrWhiteSpace(block.MediaUrl) ||
                            !string.IsNullOrWhiteSpace(block.TextContent) ||
                            !string.IsNullOrWhiteSpace(block.FileKey))
                        {
                            throw new ArgumentException(
                                "Video blocks must contain a media URL only.");
                        }
                        break;

                    default:
                        throw new ArgumentException(
                            $"Unsupported block type: {block.BlockType}");
                }
            }
        }

        private async Task CleanupFilesAsync(IEnumerable<string> filePaths)
        {
            foreach (var filePath in filePaths.Distinct(StringComparer.Ordinal))
            {
                try
                {
                    bool deleted = await _fileStorageService.DeleteFileAsync(filePath);

                    if (!deleted)
                    {
                        _logger.LogWarning(
                            "Failed to delete uploaded file during cleanup: {FilePath}",
                            filePath);
                    }
                }
                catch (Exception ex)
                {
                    _logger.LogError(
                        ex,
                        "Error deleting uploaded file during cleanup: {FilePath}",
                        filePath);
                }
            }
        }
    }
}


