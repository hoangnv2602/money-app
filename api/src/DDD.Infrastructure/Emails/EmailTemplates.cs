using System.Globalization;
using System.Net;
using DDD.Abstractions.Infrastructure;
using DDD.Localization;
using static DDD.Infrastructure.Emails.EmailLayout;

namespace DDD.Infrastructure.Emails;

/// <summary>Nội dung mọi lá thư app gửi đi.</summary>
public static class EmailTemplates
{
    public static EmailContent VerificationCode(string code, int validMinutes) => new(
        Lang.Pick($"{code} là mã xác minh {Brand}", $"{code} is your {Brand} verification code"),
        Render(
            Lang.Pick("Xác minh email", "Verify your email"),
            Lang.Pick($"Mã có hiệu lực trong {validMinutes} phút.", $"This code is valid for {validMinutes} minutes."),
            Paragraph(Lang.Pick(
                    $"Nhập mã này vào app {Brand} để xác minh email của bạn:",
                    $"Enter this code in the {Brand} app to verify your email:"))
                + Code(code)
                + Paragraph(Lang.Pick(
                    $"Mã có hiệu lực trong <b>{validMinutes} phút</b>.",
                    $"This code is valid for <b>{validMinutes} minutes</b>.")),
            Lang.Pick(
                $"Đừng đưa mã cho bất kỳ ai, kể cả người tự nhận là nhân viên {Brand}. Nếu bạn không đăng ký {Brand}, hãy bỏ qua email này.",
                $"Don't share this code with anyone, even someone claiming to work for {Brand}. If you didn't sign up for {Brand}, you can ignore this email.")),
        Lang.Pick(
            $"""
            Xác minh email

            Nhập mã này vào app {Brand} để xác minh email của bạn:

            {code}

            Mã có hiệu lực trong {validMinutes} phút. Đừng đưa mã cho bất kỳ ai.
            Nếu bạn không đăng ký {Brand}, hãy bỏ qua email này.
            {TextFooter}
            """,
            $"""
            Verify your email

            Enter this code in the {Brand} app to verify your email:

            {code}

            This code is valid for {validMinutes} minutes. Don't share it with anyone.
            If you didn't sign up for {Brand}, you can ignore this email.
            {TextFooter}
            """));

    public static EmailContent PasswordReset(string resetLink, int validMinutes)
    {
        var duration = Duration(validMinutes);

        return new(
            Lang.Pick($"Đặt lại mật khẩu {Brand}", $"Reset your {Brand} password"),
            Render(
                Lang.Pick("Đặt lại mật khẩu", "Reset your password"),
                Lang.Pick($"Liên kết dùng được một lần, trong {duration}.", $"This link works once, for {duration}."),
                Paragraph(Lang.Pick(
                        "Có yêu cầu đặt lại mật khẩu cho tài khoản dùng email này. Bấm nút bên dưới để tạo mật khẩu mới.",
                        "Someone asked to reset the password for the account using this email. Use the button below to create a new password."))
                    + Button(Lang.Pick("Tạo mật khẩu mới", "Create a new password"), resetLink)
                    + Paragraph(Lang.Pick(
                        $"Liên kết chỉ dùng được một lần và hết hạn sau <b>{duration}</b>.",
                        $"The link works only once and expires in <b>{duration}</b>.")),
                Lang.Pick(
                    "Nếu bạn không yêu cầu, hãy bỏ qua email này. Mật khẩu hiện tại vẫn giữ nguyên.",
                    "If you didn't ask for this, you can ignore this email. Your current password stays the same.")),
            Lang.Pick(
                $"""
                Đặt lại mật khẩu

                Có yêu cầu đặt lại mật khẩu cho tài khoản dùng email này.
                Mở liên kết sau để tạo mật khẩu mới:

                {resetLink}

                Liên kết chỉ dùng được một lần và hết hạn sau {duration}.
                Nếu bạn không yêu cầu, hãy bỏ qua email này. Mật khẩu hiện tại vẫn giữ nguyên.
                {TextFooter}
                """,
                $"""
                Reset your password

                Someone asked to reset the password for the account using this email.
                Open this link to create a new password:

                {resetLink}

                The link works only once and expires in {duration}.
                If you didn't ask for this, you can ignore this email. Your current password stays the same.
                {TextFooter}
                """));
    }

    public static EmailContent WalletInvitation(string to, string ownerName, string walletName, bool canWrite)
    {
        var owner = Unlinked(ownerName);
        var wallet = Unlinked(walletName);
        var permission = canWrite
            ? Lang.Pick("Xem ví và ghi giao dịch", "View the wallet and record transactions")
            : Lang.Pick("Chỉ xem số dư và giao dịch", "View the balance and transactions only");

        return new(
            Lang.Pick($"Lời mời dùng chung ví trên {Brand}", $"You're invited to share a wallet on {Brand}"),
            Render(
                Lang.Pick("Lời mời dùng chung ví", "Shared wallet invitation"),
                Lang.Pick("Mở app để đồng ý hoặc từ chối.", "Open the app to accept or decline."),
                Paragraph(Lang.Pick(
                        $"<b>{Encode(owner)}</b> mời bạn dùng chung một ví trên {Brand}.",
                        $"<b>{Encode(owner)}</b> invited you to share a wallet on {Brand}."))
                    + Facts(
                        (Lang.Pick("Ví", "Wallet"), Encode(wallet)),
                        (Lang.Pick("Quyền của bạn", "You can"), permission))
                    + Paragraph(Lang.Pick("Để nhận lời mời:", "To accept:"))
                    + Steps(
                        Lang.Pick(
                            $"Mở app {Brand}, đăng nhập bằng email <b>{Encode(to)}</b>. Chưa có tài khoản thì đăng ký bằng đúng email này.",
                            $"Open the {Brand} app and log in with <b>{Encode(to)}</b>. If you don't have an account, sign up with this same email."),
                        Lang.Pick(
                            "Vào <b>Tài khoản → Lời mời chia sẻ ví</b>.",
                            "Go to <b>Account → Wallet invitations</b>."),
                        Lang.Pick("Bấm <b>Đồng ý</b>.", "Tap <b>Accept</b>.")),
                Lang.Pick(
                    "Nếu bạn không quen người này, hãy bỏ qua email. Chưa bấm Đồng ý thì không có gì xảy ra.",
                    "If you don't know this person, you can ignore this email. Nothing happens unless you tap Accept.")),
            Lang.Pick(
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
                """,
                $"""
                Shared wallet invitation

                {owner} invited you to share a wallet on {Brand}.

                Wallet: {wallet}
                You can: {permission}

                To accept:
                1. Open the {Brand} app and log in with {to}. If you don't have an account, sign up with this same email.
                2. Go to Account → Wallet invitations.
                3. Tap Accept.

                If you don't know this person, you can ignore this email. Nothing happens unless you tap Accept.
                {TextFooter}
                """));
    }

    // Thư này chỉ gửi cho quản trị, mà trang quản trị chỉ có tiếng Việt.
    public static EmailContent TransferReported(TransferReportedEmail order)
    {
        var customer = $"{Unlinked(order.CustomerName)} ({order.CustomerEmail})";

        return new(
            $"Chờ xác nhận chuyển khoản {order.Code}",
            Render(
                "Có khách báo đã chuyển khoản",
                $"{Money(order.Amount)}, nội dung {order.Code}.",
                Paragraph("Đối chiếu sao kê rồi xác nhận để mở gói cho khách.")
                    + Facts(
                        ("Nội dung", Encode(order.Code)),
                        ("Số tiền", Money(order.Amount)),
                        ("Gói", Encode(order.PlanName)),
                        ("Khách hàng", Encode(customer)))
                    + Button("Mở trang đối chiếu", order.ReviewUrl),
                "Khách báo đã chuyển chưa có nghĩa là tiền đã về. Chỉ xác nhận khi thấy khoản tiền trong sao kê."),
            $"""
            Có khách báo đã chuyển khoản

            Nội dung: {order.Code}
            Số tiền: {Money(order.Amount)}
            Gói: {order.PlanName}
            Khách hàng: {customer}

            Đối chiếu sao kê rồi xác nhận tại: {order.ReviewUrl}

            Chỉ xác nhận khi thấy khoản tiền trong sao kê.
            {TextFooter}
            """);
    }

    public static EmailContent PlanActivated(PlanActivatedEmail order)
    {
        var until = Lang.Date(order.EndDate);
        var plan = Lang.Name(order.PlanName);

        return new(
            Lang.Pick($"Gói {plan} đã được mở", $"Your {plan} plan is active"),
            Render(
                Lang.Pick("Đã nhận được tiền", "Payment received"),
                Lang.Pick($"Gói {plan} dùng được tới {until}.", $"Your {plan} plan is active until {until}."),
                Paragraph(Lang.Pick(
                        $"Cảm ơn bạn. Chúng tôi đã nhận được tiền và mở gói <b>{Encode(plan)}</b> cho bạn.",
                        $"Thank you. We've received your payment and activated your <b>{Encode(plan)}</b> plan."))
                    + Facts(
                        (Lang.Pick("Dùng tới", "Active until"), until),
                        (Lang.Pick("Số tiền", "Amount"), Money(order.Amount)),
                        (Lang.Pick("Nội dung", "Reference"), Encode(order.Code))),
                Lang.Pick(
                    $"App {Brand} tự nhận gói mới, bạn không cần làm gì thêm.",
                    $"The {Brand} app picks up your new plan automatically. There's nothing else to do.")),
            Lang.Pick(
                $"""
                Đã nhận được tiền

                Cảm ơn bạn. Chúng tôi đã nhận được tiền và mở gói {plan} cho bạn.

                Dùng tới: {until}
                Số tiền: {Money(order.Amount)}
                Nội dung: {order.Code}
                {TextFooter}
                """,
                $"""
                Payment received

                Thank you. We've received your payment and activated your {plan} plan.

                Active until: {until}
                Amount: {Money(order.Amount)}
                Reference: {order.Code}
                {TextFooter}
                """));
    }

    private static string Money(decimal amount)
    {
        var text = amount.ToString("#,0", CultureInfo.InvariantCulture);
        return Lang.Pick(text.Replace(',', '.'), text) + " đ";
    }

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
        minutes % 60 == 0
            ? Lang.Pick($"{minutes / 60} giờ", minutes == 60 ? "1 hour" : $"{minutes / 60} hours")
            : Lang.Pick($"{minutes} phút", $"{minutes} minutes");
}
