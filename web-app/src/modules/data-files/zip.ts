import { FileError } from "./cell.ts"
import { t } from "../../shared/lib/i18n.ts"

const CRC_TABLE = Uint32Array.from({ length: 256 }, (_, index) => {
  let value = index
  for (let bit = 0; bit < 8; bit++) value = value & 1 ? 0xedb88320 ^ (value >>> 1) : value >>> 1
  return value
})

function crc32(bytes: Uint8Array): number {
  let crc = 0xffffffff
  for (const byte of bytes) crc = CRC_TABLE[(crc ^ byte) & 0xff] ^ (crc >>> 8)
  return (crc ^ 0xffffffff) >>> 0
}

const pump = async (bytes: Uint8Array, transform: CompressionStream | DecompressionStream, limit: number) => {
  const reader = new Blob([bytes as Uint8Array<ArrayBuffer>]).stream().pipeThrough(transform).getReader()
  const parts: Uint8Array[] = []
  let size = 0
  for (;;) {
    const { done, value } = await reader.read()
    if (done) break
    size += value.length
    if (size > limit) {
      await reader.cancel()
      throw new FileError(t("File Excel quá lớn. Hãy tách thành nhiều file.", "The Excel file is too large. Please split it into several files."))
    }
    parts.push(value)
  }
  const all = new Uint8Array(size)
  let offset = 0
  for (const part of parts) {
    all.set(part, offset)
    offset += part.length
  }
  return all
}

/** File nén vài MB có thể bung ra hàng GB và làm treo trình duyệt. */
const MAX_UNPACKED = 150 * 1024 * 1024

/** Trả về hàm mở từng file bên trong, file nào không có thì ra null. */
export function openZip(bytes: Uint8Array): (path: string) => Promise<string | null> {
  const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength)
  const text = new TextDecoder()

  let end = bytes.length - 22
  while (end >= 0 && view.getUint32(end, true) !== 0x06054b50) end--
  if (end < 0) throw new RangeError(t("Không phải file zip", "Not a zip file"))

  const entries = new Map<string, { method: number; size: number; offset: number }>()
  let at = view.getUint32(end + 16, true)
  for (let left = view.getUint16(end + 10, true); left > 0; left--) {
    if (view.getUint32(at, true) !== 0x02014b50) throw new RangeError(t("Mục lục hỏng", "Broken directory"))
    const nameLength = view.getUint16(at + 28, true)
    entries.set(text.decode(bytes.subarray(at + 46, at + 46 + nameLength)), {
      method: view.getUint16(at + 10, true),
      size: view.getUint32(at + 20, true),
      offset: view.getUint32(at + 42, true),
    })
    at += 46 + nameLength + view.getUint16(at + 30, true) + view.getUint16(at + 32, true)
  }

  let budget = MAX_UNPACKED
  return async (path) => {
    const entry = entries.get(path)
    if (!entry) return null
    const start = entry.offset + 30 + view.getUint16(entry.offset + 26, true) + view.getUint16(entry.offset + 28, true)
    const data = bytes.subarray(start, start + entry.size)
    const content = entry.method === 0 ? data : await pump(data, new DecompressionStream("deflate-raw"), budget)
    budget -= content.length
    return text.decode(content)
  }
}

export async function writeZip(files: [path: string, content: string][]): Promise<Uint8Array<ArrayBuffer>> {
  const encoder = new TextEncoder()
  const parts: Uint8Array[] = []
  const directory: Uint8Array[] = []
  let offset = 0

  for (const [path, content] of files) {
    const name = encoder.encode(path)
    const raw = encoder.encode(content)
    const packed = await pump(raw, new CompressionStream("deflate-raw"), Infinity)

    // Phần giống nhau của đầu file và mục lục: phiên bản, cờ, cách nén, giờ (1/1/1980), mã kiểm, kích thước.
    const common = new DataView(new ArrayBuffer(26))
    common.setUint16(0, 20, true)
    common.setUint16(4, 8, true)
    common.setUint16(8, 0x21, true)
    common.setUint32(10, crc32(raw), true)
    common.setUint32(14, packed.length, true)
    common.setUint32(18, raw.length, true)
    common.setUint16(22, name.length, true)
    const shared = new Uint8Array(common.buffer)

    const entry = new Uint8Array(46 + name.length)
    entry.set([0x50, 0x4b, 1, 2, 20, 0])
    entry.set(shared, 6)
    new DataView(entry.buffer).setUint32(42, offset, true)
    entry.set(name, 46)
    directory.push(entry)

    parts.push(Uint8Array.of(0x50, 0x4b, 3, 4), shared, name, packed)
    offset += 4 + shared.length + name.length + packed.length
  }

  const tail = new DataView(new ArrayBuffer(22))
  tail.setUint32(0, 0x06054b50, true)
  tail.setUint16(8, files.length, true)
  tail.setUint16(10, files.length, true)
  tail.setUint32(12, directory.reduce((sum, entry) => sum + entry.length, 0), true)
  tail.setUint32(16, offset, true)

  return new Uint8Array(await new Blob([...parts, ...directory, tail] as BlobPart[]).arrayBuffer())
}
