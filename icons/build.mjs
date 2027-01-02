// Sinh hình icon cho app, web và trang quản trị từ category-icons.mjs và app-icons.mjs: node icons/build.mjs
import { writeFileSync } from "node:fs"
import { art as appArt, names as appNames, walletIcons } from "./app-icons.mjs"
import { aliases, colors, groups, hidden } from "./category-icons.mjs"
import { rules } from "./icon-rules.mjs"
import { navIcons } from "./nav-icons.mjs"

const root = new URL("..", import.meta.url)
const num = (value) => String(+value.toFixed(3))

const ellipse = (x, y, rx, ry = rx) =>
  `M${num(x - rx)} ${num(y)}a${num(rx)} ${num(ry)} 0 1 1 ${num(2 * rx)} 0a${num(rx)} ${num(ry)} 0 1 1 ${num(-2 * rx)} 0Z`

const rect = (x, y, w, h, r) => {
  if (!r) return `M${num(x)} ${num(y)}h${num(w)}v${num(h)}h${num(-w)}Z`
  const arc = (dx, dy) => `a${num(r)} ${num(r)} 0 0 1 ${num(dx)} ${num(dy)}`
  return `M${num(x + r)} ${num(y)}h${num(w - 2 * r)}${arc(r, r)}v${num(h - 2 * r)}${arc(-r, r)}h${num(2 * r - w)}${arc(-r, -r)}v${num(2 * r - h)}${arc(r, -r)}Z`
}

const shapes = { c: ellipse, e: ellipse, r: rect }
const expand = (d) =>
  d
    .replace(/([cer])\((.*?)\)/g, (_, kind, args) => shapes[kind](...args.split(",").map(Number)))
    .replace(/\.\d+/g, (digits) => digits.replace(/\.?0+$/, ""))

const parse = (layer) => {
  const [, color, width, d] = layer.match(/^([^ /]+)(?:\/([\d.]+))? (.+)$/)
  const fill = color[0] === "#" ? color : colors[color]
  if (!fill) throw new Error(`Không có màu ${color}`)
  return { color: fill, width: width ? +width : 0, d: expand(d) }
}

const names = Object.fromEntries(Object.entries(groups).map(([group, set]) => [group, Object.keys(set)]))
export const icons = Object.fromEntries(
  Object.entries({ ...Object.assign({}, ...Object.values(groups)), ...hidden, ...appArt }).map(([name, [color, ...layers]]) => [name, { color, layers: layers.map(parse) }]),
)

for (const [icon] of rules) if (!icons[icon]) throw new Error(`Luật đoán dùng icon không có: ${icon}`)
for (const art of [...Object.values(appNames), ...walletIcons]) if (!icons[art]) throw new Error(`Không có hình ${art}`)

export const nav = Object.fromEntries(
  Object.entries(navIcons).map(([name, layers]) => [
    name,
    layers.map((layer) => {
      const [, solid, width, d] = layer.match(/^([01])(?:\/([\d.]+))? (.+)$/)
      return { soft: solid === "0", width: width ? +width : 0, d: expand(d) }
    }),
  ]),
)

const note = "Sinh bởi `node icons/build.mjs` từ thư mục icons/, đừng sửa tay."
// #RRGGBBAA của web thành 0xAARRGGBB của Flutter.
const argb = (hex) => `0x${(hex.slice(7) || "FF") + hex.slice(1, 7)}`

writeFileSync(
  new URL("money_app/lib/core/utils/category_icon_set.dart", root),
  `// ${note}
// ignore_for_file: lines_longer_than_80_chars

/// \`width\` bằng 0 là tô đặc, còn lại là độ dày nét.
typedef IconLayer = ({int color, double width, String d});
typedef CategoryIconArt = ({String color, List<IconLayer> layers});

const categoryIconAliases = <String, String>{
${Object.entries(aliases).map(([old, name]) => `  '${old}': '${name}',`).join("\n")}
};

const categoryIconArt = <String, CategoryIconArt>{
${Object.entries(icons)
  .map(([name, i]) => `  '${name}': (\n    color: '${i.color}',\n    layers: [\n${i.layers.map((l) => `      (color: ${argb(l.color)}, width: ${l.width}, d: '${l.d}'),`).join("\n")}\n    ],\n  ),`)
  .join("\n")}
};

const categoryIconGroups = <String, List<String>>{
${Object.entries(names).map(([group, list]) => `  '${group}': [${list.map((n) => `'${n}'`).join(", ")}],`).join("\n")}
};

const categoryIconRules = <(String, List<String>)>[
${rules.map(([icon, phrases]) => `  ('${icon}', [${phrases.map((p) => `'${p}'`).join(", ")}]),`).join("\n")}
];

/// Nhóm đứng đầu bảng chọn icon của ví.
const walletIconNames = [${walletIcons.map((n) => `'${n}'`).join(", ")}];

/// Hình của các tính năng trong app, vẽ bằng \`AppIconTile\`.
enum AppIcon {
${Object.entries(appNames).map(([name, art]) => `  ${name}('${art}')`).join(",\n")};

  final String art;
  const AppIcon(this.art);
}

/// Hình của menu chính, vẽ bằng \`NavGlyph\`. Một màu, lớp \`soft\` thì mờ.
enum NavIcon {
${Object.entries(nav).map(([name, layers]) => `  ${name}([\n${layers.map((l) => `    (soft: ${l.soft}, width: ${l.width}, d: '${l.d}'),`).join("\n")}\n  ])`).join(",\n")};

  final List<({bool soft, double width, String d})> layers;
  const NavIcon(this.layers);
}
`,
)
const webSet = `// ${note}

/** \`width\` bằng 0 là tô đặc, còn lại là độ dày nét. */
export type CategoryIconArt = { color: string; layers: { color: string; width: number; d: string }[] }

export const categoryIconAliases: Record<string, string> = ${JSON.stringify(aliases, null, 2)}

export const categoryIconArt: Record<string, CategoryIconArt> = ${JSON.stringify(icons, null, 2)}

export const categoryIconGroups = ${JSON.stringify(names, null, 2)}

export const categoryIconRules: [icon: string, phrases: string[]][] = ${JSON.stringify(rules, null, 2)}

/** Nhóm đứng đầu bảng chọn icon của ví. */
export const walletIcons = ${JSON.stringify(walletIcons)}

/** Hình của các tính năng trong app, vẽ bằng \`AppIcon\`. */
export const appIcons = ${JSON.stringify(appNames, null, 2)} as const

/** Hình của menu chính, vẽ bằng \`NavIcon\`. Một màu, lớp \`soft\` thì mờ. */
export const navIcons = ${JSON.stringify(nav, null, 2)}
`
for (const web of ["web-app", "web-admin-module"]) writeFileSync(new URL(`${web}/src/modules/categories/categoryIconSet.ts`, root), webSet)
console.log(`${Object.keys(icons).length} icon, ${Object.values(names).flat().length} icon cho chọn`)
