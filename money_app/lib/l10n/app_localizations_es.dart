// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Hola de nuevo';

  @override
  String get loginCreateAccount => 'Crea una cuenta nueva';

  @override
  String get loginSubtitleLogin =>
      'Inicia sesión para administrar tus finanzas';

  @override
  String get loginSubtitleRegister => 'Regístrate para empezar';

  @override
  String get fullName => 'Nombre completo';

  @override
  String get pleaseEnterFullName => 'Ingresa tu nombre completo';

  @override
  String get email => 'Correo electrónico';

  @override
  String get pleaseEnterEmail => 'Ingresa tu correo electrónico';

  @override
  String get pleaseEnterValidEmail => 'Ingresa un correo electrónico válido';

  @override
  String get password => 'Contraseña';

  @override
  String get pleaseEnterPassword => 'Ingresa tu contraseña';

  @override
  String get passwordTooShort =>
      'La contraseña debe tener al menos 6 caracteres';

  @override
  String get login => 'Iniciar sesión';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get or => 'O';

  @override
  String get continueWithGoogle => 'Continuar con Google';

  @override
  String get noAccountYetRegister => '¿No tienes cuenta? Regístrate';

  @override
  String get alreadyHaveAccountLogin => '¿Ya tienes cuenta? Inicia sesión';

  @override
  String get language => 'Idioma';

  @override
  String get chooseLanguage => 'Elegir idioma';

  @override
  String get chooseWallet => 'Elegir billetera';

  @override
  String get noWalletsYetCreateOne =>
      'Aún no hay billeteras. ¡Crea una primero!';

  @override
  String get note => 'Nota';

  @override
  String get enterNote => 'Escribe una nota';

  @override
  String get chooseCategory => 'Elegir categoría';

  @override
  String get tabExpense => 'Gasto';

  @override
  String get tabIncome => 'Ingreso';

  @override
  String get tabDebt => 'Deuda';

  @override
  String get otherGroup => 'Otro';

  @override
  String get noCategoriesForThisType => 'Aún no hay categorías de este tipo';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Ninguna categoría coincide con \"$keyword\"';
  }

  @override
  String get search => 'Buscar';

  @override
  String get account => 'Cuenta';

  @override
  String get reload => 'Recargar';

  @override
  String get manageAccount => 'Administrar cuenta';

  @override
  String get savingsGoals => 'Metas de ahorro';

  @override
  String get reminders => 'Recordatorios';

  @override
  String get loggedInDevices => 'Dispositivos conectados';

  @override
  String get changePassword => 'Cambiar contraseña';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Claro';

  @override
  String get support => 'Ayuda';

  @override
  String get aboutUs => 'Acerca de';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String appVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get defaultUserName => 'Usuario';

  @override
  String get freeAccountUpgrade => 'Cuenta gratuita';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · hasta el $until';
  }

  @override
  String get myWallets => 'Mis billeteras';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count billeteras',
      one: '$count billetera',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Información de la cuenta';

  @override
  String fullNameValue(String name) {
    return 'Nombre completo: $name';
  }

  @override
  String emailValue(String email) {
    return 'Correo: $email';
  }

  @override
  String get close => 'Cerrar';

  @override
  String get currentPassword => 'Contraseña actual';

  @override
  String get newPasswordMinLength => 'Contraseña nueva (mínimo 6 caracteres)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'Después del cambio, puedes cerrar la sesión en los demás dispositivos conectados.';

  @override
  String get logoutAllDevicesTitle =>
      '¿Cerrar sesión en los demás dispositivos?';

  @override
  String get logoutAllDevicesQuestion =>
      '¿Quieres cerrar la sesión en todos los demás dispositivos conectados?';

  @override
  String get keepAllDevicesLoggedIn => 'No, mantenerlos';

  @override
  String get logoutAllDevicesConfirm => 'Cerrar todas';

  @override
  String get cancel => 'Cancelar';

  @override
  String get change => 'Cambiar';

  @override
  String get logoutConfirmMessage => '¿Cerrar sesión en este dispositivo?';

  @override
  String get registerTitle => 'Registrarse';

  @override
  String get confirmPassword => 'Confirmar contraseña';

  @override
  String get pleaseConfirmPassword => 'Confirma tu contraseña';

  @override
  String get passwordsDoNotMatch => 'Las contraseñas no coinciden';

  @override
  String get navOverview => 'Resumen';

  @override
  String get navTransactions => 'Transacciones';

  @override
  String get navBudget => 'Presupuesto';

  @override
  String get navTransactionSingular => 'Transacción';

  @override
  String get transfer => 'Transferencia';

  @override
  String get recurringShort => 'Recurrente';

  @override
  String get addNew => 'Agregar';

  @override
  String get couldNotLoadOverview =>
      'No se pudieron cargar los datos del resumen';

  @override
  String get retry => 'Reintentar';

  @override
  String get totalBalance => 'Saldo total';

  @override
  String totalBalanceExcluding(int count) {
    return 'Saldo total (sin $count billeteras ocultas)';
  }

  @override
  String get totalBalanceHelpText =>
      'Este es el saldo total de todas tus billeteras.';

  @override
  String viewAllCount(int count) {
    return 'Ver todo ($count)';
  }

  @override
  String get noWalletsYet => 'Aún no hay billeteras';

  @override
  String get notEnoughDataThisMonth =>
      'No hay datos suficientes para analizar este mes';

  @override
  String get totalExpense => 'Gasto total';

  @override
  String totalSpentValue(String amount) {
    return 'Total gastado: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Mes $month/$year';
  }

  @override
  String get average => 'Promedio';

  @override
  String perDayValue(String amount) {
    return '$amount/día';
  }

  @override
  String get viewDetails => 'Ver detalles';

  @override
  String get noPreviousMonthToCompare => 'sin mes anterior para comparar';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent% vs. el mes pasado';
  }

  @override
  String get spendingInsight => 'Análisis de este mes';

  @override
  String get previousPeriod => 'Período anterior';

  @override
  String get nextPeriod => 'Período siguiente';

  @override
  String get choosePeriod => 'Elegir período';

  @override
  String get spendingInsightHelpText =>
      'La categoría en la que más gastas este mes, tu gasto diario promedio y una comparación con el mes pasado.';

  @override
  String get reportThisMonth => 'Informe de este mes';

  @override
  String reportForMonth(int month, int year) {
    return 'Informe de $month/$year';
  }

  @override
  String get viewReport => 'Ver informe';

  @override
  String get totalSpentLabel => 'Total gastado';

  @override
  String get totalIncome => 'Ingreso total';

  @override
  String get reportPageTitle => 'Informe';

  @override
  String get netIncomeLabel => 'Ingreso neto';

  @override
  String get viewDetailsAction => 'Ver detalles';

  @override
  String get netIncomeDetailTitle => 'Detalle del ingreso neto';

  @override
  String get expenseDetailTitle => 'Detalle de gastos';

  @override
  String get incomeDetailTitle => 'Detalle de ingresos';

  @override
  String reportExcludedNote(int count) {
    return 'El saldo no incluye $count billetera(s) excluida(s) del total. Los ingresos y gastos sí incluyen todas las billeteras.';
  }

  @override
  String get incomeShortLabel => 'Ingreso';

  @override
  String get expenseShortLabel => 'Gasto';

  @override
  String get reportByGroupLabel => 'Informe por grupo';

  @override
  String get viewGroupReportAction => 'Ver informe por grupo';

  @override
  String get debtLabel => 'Deuda';

  @override
  String get lendLabel => 'Préstamos';

  @override
  String get otherShortLabel => 'Otro';

  @override
  String get chooseWalletScopeTitle => 'Elegir alcance';

  @override
  String get reportHelpMessage =>
      'Las cifras provienen de las transacciones registradas en este dispositivo, para el período y las billeteras seleccionados arriba. El dinero que te prestan cuenta como ingreso, y lo que prestas o devuelves cuenta como gasto, porque ambos cambian el saldo real de la billetera.';

  @override
  String get noDataForPeriod =>
      'No hay transacciones registradas en este período';

  @override
  String get chooseGroupLabel => 'Elegir grupo';

  @override
  String get chooseGroupToViewReport => 'Elige un grupo para ver su informe';

  @override
  String get dailyAverageLabel => 'Promedio diario';

  @override
  String get compareToThreeMonthsAvgLabel =>
      'Comparar con el promedio de 3 meses';

  @override
  String get showAction => 'Mostrar';

  @override
  String get hideAction => 'Ocultar';

  @override
  String get detailsTabLabel => 'Detalles';

  @override
  String get trendTabLabel => 'Tendencia';

  @override
  String get transactionListLink => 'Lista de transacciones';

  @override
  String get overspent => 'Gastado de más';

  @override
  String get remainingThisMonth => 'Restante este mes';

  @override
  String get noIncomeRecordedThisMonth => 'Sin ingresos registrados este mes';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'Gastaste el $percent% de tus ingresos';
  }

  @override
  String get quickActions => 'Acciones rápidas';

  @override
  String get goals => 'Metas';

  @override
  String get proPlan => 'Plan Pro';

  @override
  String get recentTransactions => 'Transacciones recientes';

  @override
  String get viewAll => 'Ver todo';

  @override
  String get noTransactionsYet => 'Aún no hay transacciones';

  @override
  String get topSpending => 'Mayores gastos';

  @override
  String get noExpensesThisMonth => 'Sin gastos registrados este mes';

  @override
  String get countedTowardTotal => 'Se incluyen en el total';

  @override
  String get notCountedTowardTotal => 'No se incluyen en el total';

  @override
  String get done => 'Listo';

  @override
  String get edit => 'Editar';

  @override
  String get grandTotal => 'Total general';

  @override
  String get grandTotalHelpText =>
      'El saldo total de las billeteras incluidas en el total, sin las que marcaste como excluidas. Las billeteras en otras monedas se muestran aparte porque la app no convierte tipos de cambio.';

  @override
  String get addWallet => 'Agregar billetera';

  @override
  String get linkService => 'Vincular un servicio';

  @override
  String deleteWalletTitle(String name) {
    return '¿Eliminar \"$name\"?';
  }

  @override
  String get deleteWalletMessage =>
      'Todas las transacciones de esta billetera se eliminarán con ella y no se podrán recuperar. Las transferencias ya enviadas a otras billeteras se conservan.';

  @override
  String get delete => 'Eliminar';

  @override
  String get addWalletTitle => 'Agregar billetera';

  @override
  String get chooseWalletType => 'Elegir tipo de billetera';

  @override
  String get walletTypeCash => 'Efectivo';

  @override
  String get walletTypeCashSubtitle => 'Dinero en efectivo';

  @override
  String get walletTypeBank => 'Banco';

  @override
  String get walletTypeBankSubtitle => 'Cuenta bancaria, tarjeta de débito';

  @override
  String get walletTypeEWallet => 'Billetera electrónica';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Billetera de ahorro';

  @override
  String get walletTypeSavingsSubtitle => 'Dinero ahorrado';

  @override
  String get later => 'Más tarde';

  @override
  String get currencyLabel => 'Moneda';

  @override
  String get currencyListLoadError =>
      'No se pudo cargar la lista de monedas. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get linkedBank => 'Banco vinculado';

  @override
  String get notLinked => 'Sin vincular';

  @override
  String get noNoteYet => 'Aún sin nota';

  @override
  String get excludeFromTotal => 'Excluir del total';

  @override
  String get excludeFromTotalHelpText =>
      'Excluir esta billetera del saldo total que se muestra en la pantalla de inicio';

  @override
  String get action => 'Acción';

  @override
  String get transferToAnotherWallet => 'Transferir a otra billetera';

  @override
  String get deleteWallet => 'Eliminar billetera';

  @override
  String get currencyVnd => 'Dong vietnamita';

  @override
  String get currencyUsd => 'Dólar estadounidense';

  @override
  String get currencyEur => 'Euro';

  @override
  String get couldNotLoadGoals => 'No se pudieron cargar las metas';

  @override
  String get addGoal => 'Agregar meta';

  @override
  String get noGoalsYet => 'Aún no hay metas';

  @override
  String get goalExplanation =>
      'Una meta es una billetera de ahorro con un monto objetivo: al poner dinero en ella, la meta avanza sola, sin hacer nada más.';

  @override
  String get createGoal => 'Crear meta';

  @override
  String get goalReached => 'Meta alcanzada 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'faltan $amount';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '$days día',
    );
    return '$_temp0 de retraso';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Quedan $days días',
      one: 'Queda $days día',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'necesitas $amount/mes';
  }

  @override
  String get goalStatusCompleted => 'Completadas';

  @override
  String get goalStatusOverdue => 'Atrasadas';

  @override
  String get goalStatusInProgress => 'En curso';

  @override
  String get editWallet => 'Editar billetera';

  @override
  String addWalletTypeTitle(String type) {
    return 'Agregar $type';
  }

  @override
  String get walletName => 'Nombre de la billetera';

  @override
  String get walletNameHint => 'p. ej., Efectivo';

  @override
  String get currentAmount => 'Monto actual';

  @override
  String get initialBalance => 'Saldo inicial';

  @override
  String get chooseBank => 'Elegir un banco';

  @override
  String get goalTarget => 'Objetivo';

  @override
  String get endDate => 'Fecha de fin';

  @override
  String get noDeadlineSet => 'Sin fecha límite';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Excluir esta billetera del saldo total';

  @override
  String get save => 'Guardar';

  @override
  String get keypadDone => 'LISTO';

  @override
  String get needAtLeastTwoWallets =>
      'Necesitas al menos 2 billeteras para transferir dinero.\nPrimero crea otra billetera.';

  @override
  String get fromWallet => 'Desde la billetera';

  @override
  String get transferFromWalletTitle => 'Transferir desde la billetera';

  @override
  String get toWallet => 'A la billetera';

  @override
  String get transferToWalletTitle => 'Transferir a la billetera';

  @override
  String get transferAmount => 'Monto a transferir';

  @override
  String get receivedAmount => 'Monto recibido';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'Las dos billeteras usan monedas distintas ($from → $to), así que debes ingresar el monto realmente recibido.';
  }

  @override
  String get transferDate => 'Fecha de la transferencia';

  @override
  String get afterTransfer => 'Después de la transferencia';

  @override
  String get balanceAdjustmentTitle => 'Ajustar saldo';

  @override
  String get currentBalanceLabel => 'Saldo actual';

  @override
  String get actualBalanceLabel => 'Saldo real';

  @override
  String get chooseWalletToAdjustTitle => 'Elige una billetera para ajustar';

  @override
  String get balanceAlreadyMatchesMessage =>
      'El saldo ya coincide, no hace falta ajustarlo.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'El saldo aumentará en $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'El saldo disminuirá en $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Saldo ajustado';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'No se pudo ajustar el saldo: $message';
  }

  @override
  String get duplicate => 'Duplicar';

  @override
  String get deleteTransactionAction => 'Eliminar transacción';

  @override
  String get deleteTransferConfirmMessage =>
      '¿Eliminar esta transferencia? Se eliminarán los dos lados en ambas billeteras.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return '¿Eliminar \"$title\"? Se recalculará el saldo de la billetera.';
  }

  @override
  String get editTransaction => 'Editar transacción';

  @override
  String get addTransaction => 'Agregar transacción';

  @override
  String get chooseAccount => 'Elegir cuenta';

  @override
  String get amount => 'Monto';

  @override
  String get category => 'Categoría';

  @override
  String get allWallets => 'Todas las billeteras';

  @override
  String get selectedWalletFallback => 'Billetera seleccionada';

  @override
  String get searchTransactionsTooltip => 'Buscar transacciones';

  @override
  String get searchByNameNoteCategoryHint =>
      'Buscar por nombre, nota o categoría';

  @override
  String get closeSearchTooltip => 'Cerrar búsqueda';

  @override
  String get optionsTooltip => 'Opciones';

  @override
  String get fromDate => 'Desde la fecha';

  @override
  String get toDate => 'Hasta la fecha';

  @override
  String get moneyIn => 'Entradas';

  @override
  String get moneyOut => 'Salidas';

  @override
  String get walletTransferRow => 'Transferencia entre billeteras';

  @override
  String get transferMovedInsideTooltip =>
      'Dinero movido entre tus propias billeteras.\nNo es ingreso ni gasto, así que no se cuenta en las dos filas de arriba.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Dinero transferido desde otra de tus billeteras.\nNo es ingreso ni gasto, así que no se cuenta en las dos filas de arriba.';

  @override
  String get balanceAdjustmentRow => 'Ajuste de saldo';

  @override
  String get balanceAdjustmentTooltip =>
      'El saldo de la billetera se corrigió para que coincida con la realidad.\nNo es ingreso ni gasto, así que no se cuenta en las dos filas de arriba.';

  @override
  String get viewByGroupMenuItem => 'Ver por grupo';

  @override
  String get bulkDeleteMenuItem => 'Eliminar varias transacciones';

  @override
  String get adjustBalanceMenuItem => 'Ajustar saldo';

  @override
  String get syncWalletMenuItem => 'Sincronizar billetera';

  @override
  String get syncWalletSuccessLog => 'Sincronizado';

  @override
  String syncWalletFailedLog(String message) {
    return 'Error al sincronizar: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return 'Seleccionadas: $count';
  }

  @override
  String get cancelSelectionTooltip => 'Cancelar selección';

  @override
  String get deleteSelectedAction => 'Eliminar';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transacciones',
      one: '$count transacción',
    );
    return '¿Eliminar $_temp0?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'Se recalcularán los saldos de las billeteras. Si seleccionaste una transferencia, también se eliminará su otro lado en la otra billetera.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'No se pudieron eliminar $failed/$total transacciones: $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se eliminaron $count transacciones',
      one: 'Se eliminó $count transacción',
    );
    return '$_temp0';
  }

  @override
  String get selectModeEnterTooltip => 'Seleccionar varias';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Ninguna transacción cargada coincide con \"$keyword\"';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return 'Transacciones cargadas que coinciden con \"$keyword\": $count';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Solo se cuentan las transacciones en $currency. Las billeteras en $walletNames no se suman aquí.';
  }

  @override
  String balanceOfWallet(String name) {
    return 'Saldo en $name';
  }

  @override
  String get balanceLabel => 'Saldo';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count billeteras ocultas',
      one: '$count billetera oculta',
    );
    return 'Saldo (incluye $_temp0)';
  }

  @override
  String get couldNotLoadTransactions =>
      'No se pudieron cargar las transacciones';

  @override
  String noTransactionsInPeriod(String period) {
    return 'No hay transacciones en \"$period\"';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Ninguna transacción coincide con \"$keyword\"';
  }

  @override
  String transferToWalletName(String name) {
    return 'A $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'De $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'Se muestran todas las transacciones ($count)';
  }

  @override
  String get noWalletsShort => 'Aún no hay billeteras';

  @override
  String get allWalletsSubtitle =>
      'Reunir las transacciones de todas tus billeteras';

  @override
  String get budgetTitle => 'Presupuesto';

  @override
  String get previousMonth => 'Mes anterior';

  @override
  String get nextMonth => 'Mes siguiente';

  @override
  String monthSlashYear(int month, int year) {
    return 'Mes $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'No se pudieron cargar los presupuestos';

  @override
  String get noBudgetsYet => 'Aún no hay presupuestos';

  @override
  String get createBudgetToTrackSpending =>
      'Crea un presupuesto para controlar tus gastos';

  @override
  String get createBudget => 'Crear presupuesto';

  @override
  String get spentLabel => 'Gastado';

  @override
  String get overLimit => 'Excedido';

  @override
  String get remaining => 'Restante';

  @override
  String get deleteBudgetTitle => 'Eliminar presupuesto';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return '¿Eliminar el límite \"$name\"?';
  }

  @override
  String get overallTotal => 'Total general';

  @override
  String get editBudget => 'Editar presupuesto';

  @override
  String get addBudget => 'Agregar presupuesto';

  @override
  String get lockedFieldsNote =>
      'La categoría y el período no se pueden cambiar después de crearlo. Para cambiarlos, elimina este presupuesto y crea uno nuevo.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'Ya hay un presupuesto general para el período $range. Edítalo en lugar de crear uno nuevo.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'Ya hay un presupuesto de la categoría $category que coincide con el período $range.';
  }

  @override
  String get budgetCalculationTitle => 'Cómo se calcula el presupuesto';

  @override
  String get budgetCalculationExplanation =>
      'Lo gastado solo incluye los gastos dentro del período exacto y en billeteras de la misma moneda. Las transacciones registradas por adelantado para el próximo período aún no se cuentan. Cada categoría solo puede tener un presupuesto por período, y los períodos no pueden superponerse.';

  @override
  String get periodTypeLabel => 'Tipo de período';

  @override
  String get choosePeriodType => 'Elegir tipo de período';

  @override
  String get periodTypeDay => 'Día';

  @override
  String get periodTypeWeek => 'Semana';

  @override
  String get periodTypeMonth => 'Mes';

  @override
  String get periodTypeQuarter => 'Trimestre';

  @override
  String get periodTypeYear => 'Año';

  @override
  String get periodTypeAll => 'Todo';

  @override
  String get periodTypeCustom => 'Personalizado';

  @override
  String get timeRangeSheetTitle => 'Intervalo de tiempo';

  @override
  String get periodAppliedLabel => 'Período aplicado';

  @override
  String get customStartDateLabel => 'Desde';

  @override
  String get customEndDateLabel => 'Hasta';

  @override
  String get repeatBudgetLabel => 'Repetir';

  @override
  String get repeatBudgetHelpText =>
      'Cuando termina este período, el siguiente se crea automáticamente con la misma duración y el mismo límite.';

  @override
  String get editRecurringTransactionTitle => 'Editar transacción recurrente';

  @override
  String get recurringTransactionTitle => 'Transacción recurrente';

  @override
  String get descriptionLabel => 'Descripción';

  @override
  String get walletLabel => 'Billetera';

  @override
  String get loadingEllipsis => 'Cargando...';

  @override
  String get repeatLabel => 'Repetir';

  @override
  String get startFrom => 'Empieza el';

  @override
  String get endLabel => 'Termina';

  @override
  String get noLimit => 'Sin límite';

  @override
  String get dayOfMonthLabel => 'Día del mes';

  @override
  String followStartDate(int day) {
    return 'Igual que la fecha de inicio ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'Día $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' el día $day';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, registra automáticamente $amount ($category) en la billetera $wallet.';
  }

  @override
  String get couldNotLoadList => 'No se pudo cargar la lista';

  @override
  String get addRule => 'Agregar regla';

  @override
  String get noRecurringTransactionsYet =>
      'Aún no hay transacciones recurrentes';

  @override
  String get recurringTransactionExplanation =>
      'Crea reglas para lo que se repite, como el alquiler, el salario o las suscripciones: la app registrará la transacción automáticamente en su fecha.';

  @override
  String nextOccurrence(String date) {
    return 'Próxima: $date';
  }

  @override
  String get paused => 'En pausa';

  @override
  String get holdToDelete => 'Mantén presionado para eliminar';

  @override
  String get deleteRuleTitle => 'Eliminar regla';

  @override
  String deleteRuleConfirmMessage(String description) {
    return '¿Eliminar \"$description\"? Las transacciones ya generadas se conservan.';
  }

  @override
  String get editReminder => 'Editar recordatorio';

  @override
  String get newReminder => 'Nuevo recordatorio';

  @override
  String get whatToRemind => 'Qué recordar';

  @override
  String get whatToRemindHint => 'P. ej., Pagar el alquiler';

  @override
  String get reminderTypeLabel => 'Tipo de recordatorio';

  @override
  String get typeBill => 'Factura';

  @override
  String get typeCustom => 'Personalizado';

  @override
  String get reminderDateLabel => 'Fecha del recordatorio';

  @override
  String get reminderTimeLabel => 'Hora del recordatorio';

  @override
  String get relatedBudgetLabel => 'Presupuesto relacionado';

  @override
  String get relatedGoalLabel => 'Meta relacionada';

  @override
  String get notAttached => 'Sin asociar';

  @override
  String get reminderHintText =>
      'Tu teléfono mostrará una notificación a la hora del recordatorio, incluso sin conexión.';

  @override
  String get noBudgetsToAttach => 'Aún no hay presupuestos para asociar.';

  @override
  String get noGoalsToAttach => 'Aún no hay metas para asociar.';

  @override
  String get reminderHintWeb =>
      'La versión web no puede enviar notificaciones, así que revisa Recordatorios para ver lo pendiente. Usa la app del teléfono para recibir avisos a tiempo.';

  @override
  String get remindersTitle => 'Recordatorios';

  @override
  String get couldNotLoadReminders => 'No se pudieron cargar los recordatorios';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'Pendientes';

  @override
  String get doneSection => 'Listo';

  @override
  String get addReminder => 'Agregar recordatorio';

  @override
  String get noRemindersYet => 'Aún no hay recordatorios';

  @override
  String get reminderListExplanation =>
      'Lleva el control de lo que vence, como el alquiler, las deudas o la revisión de tu presupuesto, para que no se te pase nada.';

  @override
  String get unmark => 'Desmarcar';

  @override
  String get markDone => 'Marcar como hecho';

  @override
  String get holdToDeleteMultiline => 'Mantén para\neliminar';

  @override
  String dueNow(String time) {
    return 'Vence ahora: $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '$days día',
    );
    return '$_temp0 de retraso: $time';
  }

  @override
  String todayAt(String time) {
    return 'Hoy $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Mañana $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Quedan $days días',
      one: 'Queda $days día',
    );
    return '$_temp0: $time';
  }

  @override
  String get deleteReminderTitle => 'Eliminar recordatorio';

  @override
  String deleteReminderConfirmMessage(String title) {
    return '¿Eliminar \"$title\"?';
  }

  @override
  String get upgradePlanPageTitle => 'Mejorar plan';

  @override
  String get upgradeAccountHeading => 'Mejorar cuenta';

  @override
  String get inUse => 'En uso';

  @override
  String expiresOn(String date) {
    return 'Vence el $date';
  }

  @override
  String get logoutDeviceTooltip => 'Cerrar sesión en este dispositivo';

  @override
  String get logoutDeviceTitle => '¿Cerrar sesión en este dispositivo?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return 'Se cerrará la sesión en $deviceName y habrá que iniciarla de nuevo.\n\nTus datos no se ven afectados: las billeteras, transacciones y presupuestos siguen en el servidor.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'Dispositivos en uso: $used/$max';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Alcanzaste el límite. Cierra la sesión en un dispositivo antes de agregar otro.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max billeteras',
      one: '$max billetera',
    );
    return 'El plan gratuito permite hasta $_temp0. Necesitas Premium para crear más.';
  }

  @override
  String get freePlanCategoryLimit =>
      'El plan gratuito no permite crear categorías de gastos. Puedes seguir usando las predeterminadas.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'El plan gratuito no permite crear categorías de gastos. Elige una categoría predeterminada para: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'La cantidad máxima de dispositivos depende de tu plan de suscripción.';

  @override
  String get deviceCalculationTitle => 'Cómo se cuentan los dispositivos';

  @override
  String get deviceCalculationExplanation =>
      'Cada dispositivo se cuenta una sola vez, aunque inicies sesión en él varias veces. Al cerrar sesión, el lugar se libera de inmediato. Si reinstalas la app, se cuenta como un dispositivo nuevo.';

  @override
  String get noDevicesRecordedYet => 'Aún no hay dispositivos registrados';

  @override
  String get pullToReloadHint =>
      'Desliza hacia abajo para recargar. Si sigue vacío, vuelve a iniciar sesión.';

  @override
  String get currentDeviceBadge => 'Este dispositivo';

  @override
  String lastActive(String label) {
    return 'Activo: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices dispositivos',
      one: '$maxDevices dispositivo',
    );
    return 'Llegaste a $_temp0';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Elige un dispositivo para cerrar su sesión y luego se iniciará en este.';

  @override
  String get phoneNumberLabel => 'Número de teléfono';

  @override
  String get phoneNumberHint => 'P. ej., 0912345678';

  @override
  String get dateOfBirthLabel => 'Fecha de nacimiento';

  @override
  String get notSetYet => 'Sin definir';

  @override
  String get addressLabel => 'Dirección';

  @override
  String get addressHint => 'P. ej., 1 ABC Street, District 1, HCMC';

  @override
  String get convertCurrencyTooltip => 'Convertir desde otra moneda';

  @override
  String get convertCurrencyTitle => 'Convertir con tipo de cambio';

  @override
  String get convertFromLabel => 'Desde';

  @override
  String get convertAmountHint => 'Ingresa un monto';

  @override
  String get applyAction => 'Aplicar';

  @override
  String get checkRateAction => 'Ver tipo de cambio';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Convertido desde $amount con un tipo de cambio de referencia.';
  }

  @override
  String get convertHelperNote =>
      'Es solo una sugerencia al ingresar el monto: no se aplica automáticamente a los saldos ni a los totales.';

  @override
  String get insightWeekTitle => 'Esta semana vs. la pasada';

  @override
  String get insightMonthTitle => 'Este mes vs. el pasado';

  @override
  String get thisWeekLabel => 'Esta semana';

  @override
  String get lastWeekLabel => 'Semana pasada';

  @override
  String get thisMonthLabel => 'Este mes';

  @override
  String get noPreviousPeriodToCompare =>
      'Aún no hay datos del período anterior';

  @override
  String get insightHelpText =>
      'Compara las entradas y salidas de dinero entre dos períodos consecutivos. Es solo una referencia: no afecta los saldos ni los totales guardados.';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get displaySection => 'Pantalla';

  @override
  String get systemSection => 'Sistema';

  @override
  String get databaseSection => 'Base de datos';

  @override
  String get firstDayOfWeekLabel => 'Primer día de la semana';

  @override
  String get weekdayMonday => 'Lunes';

  @override
  String get weekdaySunday => 'Domingo';

  @override
  String get moneyDisplayStyleLabel => 'Formato de los montos';

  @override
  String get moneyAbbreviateLabel => 'Abreviar montos grandes';

  @override
  String get moneyShowCurrencyUnitLabel => 'Mostrar la moneda';

  @override
  String get moneyAlwaysShowDecimalsSection => 'Mostrar siempre los decimales';

  @override
  String get moneyDecimalSeparatorSection => 'Separador decimal';

  @override
  String get moneyNegativeStyleSection =>
      'Estilo de números positivos/negativos';

  @override
  String get moneyNegativeStyleDefault => 'Color predeterminado';

  @override
  String get moneyNegativeStyleSign => 'Usar signo +/-';

  @override
  String get moneyNegativeStyleParentheses => 'Usar paréntesis ( )';

  @override
  String get dateFormatLabel => 'Formato de fecha';

  @override
  String get overviewDisplayModeLabel => 'Vista del resumen';

  @override
  String get chooseOverviewDisplayMode => 'Elegir vista';

  @override
  String get overviewModeMoneyInOut => 'Entradas/Salidas';

  @override
  String get overviewModeBalance => 'Saldo inicial/final';

  @override
  String get openingBalanceLabel => 'Saldo inicial del período';

  @override
  String get closingBalanceLabel => 'Saldo final del período';

  @override
  String get todayAllowance => 'Disponible para gastar hoy';

  @override
  String get todayAllowanceOver => 'Presupuesto de este mes excedido';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'quedan $days días',
      one: 'queda $days día',
    );
    return 'Según los presupuestos mensuales, $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'Límites mensuales';

  @override
  String periodLimitTitle(String period) {
    return 'Límites: $period';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Quedan $days días',
      one: 'Queda $days día',
    );
    return '$_temp0, $amount por día';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Quedan $days días',
      one: 'Queda $days día',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => 'Mensual';

  @override
  String get budgetGroupOther => 'Otros períodos';

  @override
  String budgetOverBy(String amount) {
    return 'Excedido por $amount';
  }

  @override
  String budgetLeft(String amount) {
    return 'Quedan $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Límite: $amount';
  }

  @override
  String get budgetProjected => 'Previsto';

  @override
  String get noBudgetsForFilter =>
      'No hay presupuestos de este tipo de período';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'Al presupuesto $name le quedan $left; después de esto, $after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'Al presupuesto $name le quedan $left; con esto se excede por $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'El presupuesto $name ya se excedió por $over';
  }

  @override
  String get filterAll => 'Todo';

  @override
  String get filterExpense => 'Gasto';

  @override
  String get filterIncome => 'Ingreso';

  @override
  String get filterDebt => 'Deuda';

  @override
  String get filterTransfer => 'Transferencia';

  @override
  String get noTransactionsOfType =>
      'No hay transacciones de este tipo en este período';

  @override
  String get moneyDifference => 'Diferencia';

  @override
  String get otherCategory => 'Otro';

  @override
  String get accountGroupMoney => 'Mi dinero';

  @override
  String get accountGroupSecurity => 'Seguridad y ajustes';

  @override
  String get freePlanShort => 'Gratis';

  @override
  String get yesterdayShort => 'Ayer';

  @override
  String get todayShort => 'Hoy';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get forgotPasswordTitle => 'Recuperar contraseña';

  @override
  String get forgotPasswordIntro =>
      'Ingresa el correo con el que te registraste. Te enviaremos un enlace para crear una contraseña nueva.';

  @override
  String get sendResetLink => 'Enviar enlace';

  @override
  String get backToLogin => 'Volver a iniciar sesión';

  @override
  String get resendResetLink => '¿No te llegó? Enviar de nuevo';

  @override
  String get resetLinkSentTitle => 'Revisa tu correo';

  @override
  String resetLinkSentMessage(String email) {
    return 'Si $email está registrado, en unos minutos llegará un enlace para restablecer la contraseña. Revisa también la carpeta de spam.';
  }

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteForever => 'Eliminar para siempre';

  @override
  String get deleteAccountWarningTitle => 'Esto no se puede deshacer';

  @override
  String get deleteAccountWarning =>
      'Todas tus billeteras, transacciones, presupuestos, metas, recordatorios y tu plan actual se eliminarán del servidor y de este dispositivo. Exporta antes un CSV si quieres conservar una copia.';

  @override
  String get deleteAccountPasswordHint =>
      'Ingresa tu contraseña para confirmar';

  @override
  String get deleteAccountGoogleHint =>
      '¿Te registraste con Google y no tienes contraseña?';

  @override
  String get confirmWithGoogle => 'Confirmar con Google';

  @override
  String get deleteAccountConfirmTitle => '¿Eliminar esta cuenta?';

  @override
  String get deleteAccountConfirmMessage =>
      'Todos los datos se eliminan de inmediato y no se pueden recuperar.';

  @override
  String get newCategory => 'Nueva categoría';

  @override
  String get parentCategoryLabel => 'Categoría principal';

  @override
  String get noParentCategory => 'Ninguna';

  @override
  String get futureTransactionHint =>
      'Programada: el saldo solo cambia en esta fecha.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Incluye los gastos de las subcategorías: $names';
  }

  @override
  String get addCategory => 'Agregar categoría';

  @override
  String get editCategory => 'Editar categoría';

  @override
  String get categoryNameHint => 'Nombre de la categoría';

  @override
  String get categoryGroupLabel => 'Grupo';

  @override
  String get chooseCategoryGroup => 'Elegir un grupo';

  @override
  String get chooseIcon => 'Elige un ícono';

  @override
  String get iconGroupFamily => 'Familia';

  @override
  String get iconGroupMoney => 'Dinero';

  @override
  String get iconLabel => 'Ícono';

  @override
  String get myCategoriesSection => 'Tuyas';

  @override
  String get systemCategoriesSection => 'Predeterminadas';

  @override
  String get noCustomCategories =>
      'No has creado ninguna categoría. Toca para agregar una.';

  @override
  String get categoryHidden => 'Ocultas';

  @override
  String get hideCategory => 'Ocultar';

  @override
  String get showCategory => 'Volver a mostrar';

  @override
  String deleteCategoryTitle(String name) {
    return '¿Eliminar la categoría $name?';
  }

  @override
  String get deleteCategoryMessage =>
      'Tus transacciones y presupuestos no se ven afectados. Una categoría en uso solo se puede ocultar, no eliminar.';

  @override
  String get accountGroupInfo => 'Información';

  @override
  String get contactUs => 'Contáctanos';

  @override
  String get registerAgreement =>
      'Al crear una cuenta, aceptas los [Términos de uso] y la [Política de privacidad].';

  @override
  String get termsOfUse => 'Términos de uso';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get openSourceLicenses => 'Licencias de código abierto';

  @override
  String get aboutDescription =>
      'Controla tus gastos, billeteras, presupuestos y metas de ahorro.';

  @override
  String get faqCurrencyQ =>
      '¿Por qué mi billetera en USD no se suma al total?';

  @override
  String get faqCurrencyA =>
      'Cada moneda se cuenta por separado y nunca se convierte. Los tipos de cambio varían a diario, así que un total combinado no sería un saldo real.';

  @override
  String get faqFutureQ =>
      '¿Las transacciones futuras cuentan en mi presupuesto?';

  @override
  String get faqFutureA =>
      'Todavía no. Una transacción registrada por adelantado solo cuenta como gasto cuando llega su fecha.';

  @override
  String get faqAllowanceQ =>
      '¿Cómo se calcula \"disponible para gastar hoy\"?';

  @override
  String get faqAllowanceA =>
      'Es lo que queda de tu presupuesto mensual dividido entre los días restantes, incluido hoy. La tarjeta se oculta si no tienes un presupuesto mensual.';

  @override
  String get faqOfflineQ => '¿Puedo usar la app sin conexión?';

  @override
  String get faqOfflineA =>
      'Sí, para billeteras, transacciones y presupuestos: se envían cuando vuelves a tener conexión. Las categorías, los recordatorios y las transacciones recurrentes necesitan conexión.';

  @override
  String get faqCategoryQ => '¿Por qué no puedo eliminar una categoría?';

  @override
  String get faqCategoryA =>
      'Una categoría usada en una transacción, un presupuesto o una regla recurrente solo se puede ocultar. Deja de aparecer al elegir, pero tu historial queda intacto.';

  @override
  String get faqDeviceQ => '¿Perderé mis datos si cambio de teléfono?';

  @override
  String get faqDeviceA =>
      'No. Inicia sesión con la misma cuenta y se descargan automáticamente. Antes, abre la app con conexión en tu teléfono anterior para que se envíe lo registrado sin conexión.';

  @override
  String get comingSoon => 'Próximamente';

  @override
  String get plansComingSoonMessage =>
      'Estos planes aún están en preparación y no se pueden comprar todavía. Todo lo de la versión gratuita sigue funcionando como siempre.';

  @override
  String get transactionTypeLabel => 'Tipo de transacción';

  @override
  String get categoryTypeLabel => 'Tipo de categoría';

  @override
  String get clearFilter => 'Quitar filtro';

  @override
  String get shareWallet => 'Compartir billetera';

  @override
  String get inviteByEmail => 'Invitar por correo';

  @override
  String get shareWalletExplanation =>
      'Las personas que invites deben aceptar antes de ver la billetera. Podrán ver todas sus transacciones y los nombres de las categorías que creaste. Solo tú puedes editar o eliminar la billetera e invitar a otras personas.';

  @override
  String get shareWaiting => 'Pendiente de aceptación';

  @override
  String get permissionView => 'Solo ver';

  @override
  String get permissionWrite => 'Puede agregar transacciones';

  @override
  String get permissionViewDescription =>
      'Puede ver el saldo y las transacciones, pero no cambiar nada.';

  @override
  String get permissionWriteDescription =>
      'Puede agregar transacciones, y editar o eliminar las que agregó.';

  @override
  String get removeMember => 'Quitar de la billetera';

  @override
  String get cancelInvitation => 'Cancelar invitación';

  @override
  String get shareEmptyTitle => 'Esta billetera aún no está compartida';

  @override
  String get shareEmptyHint =>
      'Invita a alguien por correo para llevar juntos esta billetera.';

  @override
  String get inviteEmailHint => 'Correo de la persona a invitar';

  @override
  String get inviteExplanation =>
      'Recibirá un correo y verá la invitación en la app al iniciar sesión con ese mismo correo. Si no tiene cuenta, la verá después de registrarse con este correo.';

  @override
  String get sendInvitation => 'Enviar invitación';

  @override
  String get walletInvitations => 'Invitaciones a billeteras';

  @override
  String get noInvitationsTitle => 'Sin invitaciones';

  @override
  String get noInvitationsHint =>
      'Cuando alguien te invite a compartir una billetera, aparecerá aquí.';

  @override
  String get declineInvitation => 'Rechazar';

  @override
  String get acceptInvitation => 'Aceptar';

  @override
  String get sharedWithMe => 'Compartidas contigo';

  @override
  String get walletOwnerLabel => 'Propietario';

  @override
  String get yourPermissionLabel => 'Tu permiso';

  @override
  String get leaveWallet => 'Salir de esta billetera';

  @override
  String get readOnlyTransactionNote => 'Solo puedes ver esta transacción.';

  @override
  String changePermissionTo(String permission) {
    return 'Cambiar a $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name dejará de ver esta billetera. Las transacciones que agregó se conservan.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'La invitación enviada a $email dejará de funcionar.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Invitación de $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return 'Pendientes: $count';
  }

  @override
  String get walletEventsShared =>
      'Quienes comparten una billetera también ven los eventos asignados a ella.';

  @override
  String walletOfOwner(String name) {
    return 'De $name';
  }

  @override
  String recordedBy(String name) {
    return 'por $name';
  }

  @override
  String get recordedByMe => 'Agregado por ti';

  @override
  String get recorder => 'Agregado por';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Dejarás de ver $wallet. Las transacciones que agregaste se quedan en la billetera de $owner.';
  }

  @override
  String get verifyEmail => 'Verificar correo';

  @override
  String get emailNotVerified => 'Sin verificar';

  @override
  String get wrongEmailGoBack => '¿Correo equivocado? Vuelve y corrígelo';

  @override
  String get verifyEmailReason =>
      'Las invitaciones a billeteras se envían por correo, así que la app necesita saber que esta dirección es tuya.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Verifica tu correo para ver las invitaciones';

  @override
  String verificationCodeSent(String email) {
    return 'Enviamos un código de 6 dígitos a $email. Es válido durante 15 minutos. Revisa también la carpeta de spam.';
  }

  @override
  String get resendCode => 'Reenviar código';

  @override
  String resendCodeIn(int seconds) {
    return 'Reenviar código en $seconds s';
  }

  @override
  String get confirmCode => 'Verificar';

  @override
  String get appLock => 'Bloqueo de la app';

  @override
  String get appLockWithPin => 'Bloquear con PIN';

  @override
  String get appLockOn => 'Activado';

  @override
  String get appLockOff => 'Desactivado';

  @override
  String get appLockExplain =>
      'La app se bloquea al volver a abrirla o si la dejas por 30 segundos o más. Al cerrar sesión se desactiva el bloqueo.';

  @override
  String get unlockWithBiometrics => 'Desbloquear con huella o rostro';

  @override
  String get biometricReason => 'Confirma que eres tú para abrir la app';

  @override
  String get changePin => 'Cambiar PIN';

  @override
  String get createPin => 'Crear un PIN';

  @override
  String get createPinHint => 'Elige dígitos que solo tú sepas';

  @override
  String get repeatPin => 'Repite el PIN';

  @override
  String get repeatPinHint => 'Ingresa otra vez los mismos dígitos';

  @override
  String get useFourDigitPin => 'Usar un PIN de 4 dígitos';

  @override
  String get useSixDigitPin => 'Usar un PIN de 6 dígitos';

  @override
  String get enterPin => 'Ingresa el PIN';

  @override
  String get enterCurrentPin => 'Ingresa el PIN actual';

  @override
  String get wrongPin => 'PIN incorrecto';

  @override
  String get pinMismatch => 'Los PIN no coinciden. Empieza de nuevo.';

  @override
  String get pinTooEasy => 'Este PIN es muy fácil de adivinar. Elige otro.';

  @override
  String get pinErase => 'Borrar un dígito';

  @override
  String get forgotPin => 'Olvidé mi PIN';

  @override
  String get forgotPinExplain =>
      'Se cerrará tu sesión. Inicia sesión de nuevo para volver a entrar y crear un PIN nuevo. Los datos de este dispositivo se conservan.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds segundos',
      one: '$seconds segundo',
    );
    return 'Demasiados intentos fallidos. Inténtalo de nuevo en $_temp0.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return '$count de $total dígitos ingresados';
  }

  @override
  String get debtBook => 'Libro de deudas';

  @override
  String get addDebt => 'Agregar deuda';

  @override
  String get debtOwedToMe => 'Me deben';

  @override
  String get debtIOwe => 'Debo';

  @override
  String get debtSettled => 'Saldadas';

  @override
  String get debtTheyOweMe => 'Aún me debe';

  @override
  String get debtIOweThem => 'Aún le debo';

  @override
  String get debtCollect => 'Registrar cobro';

  @override
  String get debtRepay => 'Registrar pago';

  @override
  String get debtSetReminder => 'Crear recordatorio';

  @override
  String get debtPerson => 'Quien presta o recibe';

  @override
  String get debtPersonHint => 'Ingresa un nombre';

  @override
  String debtSamePerson(String name) {
    return 'Usar el nombre que ya está en tu libro de deudas: $name';
  }

  @override
  String get debtRename => 'Cambiar nombre o combinar';

  @override
  String debtMergeWith(String target) {
    return 'Combinar con $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return '¿Cambiar el nombre de $source a $target?';
  }

  @override
  String debtRenameNote(String source) {
    return 'Todos los préstamos y pagos de $source pasarán a tener el nuevo nombre.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'Todos los préstamos y pagos de $source pasarán a $target. Combínalos solo si son la misma persona, porque no se puede deshacer.';
  }

  @override
  String get debtDueDate => 'Fecha de vencimiento';

  @override
  String get debtNoDueDate => 'Sin vencimiento';

  @override
  String get debtClearDueDate => 'Quitar vencimiento';

  @override
  String get debtDueToday => 'Vence hoy';

  @override
  String get debtUnnamed => 'Sin nombre';

  @override
  String get debtUnnamedHint =>
      'Agrega un nombre para incluirla en el libro de deudas';

  @override
  String get debtNotCountedYet => 'próxima, aún no se cuenta';

  @override
  String get debtPersonEmpty => 'No queda nada aquí.';

  @override
  String get debtBookEmpty =>
      'Aún no hay deudas. Registra con un nombre el dinero que prestas o te prestan y la app llevará la cuenta de lo que falta.';

  @override
  String get debtBookExplain =>
      'Los saldos provienen de las transacciones de deuda que tienen nombre. Cuando se devuelva una parte, registra un cobro o un pago con el mismo nombre. Registra los intereses como un ingreso o gasto aparte.';

  @override
  String debtDueOn(String date) {
    return 'Vence el $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días de retraso',
      one: '$days día de retraso',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deudas sin nombre',
      one: '$count deuda sin nombre',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Cobrar a $name: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Pagar a $name: $amount';
  }

  @override
  String get quickEntry => 'Registro rápido';

  @override
  String get quickEntryHint => 'p. ej. café 4,50';

  @override
  String get quickEntryExamples =>
      'Escribe una línea con un monto y la app elige la categoría:\n• almuerzo 12 ayer\n• gasolina 40 el lunes\n• presté 20 a Ana';

  @override
  String get quickEntryNoAmount => 'Aún sin monto';

  @override
  String get quickEntryEditMore => 'Editar más';

  @override
  String get quickEntryDate => 'Fecha';

  @override
  String get importFile => 'Importar desde CSV/Excel';

  @override
  String get importIntro =>
      'Trae transacciones de otra app o de una hoja de cálculo.';

  @override
  String get importHelp =>
      'Un archivo .xlsx o .csv con una columna de fecha y otra de monto. Las columnas de categoría, billetera y nota también se usan si existen.\n\nRevisas todo antes de importar y puedes deshacerlo justo después.';

  @override
  String get importChooseFile => 'Elegir archivo';

  @override
  String get importOtherFile => 'Elegir otro archivo';

  @override
  String get importNeedWallet =>
      'Crea al menos una billetera antes de importar.';

  @override
  String get importColumns => 'Columnas del archivo';

  @override
  String get importColumnsMissing =>
      'Indica a la app qué columnas contienen la fecha y el monto.';

  @override
  String get importColumnNone => 'Ninguna';

  @override
  String get importFieldDate => 'Fecha';

  @override
  String get importFieldAmount => 'Monto';

  @override
  String get importFieldMoneyIn => 'Entradas';

  @override
  String get importFieldMoneyOut => 'Salidas';

  @override
  String get importFieldType => 'Tipo (ingreso/gasto)';

  @override
  String get importFieldCategory => 'Categoría';

  @override
  String get importFieldWallet => 'Billetera';

  @override
  String get importFieldCurrency => 'Moneda';

  @override
  String get importFieldNote => 'Nota';

  @override
  String get importFieldPerson => 'Quien presta o recibe';

  @override
  String get importFieldDueDate => 'Fecha de vencimiento';

  @override
  String get importWallets => 'Importar a la billetera';

  @override
  String get importWalletUnnamed => 'Todas las transacciones';

  @override
  String get importCategories => 'Categorías que aún no están en la app';

  @override
  String get importCategoryUnnamed => 'Sin categoría indicada';

  @override
  String get importSimilarNames => 'Nombres parecidos';

  @override
  String get importSimilarNamesHelp =>
      'Actívalo si son la misma persona, para que el libro de deudas no la divida en dos.';

  @override
  String importRecordAs(String name, String target) {
    return 'Registrar $name como $target';
  }

  @override
  String get importKeepBalance => 'Mantener los saldos de las billeteras';

  @override
  String get importKeepBalanceHelp =>
      'Actívalo si los saldos ya son correctos: la app agrega un ajuste antes de la primera transacción. Desactívalo para una billetera nueva y vacía.';

  @override
  String get importBalanceAfter => 'Saldo después de importar';

  @override
  String get importSample => 'Vista previa';

  @override
  String get importNothing => 'No hay transacciones nuevas para importar.';

  @override
  String get importTransfersNote =>
      'Las transferencias se guardan como ajustes de saldo, no como ingresos ni gastos.';

  @override
  String get importUndo => 'Deshacer';

  @override
  String get importUndone =>
      'Deshecho. Las categorías recién creadas se conservan.';

  @override
  String get importFinish => 'Listo';

  @override
  String get importNoGroup =>
      'Los grupos de categorías aún no se han cargado. Conéctate a internet e inténtalo de nuevo.';

  @override
  String importCategoryNew(String name) {
    return 'Crear \"$name\"';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transacciones',
      one: '$count transacción',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron importar $count filas',
      one: 'No se pudo importar $count fila',
    );
    return '$_temp0';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Fila $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se omitieron $count transacciones que ya estaban',
      one: 'Se omitió $count transacción que ya estaba',
    );
    return '$_temp0 en tus registros.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transacciones',
      one: '$count transacción',
    );
    return 'Importar $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se importaron $count transacciones',
      one: 'Se importó $count transacción',
    );
    return '$_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transacciones',
      one: '$count transacción',
    );
    return '$_temp0, del $from al $to';
  }

  @override
  String get events => 'Eventos';

  @override
  String get eventAdd => 'Agregar evento';

  @override
  String get eventNew => 'Nuevo evento';

  @override
  String get eventEdit => 'Editar evento';

  @override
  String get eventEmpty => 'Aún no hay eventos';

  @override
  String get eventExplanation =>
      'Agrupa los ingresos y gastos de una misma ocasión, como un viaje o una boda, para ver cuánto costó.';

  @override
  String get eventRunning => 'En curso';

  @override
  String get eventFinished => 'Terminado';

  @override
  String get eventLoadFailed => 'No se pudieron cargar los eventos';

  @override
  String get eventName => 'Nombre del evento';

  @override
  String get eventNameHint => 'Por ejemplo: Viaje a Da Nang';

  @override
  String get eventStart => 'Fecha de inicio';

  @override
  String get eventEnd => 'Fecha de fin';

  @override
  String get eventNoEnd => 'Sin definir';

  @override
  String get eventWallet => 'Billetera';

  @override
  String get eventAllWallets => 'Todas mis billeteras';

  @override
  String get eventEndBeforeStart =>
      'La fecha de fin no puede ser anterior a la fecha de inicio.';

  @override
  String eventFromDate(String date) {
    return 'De $date';
  }

  @override
  String get eventSpent => 'Gastado';

  @override
  String get eventReceived => 'Recibido';

  @override
  String get eventNothingYet => 'Sin transacciones';

  @override
  String get eventNoTransactions =>
      'Aún no hay transacciones. Elige este evento en Más detalles al agregar una transacción, o activa el modo viaje para que se elija solo.';

  @override
  String get eventNone => 'Sin evento';

  @override
  String get eventChoose => 'Elegir evento';

  @override
  String get eventDeleteTitle => 'Eliminar evento';

  @override
  String eventDeleteMessage(String name) {
    return '¿Eliminar \"$name\"? Sus transacciones se quedan en tus registros.';
  }

  @override
  String get travelMode => 'Modo viaje';

  @override
  String get travelModeHelp =>
      'Las transacciones nuevas se agregan a este evento automáticamente. Se desactiva cuando termina el evento.';

  @override
  String get travelModeOn => 'Activado';

  @override
  String get moreDetails => 'Más detalles';

  @override
  String get excludeFromReport => 'Excluir de los informes';

  @override
  String get excludeFromReportHelp =>
      'Sí cambia el saldo de la billetera, pero no cuenta en ingresos, gastos, presupuestos ni informes.';

  @override
  String get excludedIncomeRow => 'Ingresos excluidos de los informes';

  @override
  String get excludedExpenseRow => 'Gastos excluidos de los informes';

  @override
  String get transferFee => 'Comisión de transferencia';

  @override
  String get transferFeeAdd => 'Agregar una comisión';

  @override
  String get transferFeeHelp =>
      'La comisión se registra como un gasto aparte en la billetera de origen.';

  @override
  String get transferFeeCategory => 'Categoría de la comisión';

  @override
  String get transferFeeNote => 'Comisión de transferencia';

  @override
  String suggestedCategory(String name) {
    return 'Sugerencia: $name';
  }

  @override
  String get walletTypeCredit => 'Tarjeta de crédito';

  @override
  String get walletTypeCreditSubtitle =>
      'Controla el límite, lo que debes y la fecha de pago';

  @override
  String get creditLimit => 'Límite de crédito';

  @override
  String get creditOwed => 'Monto adeudado';

  @override
  String get creditOwedAtStart => 'Deuda inicial';

  @override
  String get creditOwedHelp =>
      'Ingresa el saldo de tu último estado de cuenta. Cada gasto con la tarjeta aumenta lo que debes; transferir dinero a la tarjeta lo paga.';

  @override
  String get creditAvailable => 'Crédito disponible';

  @override
  String get statementDay => 'Día de corte';

  @override
  String get paymentDueDay => 'Día de pago';

  @override
  String dayOfEveryMonth(int day) {
    return 'El día $day de cada mes';
  }

  @override
  String get dayOfMonthNote =>
      'En los meses que no tienen este día, se usa el último día del mes.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'en $days días',
      one: 'mañana',
      zero: 'hoy',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'vence en $days días',
      one: 'vence mañana',
      zero: 'vence hoy',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Debes $amount';
  }

  @override
  String get nextDueDate => 'Próximo vencimiento';

  @override
  String get payCredit => 'Pagar la tarjeta';

  @override
  String get archived => 'Archivadas';

  @override
  String get archiveWallet => 'Archivar billetera';

  @override
  String get unarchiveWallet => 'Volver a usar esta billetera';

  @override
  String archiveWalletTitle(String name) {
    return '¿Archivar la billetera $name?';
  }

  @override
  String get archiveWalletMessage =>
      'La billetera desaparece de las listas donde eliges y deja de contar en tu saldo total. Sus transacciones anteriores siguen en tus registros e informes.\n\nLas transacciones recurrentes de esta billetera se desactivan. Si vuelves a usarla, tendrás que activarlas tú.';

  @override
  String get archivedWalletNote =>
      'Esta billetera está archivada, así que no puedes agregarle transacciones.';

  @override
  String get walletEditHint =>
      'Arrastra el control de la izquierda para reordenar. Apaga un interruptor para dejar la billetera fuera del total.';

  @override
  String get walletCategories => 'Categorías de la billetera';

  @override
  String get walletCategoriesAll => 'Se usan todas las categorías';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorías desactivadas',
      one: '$count categoría desactivada',
    );
    return '$_temp0';
  }

  @override
  String get walletCategoriesHelp =>
      'Las categorías que desactives ya no aparecerán al agregar una transacción a esta billetera. Las transacciones anteriores y los informes no cambian.';

  @override
  String get turnAllOn => 'Activar todas';

  @override
  String get turnAllOff => 'Desactivar todas';

  @override
  String get categoryWallets => 'Billeteras que la usan';

  @override
  String get categoryWalletsHelp =>
      'Desactívala en una billetera y la categoría ya no aparecerá al agregar una transacción allí. Las transacciones anteriores y los informes no cambian.';

  @override
  String get mergeCategory => 'Combinar con otra';

  @override
  String get mergeAction => 'Combinar';

  @override
  String mergeCategoryTitle(String source, String target) {
    return '¿Combinar $source con $target?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transacciones pasan',
      one: '$count transacción pasa',
    );
    return '$_temp0 a $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subcategorías pasan',
      one: '$count subcategoría pasa',
    );
    return '$_temp0 a $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count presupuestos pasan',
      one: '$count presupuesto pasa',
    );
    return '$_temp0 a $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se eliminan $count presupuestos',
      one: 'Se elimina $count presupuesto',
    );
    return '$_temp0 porque $target ya tiene uno para ese período.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'La categoría $source se elimina. Esto no se puede deshacer.';
  }

  @override
  String get noMergeTarget =>
      'No hay otra categoría del mismo tipo con la cual combinarla.';

  @override
  String get sortCategories => 'Ordenar';

  @override
  String get sortByName => 'Por nombre';

  @override
  String get sortByFrequency => 'Más usadas';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString transacciones',
      one: '$countString transacción',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Saldo al final del día';

  @override
  String get viewMode => 'Ver como';

  @override
  String get viewByTransaction => 'Por transacción';

  @override
  String get viewByCategory => 'Por categoría';

  @override
  String get viewCalendar => 'Calendario';

  @override
  String get calendarTitle => 'Calendario de transacciones';

  @override
  String get calendarDayEmpty => 'No hay transacciones en este día.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'Las celdas solo muestran $currency. Toca un día para ver todas las transacciones.';
  }

  @override
  String get advancedSearch => 'Búsqueda avanzada';

  @override
  String get searchResults => 'Resultados de la búsqueda';

  @override
  String get searchResetFilters => 'Restablecer';

  @override
  String get allCategoriesOption => 'Todas las categorías';

  @override
  String get amountFrom => 'Monto desde';

  @override
  String get amountTo => 'Monto hasta';

  @override
  String get anyDate => 'Cualquiera';

  @override
  String get amountRangeInvalid =>
      'El monto mínimo no puede superar el máximo.';

  @override
  String get searchNothingFound =>
      'Ninguna transacción coincide. Prueba con menos condiciones.';

  @override
  String get searchTotalsNote =>
      'Las entradas y salidas no incluyen transferencias, ajustes de saldo ni transacciones excluidas de los informes.';

  @override
  String get duplicateTitle => 'Duplicar transacción';

  @override
  String get duplicateNotCopied =>
      'Las fotos y la fecha de vencimiento no se copian.';

  @override
  String get duplicateEditFirst => 'Editar antes de guardar';

  @override
  String get duplicateDone => 'Transacción duplicada';

  @override
  String duplicateDoneOn(String date) {
    return 'La nueva transacción tiene fecha $date.';
  }

  @override
  String get viewAction => 'Ver';

  @override
  String get previousDay => 'Día anterior';

  @override
  String get nextDay => 'Día siguiente';

  @override
  String get photos => 'Fotos';

  @override
  String photosHelp(int max) {
    return 'Recibos, facturas... hasta $max fotos.';
  }

  @override
  String get addPhoto => 'Agregar foto';

  @override
  String get removePhoto => 'Quitar foto';

  @override
  String get takePhoto => 'Tomar una foto';

  @override
  String get chooseFromLibrary => 'Elegir de la galería';

  @override
  String get photoOpenFailed =>
      'No se pudo abrir la cámara o la galería. Revisa los permisos de la app en los ajustes de tu dispositivo.';

  @override
  String photoUnsupported(int size) {
    return 'No se puede usar esta foto. Elige un JPG, PNG o WebP de menos de $size MB.';
  }

  @override
  String get photoLoadFailed => 'Foto sin cargar';

  @override
  String photoCounter(int index, int total) {
    return 'Foto $index/$total';
  }

  @override
  String get budgetScopeTitle => 'El presupuesto cubre';

  @override
  String get budgetScopeTotalHelp => 'Todos los gastos del período';

  @override
  String get budgetScopeCategoriesHelp =>
      'Una o más categorías con un límite compartido';

  @override
  String get remainingCategories => 'Categorías restantes';

  @override
  String get budgetScopeRemainingHelp =>
      'Gastos en categorías sin presupuesto propio para el mismo período';

  @override
  String doneWithCount(int count) {
    return 'Listo ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Incluido en $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'El presupuesto \"$name\" ya existe para $range. Edítalo o elige otras categorías u otro período.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names y $count más';
  }

  @override
  String get finishedBudgets => 'Presupuestos terminados';

  @override
  String get noFinishedBudgets =>
      'Aún no hay presupuestos terminados. Aparecen aquí cuando termina su período.';

  @override
  String get firstDayOfMonthLabel => 'Primer día del mes';

  @override
  String get firstDayOfMonthHelp =>
      'Elige tu día de pago para que \"este mes\" vaya desde ese día hasta el día anterior del mes siguiente. Se aplica al resumen, las transacciones, los informes y los presupuestos nuevos en este dispositivo. Los presupuestos existentes conservan su período.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Promedio de los $count meses anteriores',
      one: 'Promedio del mes anterior',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Mes anterior';

  @override
  String get byMemberTitle => 'Por miembro';

  @override
  String get byMemberMe => 'Tú';

  @override
  String get bills => 'Facturas';

  @override
  String get billAdd => 'Agregar factura';

  @override
  String get billEdit => 'Editar factura';

  @override
  String get billEmpty => 'Aún no hay facturas';

  @override
  String get billExplanation =>
      'Electricidad, agua, internet, colegiatura... Recibes un recordatorio cuando vence una factura, y solo se registra cuando tocas Pagar.';

  @override
  String get billOverdue => 'Atrasadas';

  @override
  String get billDueSoon => 'Vencen en 7 días';

  @override
  String get billLater => 'Próximas';

  @override
  String get billFinished => 'Terminadas';

  @override
  String get billPay => 'Pagar';

  @override
  String get billSkip => 'Omitir este período';

  @override
  String billSkipTitle(String date) {
    return '¿Omitir el período $date?';
  }

  @override
  String get billSkipMessage =>
      'La factura pasa al siguiente período y no se registra ningún gasto.';

  @override
  String get billFinish => 'Terminar factura';

  @override
  String get billResume => 'Reanudar factura';

  @override
  String get billDeleteTitle => '¿Eliminar factura?';

  @override
  String billDeleteMessage(String name) {
    return '¿Eliminar \"$name\"? Los pagos ya registrados se quedan en tus transacciones.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Vence el $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '$days día',
    );
    return '$_temp0 de retraso';
  }

  @override
  String billLastPaid(String date) {
    return 'Último período completado: $date';
  }

  @override
  String get billFirstDue => 'Primer vencimiento';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count facturas por pagar',
      one: '$count factura por pagar',
    );
    return '$_temp0';
  }

  @override
  String billSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, te recuerda pagar $amount ($category) desde $wallet. Puedes cambiar el monto cada vez que pagas.';
  }

  @override
  String billActionFailed(String message) {
    return 'No funcionó: $message';
  }

  @override
  String get exportFile => 'Exportar a CSV/Excel';

  @override
  String get exportTitle => 'Exportar transacciones';

  @override
  String get exportRange => 'Intervalo de tiempo';

  @override
  String get exportAllTime => 'Todo el tiempo';

  @override
  String get exportLastMonth => 'Mes pasado';

  @override
  String get exportThisYear => 'Este año';

  @override
  String get exportCustomRange => 'Personalizado';

  @override
  String get exportType => 'Tipo de transacción';

  @override
  String get exportAllTypes => 'Todo';

  @override
  String get exportFormat => 'Formato';

  @override
  String get exportExcel => 'Excel (.xlsx)';

  @override
  String get exportCsvFormat => 'CSV (.csv)';

  @override
  String exportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se exportarán $count transacciones.',
      one: 'Se exportará $count transacción.',
    );
    return '$_temp0';
  }

  @override
  String get exportNothing =>
      'Ninguna transacción coincide con esta selección.';

  @override
  String get exportTypeNote =>
      'Las transferencias y los ajustes de saldo solo se incluyen con \"Todo\".';

  @override
  String get exportOfflineNote =>
      'No tienes conexión, así que el archivo solo contiene los datos que ya están en este dispositivo.';

  @override
  String get exportAction => 'Exportar';

  @override
  String exportFailed(String message) {
    return 'No se pudo exportar: $message';
  }

  @override
  String get widgetAdd => 'Agregar transacción';

  @override
  String get agree => 'Acepto';

  @override
  String get send => 'Enviar';

  @override
  String get skip => 'Omitir';

  @override
  String get viewPlans => 'Ver planes';

  @override
  String get aiUnavailable =>
      'Esta función no está disponible. Revisa tu conexión e inténtalo más tarde.';

  @override
  String get aiNeedsPremium =>
      'El escaneo de recibos y el asistente de IA requieren el plan Premium.';

  @override
  String get aiConsentTitle => 'Enviar datos a un servicio de IA';

  @override
  String get aiConsentBody =>
      'Para usar esta función, la app envía las fotos de recibos que escaneas, tus preguntas y las cifras relacionadas de tus registros (montos, categorías, notas, nombres de billeteras, nombres de personas a las que debes o prestas) al servicio de IA Claude, operado por Anthropic en EE. UU.\n\nEl servidor de la app no guarda la conversación. Anthropic puede conservar los datos hasta 30 días.\n\nPuedes desactivarlo cuando quieras en Ajustes.';

  @override
  String get aiConsentSetting => 'Enviar datos a la IA';

  @override
  String get aiConsentOn => 'Permitido';

  @override
  String get aiConsentOff => 'No permitido';

  @override
  String get aiConsentRevoke =>
      'El escaneo de recibos y el asistente dejarán de funcionar hasta que vuelvas a aceptar.';

  @override
  String get turnOff => 'Desactivar';

  @override
  String get scanReceipt => 'Escanear recibo';

  @override
  String get readingReceipt => 'Leyendo el recibo...';

  @override
  String get receiptNoAmount =>
      'No se puede leer el monto del recibo. Ingrésalo tú.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'El recibo está en $currency, pero no tienes una billetera en $currency. El monto original está en la nota; ingresa el monto convertido.';
  }

  @override
  String get assistant => 'Asistente de IA';

  @override
  String get assistantIntro =>
      'Pregunta sobre tus gastos con tus propias palabras. El asistente solo lee tus registros; nunca agrega ni cambia nada.';

  @override
  String get assistantSampleTop => '¿En qué gasté más este mes?';

  @override
  String get assistantSampleCompare =>
      '¿En qué estoy gastando más que el mes pasado?';

  @override
  String get assistantSampleBudget => '¿Qué presupuestos se están agotando?';

  @override
  String get assistantHint => 'Escribe una pregunta';

  @override
  String get assistantThinking => 'Revisando tus registros...';

  @override
  String get assistantDisclaimer =>
      'La IA puede equivocarse. Verifica las cifras importantes.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Te quedan $count preguntas',
      one: 'Te queda $count pregunta',
    );
    return '$_temp0 hoy.';
  }

  @override
  String get bankInbox => 'Transacciones bancarias';

  @override
  String bankItemsWaiting(int count) {
    return 'Transacciones bancarias por revisar: $count';
  }

  @override
  String get bankInboxEmpty =>
      'No hay nada que revisar. Cuando tu banco informe una entrada o salida de dinero, aparecerá aquí para que la confirmes.';

  @override
  String get bankRecord => 'Registrar';

  @override
  String get bankMaybeRecorded =>
      'Tus registros ya tienen el mismo monto en este día.';

  @override
  String get bankNeedsVndWallet =>
      'Necesitas una billetera en VND que aún no esté vinculada.';

  @override
  String get bankReadTitle => 'Leer notificaciones del banco';

  @override
  String get bankReadSubtitle => 'Se procesa en este dispositivo';

  @override
  String get bankReadDisclosure =>
      'La app leerá las notificaciones de apps bancarias y billeteras electrónicas para detectar el dinero que entra y sale, incluso cuando la app está cerrada.\n\nLas notificaciones se quedan en este dispositivo y nunca se envían al servidor. La app no guarda notificaciones con códigos OTP e ignora las demás apps.\n\nEn la siguiente pantalla, activa esta app en la lista de Android.';

  @override
  String get bankReadOffTitle => 'Dejar de leer notificaciones';

  @override
  String get bankReadOffBody =>
      'Se eliminarán los elementos de notificaciones que no hayas registrado. Las transacciones registradas se conservan.';

  @override
  String get bankLinks => 'Vínculos bancarios';

  @override
  String get bankLinksSubtitle => 'Recibe transacciones a través de SePay';

  @override
  String get bankLinkIntro =>
      'SePay es un servicio que sigue los cambios de saldo. Allí abres una cuenta y conectas tu banco. Esta app nunca pide ni ve tu contraseña bancaria.';

  @override
  String get bankLinkAdd => 'Vincular una billetera';

  @override
  String get bankLinkPickWallet => 'Billetera para la cuenta bancaria';

  @override
  String get bankLinkWaiting => 'Aún no se han recibido transacciones';

  @override
  String bankLinkLast(String date) {
    return 'Última recibida: $date';
  }

  @override
  String get bankLinkNewKey => 'Clave nueva';

  @override
  String get bankLinkNewKeyConfirm =>
      'La clave anterior deja de funcionar. Pega la clave nueva en SePay para seguir recibiendo transacciones.';

  @override
  String get bankLinkRemove => 'Desvincular';

  @override
  String get bankLinkRemoveConfirm =>
      'Se quitarán los elementos de esta billetera que no hayas registrado. Las transacciones registradas se conservan.';

  @override
  String get bankLinkStep1 =>
      'Crea una cuenta en sepay.vn y agrega tu cuenta bancaria.';

  @override
  String get bankLinkStep2 =>
      'Abre WebHooks, agrega un webhook y elige tanto entradas como salidas de dinero.';

  @override
  String get bankLinkStep3 =>
      'Pega la dirección de abajo como la URL a la que se llamará.';

  @override
  String get bankLinkStep4 =>
      'Elige la autenticación API Key y pega la clave de abajo.';

  @override
  String get bankLinkUrl => 'Dirección del webhook';

  @override
  String get bankLinkKey => 'Clave';

  @override
  String get bankLinkKeyOnce =>
      'La clave solo se muestra una vez. Quien la tenga puede enviar elementos falsos a tu lista de revisión, así que mantenla en privado.';

  @override
  String get bankNeedsWallet =>
      'Necesitas una billetera en VND para registrar esto.';

  @override
  String get errorUnexpected => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get errorTimeout =>
      'El servidor tardó demasiado en responder. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get errorOffline =>
      'No se puede conectar con el servidor. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get errorCancelled => 'La solicitud se canceló.';

  @override
  String get errorInsecure => 'La conexión con el servidor no es segura.';

  @override
  String get errorDeviceLimit =>
      'Alcanzaste el límite de dispositivos de tu plan.';

  @override
  String get errorBadRequest => 'Algunos datos no son válidos.';

  @override
  String get errorSessionExpired => 'Tu sesión caducó. Inicia sesión de nuevo.';

  @override
  String get errorForbidden => 'No tienes permiso para hacer esto.';

  @override
  String get errorNotFound => 'No se encontró nada.';

  @override
  String get errorConflict => 'Esto ya existe.';

  @override
  String get errorServer =>
      'El servidor tiene un problema. Inténtalo más tarde.';

  @override
  String get typeDebt => 'Préstamo';

  @override
  String get typeTransferOut => 'Transferencia enviada';

  @override
  String get typeTransferIn => 'Transferencia recibida';

  @override
  String get transferInTitle => 'Dinero recibido por transferencia';

  @override
  String transferTo(String wallet) {
    return 'A $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'De $wallet';
  }

  @override
  String get periodFuture => 'Próximas';

  @override
  String get periodThisQuarter => 'Este trimestre';

  @override
  String get periodLastQuarter => 'Trimestre pasado';

  @override
  String get periodLastYear => 'Año pasado';

  @override
  String get modeDay => 'Por día';

  @override
  String get modeWeek => 'Por semana';

  @override
  String get modeMonth => 'Por mes';

  @override
  String get modeQuarter => 'Por trimestre';

  @override
  String get modeYear => 'Por año';

  @override
  String get modeCustom => 'Intervalo personalizado';

  @override
  String get periodAll => 'Todo el tiempo';

  @override
  String get freqDaily => 'Diario';

  @override
  String get freqWeekly => 'Semanal';

  @override
  String get freqBiweekly => 'Cada dos semanas';

  @override
  String get freqMonthly => 'Mensual';

  @override
  String get freqQuarterly => 'Trimestral';

  @override
  String get freqYearly => 'Anual';

  @override
  String get reminderTypeGoal => 'Meta';

  @override
  String get unknownDevice => 'Dispositivo sin nombre';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count días',
      one: 'hace $count día',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count meses',
      one: 'hace $count mes',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Cuenta bancaria';

  @override
  String get walletTypeSavingsLabel => 'Ahorros';

  @override
  String get allWalletsScope => 'Todas las billeteras';

  @override
  String get transactionsLoadFailed =>
      'No se pudieron cargar las transacciones';

  @override
  String get notificationChannel => 'Notificaciones';

  @override
  String get notificationsTitle => 'Notificaciones';

  @override
  String get noNotificationsYet => 'Aún no hay notificaciones';

  @override
  String get notificationsExplanation =>
      'Aquí aparecerán los recordatorios, las facturas, los presupuestos y los cambios en las billeteras compartidas.';

  @override
  String get couldNotLoadNotifications =>
      'No se pudieron cargar las notificaciones';

  @override
  String get unreadLabel => 'Sin leer';

  @override
  String get csvType => 'Tipo';

  @override
  String get csvCurrency => 'Moneda';

  @override
  String get importBadDate => 'No se pudo leer la fecha';

  @override
  String get importBadAmount => 'No se pudo leer el monto';

  @override
  String get importZeroAmount => 'El monto es 0';

  @override
  String get importAmountTooLarge => 'El monto es demasiado grande';

  @override
  String get importEmptyFile => 'El archivo está vacío.';

  @override
  String get importFileTooLarge =>
      'El archivo es demasiado grande (máximo 10 MB). Divídelo en archivos más pequeños.';

  @override
  String get importNoData => 'El archivo no tiene datos.';

  @override
  String get importBadEncoding =>
      'No se pudo leer el texto de este archivo. Guárdalo de nuevo como .xlsx o “CSV UTF-8”.';

  @override
  String get importOldExcel =>
      'No se pueden leer archivos de Excel antiguos (.xls) ni protegidos con contraseña. Ábrelo en Excel y guárdalo como .xlsx o .csv.';

  @override
  String get importBadExcel =>
      'No se pudo leer este archivo de Excel. Ábrelo en Excel y guárdalo de nuevo.';

  @override
  String get importExcelTooLarge =>
      'El archivo de Excel es demasiado grande. Divídelo en archivos más pequeños.';

  @override
  String get importExcelNoData => 'El archivo de Excel no tiene datos.';

  @override
  String importColumn(int number) {
    return 'Columna $number';
  }

  @override
  String get uncategorized => 'Sin categoría';

  @override
  String get importBalanceNote => 'Corrección de saldo por archivo importado';

  @override
  String importWrongCurrency(String from, String to) {
    return 'No se puede importar $from a una billetera en $to';
  }

  @override
  String get categoryInUse =>
      'Esta categoría está en uso, así que no se puede eliminar. Puedes ocultarla.';

  @override
  String get categoryPendingSync =>
      'Algunas transacciones de esta categoría aún no se han subido. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get googleNotConfigured =>
      'El inicio de sesión con Google no está configurado en la web.';

  @override
  String get googleNoToken =>
      'Google no confirmó tu identidad. Inténtalo de nuevo.';

  @override
  String get reminderNotFound => 'No se encontró el recordatorio.';

  @override
  String get recurringNeedsWallet =>
      'Elige una billetera para la transacción recurrente.';

  @override
  String get recurringNotFound => 'No se encontró la transacción recurrente.';

  @override
  String get walletNotFound => 'Esta billetera no está en este dispositivo.';

  @override
  String get budgetNotFound => 'Este presupuesto no está en este dispositivo.';

  @override
  String get perkWallets => 'Billeteras';

  @override
  String get perkDevices => 'Dispositivos';

  @override
  String get perkCategories => 'Crea tus propias categorías de gastos';

  @override
  String get perkAi => 'Escaneo de recibos y asistente de IA';

  @override
  String get upgradeToPremium => 'Mejorar a Premium';

  @override
  String get premiumPlan => 'Plan Premium';

  @override
  String get purchaseFailed =>
      'No se pudo completar la compra. Si no se te ha cobrado nada, inténtalo de nuevo.';

  @override
  String get purchasePending =>
      'Google Play está esperando tu pago. Tu plan se activará cuando se complete.';

  @override
  String get purchaseNotConfirmed =>
      'No hay conexión con el servidor. Si ya pagaste, tu plan se activará cuando vuelvas a tener conexión.';

  @override
  String get noPurchaseToRestore =>
      'No se encontró ningún plan comprado con esta cuenta de Google.';

  @override
  String get subscribePlan => 'Suscribirse';

  @override
  String pricePerMonth(String price) {
    return '$price al mes';
  }

  @override
  String pricePerYear(String price) {
    return '$price al año';
  }

  @override
  String get planAutoRenews =>
      'Tu plan se renueva automáticamente a través de Google Play hasta que lo canceles. Puedes cancelarlo cuando quieras en Google Play.';

  @override
  String get restorePurchase => 'Restaurar compra';

  @override
  String get manageInGooglePlay => 'Administrar plan en Google Play';

  @override
  String get changePlan => 'Cambiar de plan';

  @override
  String get changePlanNote =>
      'Google Play cobra el plan nuevo de inmediato y le suma el tiempo que queda de tu plan actual. Tu plan actual deja de renovarse.';

  @override
  String get planOnOtherGoogleAccount =>
      'Tu plan actual no está en esta cuenta de Google. Cambia a la cuenta de Google con la que lo compraste e inténtalo de nuevo.';

  @override
  String get deleteAccountKeepsPlan =>
      'Eliminar tu cuenta no cancela tu plan de Google Play. Cancélalo allí primero para que no se te vuelva a cobrar.';
}
