namespace DDD.Infrastructure.Emails;

/// <summary>
/// Một lá thư đã dựng xong. Luôn có cả bản chữ thuần: thư chỉ có HTML dễ bị xếp vào thư rác,
/// và đồng hồ hay trình đọc màn hình thường đọc bản này.
/// </summary>
public sealed record EmailContent(string Subject, string Html, string Text);
