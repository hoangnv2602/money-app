import '../../../../core/utils/vietnamese_text.dart';
import '../entities/bank_item.dart';
import '../entities/bank_notification.dart';

/// Đọc thông báo biến động số dư thành một khoản tiền vào/ra. Hàm thuần, chạy ngay trên máy.
///
/// Thà bỏ sót còn hơn đọc sai: không chắc là tiền đã vào hay đã ra thì trả null.
class BankNotificationParser {
  const BankNotificationParser._();

  /// Phải khớp `BANKS` trong `BankNotificationService.kt`.
  static const bankNames = {
    'com.VCB': 'Vietcombank',
    'com.vietinbank.ipay': 'VietinBank',
    'com.vnpay.bidv': 'BIDV',
    'com.vnpay.Agribank3g': 'Agribank',
    'vn.com.techcombank.bb.app': 'Techcombank',
    'com.mbmobile': 'MB Bank',
    'mobile.acb.com.vn': 'ACB',
    'com.vnpay.vpbankonline': 'VPBank',
    'com.tpb.mb.gprsandroid': 'TPBank',
    'com.vib.myvib2': 'VIB',
    'com.sacombank.ewallet': 'Sacombank',
    'ops.namabank.com.vn': 'Nam A Bank',
    'com.mservice.momotransfer': 'MoMo',
    'vn.com.vng.zalopay': 'Zalopay',
    'com.bplus.vtpay': 'Viettel Money',
  };

  static const _number = r'(\d{1,3}(?:[.,]\d{3})+(?:[.,]\d{1,2})?|\d+)(?![\d.,]*\d)';
  static const _currency = r'(?:vnd|d)(?![a-z])';

  static final _otp = RegExp(r'\botp\b|ma xac thuc|ma xac nhan|ma giao dich dien tu');
  static final _failed = RegExp(r'that bai|khong thanh cong|bi tu choi');

  /// Số dư cũng là một số tiền, và "TK VCB 0011..." đứng ngay sau chữ "Số dư".
  static final _balance = RegExp(
    r'(?:\bso du\b|\bsd\b|\bsdc\b|kha dung|balance)[^\d+\-\n|;]{0,30}[+-]?\s*(?:vnd\s*)?[\d.,]*\d(?:\s*' '$_currency)?',
  );

  static final _signed =
      RegExp(r'(?<![\w.])([+-])\s*(vnd\s*)?' '$_number' r'\s*(' '$_currency' r')?\s*([a-z]{3}\b)?');
  static final _unsigned = RegExp('(?<![\\w.])$_number\\s*$_currency');

  static final _income =
      RegExp(r'nhan duoc|nhan tien|da nhan|vua nhan|cong tien|hoan tien|ghi co|tien vao');
  static final _expense = RegExp(
      r'thanh toan thanh cong|da thanh toan|chuyen tien thanh cong|da chuyen|tru tien|rut tien|ghi no|tien ra|giao dich thanh cong');

  /// Quảng cáo và lời nhắc cũng có số tiền, nhưng chưa có đồng nào đổi chủ.
  static final _notMoney = RegExp(
      r'voucher|khuyen mai|uu dai|giam gia|qua tang|co hoi|nhan ngay|den han|sap den|nhac ban|yeu cau|moi ban|trung thuong|hoan toi|hoan den');

  static final _content =
      RegExp(r'(?:nội dung|noi dung|\bND)\s*[:\-]\s*(.+)', caseSensitive: false, dotAll: true);

  static BankItem? parse(BankNotification notification) {
    final bank = bankNames[notification.packageName];
    if (bank == null) return null;

    final original = '${notification.title}\n${notification.text}';
    final text = VietnameseText.fold(original);
    if (_otp.hasMatch(text) || _failed.hasMatch(text)) return null;

    final read = _readSigned(text.replaceAll(_balance, ' ')) ??
        _readUnsigned(text.replaceAll(_balance, ' '));
    if (read == null || read.amount <= 0) return null;

    final content = _content.firstMatch(notification.text)?.group(1) ?? notification.text;
    return BankItem(
      id: notification.id,
      source: BankItemSource.notification,
      bankName: bank,
      isIncome: read.isIncome,
      amount: read.amount,
      occurredAt: notification.postedAt,
      content: content.replaceAll(RegExp(r'\s+'), ' ').trim(),
      notificationIds: [notification.id],
    );
  }

  static ({bool isIncome, double amount})? _readSigned(String text) {
    for (final match in _signed.allMatches(text)) {
      final number = match.group(3)!;
      final hasCurrency = match.group(2) != null || match.group(4) != null;
      // "-12-2026" cũng là dấu trừ đi với số; số tiền thì phải có dấu ngăn nghìn hoặc đơn vị.
      if (!hasCurrency && !number.contains(RegExp('[.,]'))) continue;
      if (!hasCurrency && const {'usd', 'eur', 'jpy', 'gbp', 'aud'}.contains(match.group(5))) {
        return null;
      }
      return (isIncome: match.group(1) == '+', amount: _amount(number));
    }
    return null;
  }

  static ({bool isIncome, double amount})? _readUnsigned(String text) {
    if (_notMoney.hasMatch(text)) return null;
    final number = _unsigned.firstMatch(text)?.group(1);
    if (number == null) return null;

    final income = _income.firstMatch(text)?.start;
    final expense = _expense.firstMatch(text)?.start;
    if (income == null && expense == null) return null;
    return (
      isIncome: income != null && (expense == null || income < expense),
      amount: _amount(number),
    );
  }

  static double _amount(String number) => double.parse(
        number.replaceFirst(RegExp(r'[.,]\d{1,2}$'), '').replaceAll(RegExp('[.,]'), ''),
      );
}
