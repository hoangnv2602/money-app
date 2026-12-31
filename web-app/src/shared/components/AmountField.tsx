"use client"

import { Controller, type Control, type FieldPath, type FieldValues } from "react-hook-form"
import { Field } from "@/shared/ui/field"
import { AmountInput } from "./AmountInput"

/** Ô số tiền gắn sẵn với react-hook-form; đơn vị nằm trên nhãn. */
export function AmountField<T extends FieldValues>({
  control,
  name,
  label,
  currency,
  error,
  autoFocus,
  large,
}: {
  control: Control<T>
  name: FieldPath<T>
  label: string
  currency: string
  error?: string
  autoFocus?: boolean
  large?: boolean
}) {
  return (
    <Field label={`${label} (${currency === "VND" ? "đ" : currency})`} error={error}>
      {(props) => (
        <Controller
          control={control}
          name={name}
          render={({ field }) => (
            <AmountInput
              {...props}
              autoFocus={autoFocus}
              value={field.value}
              currency={currency}
              onBlur={field.onBlur}
              onChange={field.onChange}
              className={large ? "h-14 text-2xl font-bold" : undefined}
            />
          )}
        />
      )}
    </Field>
  )
}
