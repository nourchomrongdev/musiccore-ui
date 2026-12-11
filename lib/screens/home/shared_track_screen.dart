import 'package:frontend/app.dart';
import 'package:dio/dio.dart';

class SharedTrackScreen extends StatefulWidget {
  final String trackId;

  const SharedTrackScreen({super.key, required this.trackId});

  @override
  State<SharedTrackScreen> createState() => _SharedTrackScreenState();
}

class _SharedTrackScreenState extends State<SharedTrackScreen> {
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadTrack();
  }

  Future<void> _loadTrack() async {
    try {
      final response = await ApiClient.createDio().get(
        '${ApiConfig.baseUrl}/tracks/shared/${widget.trackId}',
      );
      if (response.data is! Map) {
        throw const FormatException('Unexpected shared track response.');
      }
      final track = Map<String, dynamic>.from(response.data as Map);
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.player,
        arguments: track,
      );
    } on DioException catch (error) {
      Logger.error('Error loading shared track: $error');
      if (mounted) {
        setState(() {
          _errorMessage = 'This track is unavailable or the link has expired.';
        });
      }
    } catch (error) {
      Logger.error('Error loading shared track: $error');
      if (mounted) {
        setState(() {
          _errorMessage = 'Unable to open this track.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final errorMessage = _errorMessage;
    return Scaffold(
      body: Center(
        child: errorMessage == null
            ? const CircularProgressIndicator()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(errorMessage, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.home,
                      (route) => false,
                    ),
                    child: const Text('Go to Music App'),
                  ),
                ],
              ),
      ),
    );
  }
}
