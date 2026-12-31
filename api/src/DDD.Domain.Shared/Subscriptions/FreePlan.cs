namespace DDD.Subscriptions;

/// <summary>
/// Hạn mức khi chưa có gói "App" nào đang hiệu lực. Chỉ chặn việc tạo thêm: ví và danh mục
/// có sẵn từ trước, hoặc còn lại sau khi gói hết hạn, vẫn dùng và sửa bình thường.
/// </summary>
public static class FreePlan
{
    /// <summary>Đủ cho một điện thoại và một trình duyệt.</summary>
    public const int MaxDevices = 2;

    public const int MaxWallets = 2;
}
