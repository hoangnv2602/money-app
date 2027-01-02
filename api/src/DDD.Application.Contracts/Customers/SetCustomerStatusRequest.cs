namespace DDD.Customers;

public class SetCustomerStatusRequest
{
    /// <summary>Thiếu trường này thì báo lỗi, không tự hiểu là khoá.</summary>
    public required bool IsActive { get; set; }
}
