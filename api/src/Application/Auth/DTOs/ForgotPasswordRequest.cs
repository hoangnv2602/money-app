using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.Auth.DTOs;

public class ForgotPasswordRequest
{
    [Required]
    [EmailAddress]
    public string Email { get; set; } = string.Empty;
}
