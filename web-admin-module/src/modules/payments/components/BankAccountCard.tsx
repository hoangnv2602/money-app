"use client"

import { zodResolver } from "@hookform/resolvers/zod"
import { Controller, useForm } from "react-hook-form"
import { BANKS } from "@/modules/payments/constants"
import { useBankAccount, useUpdateBankAccount } from "@/modules/payments/hooks"
import { bankAccountSchema, type BankAccountFormData } from "@/modules/payments/schemas"
import type { BankAccountDto } from "@/modules/payments/types"
import { Button } from "@/shared/ui/button"
import { Card, CardContent, CardHeader, CardTitle } from "@/shared/ui/card"
import { Input } from "@/shared/ui/input"
import { Label } from "@/shared/ui/label"
import { NativeSelect } from "@/shared/ui/native-select"
import { Skeleton } from "@/shared/ui/skeleton"
import { Switch } from "@/shared/ui/switch"

/** Tên và mã ngân hàng phải đi cùng nhau: tên một nơi mà QR một nẻo là khách chuyển nhầm chỗ. */
const FIELDS = [
  { name: "accountNumber", label: "Account number", placeholder: "" },
  { name: "accountName", label: "Account holder", placeholder: "CONG TY TNHH ..." },
] as const

function BankAccountForm({ account }: { account: BankAccountDto }) {
  const save = useUpdateBankAccount()
  const { register, control, handleSubmit, reset, formState, watch, setValue } = useForm<BankAccountFormData>({
    resolver: zodResolver(bankAccountSchema),
    defaultValues: {
      bankBin: account.bankBin ?? "",
      bankName: account.bankName,
      accountNumber: account.accountNumber,
      accountName: account.accountName,
      isEnabled: account.isEnabled,
    },
  })
  const { errors, isDirty } = formState
  const bankBin = watch("bankBin")

  return (
    <form
      noValidate
      className="space-y-4"
      onSubmit={handleSubmit((data) => save.mutate(data, { onSuccess: () => reset(data) }))}
    >
      <div className="grid gap-4 md:grid-cols-3">
        <div className="space-y-2">
          <Label htmlFor="bankBin">Bank</Label>
          <NativeSelect
            id="bankBin"
            value={bankBin}
            onChange={({ target }) => {
              setValue("bankBin", target.value, { shouldDirty: true })
              setValue("bankName", BANKS.find((bank) => bank.bin === target.value)?.name ?? "", { shouldDirty: true })
            }}
          >
            <option value="">Other (no QR code)</option>
            {BANKS.map((bank) => (
              <option key={bank.bin} value={bank.bin}>
                {bank.name}
              </option>
            ))}
          </NativeSelect>
          {!bankBin && (
            <Input aria-label="Bank name" autoComplete="off" placeholder="Bank name" aria-invalid={!!errors.bankName} {...register("bankName")} />
          )}
          {errors.bankName && <p className="text-sm text-destructive">{errors.bankName.message}</p>}
        </div>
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
          Customers buying a plan on the web see exactly this. Double-check the account number before
          enabling, and scan the QR code once with a banking app to see that it shows the right account holder.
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
