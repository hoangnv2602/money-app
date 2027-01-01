using DDD.Payments;

namespace DDD.Application.Tests.Payments;

public class VietQrTests
{
    /// <summary>Bốn ký tự cuối tính bằng thư viện khác, không phải chép lại kết quả của chính hàm này.</summary>
    [Fact]
    public void Noi_dung_ma_qr_dung_cau_truc_vietqr() => Assert.Equal(
        "00020101021238570010A00000072701270006970403011300110123456780208QRIBFTTA53"
        + "0370454061800005802VN62150811GOIABCD234563049C0A",
        VietQr.Content("970403", "0011012345678", 180_000m, "GOIABCD2345"));
}
