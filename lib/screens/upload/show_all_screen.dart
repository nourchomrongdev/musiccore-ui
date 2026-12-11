import 'package:frontend/app.dart';
import 'package:frontend/widgets/upload/my_tracks_list.dart';

class ShowAllScreen extends StatelessWidget {
  const ShowAllScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('All My Tracks'),
        backgroundColor: Colors.transparent,
        foregroundColor: theme.colorScheme.onSurface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            MyTracksList(limit: null),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
