import { language, LOCALE, t } from "../lib/i18n.ts"

/** Bản sao của `system_names.dart` bên app: danh mục và loại tiền có sẵn do server cấp bằng tiếng Việt, chỉ dịch lúc hiện ra. */
export const ENGLISH_NAMES: Record<string, string> = {
  Lương: "Salary",
  "Thu nhập khác": "Other income",
  Thưởng: "Bonus",
  "Ăn sáng": "Breakfast",
  "Ăn uống": "Food & drinks",
  "Con cái": "Kids",
  "Đầu tư": "Investments",
  "Đi chợ": "Groceries",
  "Di chuyển": "Transport",
  "Giải trí": "Entertainment",
  "Giáo dục": "Education",
  "Hoá đơn & Tiện ích": "Bills & utilities",
  "Mua sắm": "Shopping",
  "Nhà cửa": "Housing",
  "Sức khoẻ": "Health",
  "Đi vay": "Borrowed",
  "Thu nợ": "Debt collected",
  "Vay mượn": "Borrowing",
  "Cho vay": "Lent",
  "Trả nợ": "Debt repaid",
  "Thu nhập": "Income",
  "Chi tiêu thiết yếu": "Essentials",
  "Chi tiêu cá nhân": "Personal",
  "Vay/Nợ": "Debts & loans",
  "Premium tháng": "Premium monthly",
  "Premium năm": "Premium yearly",
  "Liên kết ngân hàng": "Bank linking",
  "Không giới hạn ví và ngân sách": "Unlimited wallets and budgets",
  "Tiết kiệm 2 tháng so với gói tháng": "Two months free compared with monthly",
  "Mở khoá liên kết tài khoản ngân hàng vào ví": "Link bank accounts to your wallets",
}

/** Tên để hiện ra. So sánh hay tra danh mục thì vẫn dùng tên gốc. */
export const systemName = (name: string) => (ENGLISH_NAMES[name] ? t(name, ENGLISH_NAMES[name]) : name)

const currencies = new Intl.DisplayNames(LOCALE, { type: "currency" })

export const currencyName = (code: string, name: string) => (language === "vi" ? name : (currencies.of(code) ?? name))
