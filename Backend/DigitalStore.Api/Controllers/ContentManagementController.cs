using System;
using System.Collections.Generic;
using System.Text.Json;
using System.Threading.Tasks;
using DigitalStore.Application.DTOs;
using DigitalStore.Application.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc;

namespace DigitalStore.Api.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class ContentManagementController : ControllerBase
    {
        private readonly IContentManagementService _service;
        private readonly IWebHostEnvironment _env;

        public ContentManagementController(
            IContentManagementService service,
            IWebHostEnvironment env
        )
        {
            _service = service;
            _env = env;
        }

        [HttpGet("difficulty-levels")]
        [Authorize]
        public async Task<IActionResult> GetDifficultyLevels()
        {
            var levels = await _service.GetDifficultyLevelsAsync();
            return Ok(levels);
        }

        [HttpGet("search")]
        [Authorize]
        public async Task<IActionResult> Search(
            [FromQuery] int entityTypeId,
            [FromQuery] string? searchText
        )
        {
            var results = await _service.SearchEntitiesAsync(entityTypeId, searchText);
            return Ok(results);
        }

        [HttpGet("education-contents/grid")]
        [Authorize(Roles = "ContentManager")]
        public async Task<IActionResult> GetEducationContentsGrid(
            [FromQuery] EducationContentGridFilterDto filter
        )
        {
            var result = await _service.GetEducationContentsGridAsync(filter);
            return Ok(result);
        }

        [HttpGet("questions/grid")]
        [Authorize(Roles = "ContentManager")]
        public async Task<IActionResult> GetQuestionsGrid([FromQuery] QuestionGridFilterDto filter)
        {
            var result = await _service.GetQuestionsGridAsync(filter);
            return Ok(result);
        }

        [HttpGet("detailed-answers/grid")]
        [Authorize(Roles = "ContentManager")]
        public async Task<IActionResult> GetDetailedAnswersGrid(
            [FromQuery] DetailedAnswerGridFilterDto filter
        )
        {
            var result = await _service.GetDetailedAnswersGridAsync(filter);
            return Ok(result);
        }

        [HttpPost("upload")]
        [Authorize(Roles = "ContentManager")]
        public async Task<IActionResult> UploadImage([FromForm] UploadContentImageDto uploadDto)
        {
            if (uploadDto.ImageFile == null)
                return BadRequest("No image file provided.");

            var result = await _service.UploadImageAsync(uploadDto, _env.WebRootPath);

            if (result == null)
                return StatusCode(500, "Failed to upload image.");

            return Ok(result);
        }

        [HttpPost("questions")]
        [Authorize(Roles = "ContentManager")]
        public async Task<IActionResult> CreateQuestion([FromForm] ContentManagementFormDto form)
        {
            try
            {
                int id = await _service.CreateQuestionAsync(form);
                return StatusCode(201, new { id });
            }
            catch (ArgumentException ex)
            {
                return BadRequest(new { message = ex.Message });
            }
            catch (JsonException)
            {
                return BadRequest(new { message = "Invalid JSON in Data field." });
            }
        }

        [HttpPost("questions/{questionId:int}/detailed-answer")]
        [Authorize(Roles = "ContentManager")]
        public async Task<IActionResult> CreateDetailedAnswer(
            int questionId,
            [FromForm] ContentManagementFormDto form
        )
        {
            if (questionId <= 0)
                return BadRequest(new { message = "Invalid question ID." });

            try
            {
                int id = await _service.CreateDetailedAnswerAsync(questionId, form);
                return StatusCode(201, new { id });
            }
            catch (ArgumentException ex)
            {
                return BadRequest(new { message = ex.Message });
            }
            catch (JsonException)
            {
                return BadRequest(new { message = "Invalid JSON in Data field." });
            }
        }

        [HttpPost("education-contents")]
        [Authorize(Roles = "ContentManager")]
        public async Task<IActionResult> CreateEducationContent(
            [FromForm] ContentManagementFormDto form
        )
        {
            try
            {
                int id = await _service.CreateEducationContentAsync(form);
                return StatusCode(201, new { id });
            }
            catch (ArgumentException ex)
            {
                return BadRequest(new { message = ex.Message });
            }
            catch (JsonException)
            {
                return BadRequest(new { message = "Invalid JSON in Data field." });
            }
        }

        [HttpPut("education-contents/{id:int}")]
        [Authorize(Roles = "ContentManager")]
        public async Task<IActionResult> UpdateEducationContent(
            int id,
            [FromForm] ContentManagementFormDto form
        )
        {
            if (id <= 0)
                return BadRequest(new { message = "Invalid education content ID." });

            try
            {
                int updatedId = await _service.UpdateEducationContentAsync(id, form);
                return Ok(new { id = updatedId });
            }
            catch (ArgumentException ex)
            {
                return BadRequest(new { message = ex.Message });
            }
            catch (JsonException)
            {
                return BadRequest(new { message = "Invalid JSON in Data field." });
            }
        }

        [HttpPut("questions/{questionId:int}")]
        [Authorize(Roles = "ContentManager")]
        public async Task<IActionResult> UpdateQuestion(
            int questionId,
            [FromForm] ContentManagementFormDto form
        )
        {
            if (questionId <= 0)
                return BadRequest(new { message = "Invalid question ID." });

            try
            {
                int updatedId = await _service.UpdateQuestionAsync(questionId, form);
                return Ok(new { id = updatedId });
            }
            catch (ArgumentException ex)
            {
                return BadRequest(new { message = ex.Message });
            }
            catch (JsonException)
            {
                return BadRequest(new { message = "Invalid JSON in Data field." });
            }
        }

        [HttpPut("detailed-answers/{detailedAnswerId:int}")]
        [Authorize(Roles = "ContentManager")]
        public async Task<IActionResult> UpdateDetailedAnswer(
            int detailedAnswerId,
            [FromForm] ContentManagementFormDto form
        )
        {
            if (detailedAnswerId <= 0)
                return BadRequest(new { message = "Invalid detailed answer ID." });

            try
            {
                int updatedId = await _service.UpdateDetailedAnswerAsync(detailedAnswerId, form);
                return Ok(new { id = updatedId });
            }
            catch (ArgumentException ex)
            {
                return BadRequest(new { message = ex.Message });
            }
            catch (JsonException)
            {
                return BadRequest(new { message = "Invalid JSON in Data field." });
            }
        }
                [HttpPut("{contentType}/{id:int}/review")]
        [Authorize(Roles = "ContentManager")]
        public async Task<IActionResult> UpdateContentReviewStatus(
            string contentType,
            int id,
            [FromBody] ReviewContentRequestDto request
        )
        {
            try
            {
                await _service.UpdateContentReviewStatusAsync(
                    contentType,
                    id,
                    request
                );

                return Ok(
                    new
                    {
                        id,
                        contentType,
                        status = request.Status,
                        message = "Content review status updated successfully.",
                    }
                );
            }
            catch (KeyNotFoundException)
            {
                return NotFound(new { message = "Content not found." });
            }
            catch (ArgumentException ex)
            {
                return BadRequest(new { message = ex.Message });
            }
        }
    }
}
