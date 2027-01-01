import { FileError, type Cell, type Table } from "./cell.ts"
import { childOf, findAll, parseXml, type XmlNode } from "./xml.ts"
import { openZip, writeZip } from "./zip.ts"
import { t } from "../../shared/lib/i18n.ts"

const MAX_ROWS = 100_000
const UNREADABLE = t("Không đọc được file Excel này. Hãy mở bằng Excel rồi lưu lại.", "Couldn't read this Excel file. Please open it in Excel and save it again.")

/**
 * Đọc trang tính đầu tiên có dữ liệu.
 *
 * Ngày trong Excel chỉ là số ngày kể từ 1900, biết là ngày nhờ định dạng của ô, nên phải đọc cả bảng
 * định dạng.
 */
export async function readXlsx(bytes: Uint8Array): Promise<Table> {
  try {
    const openText = openZip(bytes)
    const open = async (path: string) => {
      const text = await openText(path)
      return text === null ? null : parseXml(text)
    }

    const workbook = await open("xl/workbook.xml")
    if (!workbook) throw new FileError(UNREADABLE)

    const targets = new Map(
      (await open("xl/_rels/workbook.xml.rels"))?.children.map(({ attributes }) => [attributes.Id, attributes.Target ?? ""]),
    )
    const shared = (await open("xl/sharedStrings.xml"))?.children.map(textOf) ?? []
    const dateStyles = dateStylesOf(await open("xl/styles.xml"))
    const starts1904 = findAll(workbook, "workbookPr").some((node) => ["1", "true"].includes(node.attributes.date1904))

    for (const sheet of findAll(workbook, "sheet")) {
      const key = Object.keys(sheet.attributes).find((name) => name.endsWith(":id"))
      const target = key && targets.get(sheet.attributes[key])
      if (!target) continue
      const rows = rowsOf(await open(target.startsWith("/") ? target.slice(1) : `xl/${target}`), shared, dateStyles, starts1904)
      if (rows.length > 0) return rows
    }
  } catch (error) {
    throw error instanceof FileError ? error : new FileError(UNREADABLE)
  }
  throw new FileError(t("File Excel không có dữ liệu.", "The Excel file has no data."))
}

function rowsOf(sheet: XmlNode | null, shared: string[], dateStyles: Set<number>, starts1904: boolean): Table {
  const rows: Table = []
  for (const row of childOf(sheet, "sheetData")?.children ?? []) {
    const cells: Cell[] = []
    for (const cell of row.children) {
      if (cell.name !== "c") continue
      // Ô trống không được ghi vào file, nên vị trí phải lấy từ tên ô ("C5").
      const column = columnOf(cell.attributes.r) ?? cells.length
      if (column > 200) continue
      while (cells.length <= column) cells.push(null)
      cells[column] = valueOf(cell, shared, dateStyles, starts1904)
    }
    if (cells.every((cell) => cell === null)) continue
    if (rows.length >= MAX_ROWS) break
    // Dòng trống không có trong file; chèn lại để số dòng khớp với Excel.
    const line = Number(row.attributes.r) || 0
    while (rows.length < line - 1 && rows.length < MAX_ROWS) rows.push([])
    rows.push(cells)
  }
  return rows
}

function valueOf(cell: XmlNode, shared: string[], dateStyles: Set<number>, starts1904: boolean): Cell {
  const type = cell.attributes.t
  if (type === "inlineStr") {
    const inline = childOf(cell, "is")
    return inline ? textOf(inline) : null
  }

  const raw = childOf(cell, "v")?.text
  if (!raw || type === "e") return null
  if (type === "s") return shared[Number(raw)] ?? null
  if (type === "str" || type === "b") return raw
  if (type === "d") {
    const date = new Date(raw)
    return Number.isNaN(date.getTime()) ? null : date
  }

  const number = Number(raw)
  if (Number.isNaN(number)) return raw
  return dateStyles.has(Number(cell.attributes.s ?? 0)) ? dateFromSerial(starts1904 ? number + 1462 : number) : number
}

export function dateFromSerial(serial: number): Date {
  const days = Math.floor(serial)
  return new Date(1899, 11, 30 + days, 0, 0, Math.round((serial - days) * 86400))
}

function dateStylesOf(styles: XmlNode | null): Set<number> {
  const custom = new Map(findAll(styles, "numFmt").map(({ attributes }) => [Number(attributes.numFmtId), attributes.formatCode ?? ""]))
  const isDate = (id: number) => {
    const code = custom.get(id)
    if (code !== undefined) {
      // Bỏ chữ trong ngoặc trước: "[Red]" có chữ d, còn "đ" hay "VND" là đơn vị tiền.
      const bare = code.replace(/"[^"]*"|\[[^\]]*\]|\\./g, "").toLowerCase()
      return /d{1,4}|yy/.test(bare) && !bare.includes("vnd")
    }
    return (id >= 14 && id <= 17) || id === 22 || (id >= 27 && id <= 36) || (id >= 50 && id <= 58)
  }
  const formats = childOf(styles, "cellXfs")?.children ?? []
  return new Set(formats.flatMap((format, index) => (isDate(Number(format.attributes.numFmtId)) ? [index] : [])))
}

/** Chữ có định dạng bị cắt thành nhiều đoạn `t`; `rPh` là phiên âm, không phải nội dung. */
const textOf = (node: XmlNode): string =>
  node.children.map((child) => (child.name === "t" ? child.text : child.name === "r" ? textOf(child) : "")).join("")

function columnOf(reference?: string): number | null {
  const letters = /^[A-Z]+/i.exec(reference ?? "")?.[0].toUpperCase()
  return letters ? [...letters].reduce((sum, letter) => sum * 26 + letter.charCodeAt(0) - 64, 0) - 1 : null
}

const TYPES = "http://schemas.openxmlformats.org/package/2006/content-types"
const RELATIONS = "http://schemas.openxmlformats.org/package/2006/relationships"
const OFFICE = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
const MAIN = "http://schemas.openxmlformats.org/spreadsheetml/2006/main"
const APP = "application/vnd.openxmlformats-officedocument.spreadsheetml"

/** Thứ tự các kiểu ô trong `cellXfs`. */
const STYLE = { header: 1, date: 2, whole: 3, fraction: 4 }

const escape = (text: string) =>
  text
    // Ký tự điều khiển lọt vào từ chỗ dán chữ làm Excel báo file hỏng.
    .replace(/[\u0000-\u0008\u000B\u000C\u000E-\u001F\uFFFE\uFFFF]/g, "")
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")

const serialOf = (date: Date) => Math.round((Date.UTC(date.getFullYear(), date.getMonth(), date.getDate()) - Date.UTC(1899, 11, 30)) / 86_400_000)

function cellXml(reference: string, value: Cell, isHeader: boolean): string {
  if (value === null || value === "") return ""
  if (typeof value === "number") return `<c r="${reference}" s="${Number.isInteger(value) ? STYLE.whole : STYLE.fraction}"><v>${value}</v></c>`
  if (value instanceof Date) return `<c r="${reference}" s="${STYLE.date}"><v>${serialOf(value)}</v></c>`
  return `<c r="${reference}" t="inlineStr"${isHeader ? ` s="${STYLE.header}"` : ""}><is><t xml:space="preserve">${escape(value)}</t></is></c>`
}

function sheetXml(rows: Table): string {
  const columns = rows[0].map((_, column) => {
    const longest = Math.max(...rows.slice(0, 200).map(({ [column]: cell }) => (cell instanceof Date ? 10 : String(cell ?? "").length)))
    return `<col min="${column + 1}" max="${column + 1}" width="${Math.min(48, Math.max(8, longest)) + 2}" customWidth="1"/>`
  })
  const body = rows.map(
    (row, index) =>
      `<row r="${index + 1}">${row.map((value, column) => cellXml(`${String.fromCharCode(65 + column)}${index + 1}`, value, index === 0)).join("")}</row>`,
  )
  return (
    `<sheetViews><sheetView workbookViewId="0"><pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews>` +
    `<cols>${columns.join("")}</cols><sheetData>${body.join("")}</sheetData>`
  )
}

/** Một trang tính, dòng đầu là tiêu đề, tối đa 26 cột. Ô ngày chỉ lấy ngày. */
export function writeXlsx(rows: Table, sheetName: string) {
  const xf = (format: number, font: number, apply: string) => `<xf numFmtId="${format}" fontId="${font}" fillId="0" borderId="0" xfId="0" ${apply}/>`
  const files: [string, string][] = [
    [
      "[Content_Types].xml",
      `<Types xmlns="${TYPES}"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>` +
        `<Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="${APP}.sheet.main+xml"/>` +
        `<Override PartName="/xl/worksheets/sheet1.xml" ContentType="${APP}.worksheet+xml"/>` +
        `<Override PartName="/xl/styles.xml" ContentType="${APP}.styles+xml"/></Types>`,
    ],
    ["_rels/.rels", `<Relationships xmlns="${RELATIONS}"><Relationship Id="rId1" Type="${OFFICE}/officeDocument" Target="xl/workbook.xml"/></Relationships>`],
    [
      "xl/workbook.xml",
      `<workbook xmlns="${MAIN}" xmlns:r="${OFFICE}"><sheets><sheet name="${escape(sheetName)}" sheetId="1" r:id="rId1"/></sheets></workbook>`,
    ],
    [
      "xl/_rels/workbook.xml.rels",
      `<Relationships xmlns="${RELATIONS}"><Relationship Id="rId1" Type="${OFFICE}/worksheet" Target="worksheets/sheet1.xml"/>` +
        `<Relationship Id="rId2" Type="${OFFICE}/styles" Target="styles.xml"/></Relationships>`,
    ],
    [
      "xl/styles.xml",
      `<styleSheet xmlns="${MAIN}"><numFmts count="1"><numFmt numFmtId="164" formatCode="dd/mm/yyyy"/></numFmts>` +
        `<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font><font><b/><sz val="11"/><name val="Calibri"/></font></fonts>` +
        `<fills count="2"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill></fills>` +
        `<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>` +
        `<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>` +
        // 3 và 4 là "#,##0" và "#,##0.00" có sẵn của Excel.
        `<cellXfs count="5">${xf(0, 0, "")}${xf(0, 1, 'applyFont="1"')}${[164, 3, 4].map((id) => xf(id, 0, 'applyNumberFormat="1"')).join("")}</cellXfs></styleSheet>`,
    ],
    ["xl/worksheets/sheet1.xml", `<worksheet xmlns="${MAIN}">${sheetXml(rows)}</worksheet>`],
  ]
  return writeZip(files.map(([path, xml]) => [path, `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>${xml}`]))
}
