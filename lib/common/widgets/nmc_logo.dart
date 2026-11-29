import 'package:flutter/material.dart';
import 'package:nmc_panel/util/constants/app_colors.dart';

class NmcLogo extends StatelessWidget {
  const NmcLogo({super.key, this.height = 36});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/logos/nmc_logo.png',
      height: height,
      errorBuilder: (_, _, _) => SizedBox(
        height: height,
        child: const Center(
          child: Text(
            'NATIONAL MOTOR COMPANY',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: TAppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}