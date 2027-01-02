import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/assistant_message.dart';
import '../../domain/repositories/assistant_repository.dart';
import '../ai_access.dart';
import '../cubit/assistant_cubit.dart';
import '../../../../core/utils/category_icon_set.dart';
import '../../../../core/widgets/app_icon_tile.dart';

/// Hỏi đáp về sổ của chính mình. Cuộc trò chuyện chỉ nằm trên màn hình này, đóng là hết.
class AssistantPage extends StatelessWidget {
  const AssistantPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<AssistantCubit>(),
        child: const _AssistantView(),
      );
}

class _AssistantView extends StatefulWidget {
  const _AssistantView();

  @override
  State<_AssistantView> createState() => _AssistantViewState();
}

class _AssistantViewState extends State<_AssistantView> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send([String? suggestion]) async {
    final question = suggestion ?? _input.text;
    final cubit = context.read<AssistantCubit>();
    if (question.trim().isEmpty || cubit.state.isThinking) return;
    if (!await ensureAiAccess(context) || !mounted) return;

    _input.clear();
    final sent = await cubit.ask(question);
    if (!sent && mounted && _input.text.isEmpty) _input.text = question;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(l10n.assistant),
      ),
      body: SafeArea(
        child: BlocBuilder<AssistantCubit, AssistantState>(
          builder: (context, state) => Column(
            children: [
              Expanded(
                child: state.messages.isEmpty && !state.isThinking
                    ? _buildIntro(l10n)
                    : ListView(
                        // Đảo chiều để câu mới nhất luôn nằm trong tầm mắt.
                        reverse: true,
                        padding: const EdgeInsets.all(16),
                        children: [
                          if (state.isThinking) _buildThinking(l10n),
                          for (final message in state.messages.reversed) _Bubble(message),
                        ],
                      ),
              ),
              if (state.error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(state.error!, style: TextStyle(color: AppTheme.errorColor)),
                ),
              _buildInput(l10n, state),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIntro(AppLocalizations l10n) => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 24),
          const AppIconTile(AppIcon.assistant, size: 72),
          const SizedBox(height: 16),
          Text(
            l10n.assistantIntro,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, height: 1.5, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          for (final question in [
            l10n.assistantSampleTop,
            l10n.assistantSampleCompare,
            l10n.assistantSampleBudget,
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  title: Text(
                    question,
                    style: TextStyle(fontSize: 14, color: AppTheme.textPrimary),
                  ),
                  trailing: Icon(Icons.north_west, size: 16, color: AppTheme.textSecondary),
                  onTap: () => _send(question),
                ),
              ),
            ),
        ],
      );

  Widget _buildThinking(AppLocalizations l10n) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Text(l10n.assistantThinking, style: TextStyle(color: AppTheme.textSecondary)),
          ],
        ),
      );

  Widget _buildInput(AppLocalizations l10n, AssistantState state) => Container(
        color: AppTheme.cardColor,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: AssistantRepository.maxQuestionLength,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: l10n.assistantHint,
                      counterText: '',
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.send,
                  onPressed: state.isThinking ? null : _send,
                  icon: Icon(
                    Icons.send,
                    color: state.isThinking ? AppTheme.textSecondary : AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
            Text(
              [
                l10n.assistantDisclaimer,
                if (state.questionsLeft case final left?) l10n.questionsLeft(left),
              ].join(' '),
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
}

class _Bubble extends StatelessWidget {
  final AssistantMessage message;

  const _Bubble(this.message);

  @override
  Widget build(BuildContext context) {
    final mine = message.fromUser;

    return Align(
      alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: Container(
        margin: EdgeInsetsDirectional.only(top: 6, bottom: 6, start: mine ? 48 : 0, end: mine ? 0 : 24),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: mine ? AppTheme.primaryColor : AppTheme.cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: SelectionArea(
          child: Text(
            message.text,
            style: TextStyle(
              fontSize: 15,
              height: 1.45,
              color: mine ? Colors.white : AppTheme.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
