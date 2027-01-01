/** Khoá là `Module` trong `PermissionDefinitions` bên api/. Tên gốc ở đó giữ nguyên vì ô lọc gửi lại đúng tên này. */
const LABELS: Record<string, string> = {
  Customers: "Khách hàng",
  Transactions: "Giao dịch",
  Budgets: "Ngân sách",
  Categories: "Danh mục",
  "Subscription Plans": "Gói đăng ký",
  Payments: "Đơn chuyển khoản",
  Currencies: "Đơn vị tiền tệ",
  "Admin Users": "Tài khoản quản trị",
  Roles: "Vai trò",
  Permissions: "Quyền",
  Dashboard: "Tổng quan",
}

export const moduleLabel = (module: string) => LABELS[module] ?? module
