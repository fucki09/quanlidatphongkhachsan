import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class PriceTag extends StatelessWidget {
  final String priceText;
  final String? suffix;

  const PriceTag({super.key, required this.priceText, this.suffix});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          priceText,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: AppColors.primary,
          ),
        ),
        if (suffix != null) ...[
          const SizedBox(width: 6),
          Text(suffix!, style: TextStyle(color: Colors.grey[600])),
        ],
      ],
    );
  }
}







