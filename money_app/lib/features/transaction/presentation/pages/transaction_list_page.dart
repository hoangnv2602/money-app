import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../wallet_share/presentation/pages/wallet_share_page.dart';
import '../../../wallet_share/presentation/widgets/leave_wallet.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../wallet/domain/entities/wallet.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/transaction_period.dart';
import '../../domain/entities/transaction_type_filter.dart';
import '../../../../core/widgets/active_filter_tag.dart';
import '../../../../core/widgets/option_menu.dart';
import '../../../../core/widgets/app_date_picker.dart';
import '../../../../core/widgets/full_screen_sheet.dart';
import '../cubit/transaction_cubit.dart';
import '../../../../core/preferences/last_wallet_store.dart';
import 'transaction_detail_page.dart';
import 'balance_adjustment_page.dart';
import 'transfer_page.dart';
import '../../../wallet/presentation/pages/wallet_form_page.dart';
import '../../../../core/widgets/wallet_picker.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/settings/overview_display_mode_cubit.dart';
import '../../../../core/settings/week_start_cubit.dart';
import '../../../../core/sync/sync_engine.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/app_money_format.dart';
import '../../../../core/utils/category_icons.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../../home/presentation/pages/group_report_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/money_text.dart';

class TransactionListPage extends StatefulWidget {
  const TransactionListPage({
    super.key,
    this.cubit,
    this.reloadSignal,
    this.searchSignal,
    this.initialWalletId,
  });

  /// Cubit do màn hình bao ngoài giữ, để nơi đó nạp lại được sau mỗi thao tác.
  ///
  /// Trang này nằm trong `IndexedStack` của `MainPage`, còn màn thêm/chuyển tiền mở
  /// **chồng lên trên** rồi đóng lại. Nếu mỗi bên tự lấy một cubit riêng từ `sl` thì
  /// bên ghi xong không có cách nào bảo bên đang hiển thị nạp lại — chuyển tiền xong
  /// danh sách vẫn là danh sách cũ cho tới khi mở lại app.
  ///
  /// Để null thì trang tự lo lấy và đóng cubit của mình (dùng khi mở như một route
  /// độc lập).
  final TransactionCubit? cubit;

  /// Đổi giá trị mỗi khi có thao tác làm đổi dữ liệu ở màn hình bao ngoài.
  ///
  /// Trang này nằm trong `IndexedStack` nên không dựng lại khi màn thêm/chuyển tiền
  /// đóng: không có tín hiệu thì nó vẫn vẽ đúng danh sách trước thao tác. Nạp lại từ
  /// đây (chứ không phải gọi thẳng cubit) vì mốc cuối của kỳ đang xem do trang tính,
  /// và tab đang hiển thị đọc dữ liệu theo đúng mốc đó.
  final ValueListenable<int>? reloadSignal;

  /// Mỗi lần đổi giá trị là mở ô tìm kiếm.
  final ValueListenable<int>? searchSignal;

  /// Ví cần mở, khi tới đây từ thông báo của ví đó. Null thì mở ví xem gần nhất.
  final String? initialWalletId;

  @override
  State<TransactionListPage> createState() => _TransactionListPageState();
}

class _TransactionListPageState extends State<TransactionListPage>
    // Số tab đổi theo dữ liệu nên TabController phải dựng lại; mỗi lần dựng là một
    // ticker mới, mà SingleTickerProviderStateMixin chỉ cho đúng một cái.
    with TickerProviderStateMixin {
  late final TransactionCubit _transactionCubit;
  late final WalletCubit _walletCubit;

  /// Chỉ số kỳ, đếm lùi về quá khứ — xem [TransactionPeriod].
  int _periodIndex = _kCurrent;

  static const int _kFuture = TransactionPeriod.future;
  static const int _kCurrent = TransactionPeriod.current;

  /// Cách chia kỳ, đổi được ở menu ba chấm.
  PeriodMode _periodMode = PeriodMode.month;

  /// Khoảng người dùng tự đặt; chỉ có nghĩa khi [_periodMode] là [PeriodMode.custom].
  DateTimeRange? _customRange;

  /// Số kỳ vuốt được, tính theo cách chia kỳ đang chọn.
  int _periodCount = TransactionPeriod.minCount;

  /// Từ khoá đang lọc; rỗng là không lọc.
  ///
  /// Lọc ngay trên máy, trong phạm vi những giao dịch của kỳ đã tải về. API chưa có
  /// tìm kiếm, mà gọi thêm một vòng mạng cho mỗi ký tự gõ vào thì vừa chậm vừa hỏng
  /// khi mất mạng — sổ giao dịch là màn hình chạy được offline.
  String _keyword = '';

  TransactionTypeFilter _typeFilter = TransactionTypeFilter.all;

  /// Ví, kỳ và số giao dịch đã có ở lần tự tải thêm gần nhất — xem [_loadRestForFilter].
  (String?, DateTime?, int)? _autoLoadedAt;

  /// Đang mở ô tìm kiếm (thay chỗ viên thuốc ví trên thanh đầu).
  bool _searching = false;

  /// Đang ở chế độ chọn nhiều giao dịch để xoá hàng loạt (mở từ "Xoá nhiều giao dịch"
  /// trong sheet tuỳ chọn khác).
  bool _selecting = false;
  final Set<String> _selectedIds = {};

  bool _syncing = false;

  /// Tab xếp theo dòng thời gian: tháng cũ nhất ở trái, "Tương lai" ở tận cùng bên phải.
  /// Chỉ số kỳ lại đếm ngược (0 = tương lai) nên hai chiều phải quy đổi cho nhau.
  int _periodOf(int tabIndex) => _periodCount - 1 - tabIndex;
  int _tabOf(int periodIndex) => _periodCount - 1 - periodIndex;

  /// Ba kỳ hiển thị trên thanh tab, xếp từ cũ (trái) sang mới (phải).
  /// Cửa sổ trượt theo kỳ đang xem, nhưng dừng lại ở hai đầu để không vượt ra ngoài.
  List<int> _visibleWindow() {
    final p = _periodIndex;

    // Sát mép mới nhất: cố định [Tháng trước | Tháng này | Tương lai].
    if (p <= 1) return [2, 1, 0];

    // Sát mép cũ nhất: giữ nguyên ba kỳ cuối.
    if (p >= _periodCount - 1) return [p, p - 1, p - 2];

    return [p + 1, p, p - 1];
  }

  /// null = đang xem gộp mọi ví.
  ///
  /// Khởi tạo từ ví xem gần nhất; ví đó có thể đã bị xoá nên còn phải đối chiếu với
  /// danh sách ví thật (xem [_dropSelectionIfWalletGone]).
  String? _selectedWalletId;

  final _lastWallet = sl<LastWalletStore>();

  final _searchController = TextEditingController();

  /// Mỗi kỳ một ScrollController riêng.
  ///
  /// Trong lúc vuốt, PageView giữ sống cả ba trang cùng lúc; dùng chung một controller
  /// thì nó bị gắn vào nhiều danh sách và đọc `position` sẽ ném lỗi.
  final Map<int, ScrollController> _scrollControllers = {};

  /// Mỗi kỳ là một tab; vuốt ngang để chuyển kỳ, chạm nhãn cũng được.
  /// Danh sách tab cuộn ngang nên không bị giới hạn ba mục như trước.
  // Không `final`: dựng lại mỗi khi số kỳ đổi theo dữ liệu.
  late TabController _periodTabController;

  @override
  void initState() {
    super.initState();
    _transactionCubit = (widget.cubit ?? sl<TransactionCubit>())
      // Mốc cuối của kỳ đang diễn ra là "bây giờ", nên phải tính lại mỗi lượt nạp —
      // xem [TransactionCubit.currentRange].
      ..currentRange = () => _rangeOf(_periodIndex);
    _walletCubit = sl<WalletCubit>()..loadWallets();
    widget.reloadSignal?.addListener(_onReloadSignal);
    widget.searchSignal?.addListener(_onSearchSignal);

    // Mở lại đúng ví lần trước đang xem thay vì luôn bắt đầu ở "Tất cả ví".
    _selectedWalletId = widget.initialWalletId ?? _lastWallet.read();

    _periodTabController = _newTabController();

    _loadTransactions(refreshWallets: true);
    _syncPeriodCount();
  }

  TabController _newTabController() {
    final controller = TabController(
      length: _periodCount,
      initialIndex: _tabOf(_periodIndex).clamp(0, _periodCount - 1),
      vsync: this,
    )..addListener(_onTabChanged);

    // Bám theo animation chứ không chờ controller báo đã đổi tab: `addListener` chỉ
    // bắn khi cú vuốt đã dừng hẳn, nên thanh kỳ sáng lên trễ hơn ngón tay một nhịp.
    controller.animation?.addListener(_onTabAnimation);

    return controller;
  }

  void _disposeTabController(TabController controller) {
    controller.animation?.removeListener(_onTabAnimation);
    controller.removeListener(_onTabChanged);
    controller.dispose();
  }

  /// Cắt số tab theo tháng cũ nhất thật sự có giao dịch.
  ///
  /// Chạy lại sau mỗi lượt nạp vì dữ liệu có thể vừa được đồng bộ về, hoặc người dùng
  /// vừa ghi một khoản cho tháng cũ hơn.
  Future<void> _syncPeriodCount() async {
    final earliest = await sl<FinanceService>().earliestTransactionDate();
    if (!mounted) return;

    final count = _periodCountFor(earliest);
    if (count == _periodCount) return;

    _rebuildTabs(count);
  }

  /// Dựng lại thanh kỳ với [count] ô.
  ///
  /// Tách riêng vì có hai đường dẫn tới đây: dữ liệu đổi (thêm giao dịch cho tháng cũ
  /// hơn) và người dùng đổi cách chia kỳ ở menu ba chấm.
  void _rebuildTabs(int count) {
    final previous = _periodTabController;

    setState(() {
      _periodCount = count;
      // Kỳ đang xem có thể nằm ngoài phạm vi mới (dữ liệu cũ vừa bị xoá hết, hoặc vừa
      // đổi sang khoảng tuỳ chọn chỉ có đúng một kỳ).
      _periodIndex = _periodIndex.clamp(0, _periodCount - 1);
      _periodTabController = _newTabController();
    });

    // Huỷ controller cũ sau khi khung hình mới đã dựng xong: TabBar và TabBarView của
    // khung hình đang hiển thị vẫn còn trỏ vào nó.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _disposeTabController(previous);
    });
  }

  /// Ngày đầu tuần người dùng chọn ở Cài Đặt — mặc định Thứ 2.
  int get _firstWeekday => sl<WeekStartCubit>().state.isoWeekday;

  int _periodCountFor(DateTime? earliest) => TransactionPeriod.count(
        _periodMode,
        earliest,
        now: DateTime.now(),
        firstWeekday: _firstWeekday,
      );

  /// Vừa có thao tác ghi ở nơi khác: tính lại mốc kỳ rồi nạp lại kỳ đang xem.
  void _onSearchSignal() {
    if (mounted) setState(() => _searching = true);
  }

  void _onReloadSignal() {
    if (mounted) _loadTransactions(refreshWallets: true);
  }

  @override
  void dispose() {
    widget.reloadSignal?.removeListener(_onReloadSignal);
    widget.searchSignal?.removeListener(_onSearchSignal);
    _disposeTabController(_periodTabController);
    _searchController.dispose();
    for (final controller in _scrollControllers.values) {
      controller.dispose();
    }
    // Cubit mượn của màn hình bao ngoài thì để nơi đó đóng.
    if (widget.cubit == null) _transactionCubit.close();
    _walletCubit.close();
    super.dispose();
  }

  /// Vuốt qua khỏi nửa đường là coi như đã sang kỳ mới: thanh kỳ sáng lên và dữ liệu
  /// bắt đầu nạp ngay lúc đó, thay vì đợi trang trượt xong mới nhúc nhích.
  void _onTabAnimation() {
    final value = _periodTabController.animation?.value;
    if (value == null) return;

    final target = _periodOf(value.round());
    if (target != _periodIndex) _selectPeriod(target);
  }

  void _onTabChanged() {
    // Chạm vào nhãn để nhảy xa: animation còn đang chạy thì đã biết đích đến, tải
    // trước ngay lúc này để lúc dừng lại là có dữ liệu.
    if (_periodTabController.indexIsChanging) {
      _prefetchPeriod(_periodOf(_periodTabController.index));
      return;
    }

    // Bình thường _onTabAnimation đã đổi kỳ từ giữa cú vuốt rồi; đây chỉ là lưới an
    // toàn cho những đường đi không qua animation.
    final target = _periodOf(_periodTabController.index);
    if (target != _periodIndex) _selectPeriod(target);
  }

  /// Khoảng thời gian của một kỳ.
  /// - Tương lai: từ bây giờ trở đi, không có mốc kết thúc.
  /// - Tháng này: đầu tháng đến thời điểm hiện tại (không lấn sang phần còn lại của tháng).
  /// - Tháng cũ hơn: trọn tháng.
  ({DateTime? start, DateTime? end}) _rangeOf(int index) => TransactionPeriod.range(
        _periodMode,
        index,
        now: DateTime.now(),
        custom: _customRange,
        firstWeekday: _firstWeekday,
      );

  String _labelOf(int index) => TransactionPeriod.label(
        _periodMode,
        index,
        now: DateTime.now(),
        custom: _customRange,
        firstWeekday: _firstWeekday,
      );


  ScrollController _scrollControllerFor(int period) =>
      _scrollControllers.putIfAbsent(period, () {
        final controller = ScrollController();
        controller.addListener(() => _onScroll(period, controller));
        return controller;
      });

  /// Gần chạm đáy thì tải thêm; cubit tự bỏ qua nếu đã hết dữ liệu hoặc đang tải.
  void _onScroll(int period, ScrollController controller) {
    // Chỉ trang đang xem mới được tải thêm: cubit chỉ giữ số trang của kỳ hiện tại,
    // trang kề mà cũng gọi thì nối dữ liệu vào nhầm kỳ.
    if (period != _periodIndex || !controller.hasClients) return;

    if (controller.position.pixels >= controller.position.maxScrollExtent - 300) {
      _transactionCubit.loadMore();
    }
  }

  /// [refreshWallets] chỉ bật khi số dư có thể đã đổi (kéo làm mới, vừa thêm/xoá
  /// giao dịch). Đổi tab thì số dư ví không đổi — gọi lại chỉ tổ giật.
  Future<void> _loadTransactions({
    bool refreshWallets = false,
    bool forceRefresh = false,
  }) {
    if (refreshWallets) _walletCubit.loadWallets(forceRefresh: forceRefresh);

    final range = _rangeOf(_periodIndex);

    return _transactionCubit
        .loadTransactions(
          walletId: _selectedWalletId,
          allWallets: _selectedWalletId == null,
          start: range.start,
          end: range.end,
          forceRefresh: forceRefresh,
        )
        // Nạp trước sau khi kỳ đang xem đã xong, không phải song song: kỳ người dùng
        // đang nhìn phải được ưu tiên đường truyền.
        .then((_) {
      if (!mounted) return;

      _prefetchNeighbours();
      _syncPeriodCount();
    });
  }

  /// Tải sẵn hai kỳ nằm ngay bên cạnh để lúc vuốt sang là có ngay.
  ///
  /// Chỉ hai kỳ kề, không nhiều hơn: vuốt liên tục qua nhiều kỳ mà nạp trước quá rộng
  /// thì số request tăng nhanh hơn hẳn số kỳ người dùng thật sự dừng lại xem.
  void _prefetchNeighbours() {
    for (final period in [_periodIndex - 1, _periodIndex + 1]) {
      _prefetchPeriod(period);
    }
  }

  void _prefetchPeriod(int period) {
    if (period < 0 || period >= _periodCount) return;

    final range = _rangeOf(period);
    _transactionCubit.prefetch(
      walletId: _selectedWalletId,
      start: range.start,
      end: range.end,
    );
  }

  void _selectPeriod(int index) {
    setState(() => _periodIndex = index.clamp(0, _periodCount - 1));
    _loadTransactions();
  }

  void _selectWallet(String? walletId) {
    _selectedWalletId = walletId;

    // Về kỳ đang diễn ra: đứng ở "3 tháng trước" của ví cũ rồi đổi sang ví khác mà giữ
    // nguyên kỳ đó rất dễ khiến người dùng tưởng ví mới không có giao dịch nào ở tháng
    // này, trong khi thật ra họ đang xem một tháng khác. Giống hệt cách _selectPeriodMode
    // xử lý khoảng tuỳ chọn: chế độ đó chỉ có đúng một kỳ (chỉ số 0).
    _periodIndex = _periodMode == PeriodMode.custom ? 0 : _kCurrent;
    _rebuildTabs(_periodCount);

    _lastWallet.write(walletId);
    _loadTransactions(refreshWallets: true);
  }

  /// Ví nhớ từ lần trước có thể đã bị xoá, hoặc thuộc tài khoản khác vừa đăng nhập.
  ///
  /// Không đối chiếu thì màn hình lọc theo một ví không tồn tại và hiện danh sách rỗng
  /// mãi mãi, mà người dùng không hiểu vì sao.
  void _dropSelectionIfWalletGone(List<Wallet> wallets) {
    if (_selectedWalletId == null || wallets.isEmpty) return;
    if (wallets.any((w) => w.id == _selectedWalletId)) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _selectWallet(null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return MultiBlocProvider(
      providers: [
        BlocProvider<TransactionCubit>.value(value: _transactionCubit),
        BlocProvider<WalletCubit>.value(value: _walletCubit),
      ],
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                color: AppTheme.cardColor,
                child: _selecting
                    ? _buildSelectionBar(l10n)
                    : (_searching ? _buildSearchBar(l10n) : _buildHeaderBar(l10n)),
              ),

              // Balance & Period tabs
              Container(
                color: AppTheme.cardColor,
                child: Column(
                  children: [
                    _buildBalanceSection(l10n),
                    _buildPeriodTabs(l10n),
                    _buildSummary(l10n),
                  ],
                ),
              ),
              if (_typeFilter != TransactionTypeFilter.all)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: ActiveFilterTag(
                    label: _typeFilterLabel(l10n, _typeFilter),
                    clearTooltip: l10n.clearFilter,
                    onClear: () => _setTypeFilter(TransactionTypeFilter.all),
                  ),
                ),

              // Mỗi trang vẽ đúng kỳ của mình: trang đang xem đọc state của cubit, hai
              // trang kề đọc thẳng cache — nhờ vậy giữa cú vuốt đã thấy số liệu thật.
              // PageView chỉ dựng trang đang xem và hai trang kề, không phải cả 38.
              Expanded(
                child: TabBarView(
                  controller: _periodTabController,
                  children: [
                    for (var tab = 0; tab < _periodCount; tab++)
                      _buildTabContent(l10n, _periodOf(tab)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Tên ví đang lọc; chưa chọn ví nào thì đang xem gộp.
  String _selectedWalletName(AppLocalizations l10n) {
    if (_selectedWalletId == null) return l10n.allWallets;

    final state = _walletCubit.state;
    if (state is WalletLoaded) {
      for (final w in state.allWallets) {
        if (w.id == _selectedWalletId) return w.name;
      }
    }
    return l10n.selectedWalletFallback;
  }

  /// Thanh kỳ: cuộn ngang, chạm để chọn, và vuốt nội dung bên dưới cũng đổi kỳ
  /// (TabBar và TabBarView dùng chung một controller).
  /// Thanh kỳ: luôn chỉ ba ô, trượt theo kỳ đang xem. Vuốt nội dung bên dưới vẫn đi
  /// qua được mọi kỳ — thanh này chỉ là chỗ chạm nhanh và cho biết đang ở đâu.
  Widget _buildPeriodTabs(AppLocalizations l10n) {
    // Khoảng tuỳ chọn chỉ có đúng một kỳ: không có kỳ nào bên cạnh để vuốt sang, nên
    // thay ba ô bằng chính khoảng đang xem, bấm vào để chọn lại.
    if (_periodMode == PeriodMode.custom) return _buildCustomRangeBar();

    final window = _visibleWindow();

    return Container(
      color: AppTheme.cardColor,
      child: Row(
        children: [
          for (final period in window)
            Expanded(child: _buildPeriodSlot(period)),
        ],
      ),
    );
  }

  Widget _buildCustomRangeBar() {
    return Container(
      color: AppTheme.cardColor,
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
      child: Center(
        child: GestureDetector(
          onTap: () => _selectPeriodMode(PeriodMode.custom),
          behavior: HitTestBehavior.opaque,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.date_range, size: 18, color: AppTheme.primaryColor),
              const SizedBox(width: 8),
              Text(
                _labelOf(0),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.edit, size: 14, color: AppTheme.primaryColor),
            ],
          ),
        ),
      ),
    );
  }

  /// Thanh đầu lúc bình thường: ví đang xem nằm trái, tìm kiếm và menu nằm phải.
  Widget _buildHeaderBar(AppLocalizations l10n) {
    return Row(
      children: [
        // Chỉ khi mở như một màn riêng (từ thông báo); nằm trong tab thì không có gì để quay lại.
        if (widget.cubit == null && Navigator.canPop(context)) ...[
          _buildCircleButton(
            Icons.arrow_back,
            () => Navigator.pop(context),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: _buildWalletPill(l10n),
          ),
        ),
        const SizedBox(width: 8),
        _buildCircleButton(
          Icons.search,
          () => setState(() => _searching = true),
          tooltip: l10n.searchTransactionsTooltip,
        ),
        const SizedBox(width: 4),
        _buildMenuButton(l10n),
      ],
    );
  }

  /// Thanh đầu lúc đang tìm: ô nhập chiếm hết chỗ, nút X để thoát.
  ///
  /// Thay chỗ viên thuốc ví chứ không chen thêm một hàng nữa: tìm kiếm là việc làm
  /// trong chốc lát, đẩy cả màn hình tụt xuống một dòng thì mỗi lần bật tắt là mỗi lần
  /// danh sách nhảy.
  Widget _buildSearchBar(AppLocalizations l10n) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 40,
            child: TextField(
              controller: _searchController,
              autofocus: true,
              onChanged: (value) => setState(() => _keyword = value),
              style: TextStyle(fontSize: 15, color: AppTheme.textPrimary),
              decoration: InputDecoration(
                hintText: l10n.searchByNameNoteCategoryHint,
                hintStyle:
                    TextStyle(fontSize: 15, color: AppTheme.textSecondary),
                prefixIcon:
                    Icon(Icons.search, size: 20, color: AppTheme.textSecondary),
                filled: true,
                fillColor: AppTheme.subtleColor,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        _buildCircleButton(Icons.close, _closeSearch, tooltip: l10n.closeSearchTooltip),
      ],
    );
  }

  void _closeSearch() {
    _searchController.clear();
    setState(() {
      _searching = false;
      _keyword = '';
    });
  }

  /// Menu ba chấm: bộ lọc và các hành động ít dùng nằm chung một chỗ, để màn hình chính
  /// chỉ còn số liệu và danh sách.
  Widget _buildMenuButton(AppLocalizations l10n) {
    return OptionMenuButton(filled: true, options: () => _menuOptions(l10n));
  }

  List<MenuOption> _menuOptions(AppLocalizations l10n) {
    final shared = _selectedSharedWallet;

    return [
      if (shared == null)
        MenuOption(
          icon: Icons.group_add_outlined,
          label: l10n.shareWallet,
          onTap: _openWalletShare,
        ),
      MenuOption.choices(
        icon: Icons.calendar_month_outlined,
        label: l10n.timeRangeSheetTitle,
        choices: [
          // "Tất cả" chỉ dành cho màn Báo cáo (xem toàn bộ lịch sử một lượt là hợp lý ở
          // đó); sổ giao dịch tải theo trang nên không hợp cho xem không giới hạn kỳ.
          for (final mode in PeriodMode.values)
            if (mode != PeriodMode.all)
              MenuChoice(
                label: TransactionPeriod.modeLabel(mode),
                selected: mode == _periodMode,
                onTap: () => _selectPeriodMode(mode),
              ),
        ],
      ),
      MenuOption.choices(
        icon: Icons.filter_list,
        label: l10n.transactionTypeLabel,
        choices: [
          for (final filter in TransactionTypeFilter.values)
            MenuChoice(
              label: _typeFilterLabel(l10n, filter),
              selected: filter == _typeFilter,
              onTap: () => _setTypeFilter(filter),
            ),
        ],
      ),
      MenuOption(
        icon: Icons.grid_view_outlined,
        label: l10n.viewByGroupMenuItem,
        onTap: _openGroupReport,
      ),
      if (shared == null || shared.canWrite)
        MenuOption(
          icon: Icons.delete_outline,
          label: l10n.bulkDeleteMenuItem,
          onTap: _enterSelectionMode,
        ),
      if (shared == null) ...[
        MenuOption(
          icon: Icons.swap_horiz,
          label: l10n.transferToAnotherWallet,
          onTap: _openTransfer,
        ),
        MenuOption(
          icon: Icons.tune,
          label: l10n.adjustBalanceMenuItem,
          onTap: _openBalanceAdjustment,
        ),
      ],
      MenuOption(
        icon: Icons.sync,
        label: l10n.syncWalletMenuItem,
        onTap: () => _syncWallet(l10n),
      ),
      if (shared == null)
        MenuOption(
          icon: Icons.edit_outlined,
          label: l10n.editWallet,
          onTap: _openWalletForm,
        )
      else
        MenuOption(
          icon: Icons.logout,
          label: l10n.leaveWallet,
          onTap: () => _leaveWallet(shared),
        ),
    ];
  }

  /// Ví đang xem, nếu là ví người khác chia sẻ.
  Wallet? get _selectedSharedWallet {
    final state = _walletCubit.state;
    if (state is! WalletLoaded) return null;
    return state.sharedWallets.where((w) => w.id == _selectedWalletId).firstOrNull;
  }

  Future<void> _leaveWallet(Wallet wallet) async {
    final left = await confirmLeaveWallet(context, wallet);
    if (!left || !mounted) return;
    _selectWallet(null);
  }

  void _setTypeFilter(TransactionTypeFilter value) => setState(() {
        _typeFilter = value;
        _autoLoadedAt = null;
      });

  String _typeFilterLabel(AppLocalizations l10n, TransactionTypeFilter filter) =>
      switch (filter) {
        TransactionTypeFilter.all => l10n.filterAll,
        TransactionTypeFilter.expense => l10n.filterExpense,
        TransactionTypeFilter.income => l10n.filterIncome,
        TransactionTypeFilter.debt => l10n.filterDebt,
        TransactionTypeFilter.transfer => l10n.filterTransfer,
      };

  void _openGroupReport() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GroupReportPage(
          walletId: _selectedWalletId,
          // Sổ giao dịch có thể đang xem theo mode khác tháng (Ngày/Tuần/Quý/Năm/Tuỳ
          // chỉnh) — GroupReportPage luôn chia theo tháng, nên không thể dùng thẳng
          // _periodIndex của trang này (một chỉ số 5 ở mode Ngày là "5 ngày trước", chứ
          // không phải "5 tháng trước"). Quy về tháng thật sự chứa mốc đầu kỳ đang xem.
          initialPeriodIndex: _monthIndexFor(_rangeOf(_periodIndex).start),
        ),
      ),
    );
  }

  int _monthIndexFor(DateTime? periodStart) {
    final now = DateTime.now();
    final reference = periodStart ?? now;
    final monthsBack = (now.year - reference.year) * 12 + (now.month - reference.month);
    return TransactionPeriod.current + monthsBack;
  }

  Future<void> _openTransfer() async {
    final saved = await showFullScreenSheet<bool>(
      context: context,
      builder: (_) => TransferPage(fromWalletId: _selectedWalletId),
    );

    if (saved == true) await _reloadAfterChange();
  }

  /// Đang xem một ví thì là đúng ví đó; đang xem gộp thì hỏi ví nào.
  Future<Wallet?> _askOwnWallet() async {
    final state = _walletCubit.state;
    if (state is! WalletLoaded || state.wallets.isEmpty) return null;

    return state.wallets.where((w) => w.id == _selectedWalletId).firstOrNull ??
        await showWalletPicker(context: context, wallets: state.wallets);
  }

  Future<void> _openWalletShare() async {
    final wallet = await _askOwnWallet();
    if (wallet == null || !mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WalletSharePage(wallet: wallet)),
    );
  }

  Future<void> _openWalletForm() async {
    final wallet = await _askOwnWallet();
    if (wallet == null || !mounted) return;

    final saved = await showFullScreenSheet<bool>(
      context: context,
      builder: (_) => WalletFormPage.edit(wallet),
    );

    if (saved == true) await _reloadAfterChange();
  }

  Future<void> _openBalanceAdjustment() async {
    final saved = await showFullScreenSheet<bool>(
      context: context,
      builder: (_) => BalanceAdjustmentPage(walletId: _selectedWalletId),
    );

    if (saved == true) await _reloadAfterChange();
  }

  Future<void> _syncWallet(AppLocalizations l10n) async {
    if (_syncing) return;
    setState(() => _syncing = true);

    final outcome = await sl<SyncEngine>().syncNow();
    if (!mounted) return;

    setState(() => _syncing = false);
    await _reloadAfterChange();
    if (!mounted) return;

    if (outcome.ok) {
      AppLog.info(l10n.syncWalletSuccessLog);
    } else {
      AppLog.error(l10n.syncWalletFailedLog(outcome.error!));
    }
  }

  // ------------------------------------------------------------ chọn nhiều để xoá

  void _enterSelectionMode() {
    setState(() {
      _selecting = true;
      _selectedIds.clear();
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _selecting = false;
      _selectedIds.clear();
    });
  }

  void _toggleSelected(Transaction tx) {
    if (!tx.canEdit) return;
    setState(() {
      if (!_selectedIds.remove(tx.id)) _selectedIds.add(tx.id);
    });
  }

  /// Thanh đầu lúc đang chọn nhiều: số lượng đã chọn ở giữa, huỷ bên trái, xoá bên phải.
  Widget _buildSelectionBar(AppLocalizations l10n) {
    return Row(
      children: [
        _buildCircleButton(Icons.close, _exitSelectionMode,
            tooltip: l10n.cancelSelectionTooltip),
        Expanded(
          child: Center(
            child: Text(
              l10n.selectedCountLabel(_selectedIds.length),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ),
        _buildCircleButton(
          Icons.delete_outline,
          _selectedIds.isEmpty ? () {} : () => _confirmDeleteSelected(l10n),
          tooltip: l10n.deleteSelectedAction,
        ),
      ],
    );
  }

  Future<void> _confirmDeleteSelected(AppLocalizations l10n) async {
    final count = _selectedIds.length;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteSelectedConfirmTitle(count)),
        content: Text(l10n.deleteSelectedConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.deleteSelectedAction, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final ids = _selectedIds.toList();
    final repository = sl<TransactionRepository>();

    var failed = 0;
    Object? lastError;

    for (final id in ids) {
      try {
        await repository.deleteTransaction(id);
      } catch (e) {
        failed++;
        lastError = e;
      }
    }

    if (!mounted) return;
    setState(() {
      _selecting = false;
      _selectedIds.clear();
    });

    await _reloadAfterChange();
    if (!mounted) return;

    if (failed == 0) {
      AppLog.info(l10n.deleteSelectedSuccessLog(ids.length));
    } else {
      AppLog.error(l10n.deleteSelectedFailedLog(
          failed, ids.length, AppException.from(lastError!).message));
    }
  }

  /// Đổi cách chia kỳ. Chọn khoảng tuỳ chọn thì hỏi ngày trước; huỷ giữa chừng là giữ
  /// nguyên cách đang xem, không bỏ người dùng lại ở một khoảng rỗng.
  Future<void> _selectPeriodMode(PeriodMode mode) async {
    DateTimeRange? custom;

    if (mode == PeriodMode.custom) {
      custom = await _askCustomRange();
      if (custom == null) return;
    }

    final earliest = await sl<FinanceService>().earliestTransactionDate();
    if (!mounted) return;

    _periodMode = mode;
    _customRange = custom;
    // Về kỳ đang diễn ra: giữ nguyên chỉ số cũ thì "3 tháng trước" thành "3 tuần
    // trước", người dùng đổi cách xem chứ không đổi chỗ đang đứng.
    _periodIndex = mode == PeriodMode.custom ? 0 : _kCurrent;

    _rebuildTabs(_periodCountFor(earliest));
    _loadTransactions();
  }

  Future<DateTimeRange?> _askCustomRange() async {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();

    final start = await showAppDatePicker(
      context: context,
      initialDate: _customRange?.start ?? DateTime(now.year, now.month, 1),
      title: l10n.fromDate,
    );
    if (start == null || !mounted) return null;

    final end = await showAppDatePicker(
      context: context,
      initialDate: _customRange?.end ?? now,
      // Chặn ngay ở lịch thay vì báo lỗi sau: khoảng ngược đầu đuôi thì truy vấn nào
      // cũng trả về rỗng, mà người dùng không hiểu vì sao.
      firstDate: start,
      title: l10n.toDate,
    );
    if (end == null) return null;

    return DateTimeRange(start: start, end: end);
  }

  /// Ví đang xem, dạng viên thuốc bấm được — đây là bộ lọc chính của cả màn hình nên
  /// phải nổi lên chứ không lẫn vào thanh tiêu đề.
  Widget _buildWalletPill(AppLocalizations l10n) {
    return GestureDetector(
      onTap: () => _showWalletSelector(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.subtleColor,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.account_balance_wallet_outlined,
                color: AppTheme.primaryColor, size: 18),
            const SizedBox(width: 8),
            // Tên ví đọc từ WalletCubit nên phải vẽ lại khi danh sách ví về; không thì
            // mở app với ví đã nhớ sẽ mắc kẹt ở "Ví đã chọn".
            // Co lại được khi hết chỗ: thanh đầu còn hai nút bên phải, nên trên máy hẹp
            // tên ví dài sẽ tràn nếu bị cố định bề rộng.
            Flexible(
              child: BlocBuilder<WalletCubit, WalletState>(
                builder: (context, _) => ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 160),
                  child: Text(
                    _selectedWalletName(l10n),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 2),
            Icon(Icons.unfold_more, color: AppTheme.textSecondary, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildCircleButton(IconData icon, VoidCallback onTap, {String? tooltip}) {
    final button = GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.subtleColor,
        ),
        child: Icon(icon, size: 20, color: AppTheme.textSecondary),
      ),
    );

    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }

  /// Tổng thu/chi của kỳ đang xem, nằm ngay dưới thanh kỳ.
  ///
  /// Đặt ở phần đầu cố định chứ không nằm trong danh sách cuộn: đây là con số người
  /// dùng mở màn hình lên để xem, cuộn xuống một chút là mất thì phải cuộn ngược lại.
  Widget _buildSummary(AppLocalizations l10n) {
    return BlocBuilder<OverviewDisplayModeCubit, OverviewDisplayMode>(
      bloc: sl<OverviewDisplayModeCubit>(),
      builder: (context, mode) {
        return BlocBuilder<TransactionCubit, TransactionState>(
          builder: (context, state) {
            final loaded = state is TransactionLoaded ? state : null;

            // Đang lọc thì tổng của cả kỳ không còn mô tả đúng danh sách bên dưới nữa.
            // Để nguyên hai con số cũ cạnh một danh sách đã bị cắt bớt là nói dối; thay
            // bằng số kết quả, thứ duy nhất đúng lúc này.
            if (_keyword.trim().isNotEmpty) {
              final matched = _filter(loaded?.transactions ?? const []).length;
              return _buildFilterBanner(l10n, matched);
            }

            // Đơn vị lấy theo loại tiền của phạm vi đang xem, không gắn cứng "đ": ví
            // USD từng hiện "-65 đ" cho 65 đô.
            final unit = loaded?.currency ?? 'VND';

            return Container(
              width: double.infinity,
              color: AppTheme.backgroundColor,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: mode == OverviewDisplayMode.balance
                  ? _buildBalanceSummary(l10n, loaded, unit)
                  : _buildMoneyInOutSummary(l10n, loaded, unit),
            );
          },
        );
      },
    );
  }

  /// Chế độ "Tiền vào/Tiền ra" — mặc định của app từ trước tới nay.
  Widget _buildMoneyInOutSummary(
      AppLocalizations l10n, TransactionLoaded? loaded, String unit) {
    final income = loaded?.totalIncome ?? 0;
    final expense = loaded?.totalExpense ?? 0;
    final net = income - expense;

    return Column(
      children: [
        // Mỗi số một dòng: xếp ba cột thì số tiền hàng trăm triệu không đủ chỗ.
        MoneyRow(
          label: l10n.moneyIn,
          amount: _signedMoney(income, unit, positive: true),
          color: Colors.green,
          icon: Icons.south_west,
        ),
        const SizedBox(height: 6),
        MoneyRow(
          label: l10n.moneyOut,
          amount: _signedMoney(expense, unit, positive: false),
          color: Colors.red,
          icon: Icons.north_east,
        ),
        Divider(height: 17, color: AppTheme.borderColor),
        MoneyRow(
          label: l10n.moneyDifference,
          amount: _signedMoney(net.abs(), unit, positive: net >= 0),
          color: net >= 0 ? Colors.green : Colors.red,
        ),
        if (loaded != null && loaded.hasTransfers) ...[
          const SizedBox(height: 6),
          _buildTransferRow(l10n, loaded, unit),
        ],
        if (loaded != null && loaded.hasAdjustments) ...[
          const SizedBox(height: 6),
          _buildAdjustmentRow(l10n, loaded, unit),
        ],
        if (loaded != null && loaded.hasExcluded) ...[
          const SizedBox(height: 6),
          _buildExcludedRow(l10n, loaded, unit),
        ],
        if (_otherCurrenciesNote(l10n, unit) case final note?) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              note,
              style: TextStyle(
                  color: AppTheme.textSecondary, fontSize: 12, height: 1.3),
            ),
          ),
        ],
      ],
    );
  }

  /// Chế độ "Số dư đầu/cuối" — tính tại máy từ số dư ban đầu của ví cộng mọi giao dịch
  /// trước/tới mốc đó (xem `FinanceService.periodBalance`), không hỏi API. Chuyển ví
  /// **có** tính vào đây (khác chế độ tiền vào/ra) vì nó thật sự làm đổi số dư.
  Widget _buildBalanceSummary(
      AppLocalizations l10n, TransactionLoaded? loaded, String unit) {
    if (loaded == null) return const SizedBox.shrink();

    return FutureBuilder<(double, double)>(
      future: sl<FinanceService>().periodBalance(
        currency: loaded.currency,
        walletId: loaded.walletId,
        start: loaded.start,
        end: loaded.end,
      ),
      builder: (context, snapshot) {
        final opening = snapshot.data?.$1 ?? 0;
        final closing = snapshot.data?.$2 ?? 0;

        return Column(
          children: [
            MoneyRow(
              label: l10n.openingBalanceLabel,
              amount: AppMoneyFormat.currency(opening, unit),
              color: AppTheme.textPrimary,
            ),
            const SizedBox(height: 6),
            MoneyRow(
              label: l10n.closingBalanceLabel,
              amount: AppMoneyFormat.currency(closing, unit),
              color: closing >= 0 ? Colors.green : Colors.red,
            ),
            if (_otherCurrenciesNote(l10n, unit) case final note?) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  note,
                  style: TextStyle(
                      color: AppTheme.textSecondary, fontSize: 12, height: 1.3),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  /// Số tiền kèm dấu và đơn vị. Số 0 không mang dấu — "-0 đ" trông như một lỗi.
  String _signedMoney(
    double amount,
    String currency, {
    required bool positive,
  }) {
    return AppMoneyFormat.signed(amount, currency, positive: positive);
  }

  /// Dòng "Chuyển ví".
  ///
  /// Chuyển tiền giữa hai ví của chính mình không phải thu nhập cũng không phải chi
  /// tiêu, nên không được cộng vào hai dòng trên. Nhưng danh sách bên dưới **có** hiện
  /// những khoản đó, nên không nói gì thì người dùng thấy "Tiền vào 0" ngay trên một
  /// dòng cộng 5 triệu và kết luận là phần tổng bị hỏng.
  Widget _buildTransferRow(
    AppLocalizations l10n,
    TransactionLoaded loaded,
    String unit,
  ) {
    final net = loaded.totalTransferIn - loaded.totalTransferOut;

    // Xem gộp mọi ví thì hai vế của cùng một lần chuyển triệt tiêu nhau, net luôn bằng
    // 0. Hiện "0 đ" ở đó thì vô nghĩa, nên đổi sang số tiền đã dịch chuyển: đúng ý
    // "tiền có đi lại, nhưng không rời khỏi túi bạn".
    final movedInside = net == 0;
    final gross = loaded.totalTransferIn > loaded.totalTransferOut
        ? loaded.totalTransferIn
        : loaded.totalTransferOut;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(l10n.walletTransferRow,
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
              ),
              const SizedBox(width: 6),
              Tooltip(
                message: movedInside
                    ? l10n.transferMovedInsideTooltip
                    : l10n.transferFromOtherWalletTooltip,
                child: Icon(Icons.help_outline,
                    size: 14, color: AppTheme.textSecondary.withValues(alpha: 0.7)),
              ),
            ],
          ),
        ),
        MoneyText(
          maxShare: 0.5,
          movedInside
              ? _signedMoney(gross, unit, positive: true)
                  .replaceFirst('+', '')
              : _signedMoney(net.abs(), unit, positive: net >= 0),
          style: TextStyle(
              color: AppTheme.textSecondary, fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  /// Dòng "Điều chỉnh số dư" — cùng lý do với [_buildTransferRow]: khoản vá số dư không
  /// phải thu nhập hay chi tiêu thật, nhưng danh sách vẫn hiện nó nên phần tổng phải
  /// giải thích được vì sao "tiền vào"/"tiền ra" không đổi dù có một dòng cộng/trừ tiền.
  Widget _buildAdjustmentRow(
    AppLocalizations l10n,
    TransactionLoaded loaded,
    String unit,
  ) {
    final net = loaded.totalAdjustmentIncrease - loaded.totalAdjustmentDecrease;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(l10n.balanceAdjustmentRow,
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
              ),
              const SizedBox(width: 6),
              Tooltip(
                message: l10n.balanceAdjustmentTooltip,
                child: Icon(Icons.help_outline,
                    size: 14, color: AppTheme.textSecondary.withValues(alpha: 0.7)),
              ),
            ],
          ),
        ),
        MoneyText(
          maxShare: 0.5,
          _signedMoney(net.abs(), unit, positive: net >= 0),
          style: TextStyle(
              color: AppTheme.textSecondary, fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  /// Dòng "Không tính vào báo cáo" — cùng lý do với [_buildTransferRow].
  Widget _buildExcludedRow(AppLocalizations l10n, TransactionLoaded loaded, String unit) {
    final net = loaded.totalExcludedIncome - loaded.totalExcludedExpense;

    return MoneyRow(
      label: l10n.excludeFromReport,
      amount: _signedMoney(net.abs(), unit, positive: net >= 0),
      color: AppTheme.textSecondary,
    );
  }

  /// Cảnh báo khi phạm vi đang xem có ví ở loại tiền khác.
  ///
  /// Hai tổng chỉ cộng được trong cùng một loại tiền — app không có tỷ giá. Xem gộp mọi
  /// ví mà có cả ví USD lẫn ví VND thì danh sách hiện cả hai, còn phần tổng chỉ tính
  /// một loại. Không nói ra thì con số trông như bị thiếu.
  String? _otherCurrenciesNote(AppLocalizations l10n, String unit) {
    if (_selectedWalletId != null) return null;

    final walletState = _walletCubit.state;
    if (walletState is! WalletLoaded) return null;

    final others = walletState.wallets
        .map((w) => w.currency)
        .where((c) => c != unit)
        .toSet();

    if (others.isEmpty) return null;

    final unitLabel = unit == 'VND' ? 'VND' : unit;
    return l10n.onlyCountingCurrencyNote(unitLabel, others.join(', '));
  }

  Widget _buildFilterBanner(AppLocalizations l10n, int matched) {
    return Container(
      width: double.infinity,
      color: AppTheme.backgroundColor,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Text(
        // Nói rõ "đã tải": lọc chạy trên máy, giao dịch của những trang chưa cuộn tới
        // thì chưa có ở đây. Ghi trống trơn "12 kết quả" là hứa nhiều hơn thực tế.
        matched == 0
            ? l10n.noMatchingLoadedTransactions(_keyword)
            : l10n.matchingLoadedTransactionsCount(matched, _keyword),
        style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
      ),
    );
  }

  /// Lọc theo từ khoá: tên giao dịch, ghi chú, danh mục và ví.
  ///
  /// Bốn trường này là tất cả những gì hiện trên một dòng giao dịch — người dùng gõ
  /// lại thứ họ vừa nhìn thấy, nên tìm ở đâu khác cũng vô ích.
  List<Transaction> _filter(List<Transaction> transactions) {
    final keyword = _keyword.trim().toLowerCase();
    final ofType = _typeFilter == TransactionTypeFilter.all
        ? transactions
        : transactions.where(_typeFilter.matches).toList();
    if (keyword.isEmpty) return ofType;

    bool has(String? value) => value?.toLowerCase().contains(keyword) ?? false;

    return ofType
        .where((tx) =>
            has(tx.description) ||
            has(tx.note) ||
            has(tx.categoryName) ||
            has(tx.walletName))
        .toList();
  }

  /// Lọc theo loại chạy trên phần đã tải. Danh sách sau khi lọc có thể ngắn tới mức không
  /// cuộn được, mà không cuộn thì trang sau không bao giờ được tải — người dùng thấy
  /// "không có khoản vay nào" trong khi nó nằm ở trang hai. Nên đang lọc thì tải hết kỳ.
  void _loadRestForFilter(int period, TransactionLoaded state) {
    if (_typeFilter == TransactionTypeFilter.all || period != _periodIndex) return;
    if (!state.hasMore || state.isLoadingMore) return;

    // Lần tải trước không thêm được gì nghĩa là nó hỏng; thử lại ngay là vòng lặp vô tận.
    final attempt = (state.walletId, state.start, state.transactions.length);
    if (_autoLoadedAt == attempt) return;
    _autoLoadedAt = attempt;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _transactionCubit.loadMore();
    });
  }

  Widget _buildPeriodSlot(int period) {
    final isSelected = period == _periodIndex;

    return InkWell(
      onTap: () => _periodTabController.animateTo(_tabOf(period)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            child: Text(
              // Viết hoa để ba kỳ trông như một dải điều hướng, không lẫn với nội dung.
              _labelOf(period).toUpperCase(),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 0.3,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? AppTheme.textPrimary : AppTheme.textSecondary,
              ),
            ),
          ),
          // Gạch chân ngắn hơn ô để chỉ đúng vào nhãn, không kéo dài sang hai bên.
          Container(
            height: 3,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primaryColor : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceSection(AppLocalizations l10n) {
    return BlocBuilder<WalletCubit, WalletState>(
      builder: (context, state) {
        final wallets = state is WalletLoaded ? state.wallets : <Wallet>[];
        final everyWallet = state is WalletLoaded ? state.allWallets : <Wallet>[];
        _dropSelectionIfWalletGone(everyWallet);

        final selected = _selectedWalletId == null
            ? null
            : everyWallet.where((w) => w.id == _selectedWalletId).firstOrNull;

        // Chọn một ví: số dư đúng ví đó.
        if (selected != null) {
          return _balanceBox(
            label: l10n.balanceOfWallet(selected.name),
            main: _formatMoney(selected.balance, selected.currency),
            others: const [],
          );
        }

        // Tất cả ví: cộng TOÀN BỘ ví, kể cả ví được đánh dấu loại khỏi tổng ở màn hình
        // tổng quan — ở đây người dùng đang chủ động chọn "xem tất cả".
        final totals = <String, double>{};
        for (final w in wallets) {
          totals[w.currency] = (totals[w.currency] ?? 0) + w.balance;
        }

        if (totals.isEmpty) {
          return _balanceBox(label: l10n.balanceLabel, main: '0 đ', others: const []);
        }

        // Loại tiền chính: theo ví mặc định, không có thì lấy loại có nhiều ví nhất.
        final defaultWallet = wallets.where((w) => w.isDefault).firstOrNull;
        final primary = defaultWallet?.currency ??
            (totals.entries.toList()
                  ..sort((a, b) => b.value.compareTo(a.value)))
                .first
                .key;

        final others = totals.entries
            .where((e) => e.key != primary)
            .map((e) => _formatMoney(e.value, e.key))
            .toList();

        // Tổng quan không cộng ví ẩn còn ở đây thì có: không ghi rõ thì hai màn hiện hai số
        // dư khác nhau mà người dùng không hiểu vì sao.
        final hiddenCount = wallets.where((w) => w.excludeFromTotal).length;

        return _balanceBox(
          label: hiddenCount == 0
              ? l10n.balanceLabel
              : l10n.balanceIncludingHidden(hiddenCount),
          main: _formatMoney(totals[primary] ?? 0, primary),
          others: others,
        );
      },
    );
  }

  String _formatMoney(double amount, String currency) =>
      AppMoneyFormat.currency(amount, currency);

  Widget _balanceBox({
    required String label,
    required String main,
    required List<String> others,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          Text(label,
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          const SizedBox(height: 4),
          MoneyText(
            main,
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          // Ví ngoại tệ hiện thành dòng riêng: không có tỷ giá thì không quy đổi được.
          if (others.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                others.join('  •  '),
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }

  /// Nội dung một kỳ.
  ///
  /// Kỳ đang xem lấy từ state của cubit (có đủ trạng thái đang tải, lỗi, tải thêm).
  /// Các kỳ khác lấy từ cache: state luôn mô tả kỳ đang xem, nên nếu trang kề cũng đọc
  /// state thì giữa cú vuốt cả ba trang cùng hiện một bộ số liệu.
  Widget _buildTabContent(AppLocalizations l10n, int period) {
    // Mọi trang dựng cùng một bộ khung, kể cả trang đang xem: giữa cú vuốt kỳ đang xem
    // đổi liên tục, nếu hai nhánh khác kiểu widget thì Flutter tháo cả cây con ra dựng
    // lại và người dùng thấy chớp một nhịp.
    return BlocBuilder<TransactionCubit, TransactionState>(
      builder: (context, state) => ValueListenableBuilder<int>(
        // Cache đổi thì cubit không emit gì cả, phải có tín hiệu riêng để vẽ lại khi
        // dữ liệu nạp trước vừa về.
        valueListenable: _transactionCubit.cacheRevision,
        builder: (context, _, _) {
          return _buildPeriodBody(
            l10n,
            period,
            period == _periodIndex ? state : _cachedStateOf(period),
          );
        },
      ),
    );
  }

  /// Dữ liệu đã có của một kỳ không phải kỳ đang xem; chưa có thì hiện vòng quay.
  TransactionState _cachedStateOf(int period) {
    final range = _rangeOf(period);

    return _transactionCubit.cachedFor(
          walletId: _selectedWalletId,
          start: range.start,
          end: range.end,
        ) ??
        TransactionLoading();
  }

  Widget _buildPeriodBody(
    AppLocalizations l10n,
    int period,
    TransactionState state,
  ) {
    if (state is TransactionLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is TransactionError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
            const SizedBox(height: 12),
            Text(l10n.couldNotLoadTransactions,
                style: TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () =>
                  _loadTransactions(refreshWallets: true, forceRefresh: true),
              child: Text(l10n.retry),
            ),
          ],
        ),
      );
    }

    if (state is TransactionLoaded) {
      final visible = _filter(state.transactions);
      _loadRestForFilter(period, state);

      if (visible.isEmpty && state.isLoadingMore) {
        return const Center(child: CircularProgressIndicator());
      }

      if (visible.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.receipt_long_outlined, size: 64, color: AppTheme.textSecondary),
              const SizedBox(height: 16),
              Text(
                _keyword.trim().isNotEmpty
                    ? l10n.noTransactionsMatchingKeyword(_keyword)
                    : _typeFilter != TransactionTypeFilter.all
                        ? l10n.noTransactionsOfType
                        : l10n.noTransactionsInPeriod(_labelOf(period)),
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            ],
          ),
        );
      }

      return Column(
        children: [
          // Transaction list
          Expanded(
            child: _buildTransactionList(period, state, visible),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildTransactionList(
    int period,
    TransactionLoaded data,
    List<Transaction> transactions,
  ) {
    // Group by date
    final grouped = <DateTime, List<Transaction>>{};
    for (final tx in transactions) {
      final date = DateTime(tx.transactionDate.year, tx.transactionDate.month, tx.transactionDate.day);
      grouped.putIfAbsent(date, () => []).add(tx);
    }

    // Kỳ đã qua: mới nhất lên đầu, vì thứ vừa xảy ra là thứ người dùng quan tâm.
    // Kỳ tương lai thì ngược lại: khoản sắp phải trả trước, khoản còn xa xuống dưới.
    // Khoảng tuỳ chọn cũng mang chỉ số 0 nhưng không phải kỳ tương lai — nó là một
    // khoảng đã trôi qua, phải xếp mới nhất lên đầu như mọi kỳ cũ khác.
    final upcomingFirst = period == _kFuture && _periodMode != PeriodMode.custom;

    final sortedDates = grouped.keys.toList()
      ..sort((a, b) => upcomingFirst ? a.compareTo(b) : b.compareTo(a));

    if (upcomingFirst) {
      // Trong cùng một ngày cũng phải theo chiều đó; danh sách gốc đang xếp giảm dần.
      for (final day in grouped.values) {
        day.sort((a, b) => a.transactionDate.compareTo(b.transactionDate));
      }
    }

    return ListView.builder(
      controller: _scrollControllerFor(period),
      padding: const EdgeInsets.all(16),
      // Thêm một ô cuối để hiện vòng quay khi đang tải trang tiếp theo.
      itemCount: sortedDates.length + 1,
      itemBuilder: (context, index) {
        if (index == sortedDates.length) return _buildListFooter(data);

        final date = sortedDates[index];
        final dayTransactions = grouped[date]!;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: AppTheme.cardColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      date.day.toString(),
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getVietnameseWeekday(date),
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            _getMonthYear(date),
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final MapEntry(key: currency, value: total)
                            in _dayTotals(dayTransactions, data.currency).entries)
                          MoneyText(
                            maxShare: 0.5,
                            _signedMoney(total.abs(), currency, positive: total >= 0),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: total >= 0 ? Colors.green : Colors.red,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              ...dayTransactions.asMap().entries.map((entry) {
                final tx = entry.value;
                final isLast = entry.key == dayTransactions.length - 1;
                final isOutgoing = tx.type.isOutgoing;
                final color = tx.categoryColor != null
                    ? _parseColor(tx.categoryColor!)
                    : _getTypeColor(tx.type);

                return InkWell(
                  onTap: () =>
                      _selecting ? _toggleSelected(tx) : _openDetail(tx),
                  child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    border: isLast
                        ? null
                        : Border(
                            bottom: BorderSide(color: AppTheme.subtleColor),
                          ),
                  ),
                  child: Row(
                    children: [
                      if (_selecting) ...[
                        Icon(
                          !tx.canEdit
                              ? Icons.lock_outline
                              : _selectedIds.contains(tx.id)
                                  ? Icons.check_circle
                                  : Icons.circle_outlined,
                          size: 22,
                          color: _selectedIds.contains(tx.id)
                              ? AppTheme.primaryColor
                              : AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 10),
                      ],
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          tx.isTransfer
                              ? Icons.swap_horiz
                              : tx.isAdjustment
                                  ? Icons.tune
                                  : categoryIcon(tx.categoryIcon),
                          color: color,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Tên danh mục là dòng chính; ghi chú xuống dòng nhỏ bên dưới.
                            Text(
                              tx.title,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            if (_subtitleOf(tx) case final sub?) ...[
                              const SizedBox(height: 2),
                              Text(
                                sub,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      MoneyText(
                        maxShare: 0.45,
                        _signedMoney(tx.amount, _currencyOf(tx, data.currency),
                            positive: !isOutgoing),
                        style: TextStyle(
                          color: tx.isTransfer || tx.isAdjustment || tx.excludeFromReport
                              ? AppTheme.textSecondary
                              : (isOutgoing ? Colors.red : Colors.green),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  /// Chân danh sách: vòng quay khi đang tải thêm, hoặc câu tổng kết khi đã hết.
  /// Chân danh sách của đúng kỳ đang vẽ — trước đây đọc state của cubit nên trang kề
  /// hiện tổng số giao dịch của kỳ khác.
  /// Nạp lại sau khi màn chi tiết sửa hoặc xoá.
  ///
  /// Dùng reloadNow chứ không phải _loadTransactions: thay đổi xảy ra ngoài cubit này
  /// nên cache trong nó vẫn còn "tươi" và một lượt nạp thường sẽ trả lại y nguyên danh
  /// sách cũ, kèm cả dòng vừa bị xoá.
  Future<void> _reloadAfterChange() async {
    _walletCubit.loadWallets();
    await _transactionCubit.reloadNow();
    if (!mounted) return;

    // Sửa ngày có thể đẩy giao dịch sang kỳ khác. Kỳ đang xem vừa đọc lại rồi, nhưng
    // các kỳ kề bên vẫn giữ nội dung cũ trong cache — vuốt sang là thấy dữ liệu sai.
    _prefetchNeighbours();

    // Dời sang một tháng cũ hơn mọi thứ đang có thì cần thêm tab để tới được chỗ đó.
    await _syncPeriodCount();
  }

  /// Mở chi tiết một giao dịch.
  Future<void> _openDetail(Transaction transaction) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TransactionDetailPage(
          transaction: transaction,
          // Nạp lại **trước** khi màn chi tiết đóng: sổ giao dịch hiện ra là đã đúng
          // rồi. Để nó tự nạp sau khi điều hướng thì người dùng thấy dòng vừa xoá còn
          // nằm đó thêm một nhịp rồi mới biến mất.
          onChanged: _reloadAfterChange,
        ),
      ),
    );

    // Không nạp lại ở đây: ghi vào SQLite đã bắn tín hiệu đổi dữ liệu và cubit tự nạp.
    // Gọi thêm một lượt nữa là màn hình chớp hai lần cho cùng một thao tác.
  }

  /// Dòng nhỏ dưới tên: ghi chú, kèm tên ví khi đang xem gộp nhiều ví.
  String? _subtitleOf(Transaction tx) {
    final parts = [
      ?_transferCounterparty(tx),
      ?tx.subtitle,
      // Xem gộp thì phải biết giao dịch thuộc ví nào.
      if (_selectedWalletId == null && tx.walletName != null) tx.walletName!,
      if (tx.createdByName case final name?) AppLocalizations.of(context)!.recordedBy(name),
    ];

    return parts.isEmpty ? null : parts.join(' • ');
  }

  /// `Đến <ví>` / `Từ <ví>` cho một vế chuyển tiền.
  ///
  /// Tên ví tra từ danh sách ví đang có, không chỉ dựa vào `counterWalletName` của bản
  /// ghi: bảng giao dịch trong máy chỉ lưu **id**, nên dòng đọc từ cache không mang theo
  /// tên nào cả. Chỉ dựa vào trường của bản ghi thì dòng nhỏ biến mất ngay sau lần đồng
  /// bộ đầu tiên.
  String? _transferCounterparty(Transaction tx) {
    if (!tx.isTransfer) return null;

    // Entity đã tự lo khi bản ghi còn mang tên (vừa nhận từ API).
    if (tx.counterWalletName?.trim().isNotEmpty ?? false) return null;

    final counterId = tx.counterWalletId;
    if (counterId == null) return null;

    final state = _walletCubit.state;
    if (state is! WalletLoaded) return null;

    final name = state.allWallets
        .where((w) => w.id == counterId)
        .map((w) => w.name)
        .firstOrNull;
    if (name == null || name.trim().isEmpty) return null;

    final l10n = AppLocalizations.of(context)!;
    return tx.type == TransactionType.transferOut
        ? l10n.transferToWalletName(name)
        : l10n.transferFromWalletName(name);
  }

  Widget _buildListFooter(TransactionLoaded state) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    if (state.hasMore) return const SizedBox(height: 24);

    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Text(
          l10n.allTransactionsShownCount(state.totalCount),
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
        ),
      ),
    );
  }

  String _getVietnameseWeekday(DateTime date) =>
      DateFormat.EEEE(Localizations.localeOf(context).languageCode).format(date);

  String _getMonthYear(DateTime date) {
    final locale = Localizations.localeOf(context).languageCode;
    if (locale != 'vi') return DateFormat.yMMMM(locale).format(date);

    const months = ['Tháng 1', 'Tháng 2', 'Tháng 3', 'Tháng 4', 'Tháng 5', 'Tháng 6', 'Tháng 7', 'Tháng 8', 'Tháng 9', 'Tháng 10', 'Tháng 11', 'Tháng 12'];
    return '${months[date.month - 1]} ${date.year}';
  }

  /// Bản ghi giao dịch không mang loại tiền, phải tra theo ví của nó.
  String _currencyOf(Transaction tx, String fallback) {
    final state = _walletCubit.state;
    if (state is! WalletLoaded) return fallback;

    return state.allWallets.where((w) => w.id == tx.walletId).firstOrNull?.currency ?? fallback;
  }

  /// Tổng phát sinh trong ngày, tách theo loại tiền — cộng 40 USD với 65.000 đ là số vô
  /// nghĩa. Vay/nợ và hai vế chuyển tiền cũng làm đổi số dư ví nên vẫn được tính; khi xem
  /// gộp mọi ví thì hai vế chuyển tiền tự triệt tiêu nhau.
  Map<String, double> _dayTotals(List<Transaction> transactions, String fallback) =>
      netByCurrency(transactions, (tx) => _currencyOf(tx, fallback));

  Color _getTypeColor(TransactionType type) {
    switch (type) {
      case TransactionType.income:
        return Colors.green;
      case TransactionType.expense:
        return Colors.red;
      case TransactionType.debt:
      case TransactionType.debtOut:
        return Colors.orange;
      case TransactionType.transferOut:
      case TransactionType.transferIn:
        return Colors.blueGrey;
      case TransactionType.adjustmentIncrease:
      case TransactionType.adjustmentDecrease:
        return Colors.purple;
    }
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppTheme.primaryColor;
    }
  }

  void _showWalletSelector(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = _walletCubit.state;
    final wallets = state is WalletLoaded ? state.allWallets : <Wallet>[];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.chooseWallet,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary)),
              const SizedBox(height: 8),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.all_inbox,
                      color: AppTheme.primaryColor, size: 20),
                ),
                title: Text(l10n.allWallets,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(l10n.allWalletsSubtitle),
                trailing: _selectedWalletId == null
                    ? Icon(Icons.check, color: AppTheme.primaryColor)
                    : null,
                onTap: () {
                  Navigator.pop(sheetContext);
                  _selectWallet(null);
                },
              ),
              const Divider(),
              if (wallets.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(l10n.noWalletsShort,
                      style: TextStyle(color: AppTheme.textSecondary)),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: wallets
                        .map((w) => _buildWalletItem(w, sheetContext))
                        .toList(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWalletItem(Wallet wallet, BuildContext sheetContext) {
    final color = _parseColor(wallet.color);
    final isSelected = wallet.id == _selectedWalletId;

    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10)),
        child: Icon(_walletIcon(wallet.walletType), color: color, size: 20),
      ),
      title: Text(wallet.name, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(
        walletSubtitle(AppLocalizations.of(context)!, wallet),
        style: TextStyle(
          color: wallet.balance < 0 ? Colors.red : AppTheme.textSecondary,
        ),
      ),
      trailing: isSelected ? Icon(Icons.check, color: AppTheme.primaryColor) : null,
      onTap: () {
        Navigator.pop(sheetContext);
        _selectWallet(wallet.id);
      },
    );
  }

  IconData _walletIcon(int walletType) => switch (walletType) {
        2 => Icons.account_balance,
        3 => Icons.account_balance_wallet,
        4 => Icons.savings_outlined,
        _ => Icons.payments_outlined,
      };
}