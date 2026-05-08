namespace Api.Src.Application.Book.DTOs;

public class BookPagedResult
{
    public IEnumerable<BookDto> Books { get; set; } = Enumerable.Empty<BookDto>();
    public int Total { get; set; }
    public int Page { get; set; }
    public int PageSize { get; set; }
}
