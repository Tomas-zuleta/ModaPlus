import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class BrandTitle extends StatelessWidget {
  const BrandTitle({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'ModaPlus',
    image: true,
    child: ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/brand/isotipo.png',
            width: 40,
            height: 40,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 8),
          const Text(
            'ModaPlus',
            style: TextStyle(
              fontFamily: 'WorkSans',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -.8,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    ),
  );
}
