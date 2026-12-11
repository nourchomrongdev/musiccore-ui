import 'package:frontend/app.dart';
import 'package:frontend/widgets/common/glass_container.dart';

class RadioCard extends StatelessWidget {
  final String title;
  const RadioCard({super.key, required this.title});

  Color _getStationColor(String name) {
    final hash = name.hashCode.abs();
    final colors = [
      const Color(0xFF6441A5),
      const Color(0xFFE94057),
      const Color(0xFF26D0CE),
      const Color(0xFFF6D365),
      const Color(0xFFFF0844),
      const Color(0xFF30CFD0),
      const Color(0xFFA8E063),
      const Color(0xFF8E2DE2),
    ];
    return colors[hash % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = _getStationColor(title);

    return GlassContainer(
      opacity: isDark ? 0.25 : 0.7,
      blur: 12,
      borderRadius: BorderRadius.circular(16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      border: Border.all(
        color: (isDark ? Colors.white : Colors.black).withValues(alpha: isDark ? 0.1 : 0.05),
        width: 1,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [accentColor, accentColor.withValues(alpha: 0.7)],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.35),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(Icons.radio_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              context.tr(title.toLowerCase().replaceAll(' ', '_'), fallback: title),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          Icon(
            Icons.play_circle_fill_rounded,
            color: accentColor,
            size: 24,
          ),
        ],
      ),
    );
  }
}
