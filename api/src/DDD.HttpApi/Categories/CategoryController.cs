using DDD.Authorization;
using DDD.Permissions;
using Microsoft.AspNetCore.Mvc;

namespace DDD.Categories;

[ApiController]
[Route("api/categories")]
public class CategoryController : ControllerBase
{
    private readonly ICategoryService _categoryService;

    public CategoryController(ICategoryService categoryService)
    {
        _categoryService = categoryService;
    }

    // Category Groups
    [HttpGet("groups")]

    [RequirePermission(PermissionDefinitions.Categories.View)]
    [AllowCustomer]
    public async Task<ActionResult<List<CategoryGroupDto>>> GetAllCategoryGroups()
    {
        var groups = await _categoryService.GetAllCategoryGroupsAsync();
        return Ok(groups);
    }

    [HttpGet("groups/{id:guid}")]


    [RequirePermission(PermissionDefinitions.Categories.View)]
    [AllowCustomer]
    public async Task<ActionResult<CategoryGroupDto>> GetCategoryGroupById(Guid id)
    {
        var group = await _categoryService.GetCategoryGroupByIdAsync(id);
        if (group == null) return NotFound();
        return Ok(group);
    }

    [HttpPost("groups")]


    [RequirePermission(PermissionDefinitions.Categories.Create)]
    [AllowCustomer]
    public async Task<ActionResult<CategoryGroupDto>> CreateCategoryGroup([FromBody] CreateCategoryGroupRequest request)
    {
        var group = await _categoryService.CreateCategoryGroupAsync(request);
        return CreatedAtAction(nameof(GetCategoryGroupById), new { id = group.Id }, group);
    }

    [HttpPut("groups/{id:guid}")]


    [RequirePermission(PermissionDefinitions.Categories.Update)]
    [AllowCustomer]
    public async Task<ActionResult<CategoryGroupDto>> UpdateCategoryGroup(Guid id, [FromBody] UpdateCategoryGroupRequest request)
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

    [HttpDelete("groups/{id:guid}")]


    [RequirePermission(PermissionDefinitions.Categories.Delete)]
    [AllowCustomer]
    public async Task<IActionResult> DeleteCategoryGroup(Guid id)
    {
        await _categoryService.DeleteCategoryGroupAsync(id);
        return NoContent();
    }

    // Categories
    [HttpGet]

    [RequirePermission(PermissionDefinitions.Categories.View)]
    [AllowCustomer]
    public async Task<ActionResult<List<CategoryDto>>> GetAllCategories()
    {
        var categories = await _categoryService.GetAllCategoriesAsync();
        return Ok(categories);
    }

    [HttpGet("{id:guid}")]


    [RequirePermission(PermissionDefinitions.Categories.View)]
    [AllowCustomer]
    public async Task<ActionResult<CategoryDto>> GetCategoryById(Guid id)
    {
        var category = await _categoryService.GetCategoryByIdAsync(id);
        if (category == null) return NotFound();
        return Ok(category);
    }

    [HttpGet("group/{groupId:guid}")]


    [RequirePermission(PermissionDefinitions.Categories.View)]
    [AllowCustomer]
    public async Task<ActionResult<List<CategoryDto>>> GetCategoriesByGroupId(Guid groupId)
    {
        var categories = await _categoryService.GetCategoriesByGroupIdAsync(groupId);
        return Ok(categories);
    }

    [HttpPost]


    [RequirePermission(PermissionDefinitions.Categories.Create)]
    [AllowCustomer]
    public async Task<ActionResult<CategoryDto>> CreateCategory([FromBody] CreateCategoryRequest request)
    {
        var category = await _categoryService.CreateCategoryAsync(request);
        return CreatedAtAction(nameof(GetCategoryById), new { id = category.Id }, category);
    }

    [HttpPut("{id:guid}")]


    [RequirePermission(PermissionDefinitions.Categories.Update)]
    [AllowCustomer]
    public async Task<ActionResult<CategoryDto>> UpdateCategory(Guid id, [FromBody] UpdateCategoryRequest request)
    {
        try
        {
            var category = await _categoryService.UpdateCategoryAsync(id, request);
            return Ok(category);
        }
        catch (InvalidOperationException)
        {
            return NotFound();
        }
    }

    [HttpGet("usage")]
    public async Task<ActionResult<IReadOnlyDictionary<Guid, int>>> GetMyUsage() =>
        Ok(await _categoryService.GetMyUsageAsync());

    /// <summary>Gộp danh mục này vào danh mục khác; không hoàn tác được.</summary>
    [HttpPost("{id:guid}/merge")]
    [RequirePermission(PermissionDefinitions.Categories.Delete)]
    [AllowCustomer]
    public async Task<ActionResult<CategoryDto>> MergeCategory(Guid id, [FromBody] MergeCategoryRequest request) =>
        Ok(await _categoryService.MergeCategoryAsync(id, request));

    [HttpDelete("{id:guid}")]


    [RequirePermission(PermissionDefinitions.Categories.Delete)]
    [AllowCustomer]
    public async Task<IActionResult> DeleteCategory(Guid id)
    {
        await _categoryService.DeleteCategoryAsync(id);
        return NoContent();
    }
}
