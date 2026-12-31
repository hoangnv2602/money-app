"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import { Controller, useForm } from "react-hook-form"
import { useBankAccount, useUpdateBankAccount } from "@/modules/payments/hooks"
import { bankAccountSchema, type BankAccountFormData } from "@/modules/payments/schemas"
import type { BankAccountDto } from "@/modules/payments/types"
import { Button } from "@/shared/ui/button"
import { Card, CardContent, CardHeader, CardTitle } from "@/shared/ui/card"
import { Input } from "@/shared/ui/input"
import { Label } from "@/shared/ui/label"
import { Skeleton } from "@/shared/ui/skeleton"
import { Switch } from "@/shared/ui/switch"

const FIELDS = [
  { name: "bankName", label: "Bank", placeholder: "Vietcombank" },
  { name: "accountNumber", label: "Account number", placeholder: "" },
  { name: "accountName", label: "Account holder", placeholder: "CONG TY TNHH ..." },
] as const

function BankAccountForm({ account }: { account: BankAccountDto }) {
  const save = useUpdateBankAccount()
  const { register, control, handleSubmit, reset, formState } = useForm<BankAccountFormData>({
    resolver: zodResolver(bankAccountSchema),
    defaultValues: {
      bankName: account.bankName,
      accountNumber: account.accountNumber,
      accountName: account.accountName,
      isEnabled: account.isEnabled,
    },
  })
  const { errors, isDirty } = formState

  return (
    <form
      noValidate
      className="space-y-4"
      onSubmit={handleSubmit((data) => save.mutate(data, { onSuccess: () => reset(data) }))}
    >
      <div className="grid gap-4 md:grid-cols-3">
        {FIELDS.map(({ name, label, placeholder }) => (
          <div key={name} className="space-y-2">
            <Label htmlFor={name}>{label}</Label>
            <Input id={name} autoComplete="off" placeholder={placeholder} aria-invalid={!!errors[name]} {...register(name)} />
            {errors[name] && <p className="text-sm text-destructive">{errors[name].message}</p>}
          </div>
        ))}
      </div>
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div className="flex items-center gap-3">
          <Controller
            control={control}
            name="isEnabled"
            render={({ field }) => <Switch id="isEnabled" checked={field.value} onCheckedChange={field.onChange} />}
          />
          <Label htmlFor="isEnabled">Accept bank transfers on the web</Label>
        </div>
        <Button type="submit" disabled={!isDirty || save.isPending}>
          {save.isPending ? "Saving..." : "Save"}
        </Button>
      </div>
    </form>
  )
}

export function BankAccountCard() {
  const { data, error } = useBankAccount()
  return (
    <Card>
      <CardHeader>
        <CardTitle>Receiving account</CardTitle>
        <p className="text-sm text-muted-foreground">
          Customers buying a plan on the web see exactly this. Double-check the account number before enabling.
        </p>
      </CardHeader>
      <CardContent>
        {data ? (
          <BankAccountForm account={data} />
        ) : error ? (
          <p className="text-sm text-destructive">{error.message}</p>
        ) : (
          <Skeleton className="h-24" />
        )}
      </CardContent>
    </Card>
  )
}
