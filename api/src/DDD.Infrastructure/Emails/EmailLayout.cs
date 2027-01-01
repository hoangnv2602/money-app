using System.Net;
using DDD.Localization;

namespace DDD.Infrastructure.Emails;

/// <summary>
/// Khung chung của mọi lá thư. Dàn trang bằng table và style viết thẳng trên thẻ, vì Outlook
/// không hiểu flexbox còn Gmail có lúc bỏ cả thẻ style. Không dùng ảnh: nhiều hộp thư chặn
/// ảnh cho tới khi người nhận bấm cho hiện.
/// </summary>
internal static class EmailLayout
{
    public const string Brand = "Chi Gọn";

    private static string Tagline => Lang.Pick("Quản lý chi tiêu cá nhân", "Personal finance manager");

    private static string NoReply =>
        Lang.Pick("Thư gửi tự động, vui lòng không trả lời.", "This is an automated email, please don't reply.");

    private const string Primary = "#6366f1";
    private const string Ink = "#1e293b";
    private const string Muted = "#64748b";
    private const string Font =
        "font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,Helvetica,Arial,sans-serif";

    /// <param name="preview">Dòng hiện cạnh tiêu đề trong danh sách thư, trước khi mở.</param>
    /// <param name="contentHtml">Các khối dựng bằng những hàm bên dưới.</param>
    /// <param name="noteHtml">Chữ nhỏ cuối thẻ, thường là "không phải bạn thì làm gì".</param>
    public static string Render(string title, string preview, string contentHtml, string noteHtml) => $"""
        <!DOCTYPE html>
        <html lang="{Lang.Current}" dir="{(Lang.IsRightToLeft ? "rtl" : "ltr")}">
        <head>
          <meta charset="utf-8">
          <meta name="viewport" content="width=device-width,initial-scale=1">
          <meta name="color-scheme" content="light">
          <meta name="supported-color-schemes" content="light">
          <title>{title}</title>
        </head>
        <body style="margin:0;padding:0;background-color:#f1f5f9">
          <div style="display:none;max-height:0;overflow:hidden;mso-hide:all">{preview}</div>
          <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="background-color:#f1f5f9">
            <tr>
              <td align="center" style="padding:32px 16px">
                <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="max-width:520px">
                  <tr>
                    <td style="padding:0 4px 16px;{Font};font-size:20px;font-weight:700;color:{Primary}">{Brand}</td>
                  </tr>
                  <tr>
                    <td style="background-color:#ffffff;border:1px solid #e2e8f0;border-top:4px solid {Primary};border-radius:12px;padding:32px 28px">
                      <h1 style="margin:0 0 16px;{Font};font-size:22px;line-height:1.3;font-weight:700;color:{Ink}">{title}</h1>
                      {contentHtml}
                      <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0">
                        <tr>
                          <td style="border-top:1px solid #e2e8f0;padding-top:16px;{Font};font-size:13px;line-height:1.6;color:{Muted}">{noteHtml}</td>
                        </tr>
                      </table>
                    </td>
                  </tr>
                  <tr>
                    <td align="center" style="padding:20px 8px 0;{Font};font-size:12px;line-height:1.6;color:{Muted}">
                      {Brand} · {Tagline}<br>{NoReply}
                    </td>
                  </tr>
                </table>
              </td>
            </tr>
          </table>
        </body>
        </html>
        """;

    public static string Paragraph(string html) =>
        $"""<p style="margin:0 0 20px;{Font};font-size:16px;line-height:1.6;color:{Ink}">{html}</p>""";

    /// <summary>Khung nổi giữa thư. Chữ để liền một khối để chạm giữ là chép được cả mã.</summary>
    public static string Code(string code) => $"""
        <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="margin:0 0 20px">
          <tr>
            <td align="center" style="background-color:#eef2ff;border-radius:10px;padding:20px 8px;font-family:Menlo,Consolas,'Courier New',monospace;font-size:34px;line-height:1.2;font-weight:700;letter-spacing:8px;color:#4338ca">{code}</td>
          </tr>
        </table>
        """;

    /// <summary>Nút, kèm liên kết đầy đủ cho hộp thư không cho bấm nút.</summary>
    public static string Button(string label, string url)
    {
        var href = WebUtility.HtmlEncode(url);

        return $"""
            <table role="presentation" cellpadding="0" cellspacing="0" border="0" style="margin:0 0 20px">
              <tr>
                <td style="background-color:{Primary};border-radius:8px">
                  <a href="{href}" style="display:inline-block;padding:13px 26px;{Font};font-size:16px;font-weight:600;color:#ffffff;text-decoration:none">{label}</a>
                </td>
              </tr>
            </table>
            <p style="margin:0 0 20px;{Font};font-size:13px;line-height:1.6;color:{Muted};word-break:break-all">{Lang.Pick("Nút không bấm được? Mở liên kết này:", "Button not working? Open this link:")}<br><a href="{href}" style="color:{Primary}">{href}</a></p>
            """;
    }

    /// <summary>Bảng nhãn – giá trị.</summary>
    public static string Facts(params (string Label, string ValueHtml)[] rows)
    {
        var body = string.Concat(rows.Select(r => $"""
            <tr>
              <td valign="top" style="padding:6px 12px 6px 16px;{Font};font-size:14px;line-height:1.5;color:{Muted};white-space:nowrap">{r.Label}</td>
              <td valign="top" style="padding:6px 16px 6px 0;{Font};font-size:14px;line-height:1.5;font-weight:600;color:{Ink};word-break:break-word">{r.ValueHtml}</td>
            </tr>
            """));

        return $"""
            <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="margin:0 0 20px;background-color:#f8fafc;border-radius:10px">
              <tr><td colspan="2" style="height:8px;font-size:0;line-height:0">&nbsp;</td></tr>
              {body}
              <tr><td colspan="2" style="height:8px;font-size:0;line-height:0">&nbsp;</td></tr>
            </table>
            """;
    }

    /// <summary>Các bước đánh số. Không dùng thẻ ol vì mỗi hộp thư thụt lề một kiểu.</summary>
    public static string Steps(params string[] stepsHtml)
    {
        var body = string.Concat(stepsHtml.Select((step, i) => $"""
            <tr>
              <td width="28" valign="top" style="padding:0 0 10px;{Font};font-size:16px;line-height:1.6;font-weight:700;color:{Primary}">{i + 1}.</td>
              <td valign="top" style="padding:0 0 10px;{Font};font-size:16px;line-height:1.6;color:{Ink};word-break:break-word">{step}</td>
            </tr>
            """));

        return $"""<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="margin:0 0 10px">{body}</table>""";
    }

    public static string TextFooter => $"""

        --
        {Brand} · {Tagline}
        {NoReply}
        """;
}
