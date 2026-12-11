import 'package:frontend/app.dart';
import 'package:dio/dio.dart';

class AboutService {
  final Dio dio;

  AboutService({required this.dio});

  Future<Map<String, dynamic>?> getAboutUs({String? locale}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lang = locale ?? prefs.getString('language_code') ?? 'en';
      
      final response = await dio.get(
        '${ApiConfig.baseUrl}/about',
        options: Options(
          headers: {
            'ngrok-skip-browser-warning': 'true',
            'Accept-Language': lang,
          },
        ),
      );
      if (response.statusCode == 200) {
        return response.data;
      }
      return null;
    } catch (e) {
      Logger.error('Error fetching about us: $e');
      return null;
    }
  }

  Future<bool> saveAboutUs(String locale, Map<String, dynamic> data) async {
    try {
      final response = await dio.post(
        '${ApiConfig.baseUrl}/about',
        data: {
          'locale': locale,
          ...data,
        },
        options: Options(
          headers: {
            'ngrok-skip-browser-warning': 'true',
          },
        ),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      Logger.error('Error saving about us: $e');
      return false;
    }
  }
}
