import SwiftUI
import WidgetKit

/// Chỉ hiện chữ app đã ghi sẵn; xem `HomeScreenWidget` bên Dart.
struct MonthEntry: TimelineEntry {
  let date: Date
  let month: String?
  let expenseLabel: String
  let expense: String
  let incomeLabel: String
  let income: String
  let addLabel: String

  static let sample = MonthEntry(
    date: Date(), month: "Tháng này", expenseLabel: "Khoản chi", expense: "1.250.000 đ",
    incomeLabel: "Khoản thu", income: "8.000.000 đ", addLabel: "Ghi giao dịch")

  static func current() -> MonthEntry {
    let data = UserDefaults(suiteName: "group.com.supperapp.moneyApp")
    func text(_ key: String) -> String { data?.string(forKey: key) ?? "" }
    return MonthEntry(
      date: Date(), month: data?.string(forKey: "month"),
      expenseLabel: text("expense_label"), expense: text("expense"),
      incomeLabel: text("income_label"), income: text("income"), addLabel: text("add_label"))
  }
}

struct MonthProvider: TimelineProvider {
  func placeholder(in context: Context) -> MonthEntry { .sample }

  func getSnapshot(in context: Context, completion: @escaping (MonthEntry) -> Void) {
    let entry = MonthEntry.current()
    completion(context.isPreview && entry.month == nil ? .sample : entry)
  }

  /// App tự gọi vẽ lại mỗi khi số đổi, nên không cần hẹn giờ.
  func getTimeline(in context: Context, completion: @escaping (Timeline<MonthEntry>) -> Void) {
    completion(Timeline(entries: [.current()], policy: .never))
  }
}

struct MonthWidgetView: View {
  @Environment(\.widgetFamily) private var family
  let entry: MonthEntry

  private let brand = Color(red: 0.388, green: 0.4, blue: 0.945)

  var body: some View {
    content
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
      .widgetURL(URL(string: "moneyapp://home?homeWidget"))
      .modifier(CardBackground())
  }

  @ViewBuilder private var content: some View {
    if let month = entry.month {
      VStack(alignment: .leading, spacing: 6) {
        Text(month).font(.caption).foregroundColor(.secondary)
        amount(entry.expenseLabel, entry.expense, .red)
        amount(entry.incomeLabel, entry.income, .green)
        // Cỡ nhỏ thì iOS chỉ cho một chỗ bấm duy nhất.
        if family != .systemSmall, let url = URL(string: "moneyapp://add?homeWidget") {
          Link(destination: url) {
            Text(entry.addLabel)
              .font(.footnote.bold())
              .foregroundColor(.white)
              .frame(maxWidth: .infinity)
              .padding(.vertical, 8)
              .background(brand)
              .clipShape(RoundedRectangle(cornerRadius: 12))
          }
        }
      }
    } else {
      Text("Mở app và đăng nhập để xem thu chi tháng này")
        .font(.footnote)
        .foregroundColor(.secondary)
    }
  }

  @ViewBuilder private func amount(_ label: String, _ value: String, _ color: Color) -> some View {
    let number = Text(value).font(.headline).foregroundColor(color)
      .lineLimit(1).minimumScaleFactor(0.5)
    if family == .systemSmall {
      VStack(alignment: .leading, spacing: 0) {
        Text(label).font(.caption2)
        number
      }
    } else {
      HStack {
        Text(label).font(.footnote)
        Spacer(minLength: 8)
        number
      }
    }
  }
}

/// iOS 17 bắt khai nền riêng và tự chừa lề; bản cũ thì phải tự làm cả hai.
private struct CardBackground: ViewModifier {
  func body(content: Content) -> some View {
    if #available(iOS 17.0, *) {
      content.containerBackground(Color(.systemBackground), for: .widget)
    } else {
      content.padding().background(Color(.systemBackground))
    }
  }
}

@main
struct MonthWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "MonthWidget", provider: MonthProvider()) { MonthWidgetView(entry: $0) }
      .configurationDisplayName("Thu chi tháng này")
      .description("Xem nhanh thu chi trong tháng và ghi giao dịch mới.")
      .supportedFamilies([.systemSmall, .systemMedium])
  }
}
