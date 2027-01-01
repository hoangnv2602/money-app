/**
 * Văn bản pháp lý chỉ có tiếng Việt và tiếng Anh, thứ tiếng khác xem bản tiếng Anh: dịch sai một câu ở đây là hứa sai với
 * người dùng, nên không đi qua `t()` và thư mục `i18n/`.
 */
export interface LegalDocument {
  title: string
  intro: string
  sections: { heading: string; body?: string; items?: string[] }[]
}

export type LegalLanguage = "vi" | "en"
export type LegalText = Record<LegalLanguage, LegalDocument>

export const UPDATED_AT = new Date(Date.UTC(2027, 0, 1))
