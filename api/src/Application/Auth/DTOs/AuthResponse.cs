namespace Api.Src.Application.Auth.DTOs;

public class AuthResponse
{
    public string AccessToken { get; set; } = string.Empty;
    public string RefreshToken { get; set; } = string.Empty;
    public AdminDto? Admin { get; set; }
    public CustomerDto? Customer { get; set; }
}
