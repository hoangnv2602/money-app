"use client"

import { useLayoutEffect, useRef, type ComponentProps } from "react"
import { Input } from "@/shared/ui/field"
import { displayAmountInput, parseAmountInput, parsePastedAmount } from "@/shared/utils/money"

export function AmountInput({
  value,
  currency,
  onChange,
  ...props
}: Omit<ComponentProps<"input">, "value" | "onChange"> & {
  value: string
  currency: string
  onChange: (raw: string) => void
}) {
  const ref = useRef<HTMLInputElement>(null)
  // Số ký tự còn lại bên phải con trỏ. Thêm dấu ngăn nghìn làm chuỗi dài ra, giữ theo mép
  // trái thì sửa giữa số là con trỏ nhảy lung tung.
  const fromEnd = useRef<number | null>(null)

  useLayoutEffect(() => {
    const input = ref.current
    if (!input || fromEnd.current === null || document.activeElement !== input) return
    const position = Math.max(0, input.value.length - fromEnd.current)
    input.setSelectionRange(position, position)
    fromEnd.current = null
  })

  return (
    <Input
      {...props}
      ref={ref}
      inputMode="decimal"
      autoComplete="off"
      placeholder="0"
      value={displayAmountInput(value)}
      onPaste={(event) => {
        event.preventDefault()
        onChange(parsePastedAmount(event.clipboardData.getData("text")))
      }}
      onChange={(event) => {
        const { value: text, selectionStart } = event.target
        const caret = selectionStart ?? text.length
        fromEnd.current = text.length - caret
        const typedDot = (event.nativeEvent as InputEvent).data === "."
        onChange(parseAmountInput(text, currency, typedDot, caret))
      }}
    />
  )
}
