import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../adaptive_widgets.dart';

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    this.labelText,
    this.hintText,
    this.onChanged,
    this.autofocus = false,
    this.cupertinoShowLabel = true,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final String? labelText;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final bool cupertinoShowLabel;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) => AdaptiveDecoratedTextField(
    controller: widget.controller,
    obscureText: _obscureText,
    onChanged: widget.onChanged,
    onSubmitted: widget.onSubmitted,
    autofocus: widget.autofocus,
    cupertinoShowLabel: widget.cupertinoShowLabel,
    decoration: InputDecoration(
      hintText: widget.hintText,
      labelText: widget.labelText,
      suffixIcon: AdaptiveIconButton(
        icon: Icon(_obscureText ? Icons.lock_open : Icons.lock),
        onPressed: () {
          setState(() => _obscureText = !_obscureText);
        },
        cupertino: (context, platform) => AdaptiveCupertinoIconButtonData(
          padding: const EdgeInsets.fromLTRB(0, 0, 5, 2),
          icon: Icon(
            _obscureText ? Icons.lock_open : Icons.lock,
            color: CupertinoColors.secondaryLabel,
            size: 20,
          ),
        ),
      ),
    ),
  );
}
