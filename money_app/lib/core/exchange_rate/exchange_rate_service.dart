import '../network/api_service.dart';

/// Tỉ giá quy đổi — chỉ để gợi ý số tiền lúc nhập liệu (xem [showCurrencyConverterSheet]
/// ở `core/widgets/currency_converter_sheet.dart`).
///
/// Không dùng để tính lại số dư hay tổng đã lưu: app không có tỷ giá cho các phép tính
/// đó — mọi phép cộng vẫn phải lọc theo `Currency` trước như quy định ở CLAUDE.md.
class ExchangeRateService {
  final ApiService _apiService;

  ExchangeRateService(this._apiService);

  Future<double> getRate(String from, String to) async {
    final response = await _apiService.get(
      '/exchange-rates',
      queryParameters: {'from': from, 'to': to},
    );
    final data = response.data as Map<String, dynamic>;
    return (data['rate'] as num).toDouble();
  }
}
