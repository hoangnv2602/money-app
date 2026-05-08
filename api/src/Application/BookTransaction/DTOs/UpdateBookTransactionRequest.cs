using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.BookTransaction.DTOs;

public class UpdateBookTransactionRequest
{
    public int? CategoryId { get; set; }

    [MaxLength(20)]
    public string? TransactionType { get; set; }

    [Range(0.01, double.MaxValue)]
    public decimal? Amount { get; set; }

    [MaxLength(500)]
    public string? Description { get; set; }

    public string? Note { get; set; }

    public DateTime? TransactionDate { get; set; }

    public bool? HasReceipt { get; set; }
    public string? ReceiptUrl { get; set; }

    [MaxLength(20)]
    public string? Status { get; set; }

    public bool? IsActive { get; set; }
}
