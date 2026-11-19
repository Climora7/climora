import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/colors.dart';
import '../util/validators.dart';

/// 6-box one-time-code input backed by ONE real text field, so paste,
/// SMS/email autofill and the keyboard "suggested code" chip all work.
class OtpInput extends StatefulWidget {
  const OtpInput({
    super.key,
    required this.controller,
    this.length = 6,
    this.onCompleted,
    this.hasError = false,
    this.enabled = true,
  });

  final TextEditingController controller;
  final int length;
  final ValueChanged<String>? onCompleted;
  final bool hasError;
  final bool enabled;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChange);
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChange);
    _focus.dispose();
    super.dispose();
  }

  void _onChange() {
    setState(() {});
    final v = widget.controller.text;
    if (v.length == widget.length) widget.onCompleted?.call(v);
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _focus.requestFocus(),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.length, (i) {
                final filled = i < text.length;
                final active = _focus.hasFocus && i == text.length.clamp(0, widget.length - 1);
                final color = widget.hasError
                    ? CColors.danger
                    : active
                        ? CColors.teal
                        : CColors.border;
                return Flexible(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      constraints: const BoxConstraints(maxWidth: 52),
                      height: 60,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: color, width: active || widget.hasError ? 2 : 1.5),
                      ),
                      child: Text(
                        filled ? text[i] : '',
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w700, color: CColors.navy),
                      ),
                    ),
                  ),
                );
              }),
            ),
            // The real input: transparent, covers the boxes.
            Positioned.fill(
              child: Opacity(
                opacity: 0.0,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  enabled: widget.enabled,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  maxLength: widget.length,
                  showCursor: false,
                  enableInteractiveSelection: false,
                  inputFormatters: [
                    TextInputFormatter.withFunction(
                      (old, v) => v.copyWith(text: normalizeDigits(v.text)),
                    ),
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: const InputDecoration(counterText: '', border: InputBorder.none),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
