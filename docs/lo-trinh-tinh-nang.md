# Lộ trình tính năng theo MoneyLover

Đối chiếu với tài liệu "How to" của MoneyLover. Chỉ làm giống **tính năng**; giao diện giữ theo app hiện tại.

## Đã có

- Ví, mục tiêu tiết kiệm, ví không tính vào tổng, chuyển tiền, điều chỉnh số dư, chia sẻ ví
- Giao dịch: thêm, sửa, sao chép, xoá nhiều, tìm kiếm, ghi nhanh, quy đổi tiền khi nhập
- Ngân sách theo kỳ, tự lặp, cảnh báo; sổ nợ; giao dịch định kỳ; nhắc nhở
- Báo cáo theo kỳ, theo nhóm; xuất CSV; nhập từ CSV/Excel; khoá app
- **Đợt 1:** sự kiện, chế độ du lịch, không tính vào báo cáo, phí chuyển tiền, gợi ý danh mục
- **Đợt 2:** thẻ tín dụng (hạn mức, ngày sao kê, ngày trả nợ, báo trước 5 ngày), lưu trữ và sắp xếp ví, gộp danh mục,
  bật/tắt danh mục theo từng ví, sắp danh mục theo tên hoặc tần suất
- **Đợt 3:** ảnh đính kèm, tìm nâng cao, xem theo lịch, số dư cuối ngày, xem theo danh mục, sao chép có chọn ngày
- **Đợt 4:** ngân sách nhiều danh mục, ngân sách "các danh mục còn lại", danh sách đã kết thúc, báo khi đạt 75%, ngày bắt đầu
  tháng tuỳ chọn, trung bình 3 tháng, báo cáo theo người ghi của ví chung
- **Đợt 5:** hoá đơn (nhắc trả, trả bằng một giao dịch, bỏ qua kỳ), xuất CSV/Excel theo ví, thời gian và loại,
  widget màn hình chính

## Bản web

Đã có thêm: sự kiện, hoá đơn, lịch giao dịch, tìm nâng cao, sổ nợ, mục tiêu, nhắc nhở, giao dịch định kỳ, chia sẻ ví,
nhập và xuất file, chế độ du lịch, ngày bắt đầu tháng, đăng ký, quên và đổi mật khẩu, quản lý tài khoản và thiết bị, thêm bỏ
ảnh, điều chỉnh số dư, mã QR khi chuyển khoản mua gói, báo cáo theo
tháng/quý/năm/khoảng tự chọn, báo cáo từng danh mục, gộp và sắp xếp danh mục, bật/tắt danh mục theo ví,
sao chép và xoá nhiều giao dịch, phí chuyển tiền, quy đổi tiền khi nhập, gợi ý danh mục, sắp xếp ví, ghi nhanh.

## Đợt 6: AI và ngân hàng

| Tính năng | App | Web | Cần gì mới chạy |
|---|---|---|---|
| Quét hoá đơn | có | có | `Ai__ApiKey` ở máy chủ, gói Premium, người dùng đồng ý |
| Trợ lý AI | có | có | như trên |
| Liên kết ngân hàng | có | có | gói Premium, tài khoản SePay của người dùng, API có địa chỉ công khai |
| Đọc thông báo ngân hàng | chỉ Android | không | quyền đọc thông báo; phải khai báo với Google Play |

iPhone không cho app đọc thông báo của app khác, nên ở đó chỉ có cách liên kết.
