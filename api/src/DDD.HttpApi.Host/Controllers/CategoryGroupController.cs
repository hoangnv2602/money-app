using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using DDD.Application.Category;
using DDD.Application.Contracts.Category;
using DDD.Application.Contracts.Common;

using DDD.Application.Contracts.Authorization;
using DDD.Domain.Authorization;
namespace DDD.HttpApi.Host.Controllers;

[ApiController]
[Route("api/category-groups")]
[Authorize]
public class CategoryGroupController : ControllerBase
{
    private readonly ICategoryService _categoryService;

    public CategoryGroupController(ICategoryService categoryService)
    {
        _categoryService = categoryService;
    }

    [HttpGet]


    [RequirePermission(PermissionDefinitions.Categories.View)]
    public async Task<ActionResult<PagedResult<CategoryGroupDto>>> GetAll([FromQuery] int page = 1, [FromQuery] int pageSize = 10, [FromQuery] string? search = null)
    {
        var (items, total) = await _categoryService.GetAllCategoryGroupsPagedAsync(page, pageSize, search);
        return Ok(new PagedResult<CategoryGroupDto>(items.ToList(), page, pageSize, total));
    }

    [HttpGet("{id:guid}")]


    [RequirePermission(PermissionDefinitions.Categories.View)]
    public async Task<ActionResult<CategoryGroupDto>> GetById(Guid id)
    {
        var group = await _categoryService.GetCategoryGroupByIdAsync(id);
        if (group == null) return NotFound();
        return Ok(group);
    }

    [HttpPost]


    [RequirePermission(PermissionDefinitions.Categories.Create)]
    public async Task<ActionResult<CategoryGroupDto>> Create([FromBody] CreateCategoryGroupRequest request)
    {
        var group = await _categoryService.CreateCategoryGroupAsync(request);
        return CreatedAtAction(nameof(GetById), new { id = group.Id }, group);
    }

    [HttpPut("{id:guid}")]


    [RequirePermission(PermissionDefinitions.Categories.Update)]
    public async Task<ActionResult<CategoryGroupDto>> Update(Guid id, [FromBody] UpdateCategoryGroupRequest request)
    {
        try
        {
            var group = await _categoryService.UpdateCategoryGroupAsync(id, request);
            return Ok(group);
        }
        catch (InvalidOperationException)
        {
            return NotFound();
        }
    }

    [HttpDelete("{id:guid}")]


    [RequirePermission(PermissionDefinitions.Categories.Delete)]
    public async Task<IActionResult> Delete(Guid id)
    {
        await _categoryService.DeleteCategoryGroupAsync(id);
        return NoContent();
    }
}
