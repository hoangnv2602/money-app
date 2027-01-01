const EURO = "AT BE BG CY DE EE ES FI FR GR HR IE IT LT LU LV MT NL PT SI SK".split(" ")

/** Trùng với danh sách ở `CurrencySeeder` bên api/ và `DeviceCurrency` bên app; nước khác thì lấy USD. */
const BY_COUNTRY: Record<string, string> = {
  VN: "VND", GB: "GBP", JP: "JPY", KR: "KRW", CN: "CNY", TW: "TWD",
  HK: "HKD", SG: "SGD", TH: "THB", MY: "MYR", ID: "IDR", PH: "PHP",
  IN: "INR", AU: "AUD", NZ: "NZD", CA: "CAD", CH: "CHF", LI: "CHF",
  SE: "SEK", NO: "NOK", DK: "DKK", PL: "PLN", CZ: "CZK", TR: "TRY",
  AE: "AED", SA: "SAR", ZA: "ZAR", BR: "BRL", MX: "MXN",
  RU: "RUB", UA: "UAH", HU: "HUF", RO: "RON", RS: "RSD", IL: "ILS",
  EG: "EGP", AR: "ARS", CL: "CLP", CO: "COP", PE: "PEN",
}

/** Tiền của ví mặc định, không có thì của ví lâu nhất; cùng quy tắc với `GetMainCurrencyAsync` bên api/. */
export function mainCurrency(ownWallets: { currency: string; isDefault: boolean; createdAt: string }[] = []): string {
  const [first] = [...ownWallets].sort(
    (a, b) => Number(b.isDefault) - Number(a.isDefault) || a.createdAt.localeCompare(b.createdAt),
  )
  return first?.currency ?? guessCurrency()
}

/** Loại tiền đoán theo ngôn ngữ trình duyệt, cho người chưa có ví nào. Có ví rồi thì lấy theo ví mặc định. */
export function guessCurrency(language = typeof navigator === "undefined" ? "vi" : navigator.language): string {
  // Trình duyệt hay chỉ báo "vi", "ja", không kèm nước: lấy nước nói thứ tiếng đó nhiều nhất.
  const region = new Intl.Locale(language).maximize().region ?? ""
  return EURO.includes(region) ? "EUR" : (BY_COUNTRY[region] ?? "USD")
}
