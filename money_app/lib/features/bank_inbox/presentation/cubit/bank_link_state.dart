part of 'bank_link_cubit.dart';

sealed class BankLinkState extends Equatable {
  @override
  List<Object?> get props => [];
}

class BankLinkLoading extends BankLinkState {}

class BankLinkLoaded extends BankLinkState {
  final List<BankLink> links;

  BankLinkLoaded(this.links);

  @override
  List<Object?> get props => [links];
}

class BankLinkError extends BankLinkState {
  final String message;

  BankLinkError(this.message);

  @override
  List<Object?> get props => [message];
}
