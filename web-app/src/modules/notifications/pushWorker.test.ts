import assert from "node:assert/strict"
import { readFileSync } from "node:fs"
import { test } from "node:test"
import { runInNewContext } from "node:vm"
import { notificationRoute } from "./notificationRoute.ts"

type Handler = (event: object) => void

/** Chạy file service worker thật với một trình duyệt giả. */
function load(pages: { messages: object[]; focused: boolean }[] = []) {
  const handlers: Record<string, Handler> = {}
  const shown: { title: string; options: { body: string; data: { url: string } } }[] = []
  const opened: string[] = []
  const self = {
    addEventListener: (name: string, handler: Handler) => (handlers[name] = handler),
    registration: { showNotification: async (title: string, options: (typeof shown)[number]["options"]) => void shown.push({ title, options }) },
    clients: {
      matchAll: async () => pages.map((page) => ({ postMessage: (message: object) => page.messages.push(message), focus: async () => (page.focused = true) })),
      openWindow: async (url: string) => void opened.push(url),
    },
  }
  runInNewContext(readFileSync(new URL("../../../public/push-sw.js", import.meta.url), "utf8"), { self })

  const fire = async (name: string, event: object) => {
    let done: Promise<unknown> | undefined
    handlers[name]({ ...event, waitUntil: (work: Promise<unknown>) => (done = work) })
    await done
  }
  const push = (data?: object) => fire("push", { data: { json: () => ({ notification: { title: "Tiêu đề", body: "Nội dung" }, data }) } })
  const click = () => fire("notificationclick", { notification: { close() {}, data: shown.at(-1)!.options.data } })
  return { shown, opened, push, click }
}

test("hiện thông báo, bấm vào thì mở đúng trang", async () => {
  const worker = load()
  for (const [data, url] of [
    [{ type: "reminder", relatedId: "1" }, "/reminders"],
    [{ type: "bill", relatedId: "1" }, "/bills"],
    [{ type: "wallet_invitation", relatedId: "1" }, "/wallets"],
    [{ type: "shared_wallet", relatedId: "a b" }, "/transactions?walletId=a%20b"],
    [undefined, "/overview"],
  ] as const) {
    await worker.push(data)
    assert.equal(worker.shown.at(-1)?.title, "Tiêu đề")
    await worker.click()
    assert.equal(worker.opened.at(-1), url)
  }
})

test("bấm trong danh sách mở cùng trang với bấm thông báo đẩy", async () => {
  const worker = load()
  for (const type of ["reminder", "recurring_rule", "bill", "budget", "credit_due", "wallet_invitation", "own_activity", "shared_wallet"]) {
    await worker.push({ type, relatedId: "a b" })
    await worker.click()
    assert.equal(notificationRoute({ type, relatedId: "a b" }), worker.opened.at(-1))
  }
})

test("đang mở trang thì trang tự làm mới, bấm vào thì chuyển màn chứ không mở thẻ mới", async () => {
  const page = { messages: [] as { type: string; url?: string }[], focused: false }
  const worker = load([page])

  await worker.push({ type: "budget" })
  assert.deepEqual(page.messages.map(({ type }) => type), ["push"])
  await worker.click()

  assert.equal(page.messages.at(-1)?.url, "/budgets")
  assert.equal(page.focused, true)
  assert.deepEqual(worker.opened, [])
})
