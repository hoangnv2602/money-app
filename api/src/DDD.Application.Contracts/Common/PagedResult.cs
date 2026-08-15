namespace DDD.Application.Contracts.Common;

/// <summary>
/// Paged list returned by application services. The response wrapper lifts <see cref="Items"/>
/// into <c>data</c> and the paging numbers into <c>meta</c>.
/// </summary>
public class PagedResult<T>
{
    public IReadOnlyList<T> Items { get; init; } = [];

    public int Page { get; init; }

    public int PageSize { get; init; }

    public int Total { get; init; }

    public PagedResult() { }

    public PagedResult(IReadOnlyList<T> items, int page, int pageSize, int total)
    {
        Items = items;
        Page = page;
        PageSize = pageSize;
        Total = total;
    }
}
