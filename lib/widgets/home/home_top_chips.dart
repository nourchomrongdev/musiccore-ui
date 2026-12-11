import 'package:frontend/app.dart';

class HomeTopChips extends StatelessWidget {
  final String username;
  final String? profilePicUrl;
  final VoidCallback? onAvatarTap;
  final String selectedCategory;
  final Function(String) onCategorySelected;

  const HomeTopChips({
    super.key,
    this.username = "User",
    this.profilePicUrl,
    this.onAvatarTap,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  Widget _chip(BuildContext context, String text, String display) {
    final theme = Theme.of(context);
    final isSelected = selectedCategory == text;
    return GestureDetector(
      onTap: () => onCategorySelected(text),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          display,
          style: TextStyle(
            color: isSelected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurface,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: onAvatarTap,
          child: AppAvatar(
            username: username,
            imageUrl: profilePicUrl,
            radius: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _chip(context, "All", context.tr('all', fallback: "All")),
                const SizedBox(width: 8),
                _chip(context, "Music", context.tr('music', fallback: "Music")),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
