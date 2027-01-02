// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Chi Gọn';

  @override
  String get loginWelcomeBack => 'Que bom ver você de novo';

  @override
  String get loginCreateAccount => 'Crie uma nova conta';

  @override
  String get loginSubtitleLogin => 'Entre para gerenciar suas finanças';

  @override
  String get loginSubtitleRegister => 'Cadastre-se para começar';

  @override
  String get fullName => 'Nome completo';

  @override
  String get pleaseEnterFullName => 'Digite seu nome completo';

  @override
  String get email => 'E-mail';

  @override
  String get pleaseEnterEmail => 'Digite seu e-mail';

  @override
  String get pleaseEnterValidEmail => 'Digite um e-mail válido';

  @override
  String get password => 'Senha';

  @override
  String get pleaseEnterPassword => 'Digite sua senha';

  @override
  String get passwordTooShort => 'A senha deve ter pelo menos 6 caracteres';

  @override
  String get login => 'Entrar';

  @override
  String get createAccount => 'Criar conta';

  @override
  String get or => 'Ou';

  @override
  String get continueWithGoogle => 'Continuar com o Google';

  @override
  String get noAccountYetRegister => 'Não tem uma conta? Cadastre-se';

  @override
  String get alreadyHaveAccountLogin => 'Já tem uma conta? Entre';

  @override
  String get language => 'Idioma';

  @override
  String get chooseLanguage => 'Escolher idioma';

  @override
  String get chooseWallet => 'Escolher carteira';

  @override
  String get noWalletsYetCreateOne =>
      'Nenhuma carteira ainda. Crie uma primeiro!';

  @override
  String get note => 'Nota';

  @override
  String get enterNote => 'Digite uma nota';

  @override
  String get chooseCategory => 'Escolher categoria';

  @override
  String get tabExpense => 'Despesa';

  @override
  String get tabIncome => 'Receita';

  @override
  String get tabDebt => 'Dívida';

  @override
  String get otherGroup => 'Outro';

  @override
  String get noCategoriesForThisType => 'Ainda não há categorias deste tipo';

  @override
  String noCategoriesMatching(String keyword) {
    return 'Nenhuma categoria corresponde a \"$keyword\"';
  }

  @override
  String get search => 'Buscar';

  @override
  String get account => 'Conta';

  @override
  String get reload => 'Recarregar';

  @override
  String get manageAccount => 'Gerenciar conta';

  @override
  String get savingsGoals => 'Metas de economia';

  @override
  String get reminders => 'Lembretes';

  @override
  String get loggedInDevices => 'Dispositivos conectados';

  @override
  String get changePassword => 'Alterar senha';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Claro';

  @override
  String get support => 'Suporte';

  @override
  String get aboutUs => 'Sobre';

  @override
  String get logout => 'Sair';

  @override
  String appVersion(String version) {
    return 'Versão $version';
  }

  @override
  String get defaultUserName => 'Usuário';

  @override
  String get freeAccountUpgrade => 'Conta gratuita';

  @override
  String planActiveUntil(String planName, String until) {
    return '$planName · até $until';
  }

  @override
  String get myWallets => 'Minhas carteiras';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carteiras',
      one: '$count carteira',
    );
    return '$_temp0';
  }

  @override
  String get accountInfo => 'Informações da conta';

  @override
  String fullNameValue(String name) {
    return 'Nome completo: $name';
  }

  @override
  String emailValue(String email) {
    return 'E-mail: $email';
  }

  @override
  String get close => 'Fechar';

  @override
  String get currentPassword => 'Senha atual';

  @override
  String get newPasswordMinLength => 'Nova senha (mínimo de 6 caracteres)';

  @override
  String get changePasswordLogsOutOtherDevices =>
      'Depois de alterar, você pode sair dos outros dispositivos conectados.';

  @override
  String get logoutAllDevicesTitle => 'Sair dos outros dispositivos?';

  @override
  String get logoutAllDevicesQuestion =>
      'Quer sair de todos os outros dispositivos conectados no momento?';

  @override
  String get keepAllDevicesLoggedIn => 'Não, manter';

  @override
  String get logoutAllDevicesConfirm => 'Sair de todos';

  @override
  String get cancel => 'Cancelar';

  @override
  String get change => 'Alterar';

  @override
  String get logoutConfirmMessage => 'Sair deste dispositivo?';

  @override
  String get registerTitle => 'Cadastrar-se';

  @override
  String get confirmPassword => 'Confirmar senha';

  @override
  String get pleaseConfirmPassword => 'Confirme sua senha';

  @override
  String get passwordsDoNotMatch => 'As senhas não coincidem';

  @override
  String get navOverview => 'Visão geral';

  @override
  String get navTransactions => 'Transações';

  @override
  String get navBudget => 'Orçamento';

  @override
  String get navTransactionSingular => 'Transação';

  @override
  String get transfer => 'Transferência';

  @override
  String get recurringShort => 'Recorrente';

  @override
  String get addNew => 'Adicionar';

  @override
  String get couldNotLoadOverview =>
      'Não foi possível carregar os dados da visão geral';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get totalBalance => 'Saldo total';

  @override
  String totalBalanceExcluding(int count) {
    return 'Saldo total (sem $count carteiras ocultas)';
  }

  @override
  String get totalBalanceHelpText =>
      'Este é o saldo total de todas as suas carteiras.';

  @override
  String viewAllCount(int count) {
    return 'Ver tudo ($count)';
  }

  @override
  String get noWalletsYet => 'Nenhuma carteira ainda';

  @override
  String get notEnoughDataThisMonth =>
      'Não há dados suficientes para analisar este mês';

  @override
  String get totalExpense => 'Despesa total';

  @override
  String totalSpentValue(String amount) {
    return 'Total gasto: $amount';
  }

  @override
  String monthYear(int month, int year) {
    return 'Mês $month/$year';
  }

  @override
  String get average => 'Média';

  @override
  String perDayValue(String amount) {
    return '$amount/dia';
  }

  @override
  String get viewDetails => 'Ver detalhes';

  @override
  String get noPreviousMonthToCompare => 'sem mês anterior para comparar';

  @override
  String percentVsLastMonth(String percent) {
    return '$percent% vs. mês passado';
  }

  @override
  String get spendingInsight => 'Análise deste mês';

  @override
  String get previousPeriod => 'Período anterior';

  @override
  String get nextPeriod => 'Próximo período';

  @override
  String get choosePeriod => 'Escolher período';

  @override
  String get spendingInsightHelpText =>
      'A categoria em que você mais gasta neste mês, seu gasto médio diário e uma comparação com o mês passado.';

  @override
  String get reportThisMonth => 'Relatório deste mês';

  @override
  String reportForMonth(int month, int year) {
    return 'Relatório de $month/$year';
  }

  @override
  String get viewReport => 'Ver relatório';

  @override
  String get totalSpentLabel => 'Total gasto';

  @override
  String get totalIncome => 'Receita total';

  @override
  String get reportPageTitle => 'Relatório';

  @override
  String get netIncomeLabel => 'Resultado líquido';

  @override
  String get viewDetailsAction => 'Ver detalhes';

  @override
  String get netIncomeDetailTitle => 'Detalhes do resultado líquido';

  @override
  String get expenseDetailTitle => 'Detalhes das despesas';

  @override
  String get incomeDetailTitle => 'Detalhes das receitas';

  @override
  String reportExcludedNote(int count) {
    return 'O saldo não inclui $count carteira(s) excluída(s) do total. As receitas e despesas ainda abrangem todas as carteiras.';
  }

  @override
  String get incomeShortLabel => 'Receita';

  @override
  String get expenseShortLabel => 'Despesa';

  @override
  String get reportByGroupLabel => 'Relatório por grupo';

  @override
  String get viewGroupReportAction => 'Ver relatório por grupo';

  @override
  String get debtLabel => 'Dívida';

  @override
  String get lendLabel => 'Empréstimos';

  @override
  String get otherShortLabel => 'Outro';

  @override
  String get chooseWalletScopeTitle => 'Escolher escopo';

  @override
  String get reportHelpMessage =>
      'Os números vêm das transações registradas neste dispositivo, para o período e as carteiras selecionados acima. Dinheiro que você pega emprestado conta como receita, e o que você empresta ou devolve conta como despesa, pois ambos mudam o saldo real da carteira.';

  @override
  String get noDataForPeriod => 'Nenhuma transação registrada neste período';

  @override
  String get chooseGroupLabel => 'Escolher grupo';

  @override
  String get chooseGroupToViewReport => 'Escolha um grupo para ver o relatório';

  @override
  String get dailyAverageLabel => 'Média diária';

  @override
  String get compareToThreeMonthsAvgLabel => 'Comparar com a média de 3 meses';

  @override
  String get showAction => 'Mostrar';

  @override
  String get hideAction => 'Ocultar';

  @override
  String get detailsTabLabel => 'Detalhes';

  @override
  String get trendTabLabel => 'Tendência';

  @override
  String get transactionListLink => 'Lista de transações';

  @override
  String get overspent => 'Gasto a mais';

  @override
  String get remainingThisMonth => 'Restante neste mês';

  @override
  String get noIncomeRecordedThisMonth =>
      'Nenhuma receita registrada neste mês';

  @override
  String percentOfIncomeSpent(String percent) {
    return 'Você gastou $percent% da receita';
  }

  @override
  String get quickActions => 'Ações rápidas';

  @override
  String get goals => 'Metas';

  @override
  String get proPlan => 'Plano Pro';

  @override
  String get recentTransactions => 'Transações recentes';

  @override
  String get viewAll => 'Ver tudo';

  @override
  String get noTransactionsYet => 'Nenhuma transação ainda';

  @override
  String get topSpending => 'Maiores gastos';

  @override
  String get noExpensesThisMonth => 'Nenhuma despesa registrada neste mês';

  @override
  String get countedTowardTotal => 'Contam no total';

  @override
  String get notCountedTowardTotal => 'Não contam no total';

  @override
  String get done => 'Concluído';

  @override
  String get edit => 'Editar';

  @override
  String get grandTotal => 'Total geral';

  @override
  String get grandTotalHelpText =>
      'O saldo total das carteiras que contam no total, sem as que você marcou como excluídas. Carteiras em outras moedas aparecem separadas, pois o app não converte câmbio.';

  @override
  String get addWallet => 'Adicionar carteira';

  @override
  String get linkService => 'Vincular um serviço';

  @override
  String deleteWalletTitle(String name) {
    return 'Excluir \"$name\"?';
  }

  @override
  String get deleteWalletMessage =>
      'Todas as transações desta carteira serão excluídas com ela e não poderão ser recuperadas. Transferências já enviadas para outras carteiras continuam lá.';

  @override
  String get delete => 'Excluir';

  @override
  String get addWalletTitle => 'Adicionar carteira';

  @override
  String get chooseWalletType => 'Escolher tipo de carteira';

  @override
  String get walletTypeCash => 'Dinheiro';

  @override
  String get walletTypeCashSubtitle => 'Dinheiro em mãos';

  @override
  String get walletTypeBank => 'Banco';

  @override
  String get walletTypeBankSubtitle => 'Conta bancária, cartão de débito';

  @override
  String get walletTypeEWallet => 'Carteira digital';

  @override
  String get walletTypeEWalletSubtitle => 'Momo, ZaloPay...';

  @override
  String get walletTypeSavings => 'Carteira de poupança';

  @override
  String get walletTypeSavingsSubtitle => 'Dinheiro guardado';

  @override
  String get later => 'Depois';

  @override
  String get currencyLabel => 'Moeda';

  @override
  String get currencyListLoadError =>
      'Não foi possível carregar a lista de moedas. Verifique sua conexão e tente de novo.';

  @override
  String get linkedBank => 'Banco vinculado';

  @override
  String get notLinked => 'Não vinculado';

  @override
  String get noNoteYet => 'Nenhuma nota ainda';

  @override
  String get excludeFromTotal => 'Excluir do total';

  @override
  String get excludeFromTotalHelpText =>
      'Deixar esta carteira fora do saldo total mostrado na tela inicial';

  @override
  String get action => 'Ação';

  @override
  String get transferToAnotherWallet => 'Transferir para outra carteira';

  @override
  String get deleteWallet => 'Excluir carteira';

  @override
  String get currencyVnd => 'Dong vietnamita';

  @override
  String get currencyUsd => 'Dólar americano';

  @override
  String get currencyEur => 'Euro';

  @override
  String get couldNotLoadGoals => 'Não foi possível carregar as metas';

  @override
  String get addGoal => 'Adicionar meta';

  @override
  String get noGoalsYet => 'Nenhuma meta ainda';

  @override
  String get goalExplanation =>
      'Uma meta é uma carteira de poupança com um valor-alvo: ao colocar dinheiro nela, a meta avança automaticamente, sem precisar fazer mais nada.';

  @override
  String get createGoal => 'Criar meta';

  @override
  String get goalReached => 'Meta alcançada 🎉';

  @override
  String goalStillNeeds(String amount) {
    return 'faltam $amount';
  }

  @override
  String goalOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '$days dia',
    );
    return '$_temp0 de atraso';
  }

  @override
  String goalDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Faltam $days dias',
      one: 'Falta $days dia',
    );
    return '$_temp0';
  }

  @override
  String goalMonthlyNeeded(String amount) {
    return 'precisa de $amount/mês';
  }

  @override
  String get goalStatusCompleted => 'Concluídas';

  @override
  String get goalStatusOverdue => 'Atrasadas';

  @override
  String get goalStatusInProgress => 'Em andamento';

  @override
  String get editWallet => 'Editar carteira';

  @override
  String addWalletTypeTitle(String type) {
    return 'Adicionar $type';
  }

  @override
  String get walletName => 'Nome da carteira';

  @override
  String get walletNameHint => 'ex.: Dinheiro';

  @override
  String get currentAmount => 'Valor atual';

  @override
  String get initialBalance => 'Saldo inicial';

  @override
  String get chooseBank => 'Escolha um banco';

  @override
  String get goalTarget => 'Valor-alvo';

  @override
  String get endDate => 'Data final';

  @override
  String get noDeadlineSet => 'Sem prazo definido';

  @override
  String get excludeFromTotalHelpTextShort =>
      'Deixar esta carteira fora do saldo total';

  @override
  String get save => 'Salvar';

  @override
  String get keypadDone => 'OK';

  @override
  String get needAtLeastTwoWallets =>
      'Você precisa de pelo menos 2 carteiras para transferir dinheiro.\nCrie outra carteira primeiro.';

  @override
  String get fromWallet => 'Da carteira';

  @override
  String get transferFromWalletTitle => 'Transferir da carteira';

  @override
  String get toWallet => 'Para a carteira';

  @override
  String get transferToWalletTitle => 'Transferir para a carteira';

  @override
  String get transferAmount => 'Valor a transferir';

  @override
  String get receivedAmount => 'Valor recebido';

  @override
  String differentCurrencyWarning(String from, String to) {
    return 'As duas carteiras usam moedas diferentes ($from → $to), então você precisa informar o valor realmente recebido.';
  }

  @override
  String get transferDate => 'Data da transferência';

  @override
  String get afterTransfer => 'Após a transferência';

  @override
  String get balanceAdjustmentTitle => 'Ajustar saldo';

  @override
  String get currentBalanceLabel => 'Saldo atual';

  @override
  String get actualBalanceLabel => 'Saldo real';

  @override
  String get chooseWalletToAdjustTitle => 'Escolha uma carteira para ajustar';

  @override
  String get balanceAlreadyMatchesMessage =>
      'O saldo já confere, não é preciso ajustar.';

  @override
  String balanceAdjustmentIncreasePreview(String amount) {
    return 'O saldo vai aumentar $amount';
  }

  @override
  String balanceAdjustmentDecreasePreview(String amount) {
    return 'O saldo vai diminuir $amount';
  }

  @override
  String get balanceAdjustmentSavedLog => 'Saldo ajustado';

  @override
  String balanceAdjustmentFailedLog(String message) {
    return 'Não foi possível ajustar o saldo: $message';
  }

  @override
  String get duplicate => 'Duplicar';

  @override
  String get deleteTransactionAction => 'Excluir transação';

  @override
  String get deleteTransferConfirmMessage =>
      'Excluir esta transferência? Os dois lados, nas duas carteiras, serão excluídos.';

  @override
  String deleteTransactionConfirmMessage(String title) {
    return 'Excluir \"$title\"? O saldo da carteira será recalculado.';
  }

  @override
  String get editTransaction => 'Editar transação';

  @override
  String get addTransaction => 'Adicionar transação';

  @override
  String get chooseAccount => 'Escolher conta';

  @override
  String get amount => 'Valor';

  @override
  String get category => 'Categoria';

  @override
  String get allWallets => 'Todas as carteiras';

  @override
  String get selectedWalletFallback => 'Carteira selecionada';

  @override
  String get searchTransactionsTooltip => 'Buscar transações';

  @override
  String get searchByNameNoteCategoryHint =>
      'Buscar por nome, nota ou categoria';

  @override
  String get closeSearchTooltip => 'Fechar busca';

  @override
  String get optionsTooltip => 'Opções';

  @override
  String get fromDate => 'Data inicial';

  @override
  String get toDate => 'Data final';

  @override
  String get moneyIn => 'Entradas';

  @override
  String get moneyOut => 'Saídas';

  @override
  String get walletTransferRow => 'Transferência entre carteiras';

  @override
  String get transferMovedInsideTooltip =>
      'Dinheiro movido entre suas próprias carteiras.\nNão é receita nem despesa, por isso não conta nas duas linhas acima.';

  @override
  String get transferFromOtherWalletTooltip =>
      'Dinheiro transferido de outra carteira sua.\nNão é receita nem despesa, por isso não conta nas duas linhas acima.';

  @override
  String get balanceAdjustmentRow => 'Ajuste de saldo';

  @override
  String get balanceAdjustmentTooltip =>
      'O saldo da carteira foi corrigido para bater com a realidade.\nNão é receita nem despesa, por isso não conta nas duas linhas acima.';

  @override
  String get viewByGroupMenuItem => 'Ver por grupo';

  @override
  String get bulkDeleteMenuItem => 'Excluir várias transações';

  @override
  String get adjustBalanceMenuItem => 'Ajustar saldo';

  @override
  String get syncWalletMenuItem => 'Sincronizar carteira';

  @override
  String get syncWalletSuccessLog => 'Sincronizado';

  @override
  String syncWalletFailedLog(String message) {
    return 'Falha na sincronização: $message';
  }

  @override
  String selectedCountLabel(int count) {
    return 'Selecionadas: $count';
  }

  @override
  String get cancelSelectionTooltip => 'Cancelar seleção';

  @override
  String get deleteSelectedAction => 'Excluir';

  @override
  String deleteSelectedConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transações',
      one: '$count transação',
    );
    return 'Excluir $_temp0?';
  }

  @override
  String get deleteSelectedConfirmMessage =>
      'Os saldos das carteiras serão recalculados. Se houver uma transferência selecionada, o outro lado dela na outra carteira também será excluído.';

  @override
  String deleteSelectedFailedLog(int failed, int total, String message) {
    return 'Não foi possível excluir $failed/$total transações: $message';
  }

  @override
  String deleteSelectedSuccessLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transações excluídas',
      one: '$count transação excluída',
    );
    return '$_temp0';
  }

  @override
  String get selectModeEnterTooltip => 'Selecionar várias';

  @override
  String noMatchingLoadedTransactions(String keyword) {
    return 'Nenhuma transação carregada corresponde a \"$keyword\"';
  }

  @override
  String matchingLoadedTransactionsCount(int count, String keyword) {
    return 'Transações carregadas que correspondem a \"$keyword\": $count';
  }

  @override
  String onlyCountingCurrencyNote(String currency, String walletNames) {
    return 'Contando apenas transações em $currency. Carteiras em $walletNames não são somadas aqui.';
  }

  @override
  String balanceOfWallet(String name) {
    return 'Saldo em $name';
  }

  @override
  String get balanceLabel => 'Saldo';

  @override
  String balanceIncludingHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carteiras ocultas',
      one: '$count carteira oculta',
    );
    return 'Saldo (incluindo $_temp0)';
  }

  @override
  String get couldNotLoadTransactions =>
      'Não foi possível carregar as transações';

  @override
  String noTransactionsInPeriod(String period) {
    return 'Nenhuma transação em \"$period\"';
  }

  @override
  String noTransactionsMatchingKeyword(String keyword) {
    return 'Nenhuma transação corresponde a \"$keyword\"';
  }

  @override
  String transferToWalletName(String name) {
    return 'Para $name';
  }

  @override
  String transferFromWalletName(String name) {
    return 'De $name';
  }

  @override
  String allTransactionsShownCount(int count) {
    return 'Todas as transações exibidas ($count)';
  }

  @override
  String get noWalletsShort => 'Nenhuma carteira ainda';

  @override
  String get allWalletsSubtitle =>
      'Reunir as transações de todas as suas carteiras';

  @override
  String get budgetTitle => 'Orçamento';

  @override
  String get previousMonth => 'Mês anterior';

  @override
  String get nextMonth => 'Próximo mês';

  @override
  String monthSlashYear(int month, int year) {
    return 'Mês $month/$year';
  }

  @override
  String get couldNotLoadBudgets => 'Não foi possível carregar os orçamentos';

  @override
  String get noBudgetsYet => 'Nenhum orçamento ainda';

  @override
  String get createBudgetToTrackSpending =>
      'Crie um orçamento para acompanhar seus gastos';

  @override
  String get createBudget => 'Criar orçamento';

  @override
  String get spentLabel => 'Gasto';

  @override
  String get overLimit => 'Excedido';

  @override
  String get remaining => 'Restante';

  @override
  String get deleteBudgetTitle => 'Excluir orçamento';

  @override
  String deleteBudgetConfirmMessage(String name) {
    return 'Excluir o limite \"$name\"?';
  }

  @override
  String get overallTotal => 'Total geral';

  @override
  String get editBudget => 'Editar orçamento';

  @override
  String get addBudget => 'Adicionar orçamento';

  @override
  String get lockedFieldsNote =>
      'A categoria e o período não podem ser alterados depois da criação. Para alterá-los, exclua este orçamento e crie outro.';

  @override
  String duplicateBudgetTotalMessage(String range) {
    return 'Já existe um orçamento geral para o período $range. Edite-o em vez de criar outro.';
  }

  @override
  String duplicateBudgetCategoryMessage(String range, String category) {
    return 'Já existe um orçamento da categoria $category que coincide com o período $range.';
  }

  @override
  String get budgetCalculationTitle => 'Como o orçamento é calculado';

  @override
  String get budgetCalculationExplanation =>
      'O valor gasto conta apenas as despesas dentro do período exato e em carteiras da mesma moeda. Transações registradas com antecedência para o próximo período ainda não são contadas. Cada categoria só pode ter um orçamento por período, e os períodos não podem se sobrepor.';

  @override
  String get periodTypeLabel => 'Tipo de período';

  @override
  String get choosePeriodType => 'Escolher tipo de período';

  @override
  String get periodTypeDay => 'Dia';

  @override
  String get periodTypeWeek => 'Semana';

  @override
  String get periodTypeMonth => 'Mês';

  @override
  String get periodTypeQuarter => 'Trimestre';

  @override
  String get periodTypeYear => 'Ano';

  @override
  String get periodTypeAll => 'Tudo';

  @override
  String get periodTypeCustom => 'Personalizado';

  @override
  String get timeRangeSheetTitle => 'Intervalo de tempo';

  @override
  String get periodAppliedLabel => 'Período aplicado';

  @override
  String get customStartDateLabel => 'De';

  @override
  String get customEndDateLabel => 'Até';

  @override
  String get repeatBudgetLabel => 'Repetir';

  @override
  String get repeatBudgetHelpText =>
      'Quando este período terminar, o próximo será criado automaticamente com a mesma duração e o mesmo limite.';

  @override
  String get editRecurringTransactionTitle => 'Editar transação recorrente';

  @override
  String get recurringTransactionTitle => 'Transação recorrente';

  @override
  String get descriptionLabel => 'Descrição';

  @override
  String get walletLabel => 'Carteira';

  @override
  String get loadingEllipsis => 'Carregando...';

  @override
  String get repeatLabel => 'Repetir';

  @override
  String get startFrom => 'Começa em';

  @override
  String get endLabel => 'Termina';

  @override
  String get noLimit => 'Sem limite';

  @override
  String get dayOfMonthLabel => 'Dia do mês';

  @override
  String followStartDate(int day) {
    return 'Igual à data de início ($day)';
  }

  @override
  String dayNumber(int day) {
    return 'Dia $day';
  }

  @override
  String recurringSummaryAnchor(int day) {
    return ' no dia $day';
  }

  @override
  String recurringSummary(
    String frequency,
    String anchor,
    String amount,
    String category,
    String wallet,
  ) {
    return '$frequency$anchor, registra automaticamente $amount ($category) na carteira $wallet.';
  }

  @override
  String get couldNotLoadList => 'Não foi possível carregar a lista';

  @override
  String get addRule => 'Adicionar regra';

  @override
  String get noRecurringTransactionsYet => 'Nenhuma transação recorrente ainda';

  @override
  String get recurringTransactionExplanation =>
      'Crie regras para itens que se repetem, como aluguel, salário ou assinaturas: o app registra a transação automaticamente na data certa.';

  @override
  String nextOccurrence(String date) {
    return 'Próxima: $date';
  }

  @override
  String get paused => 'Pausada';

  @override
  String get holdToDelete => 'Segure para excluir';

  @override
  String get deleteRuleTitle => 'Excluir regra';

  @override
  String deleteRuleConfirmMessage(String description) {
    return 'Excluir \"$description\"? As transações já geradas são mantidas.';
  }

  @override
  String get editReminder => 'Editar lembrete';

  @override
  String get newReminder => 'Novo lembrete';

  @override
  String get whatToRemind => 'O que lembrar';

  @override
  String get whatToRemindHint => 'Ex.: Pagar o aluguel';

  @override
  String get reminderTypeLabel => 'Tipo de lembrete';

  @override
  String get typeBill => 'Conta a pagar';

  @override
  String get typeCustom => 'Personalizado';

  @override
  String get reminderDateLabel => 'Data do lembrete';

  @override
  String get reminderTimeLabel => 'Hora do lembrete';

  @override
  String get relatedBudgetLabel => 'Orçamento relacionado';

  @override
  String get relatedGoalLabel => 'Meta relacionada';

  @override
  String get notAttached => 'Sem vínculo';

  @override
  String get reminderHintText =>
      'Seu celular mostrará uma notificação na hora do lembrete, mesmo sem internet.';

  @override
  String get noBudgetsToAttach => 'Ainda não há orçamentos para vincular.';

  @override
  String get noGoalsToAttach => 'Ainda não há metas para vincular.';

  @override
  String get reminderHintWeb =>
      'A versão web não envia notificações, então confira os Lembretes para ver o que está para vencer. Use o app no celular para ser avisado na hora.';

  @override
  String get remindersTitle => 'Lembretes';

  @override
  String get couldNotLoadReminders => 'Não foi possível carregar os lembretes';

  @override
  String sectionCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get toDoSection => 'A fazer';

  @override
  String get doneSection => 'Concluído';

  @override
  String get addReminder => 'Adicionar lembrete';

  @override
  String get noRemindersYet => 'Nenhum lembrete ainda';

  @override
  String get reminderListExplanation =>
      'Acompanhe o que está para vencer, como aluguel, dívidas ou a revisão do orçamento, para não deixar nada passar.';

  @override
  String get unmark => 'Desmarcar';

  @override
  String get markDone => 'Marcar como feito';

  @override
  String get holdToDeleteMultiline => 'Segure para\nexcluir';

  @override
  String dueNow(String time) {
    return 'Vence agora: $time';
  }

  @override
  String overdueDays(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '$days dia',
    );
    return '$_temp0 de atraso: $time';
  }

  @override
  String todayAt(String time) {
    return 'Hoje $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Amanhã $time';
  }

  @override
  String daysLeftDash(int days, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Faltam $days dias',
      one: 'Falta $days dia',
    );
    return '$_temp0: $time';
  }

  @override
  String get deleteReminderTitle => 'Excluir lembrete';

  @override
  String deleteReminderConfirmMessage(String title) {
    return 'Excluir \"$title\"?';
  }

  @override
  String get upgradePlanPageTitle => 'Fazer upgrade do plano';

  @override
  String get upgradeAccountHeading => 'Fazer upgrade da conta';

  @override
  String get inUse => 'Em uso';

  @override
  String expiresOn(String date) {
    return 'Expira em $date';
  }

  @override
  String get logoutDeviceTooltip => 'Sair deste dispositivo';

  @override
  String get logoutDeviceTitle => 'Sair deste dispositivo?';

  @override
  String logoutDeviceConfirmMessage(String deviceName) {
    return '$deviceName será desconectado e precisará entrar de novo.\n\nSeus dados não são afetados: carteiras, transações e orçamentos continuam no servidor.';
  }

  @override
  String deviceQuotaUsage(int used, int max) {
    return 'Dispositivos em uso: $used/$max';
  }

  @override
  String get deviceQuotaFullMessage =>
      'Você atingiu o limite. Saia de um dispositivo antes de adicionar outro.';

  @override
  String freePlanWalletLimit(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max carteiras',
      one: '$max carteira',
    );
    return 'O plano gratuito permite até $_temp0. Você precisa do Premium para criar mais.';
  }

  @override
  String get freePlanCategoryLimit =>
      'O plano gratuito não permite criar categorias de despesa. Você ainda pode usar as categorias padrão.';

  @override
  String importNeedsPremiumCategory(String names) {
    return 'O plano gratuito não permite criar categorias de despesa. Escolha uma categoria padrão para: $names.';
  }

  @override
  String get deviceQuotaDependsOnPlan =>
      'O número máximo de dispositivos depende do seu plano de assinatura.';

  @override
  String get deviceCalculationTitle => 'Como os dispositivos são contados';

  @override
  String get deviceCalculationExplanation =>
      'Cada dispositivo é contado uma vez, mesmo que você entre nele várias vezes. Ao sair, a vaga é liberada na hora. Reinstalar o app conta como um novo dispositivo.';

  @override
  String get noDevicesRecordedYet => 'Nenhum dispositivo registrado ainda';

  @override
  String get pullToReloadHint =>
      'Puxe para baixo para recarregar. Se continuar vazio, tente entrar de novo.';

  @override
  String get currentDeviceBadge => 'Este dispositivo';

  @override
  String lastActive(String label) {
    return 'Ativo: $label';
  }

  @override
  String deviceLimitReachedTitle(int maxDevices) {
    String _temp0 = intl.Intl.pluralLogic(
      maxDevices,
      locale: localeName,
      other: '$maxDevices dispositivos',
      one: '$maxDevices dispositivo',
    );
    return 'Limite de $_temp0 atingido';
  }

  @override
  String get chooseDeviceToLogoutHint =>
      'Escolha um dispositivo para sair e, em seguida, este será conectado.';

  @override
  String get phoneNumberLabel => 'Número de telefone';

  @override
  String get phoneNumberHint => 'Ex.: 0912345678';

  @override
  String get dateOfBirthLabel => 'Data de nascimento';

  @override
  String get notSetYet => 'Não definido';

  @override
  String get addressLabel => 'Endereço';

  @override
  String get addressHint => 'Ex.: 1 ABC Street, District 1, HCMC';

  @override
  String get convertCurrencyTooltip => 'Converter de outra moeda';

  @override
  String get convertCurrencyTitle => 'Converter pelo câmbio';

  @override
  String get convertFromLabel => 'De';

  @override
  String get convertAmountHint => 'Digite um valor';

  @override
  String get applyAction => 'Aplicar';

  @override
  String get checkRateAction => 'Ver cotação';

  @override
  String convertResultLabel(String amount, String currency) {
    return '≈ $amount $currency';
  }

  @override
  String convertedFromNote(String amount) {
    return 'Convertido de $amount por uma taxa de referência.';
  }

  @override
  String get convertHelperNote =>
      'É só uma sugestão ao digitar o valor: não é aplicada automaticamente aos saldos ou totais.';

  @override
  String get insightWeekTitle => 'Esta semana vs. semana passada';

  @override
  String get insightMonthTitle => 'Este mês vs. mês passado';

  @override
  String get thisWeekLabel => 'Esta semana';

  @override
  String get lastWeekLabel => 'Semana passada';

  @override
  String get thisMonthLabel => 'Este mês';

  @override
  String get noPreviousPeriodToCompare =>
      'Ainda não há dados do período anterior';

  @override
  String get insightHelpText =>
      'Compara as entradas e saídas de dinheiro entre dois períodos seguidos. É só uma referência: não afeta os saldos nem os totais salvos.';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get displaySection => 'Exibição';

  @override
  String get systemSection => 'Sistema';

  @override
  String get databaseSection => 'Banco de dados';

  @override
  String get firstDayOfWeekLabel => 'Primeiro dia da semana';

  @override
  String get weekdayMonday => 'Segunda-feira';

  @override
  String get weekdaySunday => 'Domingo';

  @override
  String get moneyDisplayStyleLabel => 'Formato dos valores';

  @override
  String get moneyAbbreviateLabel => 'Abreviar valores grandes';

  @override
  String get moneyShowCurrencyUnitLabel => 'Mostrar a moeda';

  @override
  String get moneyAlwaysShowDecimalsSection => 'Sempre mostrar decimais';

  @override
  String get moneyDecimalSeparatorSection => 'Separador decimal';

  @override
  String get moneyNegativeStyleSection =>
      'Estilo de números positivos/negativos';

  @override
  String get moneyNegativeStyleDefault => 'Cor padrão';

  @override
  String get moneyNegativeStyleSign => 'Usar sinal +/-';

  @override
  String get moneyNegativeStyleParentheses => 'Usar parênteses ( )';

  @override
  String get dateFormatLabel => 'Formato de data';

  @override
  String get overviewDisplayModeLabel => 'Modo de exibição da visão geral';

  @override
  String get chooseOverviewDisplayMode => 'Escolher modo de exibição';

  @override
  String get overviewModeMoneyInOut => 'Entradas/Saídas';

  @override
  String get overviewModeBalance => 'Saldo inicial/final';

  @override
  String get openingBalanceLabel => 'Saldo no início do período';

  @override
  String get closingBalanceLabel => 'Saldo no fim do período';

  @override
  String get todayAllowance => 'Disponível para gastar hoje';

  @override
  String get todayAllowanceOver => 'Acima do orçamento deste mês';

  @override
  String todayAllowanceBasis(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'faltam $days dias',
      one: 'falta $days dia',
    );
    return 'Com base nos orçamentos mensais, $_temp0';
  }

  @override
  String get monthlyLimitTitle => 'Limites mensais';

  @override
  String periodLimitTitle(String period) {
    return 'Limites: $period';
  }

  @override
  String daysLeftPerDay(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Faltam $days dias',
      one: 'Falta $days dia',
    );
    return '$_temp0, $amount por dia';
  }

  @override
  String daysLeftOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Faltam $days dias',
      one: 'Falta $days dia',
    );
    return '$_temp0';
  }

  @override
  String get budgetGroupMonthly => 'Mensal';

  @override
  String get budgetGroupOther => 'Outros períodos';

  @override
  String budgetOverBy(String amount) {
    return 'Excedido em $amount';
  }

  @override
  String budgetLeft(String amount) {
    return 'Restam $amount';
  }

  @override
  String budgetLimitOf(String amount) {
    return 'Limite: $amount';
  }

  @override
  String get budgetProjected => 'Previsto';

  @override
  String get noBudgetsForFilter => 'Nenhum orçamento deste tipo de período';

  @override
  String budgetAfterSaving(String name, String left, String after) {
    return 'O orçamento $name tem $left restantes; depois disso, $after';
  }

  @override
  String budgetAfterSavingOver(String name, String left, String over) {
    return 'O orçamento $name tem $left restantes; com isso, excede em $over';
  }

  @override
  String budgetAlreadyOver(String name, String over) {
    return 'O orçamento $name já foi excedido em $over';
  }

  @override
  String get filterAll => 'Tudo';

  @override
  String get filterExpense => 'Despesa';

  @override
  String get filterIncome => 'Receita';

  @override
  String get filterDebt => 'Dívida';

  @override
  String get filterTransfer => 'Transferência';

  @override
  String get noTransactionsOfType =>
      'Nenhuma transação deste tipo neste período';

  @override
  String get moneyDifference => 'Diferença';

  @override
  String get otherCategory => 'Outro';

  @override
  String get accountGroupMoney => 'Meu dinheiro';

  @override
  String get accountGroupSecurity => 'Segurança e configurações';

  @override
  String get freePlanShort => 'Grátis';

  @override
  String get yesterdayShort => 'Ontem';

  @override
  String get todayShort => 'Hoje';

  @override
  String get themeDark => 'Escuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get forgotPassword => 'Esqueceu a senha?';

  @override
  String get forgotPasswordTitle => 'Esqueci a senha';

  @override
  String get forgotPasswordIntro =>
      'Digite o e-mail que você usou no cadastro. Enviaremos um link para criar uma nova senha.';

  @override
  String get sendResetLink => 'Enviar link';

  @override
  String get backToLogin => 'Voltar para o login';

  @override
  String get resendResetLink => 'Não recebeu? Enviar de novo';

  @override
  String get resetLinkSentTitle => 'Confira sua caixa de entrada';

  @override
  String resetLinkSentMessage(String email) {
    return 'Se $email estiver cadastrado, um link de redefinição chegará em alguns minutos. Confira também a pasta de spam.';
  }

  @override
  String get deleteAccount => 'Excluir conta';

  @override
  String get deleteForever => 'Excluir para sempre';

  @override
  String get deleteAccountWarningTitle => 'Isto não pode ser desfeito';

  @override
  String get deleteAccountWarning =>
      'Todas as suas carteiras, transações, orçamentos, metas, lembretes e seu plano atual serão excluídos do servidor e deste dispositivo. Exporte um CSV antes se quiser guardar uma cópia.';

  @override
  String get deleteAccountPasswordHint => 'Digite sua senha para confirmar';

  @override
  String get deleteAccountGoogleHint =>
      'Cadastrou-se com o Google e não tem senha?';

  @override
  String get confirmWithGoogle => 'Confirmar com o Google';

  @override
  String get deleteAccountConfirmTitle => 'Excluir esta conta?';

  @override
  String get deleteAccountConfirmMessage =>
      'Todos os dados são removidos na hora e não podem ser recuperados.';

  @override
  String get newCategory => 'Nova categoria';

  @override
  String get parentCategoryLabel => 'Categoria principal';

  @override
  String get noParentCategory => 'Nenhuma';

  @override
  String get futureTransactionHint => 'Agendada: o saldo só muda nesta data.';

  @override
  String budgetIncludesChildren(String names) {
    return 'Inclui gastos das subcategorias: $names';
  }

  @override
  String get addCategory => 'Adicionar categoria';

  @override
  String get editCategory => 'Editar categoria';

  @override
  String get categoryNameHint => 'Nome da categoria';

  @override
  String get categoryGroupLabel => 'Grupo';

  @override
  String get chooseCategoryGroup => 'Escolha um grupo';

  @override
  String get chooseIcon => 'Escolha um ícone';

  @override
  String get iconGroupFamily => 'Família';

  @override
  String get iconGroupMoney => 'Dinheiro';

  @override
  String get iconLabel => 'Ícone';

  @override
  String get myCategoriesSection => 'Suas';

  @override
  String get systemCategoriesSection => 'Padrão';

  @override
  String get noCustomCategories =>
      'Você ainda não criou categorias. Toque para adicionar uma.';

  @override
  String get categoryHidden => 'Ocultas';

  @override
  String get hideCategory => 'Ocultar';

  @override
  String get showCategory => 'Mostrar de novo';

  @override
  String deleteCategoryTitle(String name) {
    return 'Excluir a categoria $name?';
  }

  @override
  String get deleteCategoryMessage =>
      'Suas transações e orçamentos não são afetados. Uma categoria em uso só pode ser ocultada, não excluída.';

  @override
  String get accountGroupInfo => 'Informações';

  @override
  String get contactUs => 'Fale conosco';

  @override
  String get registerAgreement =>
      'Ao criar uma conta, você concorda com os [Termos de uso] e a [Política de privacidade].';

  @override
  String get termsOfUse => 'Termos de uso';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get openSourceLicenses => 'Licenças de código aberto';

  @override
  String get aboutDescription =>
      'Acompanhe seus gastos, carteiras, orçamentos e metas de economia.';

  @override
  String get faqCurrencyQ =>
      'Por que minha carteira em USD não é somada ao total?';

  @override
  String get faqCurrencyA =>
      'Cada moeda é contada separadamente e nunca convertida. As cotações mudam todo dia, então um total combinado não seria um saldo real.';

  @override
  String get faqFutureQ => 'Transações futuras contam no meu orçamento?';

  @override
  String get faqFutureA =>
      'Ainda não. Uma transação registrada com antecedência só conta como gasto quando a data chega.';

  @override
  String get faqAllowanceQ =>
      'Como é calculado o \"disponível para gastar hoje\"?';

  @override
  String get faqAllowanceA =>
      'É o que resta do seu orçamento mensal dividido pelos dias restantes, incluindo hoje. O cartão fica oculto se você não tiver um orçamento mensal.';

  @override
  String get faqOfflineQ => 'Posso usar o app sem internet?';

  @override
  String get faqOfflineA =>
      'Sim, para carteiras, transações e orçamentos: eles são enviados quando a conexão volta. Categorias, lembretes e transações recorrentes precisam de conexão.';

  @override
  String get faqCategoryQ => 'Por que não consigo excluir uma categoria?';

  @override
  String get faqCategoryA =>
      'Uma categoria usada em uma transação, orçamento ou regra recorrente só pode ser ocultada. Ela deixa de aparecer nas escolhas, mas seu histórico fica intacto.';

  @override
  String get faqDeviceQ => 'Vou perder meus dados se trocar de celular?';

  @override
  String get faqDeviceA =>
      'Não. Entre com a mesma conta e eles são baixados automaticamente. Antes, abra o app com internet no celular antigo para enviar o que foi registrado sem conexão.';

  @override
  String get comingSoon => 'Em breve';

  @override
  String get plansComingSoonMessage =>
      'Estes planos ainda estão sendo preparados e não podem ser comprados. Tudo na versão gratuita continua funcionando normalmente.';

  @override
  String get transactionTypeLabel => 'Tipo de transação';

  @override
  String get categoryTypeLabel => 'Tipo de categoria';

  @override
  String get clearFilter => 'Limpar filtro';

  @override
  String get shareWallet => 'Compartilhar carteira';

  @override
  String get inviteByEmail => 'Convidar por e-mail';

  @override
  String get shareWalletExplanation =>
      'As pessoas convidadas precisam aceitar antes de ver a carteira. Elas podem ver todas as transações e os nomes das categorias que você criou. Só você pode editar ou excluir a carteira e convidar outras pessoas.';

  @override
  String get shareWaiting => 'Aguardando aceitação';

  @override
  String get permissionView => 'Somente ver';

  @override
  String get permissionWrite => 'Pode adicionar transações';

  @override
  String get permissionViewDescription =>
      'Pode ver o saldo e as transações, mas não pode alterar nada.';

  @override
  String get permissionWriteDescription =>
      'Pode adicionar transações e editar ou excluir as que adicionou.';

  @override
  String get removeMember => 'Remover da carteira';

  @override
  String get cancelInvitation => 'Cancelar convite';

  @override
  String get shareEmptyTitle => 'Esta carteira ainda não é compartilhada';

  @override
  String get shareEmptyHint =>
      'Convide alguém por e-mail para cuidar desta carteira com você.';

  @override
  String get inviteEmailHint => 'E-mail da pessoa a convidar';

  @override
  String get inviteExplanation =>
      'A pessoa receberá um e-mail e verá o convite no app ao entrar com esse mesmo e-mail. Se não tiver conta, verá o convite depois de se cadastrar com ele.';

  @override
  String get sendInvitation => 'Enviar convite';

  @override
  String get walletInvitations => 'Convites de carteira';

  @override
  String get noInvitationsTitle => 'Nenhum convite';

  @override
  String get noInvitationsHint =>
      'Quando alguém convidar você para compartilhar uma carteira, o convite aparecerá aqui.';

  @override
  String get declineInvitation => 'Recusar';

  @override
  String get acceptInvitation => 'Aceitar';

  @override
  String get sharedWithMe => 'Compartilhadas com você';

  @override
  String get walletOwnerLabel => 'Proprietário';

  @override
  String get yourPermissionLabel => 'Sua permissão';

  @override
  String get leaveWallet => 'Sair desta carteira';

  @override
  String get readOnlyTransactionNote => 'Você só pode ver esta transação.';

  @override
  String changePermissionTo(String permission) {
    return 'Mudar para $permission';
  }

  @override
  String removeMemberMessage(String name) {
    return '$name não verá mais esta carteira. As transações que adicionou são mantidas.';
  }

  @override
  String cancelInvitationMessage(String email) {
    return 'O convite enviado para $email deixará de funcionar.';
  }

  @override
  String invitedBy(String name, String email) {
    return 'Convite de $name ($email)';
  }

  @override
  String invitationCount(int count) {
    return 'Pendentes: $count';
  }

  @override
  String get walletEventsShared =>
      'Quem compartilha uma carteira também vê os eventos vinculados a ela.';

  @override
  String walletOfOwner(String name) {
    return 'Carteira de $name';
  }

  @override
  String recordedBy(String name) {
    return 'por $name';
  }

  @override
  String get recordedByMe => 'Adicionada por você';

  @override
  String get recorder => 'Adicionada por';

  @override
  String leaveWalletMessage(String wallet, String owner) {
    return 'Você não verá mais $wallet. As transações que você adicionou ficam na carteira de $owner.';
  }

  @override
  String get verifyEmail => 'Verificar e-mail';

  @override
  String get emailNotVerified => 'Não verificado';

  @override
  String get wrongEmailGoBack => 'E-mail errado? Volte e corrija';

  @override
  String get verifyEmailReason =>
      'Os convites de carteira são enviados por e-mail, então o app precisa saber que este endereço é seu.';

  @override
  String get verifyEmailToSeeInvitations =>
      'Verifique seu e-mail para ver os convites';

  @override
  String verificationCodeSent(String email) {
    return 'Enviamos um código de 6 dígitos para $email. Ele vale por 15 minutos. Confira também a pasta de spam.';
  }

  @override
  String get resendCode => 'Reenviar código';

  @override
  String resendCodeIn(int seconds) {
    return 'Reenviar código em $seconds s';
  }

  @override
  String get confirmCode => 'Verificar';

  @override
  String get appLock => 'Bloqueio do app';

  @override
  String get appLockWithPin => 'Bloquear com PIN';

  @override
  String get appLockOn => 'Ativado';

  @override
  String get appLockOff => 'Desativado';

  @override
  String get appLockExplain =>
      'O app é bloqueado ao ser reaberto ou depois que você sai dele por 30 segundos ou mais. Sair da conta desativa o bloqueio.';

  @override
  String get unlockWithBiometrics => 'Desbloquear com digital ou rosto';

  @override
  String get biometricReason => 'Confirme que é você para abrir o app';

  @override
  String get changePin => 'Alterar PIN';

  @override
  String get createPin => 'Criar um PIN';

  @override
  String get createPinHint => 'Escolha dígitos que só você saiba';

  @override
  String get repeatPin => 'Repita o PIN';

  @override
  String get repeatPinHint => 'Digite os mesmos dígitos de novo';

  @override
  String get useFourDigitPin => 'Usar um PIN de 4 dígitos';

  @override
  String get useSixDigitPin => 'Usar um PIN de 6 dígitos';

  @override
  String get enterPin => 'Digite o PIN';

  @override
  String get enterCurrentPin => 'Digite o PIN atual';

  @override
  String get wrongPin => 'PIN incorreto';

  @override
  String get pinMismatch => 'Os PINs não coincidem. Comece de novo.';

  @override
  String get pinTooEasy =>
      'Este PIN é muito fácil de adivinhar. Escolha outro.';

  @override
  String get pinErase => 'Apagar um dígito';

  @override
  String get forgotPin => 'Esqueci o PIN';

  @override
  String get forgotPinExplain =>
      'Você sairá da conta. Entre de novo para voltar e definir um novo PIN. Os dados deste dispositivo são mantidos.';

  @override
  String pinTryAgainIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds segundos',
      one: '$seconds segundo',
    );
    return 'Muitas tentativas erradas. Tente de novo em $_temp0.';
  }

  @override
  String pinDigitsEntered(int count, int total) {
    return '$count de $total dígitos digitados';
  }

  @override
  String get debtBook => 'Caderno de dívidas';

  @override
  String get addDebt => 'Adicionar dívida';

  @override
  String get debtOwedToMe => 'Me devem';

  @override
  String get debtIOwe => 'Eu devo';

  @override
  String get debtSettled => 'Quitadas';

  @override
  String get debtTheyOweMe => 'Ainda me deve';

  @override
  String get debtIOweThem => 'Ainda devo';

  @override
  String get debtCollect => 'Registrar recebimento';

  @override
  String get debtRepay => 'Registrar pagamento';

  @override
  String get debtSetReminder => 'Definir lembrete';

  @override
  String get debtPerson => 'Credor/devedor';

  @override
  String get debtPersonHint => 'Digite um nome';

  @override
  String debtSamePerson(String name) {
    return 'Usar o nome que já está no caderno de dívidas: $name';
  }

  @override
  String get debtRename => 'Renomear ou juntar';

  @override
  String debtMergeWith(String target) {
    return 'Juntar com $target';
  }

  @override
  String debtRenameTitle(String source, String target) {
    return 'Renomear $source para $target?';
  }

  @override
  String debtRenameNote(String source) {
    return 'Todos os empréstimos e pagamentos de $source passarão a ter o novo nome.';
  }

  @override
  String debtMergeNote(String source, String target) {
    return 'Todos os empréstimos e pagamentos de $source passarão para $target. Junte apenas se for a mesma pessoa, porque não é possível desfazer.';
  }

  @override
  String get debtDueDate => 'Vencimento';

  @override
  String get debtNoDueDate => 'Sem vencimento';

  @override
  String get debtClearDueDate => 'Limpar vencimento';

  @override
  String get debtDueToday => 'Vence hoje';

  @override
  String get debtUnnamed => 'Sem nome';

  @override
  String get debtUnnamedHint =>
      'Adicione um nome para incluir no caderno de dívidas';

  @override
  String get debtNotCountedYet => 'futura, ainda não contada';

  @override
  String get debtPersonEmpty => 'Não resta nada aqui.';

  @override
  String get debtBookEmpty =>
      'Nenhuma dívida ainda. Registre com um nome o dinheiro que você empresta ou pega emprestado, e o app acompanha o que falta.';

  @override
  String get debtBookExplain =>
      'Os saldos vêm das transações de dívida que têm um nome. Quando parte for devolvida, registre um recebimento ou pagamento com o mesmo nome. Registre os juros como receita ou despesa separada.';

  @override
  String debtDueOn(String date) {
    return 'Vence em $date';
  }

  @override
  String debtOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias de atraso',
      one: '$days dia de atraso',
    );
    return '$_temp0';
  }

  @override
  String debtUnnamedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dívidas sem nome',
      one: '$count dívida sem nome',
    );
    return '$_temp0';
  }

  @override
  String debtRemindCollect(String name, String amount) {
    return 'Receber de $name: $amount';
  }

  @override
  String debtRemindRepay(String name, String amount) {
    return 'Pagar a $name: $amount';
  }

  @override
  String get quickEntry => 'Lançamento rápido';

  @override
  String get quickEntryHint => 'ex.: café 4,50';

  @override
  String get quickEntryExamples =>
      'Digite uma linha com um valor e o app escolhe a categoria:\n• almoço 12 ontem\n• gasolina 40 na segunda\n• emprestei 20 para Ana';

  @override
  String get quickEntryNoAmount => 'Ainda sem valor';

  @override
  String get quickEntryEditMore => 'Editar mais';

  @override
  String get quickEntryDate => 'Data';

  @override
  String get importFile => 'Importar de CSV/Excel';

  @override
  String get importIntro => 'Traga transações de outro app ou de uma planilha.';

  @override
  String get importHelp =>
      'Um arquivo .xlsx ou .csv com uma coluna de data e uma de valor. As colunas de categoria, carteira e nota também são usadas, se houver.\n\nVocê revisa tudo antes de importar e pode desfazer logo depois.';

  @override
  String get importChooseFile => 'Escolher arquivo';

  @override
  String get importOtherFile => 'Escolher outro arquivo';

  @override
  String get importNeedWallet =>
      'Crie pelo menos uma carteira antes de importar.';

  @override
  String get importColumns => 'Colunas do arquivo';

  @override
  String get importColumnsMissing =>
      'Diga ao app quais colunas têm a data e o valor.';

  @override
  String get importColumnNone => 'Nenhuma';

  @override
  String get importFieldDate => 'Data';

  @override
  String get importFieldAmount => 'Valor';

  @override
  String get importFieldMoneyIn => 'Entradas';

  @override
  String get importFieldMoneyOut => 'Saídas';

  @override
  String get importFieldType => 'Tipo (receita/despesa)';

  @override
  String get importFieldCategory => 'Categoria';

  @override
  String get importFieldWallet => 'Carteira';

  @override
  String get importFieldCurrency => 'Moeda';

  @override
  String get importFieldNote => 'Nota';

  @override
  String get importFieldPerson => 'Credor/devedor';

  @override
  String get importFieldDueDate => 'Vencimento';

  @override
  String get importWallets => 'Importar para a carteira';

  @override
  String get importWalletUnnamed => 'Todas as transações';

  @override
  String get importCategories => 'Categorias que ainda não estão no app';

  @override
  String get importCategoryUnnamed => 'Nenhuma categoria informada';

  @override
  String get importSimilarNames => 'Nomes parecidos';

  @override
  String get importSimilarNamesHelp =>
      'Ative se for a mesma pessoa, para que o caderno de dívidas não a divida em duas.';

  @override
  String importRecordAs(String name, String target) {
    return 'Registrar $name como $target';
  }

  @override
  String get importKeepBalance => 'Manter os saldos das carteiras';

  @override
  String get importKeepBalanceHelp =>
      'Ative se os saldos das carteiras já estiverem certos: o app adiciona um ajuste antes da primeira transação. Desative para uma carteira nova e vazia.';

  @override
  String get importBalanceAfter => 'Saldo após a importação';

  @override
  String get importSample => 'Prévia';

  @override
  String get importNothing => 'Nenhuma transação nova para importar.';

  @override
  String get importTransfersNote =>
      'As transferências são salvas como ajustes de saldo, não como receita ou despesa.';

  @override
  String get importUndo => 'Desfazer';

  @override
  String get importUndone =>
      'Desfeito. As categorias recém-criadas são mantidas.';

  @override
  String get importFinish => 'Concluído';

  @override
  String get importNoGroup =>
      'Os grupos de categorias ainda não foram carregados. Conecte-se à internet e tente de novo.';

  @override
  String importCategoryNew(String name) {
    return 'Criar \"$name\"';
  }

  @override
  String importCategoryDetail(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transações',
      one: '$count transação',
    );
    return '$name · $_temp0';
  }

  @override
  String importIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linhas não puderam ser importadas',
      one: '$count linha não pôde ser importada',
    );
    return '$_temp0';
  }

  @override
  String importIssueLine(int line, String reason) {
    return 'Linha $line: $reason';
  }

  @override
  String importDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count transações que já estavam nos seus registros foram ignoradas',
      one: '$count transação que já estava nos seus registros foi ignorada',
    );
    return '$_temp0.';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transações',
      one: '$count transação',
    );
    return 'Importar $_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transações importadas',
      one: '$count transação importada',
    );
    return '$_temp0';
  }

  @override
  String importRange(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transações',
      one: '$count transação',
    );
    return '$_temp0, de $from a $to';
  }

  @override
  String get events => 'Eventos';

  @override
  String get eventAdd => 'Adicionar evento';

  @override
  String get eventNew => 'Novo evento';

  @override
  String get eventEdit => 'Editar evento';

  @override
  String get eventEmpty => 'Nenhum evento ainda';

  @override
  String get eventExplanation =>
      'Agrupe as receitas e despesas de uma ocasião, como uma viagem ou um casamento, para ver quanto custou.';

  @override
  String get eventRunning => 'Em andamento';

  @override
  String get eventFinished => 'Encerrado';

  @override
  String get eventLoadFailed => 'Não foi possível carregar os eventos';

  @override
  String get eventName => 'Nome do evento';

  @override
  String get eventNameHint => 'Por exemplo: Viagem a Da Nang';

  @override
  String get eventStart => 'Data de início';

  @override
  String get eventEnd => 'Data final';

  @override
  String get eventNoEnd => 'Não definido';

  @override
  String get eventWallet => 'Carteira';

  @override
  String get eventAllWallets => 'Todas as minhas carteiras';

  @override
  String get eventEndBeforeStart =>
      'A data final não pode ser anterior à data de início.';

  @override
  String eventFromDate(String date) {
    return 'De $date';
  }

  @override
  String get eventSpent => 'Gasto';

  @override
  String get eventReceived => 'Recebido';

  @override
  String get eventNothingYet => 'Nenhuma transação';

  @override
  String get eventNoTransactions =>
      'Nenhuma transação ainda. Escolha este evento em Mais detalhes ao adicionar uma transação, ou ative o modo viagem para que ele seja escolhido por você.';

  @override
  String get eventNone => 'Sem evento';

  @override
  String get eventChoose => 'Escolher evento';

  @override
  String get eventDeleteTitle => 'Excluir evento';

  @override
  String eventDeleteMessage(String name) {
    return 'Excluir \"$name\"? As transações dele continuam nos seus registros.';
  }

  @override
  String get travelMode => 'Modo viagem';

  @override
  String get travelModeHelp =>
      'As novas transações entram neste evento automaticamente. É desativado quando o evento termina.';

  @override
  String get travelModeOn => 'Ativado';

  @override
  String get moreDetails => 'Mais detalhes';

  @override
  String get excludeFromReport => 'Excluir dos relatórios';

  @override
  String get excludeFromReportHelp =>
      'Ainda altera o saldo da carteira, mas não conta em receitas, despesas, orçamentos ou relatórios.';

  @override
  String get excludedIncomeRow => 'Receitas excluídas dos relatórios';

  @override
  String get excludedExpenseRow => 'Despesas excluídas dos relatórios';

  @override
  String get transferFee => 'Taxa de transferência';

  @override
  String get transferFeeAdd => 'Adicionar uma taxa';

  @override
  String get transferFeeHelp =>
      'A taxa é registrada como uma despesa separada na carteira de origem.';

  @override
  String get transferFeeCategory => 'Categoria da taxa';

  @override
  String get transferFeeNote => 'Taxa de transferência';

  @override
  String suggestedCategory(String name) {
    return 'Sugestão: $name';
  }

  @override
  String get walletTypeCredit => 'Cartão de crédito';

  @override
  String get walletTypeCreditSubtitle =>
      'Acompanhe o limite, o que você deve e o vencimento';

  @override
  String get creditLimit => 'Limite de crédito';

  @override
  String get creditOwed => 'Valor devido';

  @override
  String get creditOwedAtStart => 'Valor devido inicial';

  @override
  String get creditOwedHelp =>
      'Digite o valor da sua última fatura. Cada despesa no cartão aumenta o que você deve; transferir dinheiro para o cartão quita o valor.';

  @override
  String get creditAvailable => 'Crédito disponível';

  @override
  String get statementDay => 'Dia de fechamento';

  @override
  String get paymentDueDay => 'Dia de vencimento';

  @override
  String dayOfEveryMonth(int day) {
    return 'Dia $day de cada mês';
  }

  @override
  String get dayOfMonthNote =>
      'Nos meses que não têm este dia, é usado o último dia do mês.';

  @override
  String creditDueWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'em $days dias',
      one: 'amanhã',
      zero: 'hoje',
    );
    return '$_temp0';
  }

  @override
  String creditDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'vence em $days dias',
      one: 'vence amanhã',
      zero: 'vence hoje',
    );
    return '$_temp0';
  }

  @override
  String creditOwedAmount(String amount) {
    return 'Você deve $amount';
  }

  @override
  String get nextDueDate => 'Próximo vencimento';

  @override
  String get payCredit => 'Pagar o cartão';

  @override
  String get archived => 'Arquivadas';

  @override
  String get archiveWallet => 'Arquivar carteira';

  @override
  String get unarchiveWallet => 'Usar esta carteira de novo';

  @override
  String archiveWalletTitle(String name) {
    return 'Arquivar a carteira $name?';
  }

  @override
  String get archiveWalletMessage =>
      'A carteira sai das listas de escolha e deixa de contar no seu saldo total. As transações antigas continuam nos registros e relatórios.\n\nAs transações recorrentes desta carteira são desativadas. Se voltar a usar a carteira, você precisará reativá-las.';

  @override
  String get archivedWalletNote =>
      'Esta carteira está arquivada, então não é possível adicionar transações a ela.';

  @override
  String get walletEditHint =>
      'Arraste a alça à esquerda para reordenar. Desligue a chave para deixar a carteira fora do total.';

  @override
  String get walletCategories => 'Categorias da carteira';

  @override
  String get walletCategoriesAll => 'Usando todas as categorias';

  @override
  String walletCategoriesOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorias desativadas',
      one: '$count categoria desativada',
    );
    return '$_temp0';
  }

  @override
  String get walletCategoriesHelp =>
      'As categorias que você desativar não aparecem mais ao adicionar uma transação a esta carteira. Transações antigas e relatórios não mudam.';

  @override
  String get turnAllOn => 'Ativar todas';

  @override
  String get turnAllOff => 'Desativar todas';

  @override
  String get categoryWallets => 'Carteiras que a usam';

  @override
  String get categoryWalletsHelp =>
      'Desative em uma carteira e a categoria não aparecerá mais ao adicionar uma transação nela. Transações antigas e relatórios não mudam.';

  @override
  String get mergeCategory => 'Mesclar com outra';

  @override
  String get mergeAction => 'Mesclar';

  @override
  String mergeCategoryTitle(String source, String target) {
    return 'Mesclar $source com $target?';
  }

  @override
  String mergeMovesTransactions(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transações passam',
      one: '$count transação passa',
    );
    return '$_temp0 para $target.';
  }

  @override
  String mergeMovesChildren(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subcategorias passam',
      one: '$count subcategoria passa',
    );
    return '$_temp0 para $target.';
  }

  @override
  String mergeMovesBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orçamentos passam',
      one: '$count orçamento passa',
    );
    return '$_temp0 para $target.';
  }

  @override
  String mergeDropsBudgets(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orçamentos são removidos',
      one: '$count orçamento é removido',
    );
    return '$_temp0 porque $target já tem um para esse período.';
  }

  @override
  String mergeFinalNote(String source) {
    return 'A categoria $source é excluída. Isto não pode ser desfeito.';
  }

  @override
  String get noMergeTarget =>
      'Não há outra categoria do mesmo tipo para mesclar.';

  @override
  String get sortCategories => 'Ordenar';

  @override
  String get sortByName => 'Por nome';

  @override
  String get sortByFrequency => 'Mais usadas';

  @override
  String transactionCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString transações',
      one: '$countString transação',
    );
    return '$_temp0';
  }

  @override
  String get endOfDayBalance => 'Saldo no fim do dia';

  @override
  String get viewMode => 'Ver como';

  @override
  String get viewByTransaction => 'Por transação';

  @override
  String get viewByCategory => 'Por categoria';

  @override
  String get viewCalendar => 'Calendário';

  @override
  String get calendarTitle => 'Calendário de transações';

  @override
  String get calendarDayEmpty => 'Nenhuma transação neste dia.';

  @override
  String calendarCurrencyNote(String currency) {
    return 'As células mostram apenas $currency. Toque em um dia para ver todas as transações.';
  }

  @override
  String get advancedSearch => 'Busca avançada';

  @override
  String get searchResults => 'Resultados da busca';

  @override
  String get searchResetFilters => 'Redefinir';

  @override
  String get allCategoriesOption => 'Todas as categorias';

  @override
  String get amountFrom => 'Valor de';

  @override
  String get amountTo => 'Valor até';

  @override
  String get anyDate => 'Qualquer';

  @override
  String get amountRangeInvalid =>
      'O valor mínimo não pode ser maior que o máximo.';

  @override
  String get searchNothingFound =>
      'Nenhuma transação encontrada. Tente menos condições.';

  @override
  String get searchTotalsNote =>
      'As entradas e saídas não incluem transferências, ajustes de saldo nem transações excluídas dos relatórios.';

  @override
  String get duplicateTitle => 'Duplicar transação';

  @override
  String get duplicateNotCopied => 'As fotos e o vencimento não são copiados.';

  @override
  String get duplicateEditFirst => 'Editar antes de salvar';

  @override
  String get duplicateDone => 'Transação duplicada';

  @override
  String duplicateDoneOn(String date) {
    return 'A nova transação tem a data $date.';
  }

  @override
  String get viewAction => 'Ver';

  @override
  String get previousDay => 'Dia anterior';

  @override
  String get nextDay => 'Próximo dia';

  @override
  String get photos => 'Fotos';

  @override
  String photosHelp(int max) {
    return 'Recibos, notas fiscais... até $max fotos.';
  }

  @override
  String get addPhoto => 'Adicionar foto';

  @override
  String get removePhoto => 'Remover foto';

  @override
  String get takePhoto => 'Tirar uma foto';

  @override
  String get chooseFromLibrary => 'Escolher da galeria';

  @override
  String get photoOpenFailed =>
      'Não foi possível abrir a câmera ou a galeria. Verifique as permissões do app nas configurações do dispositivo.';

  @override
  String photoUnsupported(int size) {
    return 'Esta foto não pode ser usada. Escolha um JPG, PNG ou WebP com menos de $size MB.';
  }

  @override
  String get photoLoadFailed => 'Foto não carregada';

  @override
  String photoCounter(int index, int total) {
    return 'Foto $index/$total';
  }

  @override
  String get budgetScopeTitle => 'O orçamento cobre';

  @override
  String get budgetScopeTotalHelp => 'Todos os gastos do período';

  @override
  String get budgetScopeCategoriesHelp =>
      'Uma ou mais categorias com um limite em comum';

  @override
  String get remainingCategories => 'Categorias restantes';

  @override
  String get budgetScopeRemainingHelp =>
      'Gastos em categorias sem orçamento próprio para o mesmo período';

  @override
  String doneWithCount(int count) {
    return 'Concluir ($count)';
  }

  @override
  String includedInParent(String parent) {
    return 'Incluído em $parent';
  }

  @override
  String duplicateBudgetMessage(String name, String range) {
    return 'O orçamento \"$name\" já existe para $range. Edite-o ou escolha outras categorias ou outro período.';
  }

  @override
  String namesAndMore(String names, int count) {
    return '$names e mais $count';
  }

  @override
  String get finishedBudgets => 'Orçamentos encerrados';

  @override
  String get noFinishedBudgets =>
      'Nenhum orçamento encerrado ainda. Eles aparecem aqui quando o período termina.';

  @override
  String get firstDayOfMonthLabel => 'Primeiro dia do mês';

  @override
  String get firstDayOfMonthHelp =>
      'Escolha o dia do seu pagamento para que \"este mês\" vá desse dia até o dia anterior do mês seguinte. Vale para a visão geral, as transações, os relatórios e os novos orçamentos neste dispositivo. Os orçamentos existentes mantêm o período.';

  @override
  String averageOfPreviousMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Média dos $count meses anteriores',
      one: 'Média do mês anterior',
    );
    return '$_temp0';
  }

  @override
  String get averageOfPreviousMonth => 'Mês anterior';

  @override
  String get byMemberTitle => 'Por membro';

  @override
  String get byMemberMe => 'Você';

  @override
  String get bills => 'Contas a pagar';

  @override
  String get billAdd => 'Adicionar conta a pagar';

  @override
  String get billEdit => 'Editar conta a pagar';

  @override
  String get billEmpty => 'Nenhuma conta a pagar ainda';

  @override
  String get billExplanation =>
      'Luz, água, internet, mensalidade... Você recebe um lembrete quando uma conta está para vencer, e ela só é registrada quando você toca em Pagar.';

  @override
  String get billOverdue => 'Atrasadas';

  @override
  String get billDueSoon => 'Vencem em até 7 dias';

  @override
  String get billLater => 'Próximas';

  @override
  String get billFinished => 'Encerradas';

  @override
  String get billPay => 'Pagar';

  @override
  String get billSkip => 'Pular este período';

  @override
  String billSkipTitle(String date) {
    return 'Pular o período $date?';
  }

  @override
  String get billSkipMessage =>
      'A conta passa para o próximo período e nenhuma despesa é registrada.';

  @override
  String get billFinish => 'Encerrar conta a pagar';

  @override
  String get billResume => 'Retomar conta a pagar';

  @override
  String get billDeleteTitle => 'Excluir conta a pagar?';

  @override
  String billDeleteMessage(String name) {
    return 'Excluir \"$name\"? Os pagamentos já registrados continuam nas suas transações.';
  }

  @override
  String billDueOn(String date, String when) {
    return 'Vence em $date, $when';
  }

  @override
  String billOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '$days dia',
    );
    return '$_temp0 de atraso';
  }

  @override
  String billLastPaid(String date) {
    return 'Último período concluído: $date';
  }

  @override
  String get billFirstDue => 'Primeiro vencimento';

  @override
  String billsToPay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contas a pagar',
      one: '$count conta a pagar',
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
    return '$frequency$anchor, lembra você de pagar $amount ($category) com $wallet. Você pode mudar o valor a cada pagamento.';
  }

  @override
  String billActionFailed(String message) {
    return 'Não deu certo: $message';
  }

  @override
  String get exportFile => 'Exportar para CSV/Excel';

  @override
  String get exportTitle => 'Exportar transações';

  @override
  String get exportRange => 'Intervalo de tempo';

  @override
  String get exportAllTime => 'Todo o período';

  @override
  String get exportLastMonth => 'Mês passado';

  @override
  String get exportThisYear => 'Este ano';

  @override
  String get exportCustomRange => 'Personalizado';

  @override
  String get exportType => 'Tipo de transação';

  @override
  String get exportAllTypes => 'Tudo';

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
      other: '$count transações serão exportadas.',
      one: '$count transação será exportada.',
    );
    return '$_temp0';
  }

  @override
  String get exportNothing => 'Nenhuma transação corresponde a esta seleção.';

  @override
  String get exportTypeNote =>
      'Transferências e ajustes de saldo só são incluídos com \"Tudo\".';

  @override
  String get exportOfflineNote =>
      'Você está sem internet, então o arquivo só terá os dados que já estão neste dispositivo.';

  @override
  String get exportAction => 'Exportar';

  @override
  String exportFailed(String message) {
    return 'Não foi possível exportar: $message';
  }

  @override
  String get widgetAdd => 'Adicionar transação';

  @override
  String get agree => 'Concordo';

  @override
  String get send => 'Enviar';

  @override
  String get skip => 'Pular';

  @override
  String get viewPlans => 'Ver planos';

  @override
  String get aiUnavailable =>
      'Este recurso não está disponível. Verifique sua conexão e tente mais tarde.';

  @override
  String get aiNeedsPremium =>
      'A leitura de recibos e o assistente de IA exigem o plano Premium.';

  @override
  String get aiConsentTitle => 'Enviar dados a um serviço de IA';

  @override
  String get aiConsentBody =>
      'Para usar este recurso, o app envia as fotos de recibos que você escaneia, suas perguntas e os números relacionados dos seus registros (valores, categorias, notas, nomes de carteiras, nomes de pessoas a quem você deve ou empresta) ao serviço de IA Claude, operado pela Anthropic nos EUA.\n\nO servidor do app não armazena a conversa. A Anthropic pode manter os dados por até 30 dias.\n\nVocê pode desativar isso quando quiser em Configurações.';

  @override
  String get aiConsentSetting => 'Enviar dados à IA';

  @override
  String get aiConsentOn => 'Permitido';

  @override
  String get aiConsentOff => 'Não permitido';

  @override
  String get aiConsentRevoke =>
      'A leitura de recibos e o assistente param de funcionar até você concordar de novo.';

  @override
  String get turnOff => 'Desativar';

  @override
  String get scanReceipt => 'Escanear recibo';

  @override
  String get readingReceipt => 'Lendo o recibo...';

  @override
  String get receiptNoAmount =>
      'Não dá para ler o valor no recibo. Digite você mesmo.';

  @override
  String receiptCurrencyMismatch(String currency) {
    return 'O recibo está em $currency, mas você não tem uma carteira em $currency. O valor original está na nota; digite o valor convertido.';
  }

  @override
  String get assistant => 'Assistente de IA';

  @override
  String get assistantIntro =>
      'Pergunte sobre seus gastos com suas palavras. O assistente só lê seus registros; nunca adiciona nem altera nada.';

  @override
  String get assistantSampleTop => 'Com o que mais gastei neste mês?';

  @override
  String get assistantSampleCompare =>
      'Onde estou gastando mais que no mês passado?';

  @override
  String get assistantSampleBudget => 'Quais orçamentos estão acabando?';

  @override
  String get assistantHint => 'Digite uma pergunta';

  @override
  String get assistantThinking => 'Consultando seus registros...';

  @override
  String get assistantDisclaimer =>
      'A IA pode errar. Confira os números importantes.';

  @override
  String questionsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restam $count perguntas',
      one: 'Resta $count pergunta',
    );
    return '$_temp0 hoje.';
  }

  @override
  String get bankInbox => 'Transações bancárias';

  @override
  String bankItemsWaiting(int count) {
    return 'Transações bancárias para revisar: $count';
  }

  @override
  String get bankInboxEmpty =>
      'Nada para revisar. Quando seu banco informar uma entrada ou saída de dinheiro, ela aparecerá aqui para você confirmar.';

  @override
  String get bankRecord => 'Registrar';

  @override
  String get bankMaybeRecorded =>
      'Seus registros já têm o mesmo valor neste dia.';

  @override
  String get bankNeedsVndWallet =>
      'Você precisa de uma carteira em VND que ainda não esteja vinculada.';

  @override
  String get bankReadTitle => 'Ler notificações do banco';

  @override
  String get bankReadSubtitle => 'Processado neste dispositivo';

  @override
  String get bankReadDisclosure =>
      'O app lerá as notificações de apps de bancos e carteiras digitais para encontrar o dinheiro que entra e sai, mesmo quando estiver fechado.\n\nAs notificações ficam neste dispositivo e nunca são enviadas ao servidor. O app não guarda notificações com códigos OTP e ignora os outros apps.\n\nNa próxima tela, ative este app na lista do Android.';

  @override
  String get bankReadOffTitle => 'Parar de ler notificações';

  @override
  String get bankReadOffBody =>
      'Os itens de notificações que você não registrou serão excluídos. As transações registradas são mantidas.';

  @override
  String get bankLinks => 'Vínculos bancários';

  @override
  String get bankLinksSubtitle => 'Receba transações pelo SePay';

  @override
  String get bankLinkIntro =>
      'O SePay é um serviço que acompanha as mudanças de saldo. Você abre uma conta e conecta seu banco lá. Este app nunca pede nem vê a senha do seu banco.';

  @override
  String get bankLinkAdd => 'Vincular uma carteira';

  @override
  String get bankLinkPickWallet => 'Carteira para a conta bancária';

  @override
  String get bankLinkWaiting => 'Nenhuma transação recebida ainda';

  @override
  String bankLinkLast(String date) {
    return 'Última recebida: $date';
  }

  @override
  String get bankLinkNewKey => 'Nova chave';

  @override
  String get bankLinkNewKeyConfirm =>
      'A chave antiga deixa de funcionar. Cole a nova chave no SePay para continuar recebendo transações.';

  @override
  String get bankLinkRemove => 'Desvincular';

  @override
  String get bankLinkRemoveConfirm =>
      'Os itens desta carteira que você não registrou serão removidos. As transações registradas são mantidas.';

  @override
  String get bankLinkStep1 =>
      'Crie uma conta em sepay.vn e adicione sua conta bancária.';

  @override
  String get bankLinkStep2 =>
      'Abra WebHooks, adicione um webhook e escolha tanto entradas quanto saídas de dinheiro.';

  @override
  String get bankLinkStep3 =>
      'Cole o endereço abaixo como a URL a ser chamada.';

  @override
  String get bankLinkStep4 =>
      'Escolha a autenticação API Key e cole a chave abaixo.';

  @override
  String get bankLinkUrl => 'Endereço do webhook';

  @override
  String get bankLinkKey => 'Chave';

  @override
  String get bankLinkKeyOnce =>
      'A chave é mostrada só uma vez. Quem tiver acesso a ela pode enviar itens falsos para sua lista de revisão, então mantenha-a em sigilo.';

  @override
  String get bankNeedsWallet =>
      'Você precisa de uma carteira em VND para registrar isto.';

  @override
  String get errorUnexpected => 'Algo deu errado. Tente de novo.';

  @override
  String get errorTimeout =>
      'O servidor demorou demais para responder. Verifique sua conexão e tente de novo.';

  @override
  String get errorOffline =>
      'Não foi possível acessar o servidor. Verifique sua conexão e tente de novo.';

  @override
  String get errorCancelled => 'A solicitação foi cancelada.';

  @override
  String get errorInsecure => 'A conexão com o servidor não é segura.';

  @override
  String get errorDeviceLimit =>
      'Você atingiu o limite de dispositivos do seu plano.';

  @override
  String get errorBadRequest => 'Algumas informações não são válidas.';

  @override
  String get errorSessionExpired => 'Sua sessão expirou. Entre de novo.';

  @override
  String get errorForbidden => 'Você não tem permissão para fazer isto.';

  @override
  String get errorNotFound => 'Nada foi encontrado.';

  @override
  String get errorConflict => 'Isto já existe.';

  @override
  String get errorServer =>
      'O servidor está com um problema. Tente mais tarde.';

  @override
  String get typeDebt => 'Empréstimo';

  @override
  String get typeTransferOut => 'Transferência enviada';

  @override
  String get typeTransferIn => 'Transferência recebida';

  @override
  String get transferInTitle => 'Dinheiro recebido por transferência';

  @override
  String transferTo(String wallet) {
    return 'Para $wallet';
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
  String get periodLastQuarter => 'Trimestre passado';

  @override
  String get periodLastYear => 'Ano passado';

  @override
  String get modeDay => 'Por dia';

  @override
  String get modeWeek => 'Por semana';

  @override
  String get modeMonth => 'Por mês';

  @override
  String get modeQuarter => 'Por trimestre';

  @override
  String get modeYear => 'Por ano';

  @override
  String get modeCustom => 'Intervalo personalizado';

  @override
  String get periodAll => 'Todo o período';

  @override
  String get freqDaily => 'Diário';

  @override
  String get freqWeekly => 'Semanal';

  @override
  String get freqBiweekly => 'A cada duas semanas';

  @override
  String get freqMonthly => 'Mensal';

  @override
  String get freqQuarterly => 'Trimestral';

  @override
  String get freqYearly => 'Anual';

  @override
  String get reminderTypeGoal => 'Meta';

  @override
  String get unknownDevice => 'Dispositivo sem nome';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count dias',
      one: 'há $count dia',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count meses',
      one: 'há $count mês',
    );
    return '$_temp0';
  }

  @override
  String get walletTypeBankLabel => 'Conta bancária';

  @override
  String get walletTypeSavingsLabel => 'Poupança';

  @override
  String get allWalletsScope => 'Todas as carteiras';

  @override
  String get transactionsLoadFailed =>
      'Não foi possível carregar suas transações';

  @override
  String get notificationChannel => 'Notificações';

  @override
  String get notificationsTitle => 'Notificações';

  @override
  String get noNotificationsYet => 'Ainda não há notificações';

  @override
  String get notificationsExplanation =>
      'Lembretes, contas a pagar, orçamentos e mudanças nas carteiras compartilhadas aparecerão aqui.';

  @override
  String get couldNotLoadNotifications =>
      'Não foi possível carregar as notificações';

  @override
  String get unreadLabel => 'Não lida';

  @override
  String get csvType => 'Tipo';

  @override
  String get csvCurrency => 'Moeda';

  @override
  String get importBadDate => 'Não foi possível ler a data';

  @override
  String get importBadAmount => 'Não foi possível ler o valor';

  @override
  String get importZeroAmount => 'O valor é 0';

  @override
  String get importAmountTooLarge => 'O valor é grande demais';

  @override
  String get importEmptyFile => 'O arquivo está vazio.';

  @override
  String get importFileTooLarge =>
      'O arquivo é grande demais (máximo de 10 MB). Divida-o em arquivos menores.';

  @override
  String get importNoData => 'O arquivo não tem dados.';

  @override
  String get importBadEncoding =>
      'Não foi possível ler o texto deste arquivo. Salve-o de novo como .xlsx ou “CSV UTF-8”.';

  @override
  String get importOldExcel =>
      'Arquivos antigos do Excel (.xls) e protegidos por senha não podem ser lidos. Abra no Excel e salve como .xlsx ou .csv.';

  @override
  String get importBadExcel =>
      'Não foi possível ler este arquivo do Excel. Abra-o no Excel e salve de novo.';

  @override
  String get importExcelTooLarge =>
      'O arquivo do Excel é grande demais. Divida-o em arquivos menores.';

  @override
  String get importExcelNoData => 'O arquivo do Excel não tem dados.';

  @override
  String importColumn(int number) {
    return 'Coluna $number';
  }

  @override
  String get uncategorized => 'Sem categoria';

  @override
  String get importBalanceNote => 'Correção de saldo do arquivo importado';

  @override
  String importWrongCurrency(String from, String to) {
    return '$from não pode ser importado para uma carteira em $to';
  }

  @override
  String get categoryInUse =>
      'Esta categoria está em uso, então não pode ser excluída. Você pode ocultá-la.';

  @override
  String get categoryPendingSync =>
      'Algumas transações desta categoria ainda não foram enviadas. Verifique sua conexão e tente de novo.';

  @override
  String get googleNotConfigured =>
      'O login com o Google não está configurado na web.';

  @override
  String get googleNoToken =>
      'O Google não confirmou sua identidade. Tente de novo.';

  @override
  String get reminderNotFound => 'Lembrete não encontrado.';

  @override
  String get recurringNeedsWallet =>
      'Escolha uma carteira para a transação recorrente.';

  @override
  String get recurringNotFound => 'Transação recorrente não encontrada.';

  @override
  String get walletNotFound => 'Esta carteira não está neste dispositivo.';

  @override
  String get budgetNotFound => 'Este orçamento não está neste dispositivo.';

  @override
  String get perkWallets => 'Carteiras';

  @override
  String get perkDevices => 'Dispositivos';

  @override
  String get perkCategories => 'Crie suas próprias categorias de despesa';

  @override
  String get perkAi => 'Leitura de recibos e assistente de IA';

  @override
  String get upgradeToPremium => 'Mudar para o Premium';

  @override
  String get premiumPlan => 'Plano Premium';

  @override
  String get purchaseFailed =>
      'Não foi possível concluir a compra. Se você não foi cobrado, tente novamente.';

  @override
  String get purchasePending =>
      'O Google Play está aguardando seu pagamento. Seu plano será ativado quando ele for concluído.';

  @override
  String get purchaseNotConfirmed =>
      'Não foi possível acessar o servidor. Se você já pagou, seu plano será ativado quando a conexão voltar.';

  @override
  String get noPurchaseToRestore =>
      'Nenhum plano comprado foi encontrado nesta conta do Google.';

  @override
  String get subscribePlan => 'Assinar';

  @override
  String pricePerMonth(String price) {
    return '$price por mês';
  }

  @override
  String pricePerYear(String price) {
    return '$price por ano';
  }

  @override
  String get planAutoRenews =>
      'Seu plano é renovado automaticamente pelo Google Play até você cancelar. Você pode cancelar quando quiser no Google Play.';

  @override
  String get restorePurchase => 'Restaurar compra';

  @override
  String get manageInGooglePlay => 'Gerenciar plano no Google Play';

  @override
  String get changePlan => 'Trocar de plano';

  @override
  String get changePlanNote =>
      'O Google Play cobra o novo plano na hora e soma a ele o tempo restante do plano atual. O plano atual deixa de ser renovado.';

  @override
  String get planOnOtherGoogleAccount =>
      'Seu plano atual não está nesta conta do Google. Mude para a conta do Google usada na compra e tente novamente.';

  @override
  String get deleteAccountKeepsPlan =>
      'Excluir sua conta não cancela seu plano do Google Play. Cancele-o lá primeiro para não ser cobrado de novo.';
}
