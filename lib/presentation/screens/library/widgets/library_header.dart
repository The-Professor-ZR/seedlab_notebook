import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../logic/auth/auth_bloc.dart';

class LibraryHeader extends StatelessWidget {
  const LibraryHeader({
    super.key,
    required this.batchCount,
    required this.seedCount,
  });

  final int batchCount;
  final int seedCount;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final name = auth is Authenticated ? auth.user.displayName.trim() : '';
    final first = name.isEmpty ? '' : name.split(RegExp(r'\s+')).first;
    final greeting = first.isEmpty
        ? AppDateUtils.greeting()
        : '${AppDateUtils.greeting()}, $first';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(greeting, style: AppTextStyles.title),
        const SizedBox(height: 2),
        Text(
          '$batchCount ${batchCount == 1 ? 'batch' : 'batches'} · '
              '$seedCount seeds in stock',
          style: AppTextStyles.bodyMuted,
        ),
      ],
    );
  }
}