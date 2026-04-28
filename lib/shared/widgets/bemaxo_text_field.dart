import 'package:flutter/material.dart';

class BemaxoTextField extends StatefulWidget {
  final String        hint;
  final IconData?     prefixIcon;
  final bool          isPassword;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final String?       errorText;

  const BemaxoTextField({
    super.key,
    required this.hint,
    required this.controller,
    this.prefixIcon,
    this.isPassword    = false,
    this.keyboardType  = TextInputType.text,
    this.errorText,
  });

  @override
  State<BemaxoTextField> createState() => _BemaxoTextFieldState();
}

class _BemaxoTextFieldState extends State<BemaxoTextField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller:   widget.controller,
      obscureText:  widget.isPassword && _obscure,
      keyboardType: widget.keyboardType,
      decoration: InputDecoration(
        hintText:  widget.hint,
        errorText: widget.errorText,
        prefixIcon: widget.prefixIcon != null
            ? Icon(widget.prefixIcon)
            : null,
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: Icon(_obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscure = !_obscure),
              )
            : null,
      ),
    );
  }
}