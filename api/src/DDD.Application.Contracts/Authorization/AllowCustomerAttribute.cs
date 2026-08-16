namespace DDD.Application.Contracts.Authorization;

/// <summary>
/// Đánh dấu endpoint phục vụ cả web admin lẫn app mobile.
///
/// <see cref="RequirePermissionAttribute"/> chỉ có nghĩa với tài khoản admin — hệ thống
/// quyền không cấp gì cho customer. Endpoint nào vừa có RequirePermission vừa được
/// customer dùng thì phải gắn thêm attribute này, nếu không customer sẽ nhận 403 khi
/// đọc chính dữ liệu của mình.
///
/// Bỏ qua kiểm tra quyền KHÔNG có nghĩa là bỏ kiểm tra sở hữu: service vẫn phải chặn
/// bằng <c>ResourceGuard</c>. Chỉ gắn attribute này lên endpoint mà service đã kiểm
/// sở hữu theo customer đang đăng nhập.
/// </summary>
[AttributeUsage(AttributeTargets.Class | AttributeTargets.Method)]
public class AllowCustomerAttribute : Attribute
{
}
