/** Một ô trong bảng. Ngày là giờ trên đồng hồ, không kèm múi giờ. */
export type Cell = string | number | Date | null

export type Table = Cell[][]

/** Câu tiếng Việt hiện thẳng cho người dùng được. */
export class FileError extends Error {}

export const isBlank = (row: Cell[]) => row.every((cell) => cell === null || String(cell).trim() === "")
