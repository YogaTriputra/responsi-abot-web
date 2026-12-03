import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/miko_animated_stage.dart';
import '../widgets/miko_avatar.dart';
import '../widgets/typing_bubble.dart';

class ChatScreen extends StatefulWidget {
  final VoidCallback onBack;
  const ChatScreen({super.key, required this.onBack});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<String> _chips = const ['Halo', 'Apa kabar?', 'Siapa namamu?'];

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 80), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send([String? preset]) {
    final text = preset ?? _controller.text;
    if (text.trim().isEmpty) return;
    if (preset == null) _controller.clear();
    _scrollToBottom();
    context.read<ChatProvider>().sendMessage(text).then((_) => _scrollToBottom());
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();

    return Scaffold(
      backgroundColor: AppTheme.surface(context),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: widget.onBack,
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            const MikoAvatar(size: 36),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Miko Chan',
                  style: AppTheme.titleSm(color: AppTheme.textPrimary(context)),
                ),
                Text(
                  chat.isTyping
                      ? 'Mengetik...'
                      : (chat.isConnected ? 'Online' : 'Offline'),
                  style: AppTheme.labelSm(
                    color: AppTheme.isDark(context)
                        ? AppColors.iceCyan
                        : AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ActionChip(
              label: Text(
                '{ } JSON',
                style: AppTheme.labelSm(
                  color: chat.showRawJson
                      ? Colors.white
                      : AppTheme.textPrimary(context),
                ),
              ),
              backgroundColor:
                  chat.showRawJson ? AppColors.primary : AppTheme.card(context),
              side: BorderSide.none,
              shape: const StadiumBorder(),
              onPressed: chat.toggleRawJson,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          MikoAnimatedStage(
            mood: chat.mood,
            isTalking: chat.isTalking,
            isTyping: chat.isTyping,
            interactionTick: chat.interactionTick,
            reactionHint: chat.reactionHint,
            onTap: chat.triggerTapReaction,
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              itemCount: chat.messages.length + (chat.isTyping ? 1 : 0),
              itemBuilder: (_, i) {
                if (i == chat.messages.length) {
                  return const TypingBubble();
                }
                return ChatBubble(
                  key: ValueKey(chat.messages[i].id),
                  message: chat.messages[i],
                  showRawJson: chat.showRawJson,
                );
              },
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _chips.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ActionChip(
                label: Text(
                  _chips[i],
                  style: AppTheme.bodySm(color: AppTheme.textSecondary(context)),
                ),
                backgroundColor: AppTheme.card(context),
                side: BorderSide.none,
                shape: const StadiumBorder(),
                onPressed: () => _send(_chips[i]),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 4, 6, 4),
                decoration: BoxDecoration(
                  color: AppTheme.card(context),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        style: AppTheme.bodyMd(
                          color: AppTheme.textPrimary(context),
                        ),
                        onSubmitted: (_) => _send(),
                        decoration: InputDecoration(
                          hintText: 'Tanya Miko Chan...',
                          hintStyle: AppTheme.bodyMd(
                            color: AppTheme.textSecondary(context).withAlpha(140),
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: chat.isTyping ? null : () => _send(),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.arrow_upward_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
