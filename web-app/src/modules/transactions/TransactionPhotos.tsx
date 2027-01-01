"use client"

import { useQuery } from "@tanstack/react-query"
import { ImagePlus, X } from "lucide-react"
import { useCallback, useRef, useState, type ReactNode } from "react"
import { toast } from "sonner"
import { ConfirmDialog } from "@/shared/components/ConfirmDialog"
import { errorMessage, http } from "@/shared/lib/http"
import { en, t } from "@/shared/lib/i18n"
import { resizePhoto } from "@/shared/lib/resizePhoto"
import { useWrite } from "@/shared/lib/useWrite"
import { photoPath, type NewPhoto } from "./transactions.api"

/** Bằng `TransactionPhotoService.MaxPhotos` bên api/. */
const MAX_PHOTOS = 5
const BOX = "size-20 overflow-hidden rounded-xl border"

function Thumb({ blob, label }: { blob: Blob; label: string }) {
  const show = useCallback(
    (link: HTMLAnchorElement) => {
      const url = URL.createObjectURL(blob)
      link.href = url
      link.querySelector("img")!.src = url
      return () => URL.revokeObjectURL(url)
    },
    [blob],
  )
  return (
    <a ref={show} target="_blank" rel="noreferrer" className={`block ${BOX}`}>
      {/* eslint-disable-next-line @next/next/no-img-element -- ảnh nằm trong bộ nhớ, next/image không tối ưu được */}
      <img alt={label} className="size-full object-cover" />
    </a>
  )
}

/** Ảnh cần kèm token nên không đặt thẳng địa chỉ API vào thẻ img được. */
function SavedPhoto({ transactionId, photoId, label }: { transactionId: string; photoId: string; label: string }) {
  const { data, error, refetch } = useQuery({
    queryKey: ["photo", photoId],
    queryFn: () => http.getBlob(photoPath(transactionId, photoId)),
    staleTime: Infinity,
  })
  if (error) {
    return (
      <button type="button" onClick={() => void refetch()} className={`${BOX} text-xs text-muted`}>
        {t("Tải lại ảnh", "Reload photo")}
      </button>
    )
  }
  return data ? <Thumb blob={data} label={label} /> : <div className={`${BOX} animate-pulse`} />
}

function Strip({ count, children, onAdd, pending }: { count: number; children: ReactNode; onAdd?: (photos: Blob[]) => void; pending?: boolean }) {
  const input = useRef<HTMLInputElement>(null)
  const pick = async (files: File[]) => {
    const room = MAX_PHOTOS - count
    if (files.length > room) toast.error(t(`Mỗi giao dịch giữ tối đa ${MAX_PHOTOS} ảnh.`, en`Each transaction can have at most ${MAX_PHOTOS} photos.`))
    try {
      onAdd?.(await Promise.all(files.slice(0, room).map(resizePhoto)))
    } catch {
      toast.error(t("Không mở được ảnh này. Hãy chọn ảnh JPG, PNG hoặc WebP.", "Couldn't open this photo. Please choose a JPG, PNG or WebP."))
    }
  }

  return (
    <div>
      <p className="mb-2 text-xs text-muted">{t("Ảnh", "Photos")}</p>
      <div className="flex flex-wrap gap-2">
        {children}
        {onAdd && count < MAX_PHOTOS && (
          <button
            type="button"
            disabled={pending}
            onClick={() => input.current?.click()}
            className={`${BOX} grid place-items-center border-dashed text-muted hover:bg-subtle disabled:opacity-50`}
          >
            <ImagePlus aria-hidden className="size-5" />
            <span className="sr-only">{t("Thêm ảnh", "Add photo")}</span>
          </button>
        )}
      </div>
      <input
        ref={input}
        type="file"
        accept="image/*"
        multiple
        aria-label={t("Chọn ảnh", "Choose photos")}
        className="hidden"
        onChange={(event) => {
          const files = [...(event.target.files ?? [])]
          event.target.value = ""
          if (files.length > 0) void pick(files)
        }}
      />
    </div>
  )
}

const Removable = ({ label, onRemove, children }: { label: string; onRemove?: () => void; children: ReactNode }) => (
  <div className="relative">
    {children}
    {onRemove && (
      <button
        type="button"
        aria-label={t(`Bỏ ${label.toLowerCase()}`, en`Remove ${label.toLowerCase()}`)}
        onClick={onRemove}
        className="absolute -top-1.5 -right-1.5 grid size-6 place-items-center rounded-full bg-foreground text-background"
      >
        <X className="size-3.5" />
      </button>
    )}
  </div>
)

/** Ảnh của giao dịch chưa lưu: giữ trong form, gửi lên sau khi giao dịch đã có trên server. */
export const NewPhotos = ({ photos, onChange }: { photos: NewPhoto[]; onChange: (photos: NewPhoto[]) => void }) => (
  <Strip count={photos.length} onAdd={(added) => onChange([...photos, ...added.map((blob) => ({ id: crypto.randomUUID(), blob }))])}>
    {photos.map((photo, index) => (
      <Removable key={photo.id} label={t(`Ảnh ${index + 1}`, en`Photo ${index + 1}`)} onRemove={() => onChange(photos.filter((item) => item !== photo))}>
        <Thumb blob={photo.blob} label={t(`Ảnh ${index + 1}`, en`Photo ${index + 1}`)} />
      </Removable>
    ))}
  </Strip>
)

/** Ảnh của giao dịch đã có: thêm hay bỏ là gửi lên ngay, không chờ nút Lưu. */
export function TransactionPhotos({ tx, editable }: { tx: { id: string; photoIds: string[] }; editable?: boolean }) {
  // `tx` là bản chụp lúc mở hộp thoại, nên phải tự theo dõi danh sách ảnh.
  const [ids, setIds] = useState(tx.photoIds)
  const [removing, setRemoving] = useState<string | null>(null)
  const add = useWrite(async (blob: Blob) => {
    const id = crypto.randomUUID()
    await http.putBlob(photoPath(tx.id, id), blob)
    setIds((current) => [...current, id])
  })
  const remove = useWrite(async (id: string) => {
    await http.delete(photoPath(tx.id, id))
    setIds((current) => current.filter((item) => item !== id))
  })

  const upload = async (blobs: Blob[]) => {
    try {
      for (const blob of blobs) await add.mutateAsync(blob)
    } catch (error) {
      toast.error(errorMessage(error))
    }
  }

  if (!editable && ids.length === 0) return null
  return (
    <>
      <Strip count={ids.length} pending={add.isPending} onAdd={editable ? (blobs) => void upload(blobs) : undefined}>
        {ids.map((id, index) => (
          <Removable key={id} label={t(`Ảnh ${index + 1}`, en`Photo ${index + 1}`)} onRemove={editable ? () => setRemoving(id) : undefined}>
            <SavedPhoto transactionId={tx.id} photoId={id} label={t(`Ảnh ${index + 1}/${ids.length}`, en`Photo ${index + 1}/${ids.length}`)} />
          </Removable>
        ))}
      </Strip>
      {removing && (
        <ConfirmDialog
          title={t("Bỏ ảnh", "Remove photo")}
          message={t("Ảnh bị xoá ngay và không lấy lại được. Giao dịch vẫn giữ nguyên.", "The photo is deleted right away and can't be recovered. The transaction stays.")}
          action={t("Bỏ ảnh", "Remove photo")}
          danger
          pending={remove.isPending}
          error={remove.error}
          onConfirm={() => remove.mutate(removing, { onSuccess: () => setRemoving(null) })}
          onClose={() => {
            remove.reset()
            setRemoving(null)
          }}
        />
      )}
    </>
  )
}
