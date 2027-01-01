/** Lần đăng nhập gần nhất, dạng người đọc được; chưa từng đăng nhập thì nói rõ. */
export function formatLastLogin(lastLoginAt?: string): string {
  if (!lastLoginAt) return "Chưa từng";

  const diff = Date.now() - new Date(lastLoginAt).getTime();
  const minutes = Math.floor(diff / 60_000);
  const hours = Math.floor(diff / 3_600_000);
  const days = Math.floor(diff / 86_400_000);

  if (minutes < 1) return "Vừa xong";
  if (minutes < 60) return `${minutes} phút trước`;
  if (hours < 24) return `${hours} giờ trước`;
  if (days < 7) return `${days} ngày trước`;
  return new Date(lastLoginAt).toLocaleDateString("vi-VN");
}
