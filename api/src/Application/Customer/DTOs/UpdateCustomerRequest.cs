using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.Customer.DTOs;

public class UpdateCustomerRequest
{
    [MaxLength(100)]
    public string? FullName { get; set; }

    [Phone]
    [MaxLength(20)]
    public string? PhoneNumber { get; set; }

    public bool? IsActive { get; set; }
}
