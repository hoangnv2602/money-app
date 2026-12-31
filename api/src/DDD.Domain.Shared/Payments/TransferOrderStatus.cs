namespace DDD.Payments;

/// <summary>Trạng thái đơn mua gói bằng chuyển khoản. Chỉ thêm giá trị mới, không đổi số cũ.</summary>
public enum TransferOrderStatus
{
    /// <summary>Khách mới xem thông tin chuyển khoản.</summary>
    Pending = 1,

    /// <summary>Khách báo đã chuyển, chờ quản trị đối chiếu sao kê.</summary>
    Reported = 2,

    /// <summary>Đã nhận tiền và mở gói.</summary>
    Paid = 3,

    /// <summary>Quản trị không thấy tiền về.</summary>
    Rejected = 4,

    /// <summary>Khách đổi sang gói khác trước khi báo đã chuyển.</summary>
    Cancelled = 5
}
