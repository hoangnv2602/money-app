using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.Book.DTOs;

public class CreateBookRequest
{
    [Required]
    [MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    public string? Description { get; set; }

    [MaxLength(10)]
    public string Icon { get; set; } = "📚";

    [MaxLength(10)]
    public string Color { get; set; } = "#3B82F6";

    [MaxLength(20)]
    public string BookType { get; set; } = "PERSONAL";
}
