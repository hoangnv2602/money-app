namespace DDD.Domain.Entities;

/// <summary>
/// Tài khoản nằm ở bảng nào. Admin và Customer là hai bảng tách rời nhưng dùng chung
/// một số luồng (quên mật khẩu), nên những chỗ đó phải nói rõ đang nhắm tới bảng nào.
/// </summary>
public enum AccountType
{
    Customer = 1,
    Admin = 2
}
