namespace Api.Src.Application.Book.DTOs;

public class BookDto
{
    public int Id { get; set; }
    public int CustomerId { get; set; }
    public string CustomerName { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string Icon { get; set; } = "📚";
    public string Color { get; set; } = "#3B82F6";
    public string BookType { get; set; } = "PERSONAL";
    public bool IsDefault { get; set; }
    public bool IsActive { get; set; }
    public decimal TotalSpent { get; set; }
    public decimal TotalIncome { get; set; }
    public DateTime CreationTime { get; set; }
}
