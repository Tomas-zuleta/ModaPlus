import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  const AuthHeader({super.key, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 7),
      Text(
        subtitle,
        style: const TextStyle(
          fontSize: 14,
          height: 1.5,
          color: AppColors.textMuted,
        ),
      ),
      const SizedBox(height: 24),
    ],
  );
}
