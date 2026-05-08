using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.Auth.DTOs;

public class VerifyEmailRequest
{
    [Required]
    public string Token { get; set; } = string.Empty;
}
