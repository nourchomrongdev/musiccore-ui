import 'package:flutter/material.dart';
import 'package:frontend/app.dart';

class MusicCoreLogo extends StatelessWidget {
  final double iconSize;
  final double fontSize;
  final Color? textColor;
  final MainAxisAlignment mainAxisAlignment;

  const MusicCoreLogo({
    super.key,
    this.iconSize = 36,
    this.fontSize = 24,
    this.textColor,
    this.mainAxisAlignment = MainAxisAlignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = textColor ?? theme.colorScheme.onSurface;

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(iconSize * 0.28),
          child: Image.asset(
            AppAssets.logoicon,
            width: iconSize,
            height: iconSize,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              width: iconSize,
              height: iconSize,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(iconSize * 0.28),
              ),
              child: Icon(
                Icons.music_note_rounded,
                color: Colors.white,
                size: iconSize * 0.6,
              ),
            ),
          ),
        ),
        SizedBox(width: iconSize * 0.35),
        Text(
          'Music App',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: color,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}
