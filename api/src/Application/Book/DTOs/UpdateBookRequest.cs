using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.Book.DTOs;

public class UpdateBookRequest
{
    [MaxLength(100)]
    public string? Name { get; set; }

    public string? Description { get; set; }

    [MaxLength(10)]
    public string? Icon { get; set; }

    [MaxLength(10)]
    public string? Color { get; set; }

    [MaxLength(20)]
    public string? BookType { get; set; }

    public bool? IsActive { get; set; }
}
