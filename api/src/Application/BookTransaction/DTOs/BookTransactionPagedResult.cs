namespace Api.Src.Application.BookTransaction.DTOs;

public class BookTransactionPagedResult
{
    public IEnumerable<BookTransactionDto> Transactions { get; set; } = Enumerable.Empty<BookTransactionDto>();
    public int Total { get; set; }
    public int Page { get; set; }
    public int PageSize { get; set; }
}
