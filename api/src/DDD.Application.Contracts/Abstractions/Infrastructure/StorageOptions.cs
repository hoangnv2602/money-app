namespace DDD.Abstractions.Infrastructure;

public class StorageOptions
{
    public const string SectionName = "Storage";

    /// <summary>
    /// Thư mục giữ ảnh đính kèm. Ở production phải là ổ đĩa còn lại sau khi triển khai bản mới.
    /// </summary>
    public string PhotoPath { get; set; } = string.Empty;
}
