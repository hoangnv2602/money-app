using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.BookTransaction.DTOs;

public class CreateBookTransactionRequest
{
    [Required]
    public int BookId { get; set; }

    [Required]
    public int CategoryId { get; set; }

    [Required]
    [MaxLength(20)]
    public string TransactionType { get; set; } = "EXPENSE";

    [Required]
    [Range(0.01, double.MaxValue)]
    public decimal Amount { get; set; }

    [MaxLength(500)]
    public string? Description { get; set; }

    public string? Note { get; set; }

    [Required]
    public DateTime TransactionDate { get; set; }

    public bool HasReceipt { get; set; } = false;
    public string? ReceiptUrl { get; set; }

    [MaxLength(20)]
    public string Status { get; set; } = "COMPLETED";
}
