import 'package:flutter/material.dart';

/// Mở [builder] dưới dạng bottom sheet cao gần hết màn hình (chỉ chừa thanh trạng
/// thái), bo góc trên — kiểu trình bày dùng chung cho **mọi** form tạo/sửa trong app
/// (ví, ngân sách, giao dịch định kỳ, nhắc nhở, hồ sơ, đổi mật khẩu, chuyển tiền, điều
/// chỉnh số dư...), thay cho `Navigator.push` kiểu trang thường.
///
/// Nhân bản đúng cách `AddTransactionSheet`
/// (`features/transaction/presentation/pages/add_transaction_page.dart`) đã làm từ
/// trước — gom về một chỗ để mọi form trông và cư xử giống nhau, thay vì mỗi form tự
/// vẽ lại `Container` bo góc của riêng nó.
///
/// [builder] thường là một trang có sẵn `Scaffold`/`AppBar` riêng (`BudgetFormPage`,
/// `TransferPage`...) — nút back mặc định của `AppBar` gọi `Navigator.pop`, và điều đó
/// tự nhiên đóng đúng sheet này, không cần sửa gì thêm ở trang đó.
///
/// `isDismissible: false` và `enableDrag: false`: form đang có dữ liệu người dùng gõ
/// dở, vuốt xuống hay chạm ra ngoài để đóng nhầm sẽ mất trắng — phải bấm nút back/huỷ
/// tường minh trong chính form.
Future<T?> showFullScreenSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    backgroundColor: Colors.transparent,
    showDragHandle: false,
    builder: (sheetContext) => _FullScreenSheetBody(builder: builder),
  );
}

/// Chiều cao của bảng trượt cao hết màn hình, chừa lại thanh trạng thái.
///
/// Lấy khoảng chừa thẳng từ [View]: `showModalBottomSheet` xoá phần chừa trên cùng khỏi
/// MediaQuery của nội dung bên trong, đọc từ đó luôn ra 0 và bảng trượt đè lên giờ/pin.
/// Trên web không có thanh trạng thái nên không thấy được lỗi này.
double fullScreenSheetHeight(BuildContext context) =>
    MediaQuery.sizeOf(context).height -
    MediaQueryData.fromView(View.of(context)).viewPadding.top;

class _FullScreenSheetBody extends StatelessWidget {
  final WidgetBuilder builder;

  const _FullScreenSheetBody({required this.builder});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: SizedBox(
        // Cao hết màn hình, chỉ chừa thanh trạng thái để bo góc trên còn nhìn thấy
        // được — giống hệt AddTransactionSheet.
        height: fullScreenSheetHeight(context),
        child: Builder(builder: builder),
      ),
    );
  }
}
