"use client"

import { http } from "@/shared/lib/http"
import { localSetting } from "@/shared/lib/localSetting"
import { getDeviceId } from "@/shared/lib/session"

const config = {
  apiKey: process.env.NEXT_PUBLIC_FIREBASE_API_KEY,
  projectId: process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID,
  messagingSenderId: process.env.NEXT_PUBLIC_FIREBASE_SENDER_ID,
  appId: process.env.NEXT_PUBLIC_FIREBASE_APP_ID,
}

/** Thiếu thì Firebase dùng khoá chung mặc định. */
const vapidKey = process.env.NEXT_PUBLIC_FIREBASE_VAPID_KEY || undefined

export const pushConfigured = Object.values(config).every(Boolean)

export const pushSupported = () => "Notification" in window && "serviceWorker" in navigator && "PushManager" in window

/** Giữ id người đã bật chứ không chỉ "bật": người khác đăng nhập trên cùng trình duyệt thì phải tự bật lấy. */
export const pushOwner = localSetting("push_owner")

/** Chỉ tải thư viện khi thật sự cần, người không bật thông báo thì không phải tải. */
async function messaging() {
  const [{ getApps, initializeApp }, firebase] = await Promise.all([import("firebase/app"), import("firebase/messaging")])
  return { firebase, instance: firebase.getMessaging(getApps()[0] ?? initializeApp(config)) }
}

const saveToken = (fcmToken: string) => http.put("/devices/fcm-token", { deviceId: getDeviceId(), fcmToken })

/** Gọi lại mỗi lần mở trang: Firebase đổi mã theo thời gian, và đăng nhập lại thì máy chủ chưa biết mã cũ. */
export async function registerPush() {
  await navigator.serviceWorker.register("/push-sw.js")
  const serviceWorkerRegistration = await navigator.serviceWorker.ready
  const { firebase, instance } = await messaging()
  await saveToken(await firebase.getToken(instance, { vapidKey, serviceWorkerRegistration }))
}

export async function unregisterPush() {
  // Máy chủ quên mã là đủ để ngừng gửi. Huỷ ở phía Firebase hỏng thì cũng không sao.
  await saveToken("")
  try {
    const { firebase, instance } = await messaging()
    await firebase.deleteToken(instance)
  } catch (error) {
    console.warn("Chưa huỷ được mã nhận thông báo ở Firebase", error)
  }
}
