import 'package:frontend/app.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('about_us', fallback: "About Us")),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<AboutController>(context, listen: false).loadAboutData(forceRefresh: true);
            },
          ),
        ],
      ),
      body: Consumer<AboutController>(
        builder: (context, controller, child) {
          if (controller.isLoading && controller.aboutData == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = controller.aboutData;
          if (data == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(context.tr('no_info', fallback: "No information available.")),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => controller.loadAboutData(forceRefresh: true),
                    child: Text(context.tr('retry', fallback: "Retry")),
                  ),
                ],
              ),
            );
          }

          // Support both new structure (header/subheader) and old (pageTitle/pageSubtitle)
          final header = data['header'] ?? data['pageTitle'] ?? data['title'] ?? 'About Us';
          final subheader = data['subheader'] ?? data['pageSubtitle'] ?? '';
          final sections = (data['sections'] as List? ?? []);

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              if (header.isNotEmpty)
                Text(
                  header,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              if (subheader.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  subheader,
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 24),
              
              // If there's content in the main object but no sections
              if (sections.isEmpty && (data['content']?.toString().isNotEmpty ?? false))
                Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: Text(
                    data['content'].toString(),
                    style: const TextStyle(fontSize: 15, height: 1.5),
                  ),
                ),

              ...sections.map((section) => _buildSection(context, section)),
              const SizedBox(height: 32),
              Center(
                child: Text(
                  "© ${DateTime.now().year} ${context.tr('app_team', fallback: 'Music App Team')}",
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSection(BuildContext context, dynamic section) {
    // Support both 'heading' (new) and 'title' (old)
    final heading = section['heading'] ?? section['title'] ?? '';
    final content = section['content'] ?? '';
    // Optional older fields
    final subtitle = section['subtitle'] ?? '';
    final subtitleContent = section['subtitle_content'] ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (heading.isNotEmpty)
            Text(
              heading,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          if (content.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              content,
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
          ],
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (subtitleContent.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitleContent,
              style: TextStyle(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
