import { APP_NAME } from "@/configs/constants"
import type { LegalText } from "./document"

/** App cũng mở trang này, mà hai cửa hàng cấm app chỉ sang cách mua khác: đừng viết ở đây là mua được trên web. */
export const TERMS: LegalText = {
  vi: {
    title: "Điều khoản sử dụng",
    intro: `Khi tạo tài khoản hoặc dùng ${APP_NAME}, bạn đồng ý với các điều dưới đây.`,
    sections: [
      {
        heading: `${APP_NAME} là gì`,
        body: "Một công cụ ghi chép và theo dõi chi tiêu cá nhân. App không giữ tiền, không chuyển tiền, không phải ngân hàng và không tư vấn tài chính, thuế hay đầu tư.",
      },
      {
        heading: "Tài khoản của bạn",
        items: [
          "Bạn cần đủ 16 tuổi và dùng email của chính mình.",
          "Bạn giữ kín mật khẩu và chịu trách nhiệm về việc dùng tài khoản. Thấy có người lạ đăng nhập, hãy đổi mật khẩu và đăng xuất thiết bị đó trong mục Tài khoản.",
        ],
      },
      {
        heading: "Dữ liệu bạn nhập",
        items: [
          "Dữ liệu là của bạn. Bạn cho phép chúng tôi lưu và xử lý chỉ để app hoạt động, như nêu trong Chính sách bảo mật.",
          "Khi chia sẻ ví, người được mời xem được ví đó, và ghi được giao dịch nếu bạn cho quyền. Hãy chỉ mời người bạn tin.",
          "Khi ghi tên người khác vào sổ nợ, bạn chịu trách nhiệm về việc được phép lưu thông tin đó.",
        ],
      },
      {
        heading: "Số liệu chỉ để tham khảo",
        body: "Báo cáo dựa trên những gì bạn nhập. Tỉ giá, kết quả quét hoá đơn, câu trả lời của trợ lý AI và khoản đọc từ ngân hàng có thể sai hoặc thiếu. Hãy kiểm tra lại với ngân hàng hoặc giấy tờ gốc trước khi quyết định việc quan trọng.",
      },
      {
        heading: "Gói trả phí",
        items: [
          "Giá, thời hạn và quyền lợi của gói hiện ra trước khi bạn trả tiền.",
          "Gói mua qua App Store hoặc Google Play theo quy định thanh toán, gia hạn và hoàn tiền của cửa hàng đó.",
          "Hết hạn gói, bạn vẫn xem được dữ liệu đã ghi; các giới hạn của gói miễn phí áp dụng trở lại.",
          "Nếu đã trả tiền mà gói không mở hoặc không dùng được, hãy liên hệ để chúng tôi xử lý hoặc hoàn tiền. Quyền của người tiêu dùng theo luật nơi bạn sống vẫn giữ nguyên.",
        ],
      },
      {
        heading: "Những việc không được làm",
        body: "Không xâm nhập tài khoản người khác, không dò tìm lỗ hổng khi chưa được phép, không gửi yêu cầu tự động làm quá tải hệ thống, không dùng app cho việc trái pháp luật.",
      },
      {
        heading: "Ngừng sử dụng",
        body: "Bạn xoá tài khoản bất cứ lúc nào. Chúng tôi có thể khoá tài khoản vi phạm điều khoản này. Nếu ngừng dịch vụ, chúng tôi sẽ báo trước để bạn kịp xuất dữ liệu.",
      },
      {
        heading: "Trách nhiệm",
        body: "Chúng tôi cố gắng giữ app chạy ổn định nhưng không cam kết app không bao giờ lỗi hoặc gián đoạn. Trong phạm vi luật cho phép, chúng tôi không chịu trách nhiệm về thiệt hại gián tiếp phát sinh từ việc dùng app. Điều này không loại bỏ trách nhiệm mà luật không cho phép loại bỏ.",
      },
      {
        heading: "Thay đổi và luật áp dụng",
        body: "Thay đổi quan trọng sẽ được báo trước qua email hoặc trong app. Điều khoản này theo luật Việt Nam, và không làm mất quyền bảo vệ người tiêu dùng bắt buộc ở nơi bạn sống.",
      },
    ],
  },
  en: {
    title: "Terms of use",
    intro: `By creating an account or using ${APP_NAME}, you agree to the terms below.`,
    sections: [
      {
        heading: `What ${APP_NAME} is`,
        body: "A tool for recording and tracking personal spending. It doesn't hold or transfer money, is not a bank, and doesn't give financial, tax or investment advice.",
      },
      {
        heading: "Your account",
        items: [
          "You must be at least 16 and use your own email address.",
          "Keep your password private. You are responsible for how your account is used. If you see a device you don't recognize, change your password and log that device out under Account.",
        ],
      },
      {
        heading: "The data you enter",
        items: [
          "Your data is yours. You allow us to store and process it only to run the app, as described in the Privacy policy.",
          "When you share a wallet, the people you invite can see it, and can add transactions if you let them. Only invite people you trust.",
          "If you enter other people's names in the debt book, you are responsible for being allowed to keep that information.",
        ],
      },
      {
        heading: "Figures are for reference only",
        body: "Reports are based on what you enter. Exchange rates, scanned receipts, AI answers and entries read from your bank can be wrong or incomplete. Check with your bank or the original documents before making important decisions.",
      },
      {
        heading: "Paid plans",
        items: [
          "The price, duration and benefits of a plan are shown before you pay.",
          "Plans bought through the App Store or Google Play follow that store's payment, renewal and refund rules.",
          "When a plan ends, you can still see everything you recorded; the limits of the free plan apply again.",
          "If you paid and the plan doesn't start or doesn't work, contact us and we will fix it or refund you. Your consumer rights under local law are not affected.",
        ],
      },
      {
        heading: "What you may not do",
        body: "Don't access other people's accounts, probe for vulnerabilities without permission, overload the service with automated requests, or use the app for anything illegal.",
      },
      {
        heading: "Ending your use",
        body: "You can delete your account at any time. We may suspend accounts that break these terms. If we shut the service down, we will give you notice so you can export your data.",
      },
      {
        heading: "Liability",
        body: "We work to keep the app running but can't promise it will never fail or be interrupted. To the extent the law allows, we are not liable for indirect losses arising from use of the app. This does not exclude any liability that the law doesn't allow us to exclude.",
      },
      {
        heading: "Changes and governing law",
        body: "We will announce important changes in advance, by email or in the app. These terms are governed by the laws of Vietnam, without taking away mandatory consumer protection where you live.",
      },
    ],
  },
}
