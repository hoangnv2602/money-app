using DDD.AdminUsers;
using DDD.Customers;

namespace DDD.Auth;

/// <summary>
/// Hồ sơ của người đang đăng nhập. Đúng một trong hai trường có giá trị, tuỳ token là
/// của app mobile (customer) hay web admin.
/// </summary>
public class CurrentUserDto
{
    public AuthenticatedCustomerDto? Customer { get; set; }
    public AdminDto? Admin { get; set; }

    public bool IsAdmin => Admin != null;
}
