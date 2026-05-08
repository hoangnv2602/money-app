namespace Api.Src.Application.BookTransaction.DTOs;

public class BookTransactionDto
{
    public int Id { get; set; }
    public int BookId { get; set; }
    public string BookName { get; set; } = string.Empty;
    public int CustomerId { get; set; }
    public string CustomerName { get; set; } = string.Empty;
    public int CategoryId { get; set; }
    public string CategoryName { get; set; } = string.Empty;
    public string CategoryIcon { get; set; } = string.Empty;
    public string TransactionType { get; set; } = "EXPENSE";
    public decimal Amount { get; set; }
    public string? Description { get; set; }
    public string? Note { get; set; }
    public DateTime TransactionDate { get; set; }
    public bool HasReceipt { get; set; }
    public string? ReceiptUrl { get; set; }
    public string Status { get; set; } = "COMPLETED";
    public bool IsActive { get; set; }
    public DateTime CreationTime { get; set; }
}
