import { APP_NAME } from "@/configs/constants"
import type { LegalText } from "./document"

/** Mỗi câu phải đúng với code: đổi dữ liệu thu thập, nơi gửi hay cách xoá thì sửa ở đây và cập nhật `UPDATED_AT`.
 * Khai báo với Apple ở `money_app/ios/Runner/PrivacyInfo.xcprivacy` phải khớp trang này. */
export const PRIVACY: LegalText = {
  vi: {
    title: "Chính sách bảo mật",
    intro: `${APP_NAME} giúp bạn ghi chép thu chi. Trang này nói rõ app lưu những gì, gửi cho ai và cách bạn xoá đi.`,
    sections: [
      {
        heading: "Dữ liệu chúng tôi lưu",
        items: [
          "Tài khoản: email, họ tên, mật khẩu đã băm (chúng tôi không đọc được mật khẩu gốc), và số điện thoại nếu bạn nhập. Đăng nhập bằng Google thì chúng tôi nhận email và tên từ Google.",
          "Sổ thu chi: ví, giao dịch, ghi chú, ảnh đính kèm, danh mục, ngân sách, hoá đơn, nhắc nhở, sự kiện, và tên người trong sổ nợ do bạn nhập.",
          "Thiết bị đăng nhập: mã do app sinh ra, loại thiết bị, lần dùng gần nhất, và mã nhận thông báo nếu bạn bật thông báo.",
          "Ngôn ngữ và múi giờ, để tính đúng ngày và gửi thông báo đúng thứ tiếng.",
          "Nội dung các thông báo app đã gửi cho bạn, để bạn xem lại.",
          "Gói đăng ký và các lần thanh toán. Chúng tôi không nhận và không lưu số thẻ của bạn.",
          "Khoản ngân hàng báo về, nếu bạn liên kết ngân hàng: tên ngân hàng, số tiền, thời điểm và nội dung giao dịch.",
        ],
      },
      {
        heading: "Dữ liệu chỉ nằm trên máy của bạn",
        items: [
          "Mã PIN khoá app. Vân tay và khuôn mặt do điện thoại xử lý, app không nhận được.",
          "Thông báo của app ngân hàng mà app đọc trên Android, khi bạn cho phép. Thông báo không được gửi lên máy chủ; chỉ khoản bạn chọn ghi vào sổ mới được lưu như một giao dịch. Tin có mã OTP bị bỏ qua.",
        ],
      },
      {
        heading: "Chúng tôi dùng dữ liệu để làm gì",
        body: "Để app hoạt động: đồng bộ giữa các máy, tính số dư và báo cáo, gửi thông báo và email bạn cần, xử lý gói đăng ký, và hỗ trợ khi bạn liên hệ. Chúng tôi không bán dữ liệu, không dùng để quảng cáo, và app không gắn công cụ theo dõi của bên thứ ba.",
      },
      {
        heading: "Ai nhận được dữ liệu",
        items: [
          "Người bạn mời vào ví chung: họ thấy giao dịch trong ví đó và tên người ghi. Ví khác của bạn thì không.",
          "Anthropic (Mỹ), chỉ khi bạn đồng ý dùng trợ lý AI hoặc quét hoá đơn: ảnh hoá đơn, câu hỏi của bạn và số liệu liên quan trong sổ. Anthropic có thể giữ dữ liệu này tới 30 ngày. Bạn tắt được trong Cài đặt.",
          "Google, khi bạn đăng nhập bằng Google hoặc nhận thông báo đẩy. Nội dung thông báo có thể gồm tên ví và số tiền.",
          "SePay, khi bạn tự liên kết ngân hàng qua dịch vụ này. SePay gửi cho chúng tôi, chúng tôi không gửi sổ của bạn cho SePay.",
          "Đơn vị cho thuê máy chủ và gửi email, để lưu trữ và chuyển thư thay chúng tôi. Họ có thể giữ nhật ký kỹ thuật như địa chỉ IP.",
          "Cơ quan nhà nước, khi luật bắt buộc.",
        ],
      },
      {
        heading: "Nhân viên của chúng tôi",
        body: "Nhân viên được phân quyền xem được thông tin tài khoản, ví và các lần thanh toán của bạn để hỗ trợ và xác nhận thanh toán.",
      },
      {
        heading: "Giữ bao lâu và xoá thế nào",
        items: [
          "Chúng tôi giữ dữ liệu khi bạn còn tài khoản.",
          "Giao dịch, ví, ngân sách hay danh mục bạn xoá sẽ biến mất khỏi app. Máy chủ vẫn giữ bản đánh dấu đã xoá để các máy khác của bạn xoá theo, cho tới khi bạn xoá tài khoản.",
          "Bạn xoá tài khoản ngay trong app hoặc trên web, ở mục Tài khoản. Tài khoản, ví, giao dịch và dữ liệu liên quan bị xoá ngay khỏi cơ sở dữ liệu đang dùng; ảnh đính kèm bị xoá trong khoảng một ngày. Việc này không hoàn tác được.",
          "Khoản bạn đã ghi vào ví của người khác vẫn ở lại ví đó.",
        ],
      },
      {
        heading: "Quyền của bạn",
        body: "Bạn xem, sửa, xuất ra file CSV hoặc Excel, và xoá dữ liệu của mình ngay trong app. Bạn rút lại đồng ý dùng AI bất cứ lúc nào. Muốn hỏi thêm hoặc yêu cầu điều app chưa làm được, hãy viết cho chúng tôi. Bạn cũng có quyền khiếu nại với cơ quan bảo vệ dữ liệu nơi bạn sống.",
      },
      {
        heading: "Bảo mật",
        body: "Mật khẩu được băm trước khi lưu. Mỗi yêu cầu đều được kiểm tra xem dữ liệu có thuộc về bạn không. Không hệ thống nào an toàn tuyệt đối, nên hãy dùng mật khẩu riêng cho app và bật khoá app.",
      },
      {
        heading: "Trẻ em",
        body: `${APP_NAME} không dành cho người dưới 16 tuổi. Nếu bạn biết một em nhỏ đã tạo tài khoản, hãy báo để chúng tôi xoá.`,
      },
      {
        heading: "Khi chính sách thay đổi",
        body: "Chúng tôi sửa ngày cập nhật ở đầu trang. Thay đổi lớn về dữ liệu thu thập hoặc nơi nhận dữ liệu sẽ được báo trước qua email hoặc trong app.",
      },
    ],
  },
  en: {
    title: "Privacy policy",
    intro: `${APP_NAME} helps you keep track of your money. This page explains what the app stores, who receives it and how you can delete it.`,
    sections: [
      {
        heading: "Data we store",
        items: [
          "Account: your email, name, hashed password (we can't read the original), and phone number if you enter one. If you sign in with Google, we receive your email and name from Google.",
          "Your ledger: wallets, transactions, notes, attached photos, categories, budgets, bills, reminders, events, and the names you enter in the debt book.",
          "Logged-in devices: an ID generated by the app, the device type, when it was last used, and a notification token if you turn notifications on.",
          "Language and time zone, so that days are counted correctly and messages arrive in your language.",
          "The notifications we have sent you, so you can look back at them.",
          "Your plan and payments. We never receive or store your card number.",
          "Transactions reported by your bank, if you link one: bank name, amount, time and description.",
        ],
      },
      {
        heading: "Data that stays on your device",
        items: [
          "Your app lock PIN. Fingerprints and face data are handled by your phone and never reach the app.",
          "Bank app notifications the app reads on Android, with your permission. They are not sent to our server; only entries you choose to add are saved, as ordinary transactions. Messages containing one-time codes are ignored.",
        ],
      },
      {
        heading: "How we use it",
        body: "To run the app: syncing your devices, calculating balances and reports, sending the notifications and emails you need, handling your plan, and helping you when you contact us. We don't sell your data or use it for advertising, and the app contains no third-party tracking tools.",
      },
      {
        heading: "Who receives it",
        items: [
          "People you invite to a shared wallet: they see that wallet's transactions and who recorded them, but not your other wallets.",
          "Anthropic (US), only if you agree to use the AI assistant or receipt scanning: receipt photos, your questions and related figures from your ledger. Anthropic may keep this data for up to 30 days. You can turn it off in Settings.",
          "Google, when you sign in with Google or receive push notifications. A notification may include a wallet name and an amount.",
          "SePay, if you link a bank through that service. SePay sends data to us; we don't send your ledger to SePay.",
          "Our hosting and email providers, which store data and deliver messages on our behalf. They may keep technical logs such as IP addresses.",
          "Public authorities, when the law requires it.",
        ],
      },
      {
        heading: "Our staff",
        body: "Authorized staff can see your account details, wallets and payments in order to help you and confirm payments.",
      },
      {
        heading: "How long we keep it, and how to delete it",
        items: [
          "We keep your data while you have an account.",
          "Transactions, wallets, budgets and categories you delete disappear from the app. The server keeps a copy marked as deleted, so your other devices remove it too, until you delete your account.",
          "You can delete your account in the app or on the web, under Account. Your account, wallets, transactions and related data are removed from the live database immediately, and attached photos within about a day. This can't be undone.",
          "Entries you recorded in someone else's wallet stay in that wallet.",
        ],
      },
      {
        heading: "Your rights",
        body: "You can view, correct, export (CSV or Excel) and delete your data in the app, and withdraw your consent to AI features at any time. Write to us with questions or requests the app doesn't cover. You may also complain to the data protection authority where you live.",
      },
      {
        heading: "Security",
        body: "Passwords are hashed before they are stored, and every request is checked to make sure the data belongs to you. No system is completely secure, so use a password you don't use elsewhere and turn on the app lock.",
      },
      {
        heading: "Children",
        body: `${APP_NAME} is not intended for anyone under 16. If you know that a child has created an account, tell us and we will delete it.`,
      },
      {
        heading: "Changes to this policy",
        body: "We will update the date at the top of this page. We will announce major changes to what we collect or who receives it in advance, by email or in the app.",
      },
    ],
  },
}
