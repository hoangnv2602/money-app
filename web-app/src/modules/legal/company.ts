/** Đặt lúc build. Thiếu một trong hai thì trang tự ghi là bản nháp, để không ai đăng nhầm. */
export const COMPANY_NAME = process.env.NEXT_PUBLIC_COMPANY_NAME ?? ""
export const COMPANY_ADDRESS = process.env.NEXT_PUBLIC_COMPANY_ADDRESS ?? ""
export const CONTACT_EMAIL = process.env.NEXT_PUBLIC_CONTACT_EMAIL ?? ""
export const IS_DRAFT = !COMPANY_NAME || !CONTACT_EMAIL
