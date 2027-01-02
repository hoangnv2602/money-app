import { containsPhrase } from "../../shared/utils/vietnamese.ts"
import { categoryIconAliases, categoryIconArt, categoryIconRules } from "./categoryIconSet.ts"

const DEFAULT = "category"
const known = new Map<string, string>()

export const artName = (icon: string) => categoryIconAliases[icon] ?? icon

export const artOf = (icon: string) => categoryIconArt[artName(icon)]

/** Màu đi theo icon, người dùng không chọn riêng. */
export const iconColor = (icon: string) => (artOf(icon) ?? categoryIconArt[DEFAULT]).color

/** Đoán icon từ tên, không đoán được thì null. Cùng bộ luật với `CategoryLook` bên app. */
export function guessIcon(name: string): string | null {
  if (!known.has(name)) known.set(name, categoryIconRules.find(([, phrases]) => phrases.some((phrase) => containsPhrase(name, phrase)))?.[0] ?? "")
  return known.get(name) || null
}

/** Hình và màu để hiện. Danh mục nhập từ app khác chưa có hình thì đoán theo tên, không ghi lên máy chủ. */
export function categoryLook(name?: string | null, icon?: string | null, color?: string | null) {
  const own = icon && icon !== DEFAULT && artOf(icon) ? icon : name && guessIcon(name)
  return own ? { icon: own, color: iconColor(own) } : { icon: DEFAULT, color: color || iconColor(DEFAULT) }
}
