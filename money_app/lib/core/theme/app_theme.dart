import 'package:flutter/material.dart';

/// Bảng màu của app, đổi theo giao diện sáng/tối.
///
/// Các màu phụ thuộc giao diện là getter chứ không phải hằng số, để mọi màn đọc cùng một
/// tên mà ra đúng màu đang dùng. Vì vậy không đặt được chúng trong biểu thức `const`.
/// Đổi giao diện xong phải dựng lại cả cây widget — xem `MoneyApp`.
class AppTheme {
  AppTheme._();

  static Brightness _brightness = Brightness.light;

  static Brightness get brightness => _brightness;
  static bool get isDark => _brightness == Brightness.dark;

  static void apply(Brightness brightness) => _brightness = brightness;

  static Color _pick(int light, int dark) => Color(isDark ? dark : light);

  // Bản tối sáng hơn một chút: #6366F1 trên nền thẻ tối chỉ đạt tương phản ~3:1, chữ
  // nhỏ như "Xem tất cả" đọc không nổi.
  static Color get primaryColor => _pick(0xFF6366F1, 0xFF7C82F6);
  static const Color secondaryColor = Color(0xFF8B5CF6);
  /// Cùng tông với màu cột biểu đồ nhưng đậm hơn, vì chủ yếu dùng cho chữ.
  static Color get successColor => _pick(0xFF23917B, 0xFF4DBBA2);
  static Color get errorColor => _pick(0xFFDE5050, 0xFFF08585);

  /// Màu cột trong biểu đồ thu, chi: mảng màu lớn mà dùng [successColor], [errorColor] thì chói.
  /// Hai màu cố ý lệch nhau về độ sáng để người mù màu đỏ–xanh vẫn phân biệt được.
  static const Color chartIncome = Color(0xFF2F9E88);
  static const Color chartExpense = Color(0xFFF29A94);

  static const Color warningColor = Color(0xFFF59E0B);

  static Color get backgroundColor => _pick(0xFFF3F5FA, 0xFF0F172A);

  /// Nền thẻ, bảng trượt.
  static Color get cardColor => _pick(0xFFFFFFFF, 0xFF1E293B);

  /// Nền ô nhập, dải chọn tab, vạch ngăn giữa các dòng.
  static Color get subtleColor => _pick(0xFFF1F5F9, 0xFF2B3950);

  /// Nền dải tab và nút phụ: đậm hơn cả nền trang lẫn nền thẻ nên đặt ở đâu cũng thấy.
  static Color get trackColor => _pick(0xFFE2E7F0, 0xFF334259);

  /// Nền nút xoá. [errorColor] ở giao diện tối sáng quá, chữ trắng đặt lên không đọc được.
  static const Color dangerButtonColor = Color(0xFFD64545);

  /// Viền thẻ và phần chưa chạy của thanh tiến độ.
  static Color get borderColor => _pick(0xFFE2E8F0, 0xFF3B4A61);

  static Color get textPrimary => _pick(0xFF1E293B, 0xFFF1F5F9);
  static Color get textSecondary => _pick(0xFF5B6980, 0xFF9FB0C7);

  /// Làm sáng các màu icon đậm (tím, chàm...) khi nền tối, không thì chìm vào nền thẻ.
  static Color onSurface(Color color) =>
      isDark ? Color.lerp(color, Colors.white, 0.35)! : color;

  /// Thẻ tổng số dư: nền đậm hơn màu chính một bậc để chữ trắng đọc rõ.
  static BoxDecoration get heroDecoration => BoxDecoration(
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
        ),
        borderRadius: BorderRadius.circular(24),
      );

  /// Khung thẻ duy nhất của app: không viền, không bóng. Thẻ trong app dùng `AppCard`, vì nền vẽ bằng Container
  /// che mất màu lúc chạm.
  static BoxDecoration get cardDecoration =>
      BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(cardRadius));

  static const double cardRadius = 16;
  static const double buttonRadius = 12;

  /// Thanh nút ghim ở đáy màn hình.
  static BoxDecoration get bottomBarDecoration => BoxDecoration(
        color: cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      );

  static ThemeData get theme {
    const buttonText = TextStyle(fontFamily: 'Roboto', fontSize: 15, fontWeight: FontWeight.w600);
    final buttonShape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(buttonRadius));
    const buttonPadding = EdgeInsets.symmetric(horizontal: 24, vertical: 14);

    OutlineInputBorder inputBorder(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: _brightness,
      // Một khai báo ở đây là mọi Text trong app đổi theo; các chỗ đặt TextStyle riêng
      // chỉ chỉnh cỡ/độ đậm nên vẫn kế thừa font này.
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: _brightness,
        primary: primaryColor,
        onPrimary: Colors.white,
        secondary: secondaryColor,
        surface: backgroundColor,
        error: errorColor,
      ),
      scaffoldBackgroundColor: backgroundColor,
      // Mặc định là xám đậm, chạm vào thẻ trắng trông như bị bẩn.
      splashColor: primaryColor.withValues(alpha: isDark ? 0.18 : 0.1),
      highlightColor: primaryColor.withValues(alpha: isDark ? 0.18 : 0.15),
      appBarTheme: AppBarTheme(
        // Liền với nền trang: Tổng quan và Sổ giao dịch không có thanh tiêu đề, để thanh trắng
        // là đổi tab thấy đầu màn hình nhấp nháy.
        backgroundColor: backgroundColor,
        foregroundColor: textPrimary,
        elevation: 0,
        // Mặc định của Material 3 là ám thêm màu lên thanh tiêu đề khi nội dung cuộn bên dưới.
        scrolledUnderElevation: 0,
        centerTitle: true,
        // Nút có nền mà sát mép màn hình thì trông như bị cắt.
        actionsPadding: const EdgeInsetsDirectional.only(end: 8),
        titleTextStyle: TextStyle(
          fontFamily: 'Roboto',
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
      ),
      // Không khai thì Material 3 tự pha nền hộp thoại và bảng trượt từ màu chủ đạo, ra
      // sắc khác hẳn nền thẻ của app.
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: TextStyle(
          fontFamily: 'Roboto',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        contentTextStyle: TextStyle(
          fontFamily: 'Roboto',
          fontSize: 14,
          height: 1.4,
          color: textSecondary,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        showDragHandle: true,
        dragHandleColor: borderColor,
        dragHandleSize: const Size(40, 4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        highlightElevation: 4,
        extendedTextStyle: buttonText,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cardRadius)),
      ),
      dividerTheme: DividerThemeData(color: subtleColor, thickness: 1),
      popupMenuTheme: PopupMenuThemeData(color: cardColor),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: textSecondary.withValues(alpha: 0.1),
          disabledForegroundColor: textSecondary,
          elevation: 0,
          padding: buttonPadding,
          textStyle: buttonText,
          shape: buttonShape,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: textSecondary.withValues(alpha: 0.1),
          disabledForegroundColor: textSecondary,
          padding: buttonPadding,
          textStyle: buttonText,
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          side: BorderSide(color: primaryColor.withValues(alpha: 0.5)),
          padding: buttonPadding,
          textStyle: buttonText,
          shape: buttonShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          backgroundColor: primaryColor.withValues(alpha: isDark ? 0.18 : 0.1),
          disabledBackgroundColor: textSecondary.withValues(alpha: 0.1),
          disabledForegroundColor: textSecondary,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          textStyle: buttonText.copyWith(fontSize: 14),
          shape: buttonShape,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        border: inputBorder(borderColor),
        enabledBorder: inputBorder(borderColor),
        focusedBorder: inputBorder(primaryColor, 2),
        errorBorder: inputBorder(errorColor),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
