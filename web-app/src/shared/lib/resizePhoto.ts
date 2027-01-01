"use client"

import { t } from "@/shared/lib/i18n"

const MAX_SIDE = 1600
const QUALITY = 0.8

/**
 * Thu nhỏ như app trước khi gửi: ảnh điện thoại thường lớn hơn mức server nhận. Vẽ lại cũng bỏ luôn vị trí
 * chụp nằm trong file gốc.
 */
export async function resizePhoto(file: File): Promise<Blob> {
  const image = await createImageBitmap(file)
  const scale = Math.min(1, MAX_SIDE / Math.max(image.width, image.height))
  const canvas = document.createElement("canvas")
  canvas.width = Math.round(image.width * scale)
  canvas.height = Math.round(image.height * scale)
  const context = canvas.getContext("2d")
  if (!context) throw new Error(t("Trình duyệt không vẽ được ảnh", "The browser couldn't draw the photo"))
  // JPEG không có nền trong suốt, không tô trắng thì phần trong suốt thành đen.
  context.fillStyle = "#fff"
  context.fillRect(0, 0, canvas.width, canvas.height)
  context.drawImage(image, 0, 0, canvas.width, canvas.height)
  image.close()
  return new Promise((resolve, reject) =>
    canvas.toBlob((blob) => (blob ? resolve(blob) : reject(new Error(t("Không nén được ảnh", "Couldn't compress the photo")))), "image/jpeg", QUALITY),
  )
}
