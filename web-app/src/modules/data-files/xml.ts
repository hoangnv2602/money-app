export interface XmlNode {
  name: string
  attributes: Record<string, string>
  children: XmlNode[]
  text: string
}

const TOKEN = /<!--[\s\S]*?-->|<!\[CDATA\[([\s\S]*?)\]\]>|<\?[\s\S]*?\?>|<![^>]*>|<\/[^>]*>|<([^\s/>]+)((?:\s+[^\s=>]+\s*=\s*(?:"[^"]*"|'[^']*'))*)\s*(\/?)>|([^<]+)/g
const ATTRIBUTE = /([^\s=]+)\s*=\s*(?:"([^"]*)"|'([^']*)')/g
const ENTITIES: Record<string, string> = { amp: "&", lt: "<", gt: ">", quot: '"', apos: "'" }

const decode = (text: string) =>
  text.includes("&")
    ? text.replace(/&(#x[\da-f]+|#\d+|\w+);/gi, (whole, code: string) => {
        if (!code.startsWith("#")) return ENTITIES[code] ?? whole
        const point = /^#x/i.test(code) ? parseInt(code.slice(2), 16) : Number(code.slice(1))
        return point <= 0x10ffff ? String.fromCodePoint(point) : whole
      })
    : text

const localName = (name: string) => name.slice(name.indexOf(":") + 1)

/**
 * Vừa đủ để đọc file Excel: bỏ tên không gian, không kiểm cú pháp. Tự viết thay vì dùng DOMParser để phần
 * đọc file chạy thử được ngoài trình duyệt.
 */
export function parseXml(source: string): XmlNode {
  const root: XmlNode = { name: "", attributes: {}, children: [], text: "" }
  const stack = [root]
  for (const match of source.matchAll(TOKEN)) {
    const [token, cdata, name, attributes, selfClosing, text] = match
    const parent = stack[stack.length - 1]
    if (text !== undefined) parent.text += decode(text)
    else if (cdata !== undefined) parent.text += cdata
    else if (name) {
      const node: XmlNode = { name: localName(name), attributes: {}, children: [], text: "" }
      // `r:id` và `id` là hai thuộc tính khác nhau, nên giữ nguyên tên đầy đủ.
      for (const [, key, double, single] of attributes.matchAll(ATTRIBUTE)) node.attributes[key] = decode(double ?? single)
      parent.children.push(node)
      if (!selfClosing) stack.push(node)
    } else if (token.startsWith("</") && stack.length > 1) stack.pop()
  }
  return root.children[0] ?? root
}

export const childOf = (node: XmlNode | null, name: string) => node?.children.find((child) => child.name === name)

export const findAll = (node: XmlNode | null, name: string): XmlNode[] =>
  node?.children.flatMap((child) => [...(child.name === name ? [child] : []), ...findAll(child, name)]) ?? []
