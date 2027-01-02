"use client"

import { SendHorizontal } from "lucide-react"
import { useEffect, useRef, useState } from "react"
import { AppIcon } from "@/modules/categories"
import { PageHeader } from "@/shared/components/PageHeader"
import { Card, Empty, QueryView } from "@/shared/components/states"
import { errorMessage } from "@/shared/lib/http"
import { en, plural, t } from "@/shared/lib/i18n"
import { Button } from "@/shared/ui/button"
import { cn } from "@/shared/utils/cn"
import { useAiGate } from "./AiGate"
import { MAX_QUESTION, useAsk, useAssistantStatus, type Message } from "./assistant.api"

const SAMPLES = [t("Tháng này tôi chi nhiều nhất vào việc gì?", "What did I spend the most on this month?"), t("So với tháng trước tôi chi nhiều hơn ở đâu?", "Where did I spend more than last month?"), t("Ngân sách nào sắp hết?", "Which budgets are almost used up?")]

/** Cuộc trò chuyện chỉ nằm trên trang này, rời trang là hết. */
function Chat() {
  const [messages, setMessages] = useState<Message[]>([])
  const [text, setText] = useState("")
  const ask = useAsk()
  const { run, gate } = useAiGate()
  const end = useRef<HTMLDivElement>(null)

  useEffect(() => {
    // Trình duyệt mới trả về một Promise, trả nó ra khỏi effect là React tưởng hàm dọn dẹp và trang vỡ.
    void end.current?.scrollIntoView({ block: "end" })
  }, [messages])

  const send = (question: string) => {
    const trimmed = question.trim()
    if (!trimmed || ask.isPending) return
    run(() => {
      const asked = [...messages, { fromUser: true, text: trimmed }]
      setMessages(asked)
      setText("")
      ask.mutate(asked, {
        onSuccess: (answer) => setMessages([...asked, { fromUser: false, text: answer.text }]),
        onError: () => {
          // Gỡ câu hỏi chưa được trả lời ra, trả chữ về ô nhập để gửi lại.
          setMessages(messages)
          setText(trimmed)
        },
      })
    })
  }

  return (
    <Card className="flex max-w-3xl flex-col gap-4">
      {messages.length === 0 ? (
        <div className="flex flex-col items-center gap-4 py-6 text-center">
          <AppIcon name="assistant" className="size-16" />
          <p className="max-w-md text-sm text-muted">
            {t("Hỏi về thu chi của bạn bằng câu bình thường. Trợ lý chỉ xem sổ, không thêm hay sửa gì.", "Ask about your money in plain language. The assistant only reads your books and never adds or edits anything.")}
          </p>
          <div className="flex flex-wrap justify-center gap-2">
            {SAMPLES.map((sample) => (
              <Button key={sample} variant="outline" className="h-auto py-2.5 whitespace-normal" onClick={() => send(sample)}>
                {sample}
              </Button>
            ))}
          </div>
        </div>
      ) : (
        <ol aria-live="polite" className="flex flex-col gap-3">
          {messages.map((message, index) => (
            <li
              key={index}
              className={cn(
                "max-w-[85%] rounded-2xl px-4 py-2.5 text-sm wrap-anywhere whitespace-pre-wrap",
                message.fromUser ? "self-end bg-primary text-white" : "self-start bg-subtle",
              )}
            >
              {message.text}
            </li>
          ))}
          {ask.isPending && <li className="animate-pulse self-start text-sm text-muted">{t("Đang xem sổ…", "Checking your books…")}</li>}
        </ol>
      )}
      <div ref={end} />
      {ask.error && (
        <p role="alert" className="text-sm text-expense">
          {errorMessage(ask.error)}
        </p>
      )}
      <form
        className="flex items-end gap-2"
        onSubmit={(event) => {
          event.preventDefault()
          send(text)
        }}
      >
        <textarea
          aria-label={t("Câu hỏi", "Question")}
          placeholder={t("Nhập câu hỏi", "Type a question")}
          rows={2}
          maxLength={MAX_QUESTION}
          value={text}
          onChange={(event) => setText(event.target.value)}
          onKeyDown={(event) => {
            // Đang gõ dấu tiếng Việt thì Enter là chốt chữ, không phải gửi.
            if (event.key !== "Enter" || event.shiftKey || event.nativeEvent.isComposing) return
            event.preventDefault()
            send(text)
          }}
          className="min-w-0 flex-1 resize-none rounded-xl border bg-card px-3.5 py-2.5 text-sm outline-none focus-visible:ring-2 focus-visible:ring-primary"
        />
        <Button type="submit" className="size-11 p-0" aria-label={t("Gửi", "Send")} disabled={!text.trim() || ask.isPending}>
          <SendHorizontal />
        </Button>
      </form>
      <p className="text-xs text-muted">
        {t("AI có thể trả lời sai, hãy kiểm tra lại số quan trọng.", "AI can be wrong, so double-check important numbers.")}
        {ask.data && ` ${t(`Còn ${ask.data.questionsLeft} câu hôm nay.`, en`${plural(ask.data.questionsLeft, "question")} left today.`)}`}
      </p>
      {gate}
    </Card>
  )
}

export function AssistantPage() {
  const query = useAssistantStatus()
  return (
    <>
      <PageHeader title={t("Trợ lý AI", "AI assistant")} />
      <QueryView query={query}>
        {(status) =>
          status.isAvailable ? (
            <Chat />
          ) : (
            <Card>
              <Empty>{t("Chức năng này chưa mở.", "This feature isn't available yet.")}</Empty>
            </Card>
          )
        }
      </QueryView>
    </>
  )
}
