// node i18n/build.mjs            sinh file dịch cho app, web, server từ i18n/<mã>.json
// node i18n/build.mjs missing es  in các câu tiếng Tây Ban Nha chưa dịch
import { mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync } from "node:fs"
import { join } from "node:path"
import { ROOT, allKeys, apiKeys, arbKey, arbText, readArb, readIosPermissions, webKeys } from "./sources.mjs"

const json = (value) => `${JSON.stringify(value, null, 2)}\n`
const arb = Object.entries(readArb()).filter(([name]) => !name.startsWith("@"))
const web = webKeys()
const api = apiKeys()
const all = allKeys()

const languages = readdirSync(join(ROOT, "i18n"))
  .filter((file) => file.endsWith(".json"))
  .map((file) => ({ code: file.slice(0, -5), ...JSON.parse(readFileSync(join(ROOT, "i18n", file), "utf8")) }))

/** Bản dịch thiếu hay thừa một giá trị thì người dùng mất con số, nên dừng luôn. */
function check({ code, messages }) {
  const values = (text) => [...new Set(text.match(/\{\d+(?=[},])/g))].sort().join()
  const wrong = Object.entries(messages).filter(([key, text]) => values(key) !== values(text) || (text.match(/\{/g) ?? []).length !== (text.match(/\}/g) ?? []).length)
  if (wrong.length > 0) throw new Error(`${code}: sai giá trị trong câu\n${wrong.map(([key, text]) => `${key}\n  ${text}`).join("\n")}`)
}

if (process.argv[2] === "missing") {
  const done = languages.find(({ code }) => code === process.argv[3])?.messages ?? {}
  console.log(json([...all].filter((key) => !(key in done))))
  process.exit()
}

languages.forEach(check)
const pick = (messages, keys) => Object.fromEntries([...keys].filter((key) => key in messages).map((key) => [key, messages[key]]))
const clean = (folder, extension, keep) => {
  mkdirSync(join(ROOT, folder), { recursive: true })
  for (const file of readdirSync(join(ROOT, folder))) if (file.endsWith(extension) && !keep.includes(file)) rmSync(join(ROOT, folder, file))
}

// Web
const webFolder = "web-app/src/messages"
clean(webFolder, ".json", [])
const names = [{ code: "vi", name: "Tiếng Việt" }, { code: "en", name: "English" }, ...languages.map(({ code, name }) => ({ code, name }))]
names.splice(2, names.length, ...names.slice(2).sort((a, b) => a.name.localeCompare(b.name, "en")))
writeFileSync(join(ROOT, webFolder, "languages.json"), json(names))

// Server
const apiFolder = "api/src/DDD.Domain.Shared/Localization/Messages"
clean(apiFolder, ".json", [])

// App
const appFolder = "money_app/lib/l10n"
clean(appFolder, ".arb", ["app_vi.arb", "app_en.arb"])
const currencies = [...readFileSync(join(ROOT, "money_app/lib/core/locale/system_names.dart"), "utf8").matchAll(/^ {2}'([A-Z]{3})':/gm)].map(([, code]) => code)
const systemNames = new Set([...readFileSync(join(ROOT, "web-app/src/shared/utils/systemNames.ts"), "utf8").matchAll(/^ {2}.*: "([^"]+)",$/gm)].map(([, name]) => name))
const dartText = (text) => `'${text.replace(/[\\'$]/g, "\\$&")}'`
const dart = []

for (const { code, name, date, shortDate, decimal, group, messages } of languages) {
  writeFileSync(join(ROOT, webFolder, `${code}.json`), json(pick(messages, web)))
  writeFileSync(join(ROOT, apiFolder, `${code}.json`), json({ name, date, shortDate, decimal, group, messages: pick(messages, api) }))

  const texts = { "@@locale": code.replace("-", "_") }
  for (const [id, english] of arb) {
    const { key, names: values } = arbKey(english)
    if (key in messages) texts[id] = arbText(messages[key], values)
  }
  writeFileSync(join(ROOT, appFolder, `app_${code.replace("-", "_")}.arb`), json(texts))

  const currencyNames = new Intl.DisplayNames(code, { type: "currency" })
  const entries = [...Object.entries(pick(messages, systemNames)), ...currencies.map((currency) => [currency, currencyNames.of(currency)])]
  dart.push(`  '${code}': {\n${entries.map(([key, text]) => `    ${dartText(key)}: ${dartText(text)},`).join("\n")}\n  },`)
  console.log(`${code}: còn ${[...all].filter((key) => !(key in messages)).length}/${all.size} câu chưa dịch`)
}

// iOS: mỗi thứ tiếng một InfoPlist.strings, tên thư mục trùng CFBundleLocalizations trong Info.plist.
const iosFolders = { pt: "pt-BR", zh: "zh-Hans" }
for (const [code, textOf] of [["vi", ({ vi }) => vi], ["en", ({ en }) => en], ...languages.map(({ code, messages }) => [code, ({ en }) => messages[en] ?? en])]) {
  const folder = join(ROOT, `money_app/ios/Runner/${iosFolders[code] ?? code}.lproj`)
  mkdirSync(folder, { recursive: true })
  writeFileSync(join(folder, "InfoPlist.strings"), `/* Sinh bởi i18n/build.mjs từ i18n/ios/permissions.json, đừng sửa tay. */\n${readIosPermissions().map(([key, text]) => `"${key}" = ${JSON.stringify(textOf(text))};\n`).join("")}`)
}

// Ghi nhanh: từ vựng của từng thứ tiếng, app và web dùng chung.
const quickEntry = JSON.parse(readFileSync(join(ROOT, "i18n/quick-entry/languages.json"), "utf8"))
writeFileSync(join(ROOT, "web-app/src/modules/transactions/quickEntryLanguages.json"), json(quickEntry))
const dartValue = (value) =>
  typeof value === "string" ? dartText(value)
  : Array.isArray(value) ? `[${value.map(dartValue).join(", ")}]`
  : typeof value === "object" ? `{${Object.entries(value).map(([key, item]) => `${dartText(key)}: ${dartValue(item)}`).join(", ")}}`
  : String(value)
const { common, currencies: typedCurrencies, symbols, ...quickLanguages } = quickEntry
writeFileSync(
  join(ROOT, "money_app/lib/features/quick_entry/domain/quick_entry_languages.dart"),
  `// Sinh bởi i18n/build.mjs từ i18n/quick-entry/languages.json, đừng sửa tay.\n// dart format off\nimport 'quick_entry_language.dart';\n\n/// Tên hãng, từ dùng chung cho mọi thứ tiếng dưới đây.\nconst quickEntryCommonKeywords = <String, List<String>>${dartValue(common)};\n\n/// Ký hiệu hay tên gọi, và những loại tiền nó có thể là. Dòng trên xét trước.\nconst quickEntryCurrencies = <(String, List<String>)>[${typedCurrencies.map(([pattern, codes]) => `(${dartText(pattern)}, ${dartValue(codes)})`).join(", ")}];\n\n/// Ký hiệu đứng trước và đứng sau số tiền.\nconst quickEntrySymbolsBefore = ${dartText(symbols.before)};\nconst quickEntrySymbolsAfter = ${dartText(symbols.after)};\n\n/// Ký hiệu trùng với chữ thường gặp, chỉ nhận khi ví đang chọn đúng loại tiền đó.\nconst quickEntrySymbolsByWallet = <String, String>${dartValue(symbols.byWallet)};\n\nconst quickEntryLanguages = <String, QuickEntryLanguage>{\n${Object.entries(quickLanguages)
    .map(([code, { debts, ...rest }]) => {
      const fields = Object.entries(rest).filter(([, value]) => value !== "").map(([name, value]) => `    ${name}: ${dartValue(value)},`)
      return `  '${code}': QuickEntryLanguage(\n    debts: [${debts.map(([pattern, name]) => `(${dartText(pattern)}, ${dartText(name)})`).join(", ")}],\n${fields.join("\n")}\n  ),`
    })
    .join("\n")}\n};\n`,
)
writeFileSync(
  join(ROOT, "money_app/lib/core/locale/translated_names.dart"),
  `// Sinh bởi i18n/build.mjs, đừng sửa tay.\n\n/// Tên có sẵn (tra theo tên tiếng Anh) và tên loại tiền (tra theo mã) ở các thứ tiếng khác.\nconst translatedNames = <String, Map<String, String>>{\n${dart.join("\n")}\n};\n\n/// Tên mỗi thứ tiếng viết bằng chính nó, theo thứ tự hiện ở Cài đặt.\nconst languageNames = {\n${names.map(({ code, name }) => `  '${code}': ${dartText(name)},`).join("\n")}\n};\n`,
)
