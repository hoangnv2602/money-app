using System.Globalization;
using System.Text;

namespace DDD.Payments;

/// <summary>
/// Nội dung mã QR chuyển khoản theo chuẩn VietQR của NAPAS. Dựng tại đây thay vì gọi dịch vụ ngoài để số tài khoản
/// và số tiền không đi đâu cả.
/// </summary>
public static class VietQr
{
    public static string Content(string bankBin, string accountNumber, decimal amount, string message)
    {
        var beneficiary = Field("00", bankBin) + Field("01", accountNumber);
        var body = Field("00", "01")
            + Field("01", "12")
            + Field("38", Field("00", "A000000727") + Field("01", beneficiary) + Field("02", "QRIBFTTA"))
            + Field("53", "704")
            + Field("54", amount.ToString("0", CultureInfo.InvariantCulture))
            + Field("58", "VN")
            + Field("62", Field("08", message))
            + "6304";
        return body + Checksum(body).ToString("X4");
    }

    private static string Field(string id, string value) => $"{id}{value.Length:00}{value}";

    /// <summary>CRC-16/CCITT-FALSE, tính trên cả phần "6304" đứng trước nó.</summary>
    private static ushort Checksum(string text)
    {
        ushort crc = 0xFFFF;
        foreach (var value in Encoding.ASCII.GetBytes(text))
        {
            crc ^= (ushort)(value << 8);
            for (var bit = 0; bit < 8; bit++)
                crc = (ushort)((crc & 0x8000) != 0 ? (crc << 1) ^ 0x1021 : crc << 1);
        }
        return crc;
    }
}
