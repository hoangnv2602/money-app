---
name: money-correctness
description: Rà các lỗi tính tiền âm thầm của app này — cộng nhầm loại tiền, tính cả giao dịch tương lai, bỏ sót bản ghi xoá mềm, cộng hai vế của giao dịch chuyển ví. Dùng khi viết hoặc sửa bất kỳ query nào cộng/trừ tiền, và khi người dùng báo "số liệu không đúng".
---

# Rà lỗi tính tiền

Lỗi tiền ở app này **không làm crash** — nó chỉ ra một con số sai trông có vẻ hợp lý. Người dùng là
người phát hiện, và đó là kiểu lỗi tệ nhất. Trước khi viết xong bất kỳ query nào cộng tiền, soát đủ
sáu mục dưới đây.

## 1. Lọc theo loại tiền

Ví USD và ví VND tồn tại song song, **app không có tỷ giá**. Mọi phép cộng phải lọc `Currency` trước.

> Đã xảy ra: 40 USD bị cộng thẳng vào ngân sách VND thành `10.235.040`.

Bảng nào tổng hợp tiền thì bản thân nó phải có cột `Currency` (như `Budget`) — không thì không có cách
nào biết đang cộng cái gì.

## 2. Loại giao dịch tương lai ra khỏi "đã chi"

Ghi trước giao dịch tháng sau là chuyện thường. Query tính số đã tiêu phải có `TransactionDate <= now`.

> Đã xảy ra: ngân sách hiện đã chi `12.735.000` trong khi thực tế mới tiêu `10.235.000`.

Ngược lại, màn hình "giao dịch tương lai" thì **cần** những bản ghi đó — đừng lọc nhầm chiều.

## 3. Bỏ qua bản ghi đã xoá mềm

`DeletedAt` + global query filter lo phần lớn, nhưng `IgnoreQueryFilters()` và SQL thô thì không. Rà lại
mọi query viết tay.

## 4. Giao dịch chuyển ví có hai vế

Một lần chuyển tiền sinh **hai** bản ghi (`TransferOut` + `TransferIn`) chung `TransferGroupId`. Cộng
cả hai vào "tổng chi" là đếm đúp và bịa ra khoản chi không có thật. Xoá cũng phải xoá cả hai vế.

Số dư ví thì dùng `BalanceSign()` của từng loại, đừng tự đoán dấu.

## 5. Số dư là số tính ra, không phải số lưu sẵn

`Số dư ví = InitialBalance + tổng phát sinh tới hết hôm nay`. Không tạo cột `Balance` cập nhật dần — nó sẽ lệch ngay
lần sửa hoặc xoá giao dịch đầu tiên. Tiến độ mục tiêu tiết kiệm cũng lấy từ số dư ví theo đúng lý do này.

## 6. Ngân sách danh mục cha gồm cả danh mục con

"Đã chi" của ngân sách "Ăn uống" tính cả khoản ghi vào "Ăn trưa", "Đi chợ". Hệ quả: ngân sách cha và
ngân sách con **không được cộng hạn mức với nhau** (`BudgetOverview.summable`), không thì một khoản chi
bị đếm hai lần.

Báo cáo và "Chi tiêu nhiều nhất" cũng gộp danh mục con vào cha (`GetTopSpendingAsync` bên API,
`FinanceCalculator.categoryBreakdown` và `HomeLocalDataSource` bên app). Từ một dòng đã gộp mở danh sách
giao dịch thì phải lọc theo cả id danh mục con, không thì danh sách thiếu tiền so với con số vừa bấm.

## Cách kiểm chứng

Không tin vào việc "code trông đúng". Chạy skill `verify-api` rồi **tự cộng tay** từ dữ liệu demo và so
với số API trả về. Dữ liệu demo cố ý có sẵn ví USD, giao dịch tương lai và một cặp chuyển ví — chính là
để bẫy đủ bốn lỗi trên.
