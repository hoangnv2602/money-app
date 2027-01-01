import 'package:equatable/equatable.dart';

import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/bank_link.dart';
import '../../domain/repositories/bank_inbox_repository.dart';

part 'bank_link_state.dart';

class BankLinkCubit extends SafeCubit<BankLinkState> {
  final BankInboxRepository _repository;

  BankLinkCubit(this._repository) : super(BankLinkLoading());

  Future<void> load() async {
    emit(BankLinkLoading());
    try {
      emit(BankLinkLoaded(await _repository.getLinks()));
    } catch (e) {
      emit(BankLinkError(AppException.from(e).message));
    }
  }

  /// Trả về liên kết kèm khoá vừa tạo. Gọi lại cho ví đã liên kết thì khoá cũ hết hiệu lực.
  Future<BankLink> connect(String walletId) async {
    final link = await _repository.connect(walletId);
    await load();
    return link;
  }

  Future<void> disconnect(String walletId) async {
    await _repository.disconnect(walletId);
    await load();
  }
}
