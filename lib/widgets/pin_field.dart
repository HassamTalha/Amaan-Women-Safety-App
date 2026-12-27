import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// Four digits, shown as dots. Clears itself once all four are in.
class PinField extends StatefulWidget {
  const PinField({super.key, required this.onDone, this.error});

  final ValueChanged<String> onDone;
  final String? error;

  @override
  State<PinField> createState() => _PinFieldState();
}

class _PinFieldState extends State<PinField> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _changed(String value) {
    if (value.length < 4) return;
    _text.clear();
    widget.onDone(value);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 230,
      child: TextField(
        controller: _text,
        onChanged: _changed,
        autofocus: true,
        obscureText: true,
        maxLength: 4,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(fontSize: 30, letterSpacing: 18),
        decoration: InputDecoration(
          labelText: 'PIN',
          counterText: '',
          errorText: widget.error,
          errorMaxLines: 2,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AmaanColors.purple, width: 2),
          ),
        ),
      ),
    );
  }
}
