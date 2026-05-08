namespace Api.Src.Application.Book.DTOs;

public class BookListRequest
{
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 10;
    public string? Search { get; set; }
}
