namespace DDD.Application.Contracts.Reminder;

/// <summary>
/// Lời nhắc của người dùng (đóng tiền nhà, xem lại ngân sách...).
///
/// Lưu ý: app hiện chỉ hiển thị danh sách — chưa có dịch vụ đẩy thông báo, nên
/// <c>IsSent</c> mới chỉ là chỗ dành sẵn cho job gửi sau này.
/// </summary>
public class ReminderDto
{
    public Guid Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public string? Message { get; set; }

    /// <summary>1=Ngân sách, 2=Hoá đơn, 3=Mục tiêu, 4=Định kỳ, 5=Tự đặt</summary>
    public int ReminderType { get; set; }
    public string ReminderTypeName { get; set; } = string.Empty;

    /// <summary>Bản ghi liên quan (ngân sách/mục tiêu/quy tắc định kỳ) nếu có.</summary>
    public Guid? RelatedId { get; set; }

    /// <summary>Tên bản ghi liên quan; null khi không gắn hoặc bản ghi đã bị xoá.</summary>
    public string? RelatedName { get; set; }

    public DateTime RemindAt { get; set; }

    /// <summary>Số ngày tới hạn nhắc; âm nghĩa là đã qua.</summary>
    public int DaysUntil { get; set; }

    /// <summary>Mốc nhắc đã trôi qua mà chưa đánh dấu xong.</summary>
    public bool IsOverdue { get; set; }

    public bool IsSent { get; set; }
    public bool IsActive { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class CreateReminderRequest
{
    public string Title { get; set; } = string.Empty;
    public string? Message { get; set; }

    /// <summary>Bỏ trống = 5 (tự đặt).</summary>
    public int? ReminderType { get; set; }

    public Guid? RelatedId { get; set; }
    public DateTime RemindAt { get; set; }
}

public class UpdateReminderRequest
{
    public string? Title { get; set; }
    public string? Message { get; set; }
    public DateTime? RemindAt { get; set; }

    /// <summary>Đánh dấu đã xử lý xong lời nhắc.</summary>
    public bool? IsSent { get; set; }

    /// <summary>Tắt lời nhắc mà không xoá.</summary>
    public bool? IsActive { get; set; }
}
