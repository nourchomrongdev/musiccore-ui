import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/controller/home/home_controller.dart';
import 'package:frontend/services/home_service.dart';

class EmptyHomeService extends HomeService {
  EmptyHomeService() : super(dio: Dio());

  @override
  Future<List<dynamic>> getRadioTracks({
    int limit = 20,
    int offset = 0,
  }) async => [];

  @override
  Future<List<dynamic>> getGenres() async => [];

  @override
  Future<List<dynamic>> getNewReleaseTracks({int limit = 10}) async => [];

  @override
  Future<List<dynamic>> getNewReleaseAlbums({int limit = 10}) async => [];
}

class FailingGenresHomeService extends EmptyHomeService {
  @override
  Future<List<dynamic>> getGenres() {
    throw StateError('service unavailable');
  }
}

void main() {
  test('empty successful responses finish loading without an error', () async {
    final controller = HomeController(homeService: EmptyHomeService());

    await controller.loadHomeData();

    expect(controller.isLoadingRadio, isFalse);
    expect(controller.radioStations, isEmpty);
    expect(controller.errorRadio, isNull);
    controller.dispose();
  });

  test('failed section requests finish loading and retain the error', () async {
    final controller = HomeController(homeService: FailingGenresHomeService());

    await controller.loadHomeData();

    expect(controller.isLoadingRadio, isFalse);
    expect(controller.errorRadio, isNotNull);
    controller.dispose();
  });
}
