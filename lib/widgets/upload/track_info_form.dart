import 'package:flutter/material.dart';

class TrackInfoForm extends StatelessWidget {
  const TrackInfoForm({super.key});

  Widget _buildTextField(BuildContext context, String label, String hint, {int maxLines = 1}) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildTextField(context, "Track Title", "Enter track name"),
        const SizedBox(height: 20),
        _buildTextField(context, "Artist Name", "Original artist or your name"),
        const SizedBox(height: 20),
        _buildTextField(context, "Album (Optional)", "Album name"),
        const SizedBox(height: 20),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Genre",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              items: const [
                DropdownMenuItem(value: "Pop", child: Text("Pop")),
                DropdownMenuItem(value: "Hip Hop", child: Text("Hip Hop")),
                DropdownMenuItem(value: "Electronic", child: Text("Electronic")),
                DropdownMenuItem(value: "Rock", child: Text("Rock")),
                DropdownMenuItem(value: "Jazz", child: Text("Jazz")),
              ],
              onChanged: (_) {},
            ),
          ],
        ),
        const SizedBox(height: 20),
        _buildTextField(context, "Description", "Tell us about your track...", maxLines: 3),
      ],
    );
  }
}
