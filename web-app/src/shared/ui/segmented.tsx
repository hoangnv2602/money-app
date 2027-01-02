import type { UseFormRegisterReturn } from "react-hook-form"
import { cn } from "@/shared/utils/cn"

/** Dải chọn một trong vài mục, là radio thật để dùng được bằng bàn phím. */
export function Segmented({
  label,
  options,
  value,
  field,
  onSelect,
}: {
  label: string
  options: { value: string; label: string }[]
  value: string
  /** Dùng trong form; ngoài form thì truyền `onSelect`. */
  field?: UseFormRegisterReturn
  onSelect?: (value: string) => void
}) {
  return (
    <div role="radiogroup" aria-label={label} className="flex flex-wrap gap-1 rounded-xl bg-track p-1">
      {options.map((option) => (
        <label
          key={option.value}
          className={cn(
            "flex-1 cursor-pointer rounded-lg px-2 py-2 text-center text-sm font-medium whitespace-nowrap has-focus-visible:outline-2 has-focus-visible:outline-primary",
            value === option.value ? "bg-primary text-white" : "text-foreground hover:bg-card/60",
          )}
        >
          <input
            type="radio"
            value={option.value}
            className="sr-only"
            {...(field ?? { name: label, checked: value === option.value, onChange: () => onSelect?.(option.value) })}
          />
          {option.label}
        </label>
      ))}
    </div>
  )
}
