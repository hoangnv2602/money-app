// Gom mọi câu tiếng Anh của app, web và server. Câu tiếng Anh (đã đổi giá trị thành {0}, {1}...) là khoá tra bản dịch.
import { readdirSync, readFileSync } from "node:fs"
import { createRequire } from "node:module"
import { dirname, join } from "node:path"
import { fileURLToPath } from "node:url"

export const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..")
const ts = createRequire(join(ROOT, "web-app/package.json"))("typescript")

const filesIn = (folder, extension) =>
  readdirSync(join(ROOT, folder), { recursive: true, withFileTypes: true })
    .filter((entry) => entry.isFile() && extension.test(entry.name) && !/\/(obj|bin|Migrations)(\/|$)/.test(entry.parentPath))
    .map((entry) => join(entry.parentPath, entry.name))

/** Web: tham số thứ hai của `t`, `serverText`, `pageTitle`, và bảng tên có sẵn. */
export function webKeys() {
  const keys = new Set()
  for (const file of filesIn("web-app/src", /\.tsx?$/)) {
    if (/\.test\.ts$/.test(file)) continue
    const source = ts.createSourceFile(file, readFileSync(file, "utf8"), ts.ScriptTarget.Latest, true, file.endsWith("x") ? ts.ScriptKind.TSX : ts.ScriptKind.TS)
    const visit = (node) => {
      if (ts.isCallExpression(node) && /^(t|serverText|pageTitle)$/.test(node.expression.getText(source))) {
        const english = node.arguments[1]
        if (ts.isStringLiteralLike(english)) keys.add(english.text)
        else if (ts.isTaggedTemplateExpression(english)) keys.add(templateKey(english.template))
        else if (!/(systemNames|i18n|serverLanguage)\.ts$/.test(file)) throw new Error(`${file}: câu tiếng Anh phải viết thẳng: ${english.getText(source)}`)
      }
      if (ts.isVariableDeclaration(node) && node.name.getText(source) === "ENGLISH_NAMES") for (const item of node.initializer.properties) keys.add(item.initializer.text)
      ts.forEachChild(node, visit)
    }
    visit(source)
  }
  return keys
}

function templateKey(template) {
  if (ts.isNoSubstitutionTemplateLiteral(template)) return template.text
  return template.templateSpans.reduce((key, { expression, literal }, index) => {
    const noun = ts.isCallExpression(expression) && expression.expression.getText() === "plural" ? expression.arguments[1].text : null
    return `${key}{${index}${noun ? `, plural, one{# ${noun}} other{# ${noun}s}` : ""}}${literal.text}`
  }, template.head.text)
}

/** Server: tham số thứ hai của `Lang.Pick`, và bảng tên có sẵn. */
export function apiKeys() {
  const keys = new Set()
  for (const file of filesIn("api/src", /\.cs$/)) {
    const code = readFileSync(file, "utf8")
    for (let at = code.indexOf("Lang.Pick("); at >= 0; at = code.indexOf("Lang.Pick(", at + 1)) {
      const first = readText(code, at + "Lang.Pick(".length)
      const second = first && readText(code, code.indexOf(",", first.end) + 1)
      if (second) keys.add(second.key)
      else if (!file.endsWith("Lang.cs")) throw new Error(`${file}: câu tiếng Anh phải viết thẳng: ${code.slice(at, at + 80)}`)
    }
    if (file.endsWith("SystemNames.cs")) for (const [, english] of code.matchAll(/\] = "([^"]+)"/g)) keys.add(english)
  }
  return keys
}

/** Đọc một chuỗi C#, kể cả $"...", """...""" và nhiều chuỗi nối bằng +. */
function readText(code, start) {
  let key = ""
  let count = 0
  let at = start
  for (;;) {
    at += /^\s*/.exec(code.slice(at))[0].length
    const open = /^(\$?)("""|")/.exec(code.slice(at, at + 5))
    if (!open) return null
    const [, interpolated, quote] = open
    at += open[0].length
    let text = ""
    while (!code.startsWith(quote, at)) {
      if (quote === '"' && code[at] === "\\") {
        text += { n: "\n", '"': '"', "\\": "\\" }[code[at + 1]]
        at += 2
      } else if (interpolated && code[at] === "{") {
        text += `{${count++}}`
        for (let depth = 0; ; at++) {
          if (code[at] === "{") depth++
          if (code[at] === "}" && --depth === 0) break
        }
        at++
      } else text += code[at++]
    }
    at += quote.length
    if (quote === '"""') {
      const lines = text.split("\n").slice(1)
      const indent = lines.pop().length
      text = lines.map((line) => line.slice(indent)).join("\n")
    }
    key += text
    const next = /^\s*\+(?=\s*\$?")/.exec(code.slice(at))
    if (!next) return { key, end: at }
    at += next[0].length
  }
}

export const readArb = () => JSON.parse(readFileSync(join(ROOT, "money_app/lib/l10n/app_en.arb"), "utf8"))

/** Câu của app dùng tên ({count}); đổi sang số thứ tự để trùng khoá với web và server. */
export function arbKey(text) {
  const names = []
  const key = text
    // Chữ trong "=0{today}" là một dạng số nhiều, không phải giá trị.
    .replace(/(?<!=\d|\w)\{(\w+)(?=[},])/g, (_, name) => {
      if (!names.includes(name)) names.push(name)
      return `{${names.indexOf(name)}`
    })
    .replace(/(\{(\d+), plural, )(.*)\}/, (_, head, index, forms) => `${head}${forms.replaceAll(`{${index}}`, "#").replace(/(?:=1|one)\{1 /, "one{# ")}}`)
  return { key, names }
}

/** Ngược lại: bản dịch dùng số thứ tự thành câu của app. */
export function arbText(translated, names) {
  return translated
    .replace(/\{(\d+), plural, (.*)\}/, (_, index, forms) => `{${index}, plural, ${forms.replaceAll("#", `{${index}}`)}}`)
    .replace(/\{(\d+)(?=[},])/g, (_, index) => `{${names[index]}`)
}

/** iOS: câu xin quyền, hệ điều hành tự hiện nên không nằm trong file .arb. */
export const readIosPermissions = () => Object.entries(JSON.parse(readFileSync(join(ROOT, "i18n/ios/permissions.json"), "utf8")))

/** Mọi câu tiếng Anh cần dịch, của cả ba dự án. */
export const allKeys = () =>
  new Set([
    ...Object.entries(readArb()).filter(([name]) => !name.startsWith("@")).map(([, text]) => arbKey(text).key),
    ...webKeys(),
    ...apiKeys(),
    ...readIosPermissions().map(([, { en }]) => en),
  ])
