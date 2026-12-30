using DDD.AdminUsers;
using DDD.Customers;

namespace DDD.Auth;

public class LoginResponse
{
    public string AccessToken { get; set; } = string.Empty;
    public string RefreshToken { get; set; } = string.Empty;
    public DateTime ExpiresAt { get; set; }
    public AuthenticatedCustomerDto? Customer { get; set; }
    public AdminDto? Admin { get; set; }
}
