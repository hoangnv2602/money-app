using Api.Src.Application.Category.DTOs;
using Api.Src.Application.Category.Services;
using Api.Src.Infrastructure.Auth;
using Api.Shared.Application.Common;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Api.Src.HttpApi.Host.Controllers;

[ApiController]
[Route("api/category-groups")]
[Authorize]
[RequirePermission("categories.view")]
public class CategoryGroupsController : ControllerBase
{
    private readonly ICategoryService _categoryService;

    public CategoryGroupsController(ICategoryService categoryService)
    {
        _categoryService = categoryService;
    }

    [HttpGet]
    [ProducesResponseType(typeof(ApiResponse<IEnumerable<CategoryGroupListDto>>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetAll(CancellationToken ct)
    {
        var result = await _categoryService.GetAllGroupsAsync(ct);
        return result.IsSuccess
            ? Ok(ApiResponse<IEnumerable<CategoryGroupListDto>>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    [HttpGet("{id}")]
    [ProducesResponseType(typeof(ApiResponse<CategoryGroupDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetById(int id, CancellationToken ct)
    {
        var result = await _categoryService.GetGroupByIdAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<CategoryGroupDto>.Ok(result.Value))
            : NotFound(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    [HttpPost]
    [RequirePermission("categories.create")]
    [ProducesResponseType(typeof(ApiResponse<CategoryGroupDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Create([FromBody] CreateCategoryGroupRequest request, CancellationToken ct)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ApiResponse.Fail("Validation failed", "VALIDATION_ERROR"));
        }

        var result = await _categoryService.CreateGroupAsync(request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<CategoryGroupDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    [HttpPut("{id}")]
    [RequirePermission("categories.edit")]
    [ProducesResponseType(typeof(ApiResponse<CategoryGroupDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Update(int id, [FromBody] UpdateCategoryGroupRequest request, CancellationToken ct)
    {
        var result = await _categoryService.UpdateGroupAsync(id, request, ct);
        return result.IsSuccess
            ? Ok(ApiResponse<CategoryGroupDto>.Ok(result.Value))
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }

    [HttpDelete("{id}")]
    [RequirePermission("categories.delete")]
    [ProducesResponseType(typeof(ApiResponse), StatusCodes.Status200OK)]
    public async Task<IActionResult> Delete(int id, CancellationToken ct)
    {
        var result = await _categoryService.DeleteGroupAsync(id, ct);
        return result.IsSuccess
            ? Ok(ApiResponse.Ok())
            : BadRequest(ApiResponse.Fail(result.Error!, result.ErrorCode));
    }
}
