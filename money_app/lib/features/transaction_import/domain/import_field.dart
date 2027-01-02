/// Những thông tin nhận từ file. Tên cột so sau khi bỏ dấu, xếp từ rõ nghĩa nhất.
enum ImportField {
  date(['ngay giao dich', 'ngay', 'ngay thang', 'date', 'transaction date', 'thoi gian', 'time']),
  amount(['so tien', 'amount', 'gia tri', 'value', 'tien', 'money']),
  moneyIn(['so tien thu', 'tien vao', 'khoan thu', 'thu', 'ghi co', 'income', 'credit', 'money in']),
  moneyOut(['so tien chi', 'tien ra', 'khoan chi', 'chi', 'ghi no', 'expense', 'debit', 'money out']),
  type(['loai giao dich', 'loai', 'thu chi', 'transaction type', 'type']),
  category(['danh muc', 'hang muc con', 'hang muc', 'hang muc cha', 'nhom', 'category', 'subcategory']),
  wallet(['vi', 'tai khoan', 'ten vi', 'wallet', 'account']),
  currency(['don vi tien', 'don vi tien te', 'loai tien', 'loai tien te', 'tien te', 'currency']),
  note(['ghi chu', 'dien giai', 'noi dung', 'mo ta', 'note', 'notes', 'description', 'memo']),
  person(['nguoi vay cho vay', 'nguoi vay', 'nguoi cho vay', 'doi tuong', 'person', 'with', 'borrower lender']),
  dueDate(['han tra', 'ngay hen tra', 'due date']);

  final List<String> names;

  const ImportField(this.names);
}
