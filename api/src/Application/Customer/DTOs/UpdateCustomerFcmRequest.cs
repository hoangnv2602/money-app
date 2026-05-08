using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.Customer.DTOs;

public class UpdateCustomerFcmRequest
{
    [Required]
    public string FcmToken { get; set; } = string.Empty;
}
