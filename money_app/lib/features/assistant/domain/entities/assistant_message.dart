import 'package:equatable/equatable.dart';

class AssistantMessage extends Equatable {
  final bool fromUser;
  final String text;

  const AssistantMessage({required this.fromUser, required this.text});

  Map<String, dynamic> toJson() => {'fromUser': fromUser, 'text': text};

  @override
  List<Object?> get props => [fromUser, text];
}
