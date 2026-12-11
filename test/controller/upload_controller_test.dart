import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/controller/upload/upload_controller.dart';

void main() {
  group('UploadController collection loading', () {
    test('keeps a successful empty tracks response as an empty state', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: <dynamic>[],
              ),
            );
          },
        ),
      );
      final controller = UploadController(dio: dio);

      await controller.fetchMyTracks('token');

      expect(controller.hasLoadedMyTracks, isTrue);
      expect(controller.myTracks, isEmpty);
      expect(controller.tracksError, isNull);
    });

    test('reports malformed tracks responses instead of treating them as empty', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: <String, dynamic>{'unexpected': true},
              ),
            );
          },
        ),
      );
      final controller = UploadController(dio: dio);

      await controller.fetchMyTracks('token');

      expect(controller.hasLoadedMyTracks, isTrue);
      expect(controller.myTracks, isEmpty);
      expect(controller.tracksError, isNotNull);
    });

    test('reports malformed albums responses instead of treating them as empty', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: <String, dynamic>{'unexpected': true},
              ),
            );
          },
        ),
      );
      final controller = UploadController(dio: dio);

      await controller.fetchMyAlbums('token');

      expect(controller.hasLoadedMyAlbums, isTrue);
      expect(controller.myAlbums, isEmpty);
      expect(controller.albumsError, isNotNull);
    });
  });
}
