namespace Api.Src.Application.Admin.DTOs;

public class AdminPagedResult
{
    public IEnumerable<AdminListDto> Admins { get; set; } = Enumerable.Empty<AdminListDto>();
    public int Total { get; set; }
    public int Page { get; set; }
    public int PageSize { get; set; }
}
