using Api.Shared.Domain.Entities;

namespace Api.Src.Domain.Entities;

/// <summary>
/// Transaction - giao dịch trong một book
/// Có thể là expense (chi tiêu) hoặc income (thu nhập)
/// </summary>
public class Transaction : DeletionAuditedEntity
{
    public int BookId { get; set; }
    
    public int CategoryId { get; set; }
    
    // Loại: EXPENSE, INCOME
    public string TransactionType { get; set; } = "EXPENSE";
    
    // Số tiền
    public decimal Amount { get; set; }
    
    // Mô tả
    public string? Description { get; set; }
    
    // Ghi chú
    public string? Note { get; set; }
    
    // Ngày giao dịch
    public DateTime TransactionDate { get; set; }
    
    // Có receipt hay không
    public bool HasReceipt { get; set; } = false;
    
    public string? ReceiptUrl { get; set; }
    
    // Trạng thái: PENDING, COMPLETED, CANCELLED
    public string Status { get; set; } = "COMPLETED";
    
    // Có đang active không
    public bool IsActive { get; set; } = true;
    
    // Navigation
    public Book Book { get; set; } = null!;
    public Category Category { get; set; } = null!;
}