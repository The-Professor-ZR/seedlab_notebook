import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import 'app_text_field.dart';

Future<String?> showTextInputDialog(
    BuildContext context, {
      required String title,
      required String label,
      required String confirmLabel,
      String initialValue = '',
      String? message,
      bool obscure = false,
      bool destructive = false,
    }) {
  return showDialog<String>(
    context: context,
    builder: (_) => _TextInputDialog(
      title: title,
      label: label,
      confirmLabel: confirmLabel,
      initialValue: initialValue,
      message: message,
      obscure: obscure,
      destructive: destructive,
    ),
  );
}

class _TextInputDialog extends StatefulWidget {
  const _TextInputDialog({
    required this.title,
    required this.label,
    required this.confirmLabel,
    required this.initialValue,
    required this.message,
    required this.obscure,
    required this.destructive,
  });

  final String title;
  final String label;
  final String confirmLabel;
  final String initialValue;
  final String? message;
  final bool obscure;
  final bool destructive;

  @override
  State<_TextInputDialog> createState() => _TextInputDialogState();
}

class _TextInputDialogState extends State<_TextInputDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() {
    final value = widget.obscure ? _controller.text : _controller.text.trim();
    if (value.isEmpty) return;
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.message != null) ...[
            Text(widget.message!),
            const SizedBox(height: 12),
          ],
          AppTextField(
            label: widget.label,
            controller: _controller,
            autofocus: true,
            obscureText: widget.obscure,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _confirm(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _confirm,
          style: widget.destructive
              ? FilledButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
          )
              : null,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}