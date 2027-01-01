import { FileError, isBlank, type Table } from "./cell.ts"
import { readCsv } from "./csv.ts"
import { readXlsx } from "./xlsx.ts"
import { t } from "../../shared/lib/i18n.ts"

const MAX_BYTES = 10 * 1024 * 1024

const startsWith = (bytes: Uint8Array, magic: number[]) => magic.every((byte, index) => bytes[index] === byte)

/** Mở file người dùng chọn thành bảng. Ném `FileError` khi không đọc được. */
export async function readTable(bytes: Uint8Array): Promise<Table> {
  if (bytes.length === 0) throw new FileError(t("File trống.", "The file is empty."))
  if (bytes.length > MAX_BYTES) throw new FileError(t("File quá lớn (tối đa 10 MB). Hãy tách thành nhiều file.", "The file is too large (10 MB at most). Please split it into several files."))
  if (startsWith(bytes, [0xd0, 0xcf, 0x11, 0xe0])) {
    throw new FileError(t("File Excel đời cũ (.xls) hoặc có đặt mật khẩu thì chưa đọc được. Hãy mở bằng Excel rồi lưu lại thành .xlsx hoặc .csv.", "Old Excel files (.xls) and password-protected files aren't supported. Open it in Excel and save it as .xlsx or .csv."))
  }

  // Nhận dạng theo nội dung: file tải từ web hay bị đổi đuôi hoặc mất đuôi.
  const rows = startsWith(bytes, [0x50, 0x4b]) ? await readXlsx(bytes) : readCsv(decode(bytes))
  // Dòng trống vẫn được giữ lại, để số dòng báo lỗi khớp với số dòng người dùng thấy.
  if (rows.every(isBlank)) throw new FileError(t("File không có dữ liệu.", "The file has no data."))
  return rows
}

function decode(bytes: Uint8Array): string {
  // "Unicode Text" của Excel là UTF-16.
  if (startsWith(bytes, [0xff, 0xfe])) return new TextDecoder("utf-16le").decode(bytes)
  if (startsWith(bytes, [0xfe, 0xff])) return new TextDecoder("utf-16be").decode(bytes)
  try {
    return new TextDecoder("utf-8", { fatal: true }).decode(bytes)
  } catch {
    // Đoán bảng mã khác thì chữ có dấu thành ký tự lạ rồi nằm luôn trong ghi chú.
    throw new FileError(t("Không đọc được chữ trong file. Hãy lưu lại thành .xlsx hoặc \"CSV UTF-8\".", "Couldn't read the text in this file. Please save it as .xlsx or \"CSV UTF-8\"."))
  }
}
