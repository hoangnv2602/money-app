using System.Net;
using static DDD.Infrastructure.Emails.EmailLayout;

namespace DDD.Infrastructure.Emails;

/// <summary>Nội dung mọi lá thư app gửi đi.</summary>
public static class EmailTemplates
{
    public static EmailContent VerificationCode(string code, int validMinutes) => new(
        $"{code} là mã xác minh {Brand}",
        Render(
            "Xác minh email",
            $"Mã có hiệu lực trong {validMinutes} phút.",
            Paragraph($"Nhập mã này vào app {Brand} để xác minh email của bạn:")
                + Code(code)
                + Paragraph($"Mã có hiệu lực trong <b>{validMinutes} phút</b>."),
            $"Đừng đưa mã cho bất kỳ ai, kể cả người tự nhận là nhân viên {Brand}. "
                + $"Nếu bạn không đăng ký {Brand}, hãy bỏ qua email này."),
        $"""
        Xác minh email

        Nhập mã này vào app {Brand} để xác minh email của bạn:

        {code}

        Mã có hiệu lực trong {validMinutes} phút. Đừng đưa mã cho bất kỳ ai.
        Nếu bạn không đăng ký {Brand}, hãy bỏ qua email này.
        {TextFooter}
        """);

    public static EmailContent PasswordReset(string resetLink, int validMinutes)
    {
        var duration = Duration(validMinutes);

        return new(
            $"Đặt lại mật khẩu {Brand}",
            Render(
                "Đặt lại mật khẩu",
                $"Liên kết dùng được một lần, trong {duration}.",
                Paragraph("Có yêu cầu đặt lại mật khẩu cho tài khoản dùng email này. "
                        + "Bấm nút bên dưới để tạo mật khẩu mới.")
                    + Button("Tạo mật khẩu mới", resetLink)
                    + Paragraph($"Liên kết chỉ dùng được một lần và hết hạn sau <b>{duration}</b>."),
                "Nếu bạn không yêu cầu, hãy bỏ qua email này. Mật khẩu hiện tại vẫn giữ nguyên."),
            $"""
            Đặt lại mật khẩu

            Có yêu cầu đặt lại mật khẩu cho tài khoản dùng email này.
            Mở liên kết sau để tạo mật khẩu mới:

            {resetLink}

            Liên kết chỉ dùng được một lần và hết hạn sau {duration}.
            Nếu bạn không yêu cầu, hãy bỏ qua email này. Mật khẩu hiện tại vẫn giữ nguyên.
            {TextFooter}
            """);
    }

    public static EmailContent WalletInvitation(string to, string ownerName, string walletName, bool canWrite)
    {
        var owner = Unlinked(ownerName);
        var wallet = Unlinked(walletName);
        var permission = canWrite ? "Xem ví và ghi giao dịch" : "Chỉ xem số dư và giao dịch";

        return new(
            $"Lời mời dùng chung ví trên {Brand}",
            Render(
                "Lời mời dùng chung ví",
                "Mở app để đồng ý hoặc từ chối.",
                Paragraph($"<b>{Encode(owner)}</b> mời bạn dùng chung một ví trên {Brand}.")
                    + Facts(("Ví", Encode(wallet)), ("Quyền của bạn", permission))
                    + Paragraph("Để nhận lời mời:")
                    + Steps(
                        $"Mở app {Brand}, đăng nhập bằng email <b>{Encode(to)}</b>. "
                            + "Chưa có tài khoản thì đăng ký bằng đúng email này.",
                        "Vào <b>Tài khoản → Lời mời chia sẻ ví</b>.",
                        "Bấm <b>Đồng ý</b>."),
                "Nếu bạn không quen người này, hãy bỏ qua email. Chưa bấm Đồng ý thì không có gì xảy ra."),
            $"""
            Lời mời dùng chung ví

            {owner} mời bạn dùng chung một ví trên {Brand}.

            Ví: {wallet}
            Quyền của bạn: {permission}

            Để nhận lời mời:
            1. Mở app {Brand}, đăng nhập bằng email {to}. Chưa có tài khoản thì đăng ký bằng đúng email này.
            2. Vào Tài khoản → Lời mời chia sẻ ví.
            3. Bấm Đồng ý.

            Nếu bạn không quen người này, hãy bỏ qua email. Chưa bấm Đồng ý thì không có gì xảy ra.
            {TextFooter}
            """);
    }

    /// <param name="details">Chữ thuần, mỗi dòng một mục.</param>
    public static EmailContent Invoice(string details) => new(
        $"Hoá đơn {Brand}",
        Render(
            "Hoá đơn",
            $"Cảm ơn bạn đã dùng {Brand}.",
            Paragraph($"Cảm ơn bạn đã dùng {Brand}. Chi tiết thanh toán:")
                + Paragraph(Encode(details).ReplaceLineEndings("<br>")),
            "Hãy giữ lại email này để đối chiếu khi cần."),
        $"""
        Hoá đơn

        Cảm ơn bạn đã dùng {Brand}. Chi tiết thanh toán:

        {details}

        Hãy giữ lại email này để đối chiếu khi cần.
        {TextFooter}
        """);

    private static string Encode(string value) => WebUtility.HtmlEncode(value);

    /// <summary>
    /// Tên người và tên ví do người dùng tự gõ, mà thư này đi tới người lạ. Mã hoá HTML chưa
    /// đủ: đặt tên ví là "trung-thuong.com" thì Gmail vẫn tự biến nó thành liên kết. Chèn ký
    /// tự rỗng sau dấu chấm để không còn là địa chỉ, và gộp dòng để không giả được đoạn văn.
    /// </summary>
    private static string Unlinked(string value) =>
        string.Join(' ', value.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries))
            .Replace(".", ".\u200B");

    private static string Duration(int minutes) =>
        minutes % 60 == 0 ? $"{minutes / 60} giờ" : $"{minutes} phút";
}
