namespace Api.Src.Application.Category.DTOs;

public class CategoryGroupPagedResult
{
    public IEnumerable<CategoryGroupListDto> Groups { get; set; } = Enumerable.Empty<CategoryGroupListDto>();
    public int Total { get; set; }
    public int Page { get; set; }
    public int PageSize { get; set; }
}
