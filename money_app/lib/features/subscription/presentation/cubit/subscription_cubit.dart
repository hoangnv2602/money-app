import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/repositories/subscription_repository.dart';

// State
abstract class SubscriptionState extends Equatable {
  const SubscriptionState();

  @override
  List<Object?> get props => [];
}

class SubscriptionInitial extends SubscriptionState {}

class SubscriptionLoading extends SubscriptionState {}

class SubscriptionLoaded extends SubscriptionState {
  final Subscription? subscription;

  const SubscriptionLoaded(this.subscription);

  @override
  List<Object?> get props => [subscription];
}

class SubscriptionError extends SubscriptionState {
  final String message;

  const SubscriptionError(this.message);

  @override
  List<Object?> get props => [message];
}

class SubscriptionUpgrading extends SubscriptionState {}

// Cubit
class SubscriptionCubit extends Cubit<SubscriptionState> {
  final SubscriptionRepository _repository;

  SubscriptionCubit(this._repository) : super(SubscriptionInitial());

  Future<void> loadSubscription() async {
    emit(SubscriptionLoading());
    try {
      final subscription = await _repository.getSubscription();
      emit(SubscriptionLoaded(subscription));
    } catch (e) {
      emit(SubscriptionLoaded(null));
    }
  }

  Future<void> upgradeToPro() async {
    emit(SubscriptionUpgrading());
    try {
      final subscription = await _repository.upgradeToPro();
      emit(SubscriptionLoaded(subscription));
    } catch (e) {
      emit(SubscriptionError(e.toString()));
    }
  }

  Future<void> cancelSubscription() async {
    try {
      await _repository.cancelSubscription();
      await loadSubscription();
    } catch (e) {
      emit(SubscriptionError(e.toString()));
    }
  }
}