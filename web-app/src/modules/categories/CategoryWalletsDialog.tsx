"use client"

import { useUpdateWallet, useWallets } from "@/modules/wallets"
import { Toggle } from "@/shared/components/FormDialog"
import { QueryView } from "@/shared/components/states"
import { errorMessage } from "@/shared/lib/http"
import { en, t } from "@/shared/lib/i18n"
import { Dialog } from "@/shared/ui/dialog"
import { systemName } from "@/shared/utils/systemNames"
import type { Category } from "./categories.api"
import { toggleHidden } from "./toggleHidden"

/** Bật tắt là lưu ngay, như màn cùng tên bên app. */
export function CategoryWalletsDialog({ category, categories, onClose }: { category: Category; categories: Category[]; onClose: () => void }) {
  const wallets = useWallets()
  const save = useUpdateWallet()

  return (
    <Dialog open onClose={onClose} title={t(`Ví dùng ${category.name}`, en`Wallets using ${systemName(category.name)}`)}>
      <div className="flex flex-col gap-4 overflow-y-auto p-5">
        <p className="text-sm text-muted">{t("Tắt ở ví nào thì danh mục không hiện khi ghi giao dịch mới vào ví đó. Giao dịch cũ và báo cáo không đổi.", "Turn a wallet off and this category won't appear when you record new transactions in it. Existing transactions and reports don't change.")}</p>
        <QueryView query={wallets}>
          {(list) => (
            <div className="flex flex-col gap-4">
              {list
                .filter((wallet) => wallet.isActive && wallet.sharePermission == null)
                .map((wallet) => (
                  <Toggle
                    key={wallet.id}
                    label={wallet.name}
                    disabled={save.isPending}
                    checked={!wallet.hiddenCategoryIds.includes(category.id)}
                    onChange={(event) =>
                      save.mutate({
                        id: wallet.id,
                        input: { hiddenCategoryIds: toggleHidden(wallet.hiddenCategoryIds, categories, category, event.target.checked) },
                      })
                    }
                  />
                ))}
            </div>
          )}
        </QueryView>
        {save.error && (
          <p role="alert" className="text-sm text-expense">
            {errorMessage(save.error)}
          </p>
        )}
      </div>
    </Dialog>
  )
}
