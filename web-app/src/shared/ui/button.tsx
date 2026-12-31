import type { ComponentProps } from "react"
import { cn } from "@/shared/utils/cn"

const variants = {
  primary: "bg-primary text-white hover:brightness-110",
  outline: "border bg-card hover:bg-subtle",
  ghost: "hover:bg-subtle",
  danger: "border border-expense/40 text-expense hover:bg-expense/10",
}

export function Button({
  variant = "primary",
  className,
  type = "button",
  ...props
}: ComponentProps<"button"> & { variant?: keyof typeof variants }) {
  return (
    <button
      type={type}
      className={cn(
        "inline-flex h-10 shrink-0 items-center justify-center gap-2 rounded-xl px-4 text-sm font-medium whitespace-nowrap transition disabled:cursor-not-allowed disabled:opacity-50 [&_svg]:size-4",
        variants[variant],
        className,
      )}
      {...props}
    />
  )
}
