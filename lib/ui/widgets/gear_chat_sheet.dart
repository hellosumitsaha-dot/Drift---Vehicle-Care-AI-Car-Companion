import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/models/gear_chat_model.dart';
import '../../core/services/gear_chat_service.dart';
import '../../core/theme/app_colors.dart';

/// Compact assistant panel UI for **Gear**, Drift's account-scoped car assistant.
/// Styled with Drift's studio graphite palette and progressive typewriter talkback.
class GearChatSheet extends StatefulWidget {
  final String userId;
  final String? activeVehicleId;
  final ValueChanged<GearSuggestedAction>? onConfirmAction;

  const GearChatSheet({
    super.key,
    required this.userId,
    this.activeVehicleId,
    this.onConfirmAction,
  });

  static Future<void> show({
    required BuildContext context,
    required String userId,
    String? activeVehicleId,
    ValueChanged<GearSuggestedAction>? onConfirmAction,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => GearChatSheet(
        userId: userId,
        activeVehicleId: activeVehicleId,
        onConfirmAction: onConfirmAction,
      ),
    );
  }

  @override
  State<GearChatSheet> createState() => _GearChatSheetState();
}

class _GearChatSheetState extends State<GearChatSheet> {
  static const List<String> _suggestedPrompts = [
    'When is my next service due?',
    'What is my insurance expiry?',
    'Show my service history',
    'How many cars have I registered?',
    'Nearby garages',
  ];

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isSending = false;
  bool _hasText = false;

  Timer? _typewriterTimer;
  String? _typingMessageId;
  String _typingFullText = '';
  int _typingCharCount = 0;

  @override
  void initState() {
    super.initState();
    GearChatService.instance.ensureUserSession(widget.userId);
    _inputController.addListener(_onInputChanged);
  }

  void _onInputChanged() {
    final next = _inputController.text.trim().isNotEmpty;
    if (next != _hasText && mounted) {
      setState(() => _hasText = next);
    }
  }

  @override
  void dispose() {
    _typewriterTimer?.cancel();
    _inputController.removeListener(_onInputChanged);
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _startTypewriter(GearMessage message) {
    _typewriterTimer?.cancel();
    final full = message.text;
    if (full.isEmpty) return;

    final step = (full.length / 42).ceil().clamp(2, 5);
    setState(() {
      _typingMessageId = message.id;
      _typingFullText = full;
      _typingCharCount = step.clamp(1, full.length);
    });
    _scrollToBottom();

    _typewriterTimer = Timer.periodic(const Duration(milliseconds: 18), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final nextCount = (_typingCharCount + step).clamp(0, _typingFullText.length);
      if (nextCount >= _typingFullText.length) {
        timer.cancel();
        setState(() {
          _typingCharCount = _typingFullText.length;
          _typingMessageId = null;
        });
      } else {
        setState(() {
          _typingCharCount = nextCount;
        });
      }
      _scrollToBottom();
    });
  }

  void _stopTypewriter() {
    _typewriterTimer?.cancel();
    _typingMessageId = null;
    _typingFullText = '';
    _typingCharCount = 0;
  }

  Future<void> _submit([String? presetPrompt]) async {
    final text = (presetPrompt ?? _inputController.text).trim();
    if (text.isEmpty || _isSending) return;

    if (presetPrompt == null) {
      _inputController.clear();
    }

    _stopTypewriter();
    setState(() => _isSending = true);
    _scrollToBottom();

    GearMessage? replyMessage;
    try {
      replyMessage = await GearChatService.instance.sendMessage(
        text,
        activeVehicleId: widget.activeVehicleId,
        expectedUserId: widget.userId,
      );
    } catch (_) {
      // Error state is recorded in session cleanly by GearChatService.
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
        if (replyMessage != null && !replyMessage.isUser) {
          _startTypewriter(replyMessage);
        } else {
          _scrollToBottom();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final messages = GearChatService.instance.messages;
    final sheetHeight = (media.size.height * 0.74).clamp(420.0, 660.0);
    final isTyping = _typingMessageId != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        10,
        0,
        10,
        media.viewInsets.bottom + media.padding.bottom + 8,
      ),
      child: Container(
        height: sheetHeight,
        decoration: BoxDecoration(
          gradient: AppColors.studioBackgroundGradient,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.surfaceCardBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.62),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(21),
          child: Column(
            children: [
              // Compact Studio Header ("Gear" ... "Ready" / "Checking..." / "Typing...")
              Container(
                color: AppColors.surfaceCard,
                padding: const EdgeInsets.fromLTRB(18, 13, 12, 13),
                child: Row(
                  children: [
                    const Text(
                      'Gear',
                      style: TextStyle(
                        color: AppColors.whitePrimary,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.1,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _isSending
                          ? 'Checking...'
                          : (isTyping ? 'Typing...' : 'Ready'),
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Tooltip(
                      message: 'Reset chat',
                      child: InkWell(
                        onTap: _isSending
                            ? null
                            : () {
                                setState(() {
                                  _stopTypewriter();
                                  GearChatService.instance.clearSession();
                                  GearChatService.instance
                                      .ensureUserSession(widget.userId);
                                });
                              },
                        borderRadius: BorderRadius.circular(8),
                        child: const Padding(
                          padding: EdgeInsets.all(5),
                          child: Icon(
                            Icons.refresh_rounded,
                            color: AppColors.textMuted,
                            size: 17,
                          ),
                        ),
                      ),
                    ),
                    Tooltip(
                      message: 'Close',
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        borderRadius: BorderRadius.circular(8),
                        child: const Padding(
                          padding: EdgeInsets.all(5),
                          child: Icon(
                            Icons.close_rounded,
                            color: AppColors.textMuted,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(
                color: AppColors.surfaceCardBorder,
                height: 1,
                thickness: 1,
              ),

              // Compact Prompt Chips Row
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                  itemCount: _suggestedPrompts.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final prompt = _suggestedPrompts[idx];
                    return InkWell(
                      onTap: _isSending ? null : () => _submit(prompt),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.surfaceElevatedBorder,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          prompt,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Conversation Feed
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  itemCount: messages.length + (_isSending ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (_isSending && index == messages.length) {
                      return _buildLoadingLine();
                    }
                    return _buildMessageItem(messages[index]);
                  },
                ),
              ),

              // Bottom Embedded Composer Box ("Ask anything" + square send button)
              Container(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                decoration: const BoxDecoration(
                  color: AppColors.canvasDark,
                  border: Border(
                    top: BorderSide(
                      color: AppColors.surfaceCardBorder,
                      width: 1,
                    ),
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.surfaceElevatedBorder,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inputController,
                          enabled: !_isSending,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _submit(),
                          style: const TextStyle(
                            color: AppColors.whitePrimary,
                            fontSize: 14.5,
                          ),
                          cursorColor: AppColors.whitePrimary,
                          decoration: const InputDecoration(
                            hintText: 'Ask anything',
                            hintStyle: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w400,
                            ),
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 6),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        key: const ValueKey<String>('gear_send_button'),
                        onTap: _isSending ? null : () => _submit(),
                        borderRadius: BorderRadius.circular(9),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: _hasText && !_isSending
                                ? AppColors.whitePrimary
                                : AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: _hasText && !_isSending
                                  ? AppColors.whitePrimary
                                  : AppColors.surfaceElevatedBorder,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.arrow_upward_rounded,
                            color: _hasText && !_isSending
                                ? AppColors.textDark
                                : AppColors.textSecondary,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingLine() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 14, right: 24),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 13,
            height: 13,
            child: CircularProgressIndicator(
              strokeWidth: 1.8,
              color: AppColors.iceSilver,
            ),
          ),
          SizedBox(width: 9),
          Flexible(
            child: Text(
              GearChatService.loadingMessage,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageItem(GearMessage msg) {
    if (msg.isUser) {
      // Compact right-aligned titanium prompt pill
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 14, left: 56),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.surfaceElevatedBorder, width: 1),
          ),
          child: Text(
            msg.text,
            style: const TextStyle(
              color: AppColors.iceSilver,
              fontSize: 14,
              height: 1.4,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      );
    }

    final isCurrentlyTyping = _typingMessageId == msg.id;
    final visibleText = isCurrentlyTyping
        ? '${_typingFullText.substring(0, _typingCharCount.clamp(0, _typingFullText.length))}▍'
        : msg.text;

    // Borderless left-aligned assistant prose with typewriter progression
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, right: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            visibleText,
            style: TextStyle(
              color: msg.isError
                  ? AppColors.textSecondary
                  : AppColors.whitePrimary.withValues(alpha: 0.94),
              fontSize: 14.5,
              height: 1.48,
              fontWeight: FontWeight.w400,
            ),
          ),
          if (!isCurrentlyTyping &&
              msg.suggestedAction != null &&
              msg.actionLabel != null) ...[
            const SizedBox(height: 10),
            InkWell(
              onTap: () {
                final action = msg.suggestedAction!;
                Navigator.of(context).pop();
                widget.onConfirmAction?.call(action);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.whitePrimary.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  msg.actionLabel!,
                  style: const TextStyle(
                    color: AppColors.whitePrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
          if (!isCurrentlyTyping && msg.quickReplies.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: msg.quickReplies.map((reply) {
                return InkWell(
                  onTap: _isSending ? null : () => _submit(reply),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.surfaceElevatedBorder),
                    ),
                    child: Text(
                      reply,
                      style: const TextStyle(
                        color: AppColors.iceSilver,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
