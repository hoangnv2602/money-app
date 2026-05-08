namespace Api.Src.Application.BookTransaction.DTOs;

public class BookTransactionListRequest
{
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 10;
    public int? BookId { get; set; }
    public int? CustomerId { get; set; }
    public DateTime? FromDate { get; set; }
    public DateTime? ToDate { get; set; }
    public string? Search { get; set; }
}
