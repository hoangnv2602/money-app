import 'app_text.dart';
import 'translated_names.dart';

/// Danh mục, gói và loại tiền có sẵn do server cấp bằng tiếng Việt, và tên tiếng Việt đó còn là khoá để ghi nhanh, nhập file
/// và sổ nợ tìm đúng danh mục. Vì vậy chỉ dịch lúc **hiện ra**, không đổi dữ liệu đã lưu.
/// Tên không có trong bảng (người dùng tự đặt) thì giữ nguyên.
String systemName(String name) =>
    appText.localeName == 'vi' ? name : _translated(_categories[name]) ?? name;

/// [key] là tên tiếng Anh, hoặc mã loại tiền.
String? _translated(String? key) =>
    translatedNames[appText.localeName.replaceAll('_', '-')]?[key] ?? key;

/// Tên tiếng Anh, không phụ thuộc ngôn ngữ đang chọn. Null với danh mục người dùng tự đặt.
String? englishCategoryName(String name) => _categories[name];

String currencyName(String code, String serverName) =>
    appText.localeName == 'vi'
        ? serverName
        : translatedNames[appText.localeName.replaceAll('_', '-')]?[code] ?? _currencies[code] ?? serverName;

const _categories = {
  'Lương': 'Salary',
  'Thu nhập khác': 'Other income',
  'Thưởng': 'Bonus',
  'Ăn sáng': 'Breakfast',
  'Ăn uống': 'Food & drinks',
  'Con cái': 'Kids',
  'Đầu tư': 'Investments',
  'Đi chợ': 'Groceries',
  'Di chuyển': 'Transport',
  'Giải trí': 'Entertainment',
  'Giáo dục': 'Education',
  'Hoá đơn & Tiện ích': 'Bills & utilities',
  'Mua sắm': 'Shopping',
  'Nhà cửa': 'Housing',
  'Sức khoẻ': 'Health',
  'Đi vay': 'Borrowed',
  'Thu nợ': 'Debt collected',
  'Vay mượn': 'Borrowing',
  'Cho vay': 'Lent',
  'Trả nợ': 'Debt repaid',
  'Ăn trưa': 'Lunch',
  'Ăn tối': 'Dinner',
  'Cà phê': 'Coffee',
  'Nhà hàng': 'Restaurants',
  'Hoá đơn điện': 'Electricity bill',
  'Hoá đơn nước': 'Water bill',
  'Hoá đơn điện thoại': 'Phone bill',
  'Hoá đơn internet': 'Internet bill',
  'Hoá đơn gas': 'Gas bill',
  'Hoá đơn TV': 'TV bill',
  'Thuê nhà': 'Rent',
  'Trả góp': 'Installments',
  'Xăng dầu': 'Fuel',
  'Gửi xe': 'Parking',
  'Bảo dưỡng xe': 'Vehicle maintenance',
  'Taxi': 'Taxi',
  'Mua xe': 'Vehicle purchase',
  'Quần áo': 'Clothing',
  'Giày dép': 'Footwear',
  'Phụ kiện': 'Accessories',
  'Làm đẹp': 'Beauty',
  'Đồ dùng cá nhân': 'Personal items',
  'Đồ gia dụng': 'Household appliances',
  'Mua sắm đồ đạc': 'Furniture',
  'Thiết bị điện tử': 'Electronics',
  'Khám chữa bệnh': 'Medical care',
  'Thuốc': 'Medicine',
  'Chăm sóc cá nhân': 'Personal care',
  'Thể thao': 'Sports',
  'Phim ảnh': 'Movies',
  'Trò chơi': 'Games',
  'Du lịch': 'Travel',
  'Tiệc tùng': 'Parties',
  'Bạn bè & Người yêu': 'Friends & partner',
  'Giao lưu, quan hệ': 'Socializing',
  'Sách': 'Books',
  'Học phí': 'Tuition',
  'Gia đình': 'Family',
  'Dịch vụ gia đình': 'Home services',
  'Sửa chữa nhà cửa': 'Home repairs',
  'Vật nuôi': 'Pets',
  'Về quê': 'Hometown visits',
  'Quà tặng & Quyên góp': 'Gifts & donations',
  'Biếu tặng': 'Gifts given',
  'Từ thiện': 'Charity',
  'Hiếu hỉ': 'Family occasions',
  'Cưới hỏi': 'Weddings',
  'Tang lễ': 'Funerals',
  'Nội ngoại': 'Parents & in-laws',
  'Thăm hỏi': 'Visiting gifts',
  'Tết': 'New Year holidays',
  'Bảo hiểm': 'Insurance',
  'Kinh doanh': 'Business',
  'Công ty': 'Work expenses',
  'Chi phí': 'Fees & charges',
  'Rút tiền': 'Cash withdrawal',
  'Các chi phí khác': 'Other expenses',
  'Thu lãi': 'Interest earned',
  'Được tặng': 'Gifts received',
  'Bán đồ': 'Selling items',
  'Đầu tư tài chính': 'Investment income',
  // Tên nhóm.
  'Thu nhập': 'Income',
  'Chi tiêu thiết yếu': 'Essentials',
  'Chi tiêu cá nhân': 'Personal',
  'Vay/Nợ': 'Debts & loans',
  // Gói.
  'Premium tháng': 'Premium monthly',
  'Premium năm': 'Premium yearly',
  'Liên kết ngân hàng': 'Bank linking',
  'Không giới hạn ví và ngân sách': 'Unlimited wallets and budgets',
  'Tiết kiệm 2 tháng so với gói tháng': 'Two months free compared with monthly',
  'Mở khoá liên kết tài khoản ngân hàng vào ví': 'Link bank accounts to your wallets',
};

const _currencies = {
  'VND': 'Vietnamese dong',
  'USD': 'US dollar',
  'EUR': 'Euro',
  'GBP': 'British pound',
  'JPY': 'Japanese yen',
  'KRW': 'South Korean won',
  'CNY': 'Chinese yuan',
  'TWD': 'New Taiwan dollar',
  'HKD': 'Hong Kong dollar',
  'SGD': 'Singapore dollar',
  'THB': 'Thai baht',
  'MYR': 'Malaysian ringgit',
  'IDR': 'Indonesian rupiah',
  'PHP': 'Philippine peso',
  'INR': 'Indian rupee',
  'AUD': 'Australian dollar',
  'NZD': 'New Zealand dollar',
  'CAD': 'Canadian dollar',
  'CHF': 'Swiss franc',
  'SEK': 'Swedish krona',
  'NOK': 'Norwegian krone',
  'DKK': 'Danish krone',
  'PLN': 'Polish zloty',
  'CZK': 'Czech koruna',
  'TRY': 'Turkish lira',
  'AED': 'UAE dirham',
  'SAR': 'Saudi riyal',
  'ZAR': 'South African rand',
  'BRL': 'Brazilian real',
  'MXN': 'Mexican peso',
  'RUB': 'Russian ruble',
  'UAH': 'Ukrainian hryvnia',
  'HUF': 'Hungarian forint',
  'RON': 'Romanian leu',
  'RSD': 'Serbian dinar',
  'ILS': 'Israeli shekel',
  'EGP': 'Egyptian pound',
  'ARS': 'Argentine peso',
  'CLP': 'Chilean peso',
  'COP': 'Colombian peso',
  'PEN': 'Peruvian sol',
};

/// Nhóm mặc định cho danh mục người dùng tự tạo.
const personalGroupName = 'Chi tiêu cá nhân';

/// Nhóm icon trùng tên danh mục có sẵn thì dùng luôn bản dịch của danh mục đó.
const iconGroupNames = {
  'food': 'Ăn uống',
  'shopping': 'Mua sắm',
  'bills': 'Nhà cửa',
  'transport': 'Di chuyển',
  'health': 'Sức khoẻ',
  'fun': 'Giải trí',
};
