import 'package:flutter/material.dart';
import 'package:nmc_panel/util/constants/app_colors.dart';

class NmcLogo extends StatelessWidget {
  const NmcLogo({
    super.key,
    this.width = 420,
    this.height,
  });

  final double width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Image.asset(
        'assets/logos/nmc_logo.png',
        width: width,
        height: height,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, _, _) => Center(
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