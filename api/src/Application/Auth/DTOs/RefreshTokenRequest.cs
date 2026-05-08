using System.ComponentModel.DataAnnotations;

namespace Api.Src.Application.Auth.DTOs;

public class RefreshTokenRequest
{
    [Required]
    public string RefreshToken { get; set; } = string.Empty;
}
