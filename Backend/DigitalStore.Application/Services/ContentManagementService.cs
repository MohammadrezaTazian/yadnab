using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.Json;
using System.Text.Json.Serialization;
using System.Threading.Tasks;
using DigitalStore.Application.DTOs;
using DigitalStore.Application.Interfaces;
using DigitalStore.Domain.Entities;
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
            PropertyNameCaseInsensitive = true,
        };

        private static T DeserializeUpdateData<T>(ContentManagementFormDto form)
            where T : class
        {
            if (form == null)
                throw new ArgumentNullException(nameof(form));

            if (string.IsNullOrWhiteSpace(form.Data))
                throw new ArgumentException("Form data is required.");

            try
            {
                return JsonSerializer.Deserialize<T>(form.Data, JsonOptions)
                    ?? throw new ArgumentException("Form data could not be parsed.");
            }
            catch (JsonException ex)
            {
                throw new ArgumentException("Form data contains invalid JSON.", ex);
            }
        }

        public ContentManagementService(
            IContentManagementRepository repository,
            IFileStorageService fileStorageService,
            ILogger<ContentManagementService> logger
        )
        {
            _repository = repository;
            _fileStorageService = fileStorageService;
            _logger = logger;
        }

        public async Task<List<DifficultyLevelDto>> GetDifficultyLevelsAsync()
        {
            var levels = await _repository.GetDifficultyLevelsAsync();

            return levels
                .Select(level => new DifficultyLevelDto
                {
                    Id = level.Id,
                    Name = level.Name,
                    NameEn = level.NameEn,
                })
                .ToList();
        }

        public async Task<List<EntitySearchResultDto>> SearchEntitiesAsync(
            int entityTypeId,
            string? searchText
        )
        {
            var entities = await _repository.SearchEntitiesAsync(entityTypeId, searchText);

            return entities
                .Select(e => new EntitySearchResultDto
                {
                    Id = e.Id,
                    Title = e.Title,
                    ExistingImageUrl = e.ExistingImageUrl,
                })
                .ToList();
        }

        public async Task<ContentImageDto?> UploadImageAsync(
            UploadContentImageDto uploadDto,
            string? webRootPath = null
        )
        {
            if (uploadDto.ImageFile == null || uploadDto.ImageFile.Length == 0)
                return null;

            string subFolder = uploadDto.EntityTypeId switch
            {
                1 => "questions",
                2 => "answers",
                3 => "edu",
                _ => "others",
            };

            string? relativeUrl = null;

            try
            {
                relativeUrl = await _fileStorageService.SaveFileAsync(
                    uploadDto.ImageFile,
                    subFolder
                );

                var contentImage = await _repository.AddContentImageAsync(
                    uploadDto.EntityTypeId,
                    uploadDto.EntityId,
                    relativeUrl,
                    uploadDto.AltText,
                    uploadDto.DisplayOrder,
                    uploadDto.ImageTypeId
                );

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
                    ImageTypeId = contentImage.ImageTypeId,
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
                        blocksJson
                    )
            );
        }

        public async Task<int> CreateDetailedAnswerAsync(
            int questionId,
            ContentManagementFormDto form
        )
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
                        blocksJson
                    )
            );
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
                        blocksJson
                    )
            );
        }

        public async Task<int> UpdateEducationContentAsync(
            int educationContentId,
            ContentManagementFormDto form
        )
        {
            if (educationContentId <= 0)
                throw new ArgumentException("Invalid education content ID.");

            if (form == null)
                throw new ArgumentNullException(nameof(form));

            if (string.IsNullOrWhiteSpace(form.Data))
                throw new ArgumentException("Form data is required.");

            UpdateEducationContentDto? data;

            try
            {
                data = JsonSerializer.Deserialize<UpdateEducationContentDto>(
                    form.Data,
                    JsonOptions
                );
            }
            catch (JsonException ex)
            {
                throw new ArgumentException("Form data contains invalid JSON.", ex);
            }

            if (data == null)
                throw new ArgumentException("Form data could not be parsed.");
            if (data.TopicId <= 0)
                throw new ArgumentException("Invalid topic ID.");

            if (string.IsNullOrWhiteSpace(data.Title))
                throw new ArgumentException("Title is required.");

            if (data.Title.Length > 200)
                throw new ArgumentException("Title cannot exceed 200 characters.");

            if (data.MediaType?.Length > 50)
                throw new ArgumentException("Media type cannot exceed 50 characters.");

            if (data.TeacherName?.Length > 100)
                throw new ArgumentException("Teacher name cannot exceed 100 characters.");

            var images = data.Images ?? new List<UpdateContentImageInputDto>();
            var blocks = data.Blocks ?? new List<UpdateContentBlockInputDto>();

            var files = form.Files ?? new List<Microsoft.AspNetCore.Http.IFormFile>();

            var fileKeys = form.FileKeys ?? new List<string>();

            if (files.Count != fileKeys.Count)
                throw new ArgumentException(
                    "The number of uploaded files must match the number of file keys."
                );

            if (fileKeys.Any(key => string.IsNullOrWhiteSpace(key)))
                throw new ArgumentException("File keys cannot be empty.");

            if (fileKeys.Distinct(StringComparer.Ordinal).Count() != fileKeys.Count)
                throw new ArgumentException("Duplicate file keys are not allowed.");

            if (images.Any(image => image == null))
                throw new ArgumentException("Images cannot contain null entries.");

            if (fileKeys.Any(key => key.Length > 100))
                throw new ArgumentException("File keys cannot exceed 100 characters.");

            if (
                images.Any(image =>
                    image.DisplayOrder < 0 || image.ImageTypeId < 1 || image.ImageTypeId > 6
                )
            )
            {
                throw new ArgumentException("Invalid image display order or image type.");
            }
            if (images.Any(image => image.AltText?.Length > 200))
                throw new ArgumentException("Alt text cannot exceed 200 characters.");

            // Validate existing image IDs.
            var existingImageIds = images
                .Where(image => image.ContentImageId.HasValue)
                .Select(image => image.ContentImageId!.Value)
                .ToHashSet();

            if (existingImageIds.Any(id => id <= 0))
                throw new ArgumentException("Invalid existing content image ID.");

            if (existingImageIds.Count != images.Count(image => image.ContentImageId.HasValue))
            {
                throw new ArgumentException("Duplicate content image IDs are not allowed.");
            }

            // Existing images must not have FileKey.
            if (
                images.Any(image =>
                    image.ContentImageId.HasValue && !string.IsNullOrWhiteSpace(image.FileKey)
                )
            )
            {
                throw new ArgumentException("Existing images cannot have a file key.");
            }

            // New images must have FileKey.
            if (
                images.Any(image =>
                    !image.ContentImageId.HasValue && string.IsNullOrWhiteSpace(image.FileKey)
                )
            )
            {
                throw new ArgumentException("Every new image must have a valid file key.");
            }

            var newImageKeys = images
                .Where(image => !image.ContentImageId.HasValue)
                .Select(image => image.FileKey!)
                .ToHashSet(StringComparer.Ordinal);

            if (newImageKeys.Count != images.Count(image => !image.ContentImageId.HasValue))
            {
                throw new ArgumentException("Duplicate image file keys are not allowed.");
            }

            var uploadedKeys = new HashSet<string>(fileKeys, StringComparer.Ordinal);

            if (!uploadedKeys.SetEquals(newImageKeys))
            {
                throw new ArgumentException(
                    "Every uploaded file must have exactly one matching new image entry."
                );
            }

            ValidateUpdateBlocks(blocks, existingImageIds, newImageKeys);

            var savedFiles = new Dictionary<string, string>(StringComparer.Ordinal);

            string imagesJson;
            string blocksJson;

            try
            {
                // Save only new images.
                for (int i = 0; i < files.Count; i++)
                {
                    var file = files[i];
                    var fileKey = fileKeys[i];

                    if (file == null || file.Length == 0)
                    {
                        throw new ArgumentException($"Uploaded file '{fileKey}' is empty.");
                    }

                    if (!_fileStorageService.IsValidImageFile(file))
                    {
                        throw new ArgumentException(
                            $"Uploaded file '{fileKey}' is not a valid image."
                        );
                    }

                    string relativeUrl = await _fileStorageService.SaveFileAsync(file, "edu");

                    if (string.IsNullOrWhiteSpace(relativeUrl))
                    {
                        throw new ArgumentException($"Saved image URL for '{fileKey}' is empty.");
                    }

                    // Register the file before checking its URL length
                    // so it can be cleaned up if validation fails.
                    savedFiles.Add(fileKey, relativeUrl);

                    if (relativeUrl.Length > 500)
                    {
                        throw new ArgumentException("Image URL cannot exceed 500 characters.");
                    }
                }

                // Build images JSON.
                imagesJson = JsonSerializer.Serialize(
                    images.Select(image => new
                    {
                        contentImageId = image.ContentImageId,
                        fileKey = string.IsNullOrWhiteSpace(image.FileKey) ? null : image.FileKey,
                        imageUrl = image.ContentImageId.HasValue
                            ? null
                            : savedFiles[image.FileKey!],
                        altText = image.AltText,
                        displayOrder = image.DisplayOrder,
                        imageTypeId = image.ImageTypeId,
                    }),
                    JsonOptions
                );

                // Build blocks JSON.
                blocksJson = JsonSerializer.Serialize(
                    blocks.Select(block => new
                    {
                        blockType = block.BlockType.Trim().ToLowerInvariant(),
                        displayOrder = block.DisplayOrder,
                        textContent = block.TextContent,
                        contentImageId = block.ContentImageId,
                        fileKey = string.IsNullOrWhiteSpace(block.FileKey) ? null : block.FileKey,
                        mediaUrl = block.MediaUrl,
                    }),
                    JsonOptions
                );
            }
            catch
            {
                // Clean up new files only if saving or preparing the request fails.
                await CleanupFilesAsync(savedFiles.Values);
                throw;
            }

            // Execute the database update outside the file-cleanup catch.
            // If the transaction outcome is uncertain, preserve new files.
            var result = await _repository.UpdateEducationContentAsync(
                educationContentId,
                data.TopicId,
                data.Title,
                data.ContentText,
                data.MediaUrl,
                data.MediaType,
                data.TeacherName,
                imagesJson,
                blocksJson
            );

            // Delete old files only after successful database update.
            await CleanupFilesAsync(result.RemovedImageUrls);

            return result.EducationContentId;
        }

        public async Task<int> UpdateQuestionAsync(int questionId, ContentManagementFormDto form)
        {
            if (questionId <= 0)
                throw new ArgumentException("Invalid question ID.");

            var data = DeserializeUpdateData<UpdateQuestionDto>(form);

            if (data.TopicId <= 0)
                throw new ArgumentException("Invalid topic ID.");

            if (string.IsNullOrWhiteSpace(data.QuestionText))
                throw new ArgumentException("Question text is required.");

            if (
                string.IsNullOrWhiteSpace(data.Option1)
                || string.IsNullOrWhiteSpace(data.Option2)
                || string.IsNullOrWhiteSpace(data.Option3)
                || string.IsNullOrWhiteSpace(data.Option4)
            )
            {
                throw new ArgumentException("All four options are required.");
            }

            if (data.CorrectOption < 1 || data.CorrectOption > 4)
                throw new ArgumentException("Correct option must be between 1 and 4.");

            if (data.DifficultyLevelId <= 0)
                throw new ArgumentException("Invalid difficulty level ID.");

            if (data.QuestionDesigner?.Length > 100)
                throw new ArgumentException("Question designer cannot exceed 100 characters.");

            return await UpdateContentEntityAsync(
                form,
                data.Images,
                data.Blocks,
                "questions",
                (imagesJson, blocksJson) =>
                    _repository.UpdateQuestionAsync(
                        questionId,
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
                        blocksJson
                    )
            );
        }

        public async Task<int> UpdateDetailedAnswerAsync(
            int detailedAnswerId,
            ContentManagementFormDto form
        )
        {
            if (detailedAnswerId <= 0)
                throw new ArgumentException("Invalid detailed answer ID.");

            var data = DeserializeUpdateData<UpdateDetailedAnswerDto>(form);

            if (data.AnswerAuthor?.Length > 100)
                throw new ArgumentException("Answer author cannot exceed 100 characters.");

            if (
                string.IsNullOrWhiteSpace(data.AnswerText)
                && (data.Blocks == null || data.Blocks.Count == 0)
            )
            {
                throw new ArgumentException(
                    "Detailed answer must contain text or at least one content block."
                );
            }

            return await UpdateContentEntityAsync(
                form,
                data.Images,
                data.Blocks,
                "answers",
                (imagesJson, blocksJson) =>
                    _repository.UpdateDetailedAnswerAsync(
                        detailedAnswerId,
                        data.AnswerText,
                        data.AnswerAuthor,
                        data.AnswerYear,
                        imagesJson,
                        blocksJson
                    )
            );
        }

        private async Task<int> CreateContentAsync<T>(
            ContentManagementFormDto form,
            string subFolder,
            Func<T, List<ContentImageInputDto>> getImages,
            Func<T, List<CreateContentBlockInputDto>> getBlocks,
            Func<T, string, string, Task<int>> createAction
        )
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
                    "The number of uploaded files must match the number of file keys."
                );

            if (fileKeys.Any(string.IsNullOrWhiteSpace))
                throw new ArgumentException("File keys cannot be empty.");

            if (fileKeys.Distinct(StringComparer.Ordinal).Count() != fileKeys.Count)
                throw new ArgumentException("Duplicate file keys are not allowed.");

            if (images.Any(image => image == null || string.IsNullOrWhiteSpace(image.FileKey)))
                throw new ArgumentException("Every image must have a valid file key.");

            if (
                images.Select(image => image.FileKey).Distinct(StringComparer.Ordinal).Count()
                != images.Count
            )
                throw new ArgumentException("Duplicate image file keys are not allowed.");

            if (
                images.Any(image =>
                    image.DisplayOrder < 0 || image.ImageTypeId < 1 || image.ImageTypeId > 6
                )
            )
                throw new ArgumentException("Invalid image display order or image type.");

            var uploadedKeys = new HashSet<string>(fileKeys, StringComparer.Ordinal);

            var imageKeys = new HashSet<string>(
                images.Select(image => image.FileKey),
                StringComparer.Ordinal
            );

            if (!uploadedKeys.SetEquals(imageKeys))
                throw new ArgumentException(
                    "Every uploaded file must have exactly one matching image entry."
                );

            ValidateBlocks(blocks, imageKeys);

            var savedFiles = new Dictionary<string, string>(StringComparer.Ordinal);

            try
            {
                for (int i = 0; i < files.Count; i++)
                {
                    var file = files[i];
                    var fileKey = fileKeys[i];

                    if (file == null || file.Length == 0)
                        throw new ArgumentException($"Uploaded file '{fileKey}' is empty.");

                    if (!_fileStorageService.IsValidImageFile(file))
                        throw new ArgumentException(
                            $"Uploaded file '{fileKey}' is not a valid image."
                        );

                    string relativeUrl = await _fileStorageService.SaveFileAsync(file, subFolder);

                    savedFiles.Add(fileKey, relativeUrl);
                }

                var imagesJson = JsonSerializer.Serialize(
                    images.Select(image => new
                    {
                        fileKey = image.FileKey,
                        imageUrl = savedFiles[image.FileKey],
                        altText = image.AltText,
                        displayOrder = image.DisplayOrder,
                        imageTypeId = image.ImageTypeId,
                    }),
                    JsonOptions
                );

                var blocksJson = JsonSerializer.Serialize(
                    blocks.Select(block => new
                    {
                        blockType = block.BlockType.Trim().ToLowerInvariant(),
                        displayOrder = block.DisplayOrder,
                        textContent = block.TextContent,
                        fileKey = block.FileKey,
                        mediaUrl = block.MediaUrl,
                    }),
                    JsonOptions
                );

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
            HashSet<string> imageKeys
        )
        {
            foreach (var block in blocks)
            {
                if (block == null)
                    throw new ArgumentException("Content blocks cannot be null.");

                if (block.DisplayOrder < 0)
                    throw new ArgumentException("Block display order cannot be negative.");

                if (string.IsNullOrWhiteSpace(block.BlockType))
                    throw new ArgumentException("Block type is required.");

                string blockType = block.BlockType.Trim().ToLowerInvariant();

                switch (blockType)
                {
                    case "text":
                    case "latex":
                        if (
                            string.IsNullOrWhiteSpace(block.TextContent)
                            || !string.IsNullOrWhiteSpace(block.FileKey)
                            || !string.IsNullOrWhiteSpace(block.MediaUrl)
                        )
                        {
                            throw new ArgumentException(
                                $"Invalid content for '{blockType}' block."
                            );
                        }
                        break;

                    case "image":
                        if (
                            string.IsNullOrWhiteSpace(block.FileKey)
                            || !imageKeys.Contains(block.FileKey)
                            || !string.IsNullOrWhiteSpace(block.TextContent)
                            || !string.IsNullOrWhiteSpace(block.MediaUrl)
                        )
                        {
                            throw new ArgumentException(
                                "Image blocks must reference an uploaded image."
                            );
                        }
                        break;

                    case "video":
                        if (
                            string.IsNullOrWhiteSpace(block.MediaUrl)
                            || !string.IsNullOrWhiteSpace(block.TextContent)
                            || !string.IsNullOrWhiteSpace(block.FileKey)
                        )
                        {
                            throw new ArgumentException(
                                "Video blocks must contain a media URL only."
                            );
                        }
                        break;

                    default:
                        throw new ArgumentException($"Unsupported block type: {block.BlockType}");
                }
            }
        }

        private async Task<int> UpdateContentEntityAsync(
            ContentManagementFormDto form,
            List<UpdateContentImageInputDto>? imagesInput,
            List<UpdateContentBlockInputDto>? blocksInput,
            string subFolder,
            Func<string, string, Task<ContentEntityUpdateResult>> updateAction
        )
        {
            var images = imagesInput ?? new List<UpdateContentImageInputDto>();
            var blocks = blocksInput ?? new List<UpdateContentBlockInputDto>();

            var files = form.Files ?? new List<Microsoft.AspNetCore.Http.IFormFile>();

            var fileKeys = form.FileKeys ?? new List<string>();

            if (files.Count != fileKeys.Count)
                throw new ArgumentException(
                    "The number of uploaded files must match the number of file keys."
                );

            if (fileKeys.Any(key => string.IsNullOrWhiteSpace(key)))
                throw new ArgumentException("File keys cannot be empty.");

            if (fileKeys.Distinct(StringComparer.Ordinal).Count() != fileKeys.Count)
                throw new ArgumentException("Duplicate file keys are not allowed.");

            if (images.Any(image => image == null))
                throw new ArgumentException("Images cannot contain null entries.");

            if (fileKeys.Any(key => key.Length > 100))
                throw new ArgumentException("File keys cannot exceed 100 characters.");

            if (
                images.Any(image =>
                    image.DisplayOrder < 0 || image.ImageTypeId < 1 || image.ImageTypeId > 6
                )
            )
            {
                throw new ArgumentException("Invalid image display order or image type.");
            }

            if (images.Any(image => image.AltText?.Length > 200))
                throw new ArgumentException("Alt text cannot exceed 200 characters.");

            var existingImageIds = images
                .Where(image => image.ContentImageId.HasValue)
                .Select(image => image.ContentImageId!.Value)
                .ToHashSet();

            if (existingImageIds.Any(id => id <= 0))
                throw new ArgumentException("Invalid existing content image ID.");

            if (existingImageIds.Count != images.Count(image => image.ContentImageId.HasValue))
            {
                throw new ArgumentException("Duplicate content image IDs are not allowed.");
            }

            if (
                images.Any(image =>
                    image.ContentImageId.HasValue && !string.IsNullOrWhiteSpace(image.FileKey)
                )
            )
            {
                throw new ArgumentException("Existing images cannot have a file key.");
            }

            if (
                images.Any(image =>
                    !image.ContentImageId.HasValue && string.IsNullOrWhiteSpace(image.FileKey)
                )
            )
            {
                throw new ArgumentException("Every new image must have a valid file key.");
            }

            var newImageKeys = images
                .Where(image => !image.ContentImageId.HasValue)
                .Select(image => image.FileKey!)
                .ToHashSet(StringComparer.Ordinal);

            if (newImageKeys.Count != images.Count(image => !image.ContentImageId.HasValue))
            {
                throw new ArgumentException("Duplicate image file keys are not allowed.");
            }

            var uploadedKeys = new HashSet<string>(fileKeys, StringComparer.Ordinal);

            if (!uploadedKeys.SetEquals(newImageKeys))
            {
                throw new ArgumentException(
                    "Every uploaded file must have exactly one matching new image entry."
                );
            }

            ValidateUpdateBlocks(blocks, existingImageIds, newImageKeys);

            var savedFiles = new Dictionary<string, string>(StringComparer.Ordinal);

            string imagesJson;
            string blocksJson;

            try
            {
                for (int i = 0; i < files.Count; i++)
                {
                    var file = files[i];
                    var fileKey = fileKeys[i];

                    if (file == null || file.Length == 0)
                        throw new ArgumentException($"Uploaded file '{fileKey}' is empty.");

                    if (!_fileStorageService.IsValidImageFile(file))
                        throw new ArgumentException(
                            $"Uploaded file '{fileKey}' is not a valid image."
                        );

                    string relativeUrl = await _fileStorageService.SaveFileAsync(file, subFolder);

                    if (string.IsNullOrWhiteSpace(relativeUrl))
                        throw new ArgumentException($"Saved image URL for '{fileKey}' is empty.");

                    savedFiles.Add(fileKey, relativeUrl);

                    if (relativeUrl.Length > 500)
                        throw new ArgumentException("Image URL cannot exceed 500 characters.");
                }

                imagesJson = JsonSerializer.Serialize(
                    images.Select(image => new
                    {
                        contentImageId = image.ContentImageId,
                        fileKey = string.IsNullOrWhiteSpace(image.FileKey) ? null : image.FileKey,
                        imageUrl = image.ContentImageId.HasValue
                            ? null
                            : savedFiles[image.FileKey!],
                        altText = image.AltText,
                        displayOrder = image.DisplayOrder,
                        imageTypeId = image.ImageTypeId,
                    }),
                    JsonOptions
                );

                blocksJson = JsonSerializer.Serialize(
                    blocks.Select(block => new
                    {
                        blockType = block.BlockType.Trim().ToLowerInvariant(),
                        displayOrder = block.DisplayOrder,
                        textContent = block.TextContent,
                        contentImageId = block.ContentImageId,
                        fileKey = string.IsNullOrWhiteSpace(block.FileKey) ? null : block.FileKey,
                        mediaUrl = block.MediaUrl,
                    }),
                    JsonOptions
                );
            }
            catch
            {
                await CleanupFilesAsync(savedFiles.Values);
                throw;
            }

            // Do not delete uploaded files if the database operation fails.
            // The transaction outcome may be uncertain.
            var result = await updateAction(imagesJson, blocksJson);

            // Delete old physical files only after successful database update.
            await CleanupFilesAsync(result.RemovedImageUrls);

            return result.EntityId;
        }

        private static void ValidateUpdateBlocks(
            List<UpdateContentBlockInputDto> blocks,
            HashSet<int> existingImageIds,
            HashSet<string> newImageKeys
        )
        {
            foreach (var block in blocks)
            {
                if (block == null)
                    throw new ArgumentException("Content blocks cannot be null.");

                if (block.DisplayOrder < 0)
                    throw new ArgumentException("Block display order cannot be negative.");

                if (string.IsNullOrWhiteSpace(block.BlockType))
                    throw new ArgumentException("Block type is required.");

                string blockType = block.BlockType.Trim().ToLowerInvariant();

                switch (blockType)
                {
                    case "text":
                    case "latex":
                        if (
                            string.IsNullOrWhiteSpace(block.TextContent)
                            || block.ContentImageId.HasValue
                            || !string.IsNullOrWhiteSpace(block.FileKey)
                            || !string.IsNullOrWhiteSpace(block.MediaUrl)
                        )
                        {
                            throw new ArgumentException(
                                $"Invalid content for '{blockType}' block."
                            );
                        }
                        break;

                    case "image":
                        bool hasExistingImage = block.ContentImageId.HasValue;
                        bool hasNewImage = !string.IsNullOrWhiteSpace(block.FileKey);

                        if (
                            hasExistingImage == hasNewImage
                            || !string.IsNullOrWhiteSpace(block.TextContent)
                            || !string.IsNullOrWhiteSpace(block.MediaUrl)
                        )
                        {
                            throw new ArgumentException(
                                "Image blocks must reference exactly one existing or new image."
                            );
                        }

                        if (
                            hasExistingImage
                            && (
                                block.ContentImageId!.Value <= 0
                                || !existingImageIds.Contains(block.ContentImageId.Value)
                            )
                        )
                        {
                            throw new ArgumentException(
                                "Image block references an unknown existing image."
                            );
                        }

                        if (hasNewImage && !newImageKeys.Contains(block.FileKey!))
                        {
                            throw new ArgumentException(
                                "Image block references an unknown new image."
                            );
                        }
                        break;

                    case "video":
                        if (
                            string.IsNullOrWhiteSpace(block.MediaUrl)
                            || !string.IsNullOrWhiteSpace(block.TextContent)
                            || block.ContentImageId.HasValue
                            || !string.IsNullOrWhiteSpace(block.FileKey)
                        )
                        {
                            throw new ArgumentException(
                                "Video blocks must contain a media URL only."
                            );
                        }
                        break;

                    default:
                        throw new ArgumentException($"Unsupported block type: {block.BlockType}");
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
                            filePath
                        );
                    }
                }
                catch (Exception ex)
                {
                    _logger.LogError(
                        ex,
                        "Error deleting uploaded file during cleanup: {FilePath}",
                        filePath
                    );
                }
            }
        }

        public async Task<EducationContentGridResultDto> GetEducationContentsGridAsync(
            EducationContentGridFilterDto filter
        )
        {
            var domainFilter = new EducationContentGridFilter
            {
                Page = filter.Page,
                PageSize = filter.PageSize,

                Search = filter.Search,
                PackageName = filter.PackageName,
                TopicTitle = filter.TopicTitle,
                Title = filter.Title,
                TeacherName = filter.TeacherName,

                CreatedFrom = filter.CreatedFrom,
                CreatedTo = filter.CreatedTo,
                ReviewStatusId = filter.ReviewStatusId,

                SortBy = filter.SortBy,
                SortDirection = filter.SortDirection,
            };

            var result = await _repository.GetEducationContentsGridAsync(domainFilter);

            return new EducationContentGridResultDto
            {
                TotalCount = result.TotalCount,
                Page = filter.Page,
                PageSize = filter.PageSize,

                Items = result
                    .Items.Select(item => new EducationContentGridItemDto
                    {
                        EducationContentId = item.EducationContentId,
                        PackageId = item.PackageId,
                        TopicId = item.TopicId,

                        PackageName = item.PackageName,
                        TopicTitle = item.TopicTitle,
                        Title = item.Title,

                        TeacherName = item.TeacherName,
                        ContentSummary = item.ContentSummary,
                        CreatedByName = item.CreatedByName,
                        CreatedAt = item.CreatedAt,
                        ContentCode = item.ContentCode,
                        ReviewStatusId = item.ReviewStatusId,
                        ReviewNote = item.ReviewNote,
                    })
                    .ToList(),
            };
        }

        public async Task<QuestionGridResultDto> GetQuestionsGridAsync(QuestionGridFilterDto filter)
        {
            var domainFilter = new QuestionGridFilter
            {
                Page = filter.Page,
                PageSize = filter.PageSize,

                Search = filter.Search,
                PackageName = filter.PackageName,
                TopicTitle = filter.TopicTitle,
                QuestionText = filter.QuestionText,
                QuestionDesigner = filter.QuestionDesigner,
                DifficultyLevelId = filter.DifficultyLevelId,
                QuestionYear = filter.QuestionYear,

                CreatedFrom = filter.CreatedFrom,
                CreatedTo = filter.CreatedTo,
                ReviewStatusId = filter.ReviewStatusId,

                SortBy = filter.SortBy,
                SortDirection = filter.SortDirection,
            };

            var result = await _repository.GetQuestionsGridAsync(domainFilter);

            return new QuestionGridResultDto
            {
                TotalCount = result.TotalCount,
                Page = filter.Page,
                PageSize = filter.PageSize,

                Items = result
                    .Items.Select(item => new QuestionGridItemDto
                    {
                        QuestionId = item.QuestionId,
                        PackageId = item.PackageId,
                        TopicId = item.TopicId,

                        PackageName = item.PackageName,
                        TopicTitle = item.TopicTitle,
                        QuestionText = item.QuestionText,

                        QuestionDesigner = item.QuestionDesigner,
                        QuestionYear = item.QuestionYear,

                        DifficultyLevelId = item.DifficultyLevelId,
                        DifficultyLevelName = item.DifficultyLevelName,
                        DifficultyLevelNameEn = item.DifficultyLevelNameEn,

                        DetailedAnswerCount = item.DetailedAnswerCount,
                        CreatedAt = item.CreatedAt,
                        ContentCode = item.ContentCode,
                        ReviewStatusId = item.ReviewStatusId,
                        ReviewNote = item.ReviewNote,
                    })
                    .ToList(),
            };
        }

        public async Task<DetailedAnswerGridResultDto> GetDetailedAnswersGridAsync(
            DetailedAnswerGridFilterDto filter
        )
        {
            var domainFilter = new DetailedAnswerGridFilter
            {
                Page = filter.Page,
                PageSize = filter.PageSize,

                Search = filter.Search,
                PackageName = filter.PackageName,
                TopicTitle = filter.TopicTitle,
                QuestionText = filter.QuestionText,
                AnswerText = filter.AnswerText,
                AnswerAuthor = filter.AnswerAuthor,
                AnswerYear = filter.AnswerYear,

                CreatedFrom = filter.CreatedFrom,
                CreatedTo = filter.CreatedTo,
                ReviewStatusId = filter.ReviewStatusId,

                SortBy = filter.SortBy,
                SortDirection = filter.SortDirection,
            };

            var result = await _repository.GetDetailedAnswersGridAsync(domainFilter);

            return new DetailedAnswerGridResultDto
            {
                TotalCount = result.TotalCount,
                Page = filter.Page,
                PageSize = filter.PageSize,

                Items = result
                    .Items.Select(item => new DetailedAnswerGridItemDto
                    {
                        DetailedAnswerId = item.DetailedAnswerId,
                        QuestionId = item.QuestionId,
                        PackageId = item.PackageId,
                        TopicId = item.TopicId,

                        PackageName = item.PackageName,
                        TopicTitle = item.TopicTitle,
                        QuestionText = item.QuestionText,

                        AnswerText = item.AnswerText,
                        AnswerAuthor = item.AnswerAuthor,
                        AnswerYear = item.AnswerYear,
                        SourceCode = item.SourceCode,
                        CreatedAt = item.CreatedAt,
                        ContentCode = item.ContentCode,
                        QuestionContentCode = item.QuestionContentCode,
                        ReviewStatusId = item.ReviewStatusId,
                        ReviewNote = item.ReviewNote,
                    })
                    .ToList(),
            };
        }

        public async Task UpdateContentReviewStatusAsync(
            string contentType,
            int contentId,
            ReviewContentRequestDto request
        )
        {
            if (string.IsNullOrWhiteSpace(contentType))
                throw new ArgumentException("Content type is required.");

            if (contentId <= 0)
                throw new ArgumentException("Invalid content ID.");

            if (request == null)
                throw new ArgumentNullException(nameof(request));

            if (request.Status < 1 || request.Status > 3)
                throw new ArgumentException("Invalid review status.");

            if (request.Note?.Length > 1000)
                throw new ArgumentException("Review note cannot exceed 1000 characters.");

            byte entityTypeId = contentType.Trim().ToLowerInvariant() switch
            {
                "question" => 1,
                "detailedanswer" => 2,
                "educationcontent" => 3,
                _ => throw new ArgumentException("Invalid content type."),
            };

            string? reviewNote = request.Status == 3 ? request.Note : null;

            await _repository.UpdateContentReviewStatusAsync(
                entityTypeId,
                contentId,
                request.Status,
                reviewNote
            );
        }
    }
}
