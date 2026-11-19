import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';
import '../../l10n/strings.dart';

/// Opens the assistant chat: a tall bottom sheet on phones, a floating panel on wide screens.
Future<void> showAssistantChat(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  if (size.width >= 700) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black26,
      builder: (ctx) => Align(
        alignment: AlignmentDirectional.bottomEnd,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Material(
            color: Colors.white,
            elevation: 12,
            borderRadius: BorderRadius.circular(28),
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              width: 440,
              height: (size.height * 0.8).clamp(380.0, 680.0),
              child: const AssistantChatPanel(),
            ),
          ),
        ),
      ),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) {
      final inset = MediaQuery.viewInsetsOf(ctx).bottom;
      return AnimatedPadding(
        duration: const Duration(milliseconds: 120),
        padding: EdgeInsets.only(bottom: inset),
        child: SizedBox(
          height: MediaQuery.sizeOf(ctx).height * 0.86,
          child: const AssistantChatPanel(),
        ),
      );
    },
  );
}

class _Msg {
  const _Msg(this.text, {required this.fromUser});
  final String text;
  final bool fromUser;
}

class AssistantChatPanel extends StatefulWidget {
  const AssistantChatPanel({super.key});

  @override
  State<AssistantChatPanel> createState() => _AssistantChatPanelState();
}

class _AssistantChatPanelState extends State<AssistantChatPanel> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _focus = FocusNode();
  final List<_Msg> _msgs = [const _Msg(S.aiGreeting, fromUser: false)];
  bool _typing = false;

  static const _suggestions = ['كيف أحجز موعدًا؟', 'أين أجد روشتتي؟', 'مواعيد العيادة'];

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _toEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent + 80,
            duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty || _typing) return;
    _input.clear();
    setState(() {
      _msgs.add(_Msg(text, fromUser: true));
      _typing = true;
    });
    _toEnd();
    // The AI backend is not connected yet: answer honestly.
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() {
      _typing = false;
      _msgs.add(const _Msg(S.aiNotReady, fromUser: false));
    });
    _toEnd();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Header(onClose: () => Navigator.of(context).pop()),
        Expanded(
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            children: [
              for (final m in _msgs) _Bubble(m),
              if (_typing) const _TypingBubble(),
              if (_msgs.length == 1) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final q in _suggestions)
                      ActionChip(
                        label: Text(q, style: const TextStyle(fontSize: 13, color: CColors.tealDark)),
                        backgroundColor: CColors.mint,
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                        onPressed: () => _send(q),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: CColors.divider)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    focusNode: _focus,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: S.aiHint,
                      filled: true,
                      fillColor: CColors.cloud,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Semantics(
                  button: true,
                  label: S.aiSend,
                  child: Material(
                    color: CColors.tealDark,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _send,
                      child: const SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(Icons.send_rounded, color: Colors.white, size: 22),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [CColors.navy, CColors.tealDark], begin: Alignment.topRight, end: Alignment.bottomLeft),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 46,
                height: 46,
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: ClipOval(child: Image.asset('assets/images/climora_ai.png', fit: BoxFit.cover)),
              ),
              PositionedDirectional(
                bottom: 0,
                end: 0,
                child: Container(
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                    color: const Color(0xFF22C55E),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(S.assistantTitle,
                    style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
                Text(S.aiOnline, style: TextStyle(color: Color(0xFFBDEFF4), fontSize: 12.5)),
              ],
            ),
          ),
          IconButton(
            tooltip: S.aiClose,
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.m);
  final _Msg m;

  @override
  Widget build(BuildContext context) {
    final user = m.fromUser;
    return Align(
      alignment: user ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78 > 340 ? 340 : MediaQuery.sizeOf(context).width * 0.78),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: user ? CColors.tealDark : CColors.cloud,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(m.text,
            style: TextStyle(fontSize: 14.5, height: 1.6, color: user ? Colors.white : CColors.text)),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: CColors.cloud, borderRadius: BorderRadius.circular(18)),
        child: const Text('• • •', style: TextStyle(color: CColors.muted, letterSpacing: 2)),
      ),
    );
  }
}
