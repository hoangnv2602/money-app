namespace DDD.Common;

public static class ImageContent
{
    /// <summary>
    /// Đọc từ nội dung chứ không tin Content-Type client gửi: file HTML đội lốt ảnh mà trả lại đúng
    /// kiểu nó tự khai thì chạy được script trên tên miền của API.
    /// </summary>
    public static string? TypeOf(ReadOnlySpan<byte> content)
    {
        if (content.StartsWith((ReadOnlySpan<byte>)[0xFF, 0xD8, 0xFF])) return "image/jpeg";
        if (content.StartsWith((ReadOnlySpan<byte>)[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) return "image/png";
        if (content.Length > 12 && content.StartsWith("RIFF"u8) && content[8..].StartsWith("WEBP"u8)) return "image/webp";

        return null;
    }
}
