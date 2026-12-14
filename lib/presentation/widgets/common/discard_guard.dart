import 'package:flutter/material.dart';

import '../../../core/constants/strings.dart';
import 'confirm_dialog.dart';

class DiscardGuard extends StatefulWidget {
  const DiscardGuard({super.key, required this.isDirty, required this.child});

  final bool isDirty;
  final Widget child;

  @override
  State<DiscardGuard> createState() => _DiscardGuardState();
}

class _DiscardGuardState extends State<DiscardGuard> {
  bool _allow = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _allow || !widget.isDirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final discard = await showConfirmDialog(
          context,
          title: AppStrings.discardChangesTitle,
          message: 'Your changes will be lost.',
          confirmLabel: 'Discard',
          destructive: true,
        );
        if (!discard || !mounted) return;
        setState(() => _allow = true);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) Navigator.of(context).maybePop();
        });
      },
      child: widget.child,
    );
  }
}