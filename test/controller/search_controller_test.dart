import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/controller/search/search_controller.dart';
import 'package:frontend/services/search_service.dart';

class ControlledSearchService extends SearchService {
  ControlledSearchService() : super(dio: Dio());

  final Map<String, Completer<Map<String, List<dynamic>>>> pending = {};

  @override
  Future<Map<String, List<dynamic>>> search(String query) {
    return pending[query]!.future;
  }
}

class FailedSearchService extends SearchService {
  FailedSearchService() : super(dio: Dio());

  @override
  Future<Map<String, List<dynamic>>> search(String query) {
    return Future.error(StateError('network offline'));
  }
}

void main() {
  test('ignores a late response for an older search query', () async {
    final service = ControlledSearchService()
      ..pending['old'] = Completer<Map<String, List<dynamic>>>()
      ..pending['new'] = Completer<Map<String, List<dynamic>>>();
    final controller = AppSearchController(searchService: service);

    final oldSearch = controller.performSearch('old');
    final newSearch = controller.performSearch('new');
    service.pending['new']!.complete({
      'tracks': ['new result'],
      'albums': [],
      'artists': [],
    });
    await newSearch;
    service.pending['old']!.complete({
      'tracks': ['old result'],
      'albums': [],
      'artists': [],
    });
    await oldSearch;

    expect(controller.trackResults, ['new result']);
    expect(controller.isLoading, isFalse);
    controller.dispose();
  });

  test('exposes search failures and always clears loading state', () async {
    final controller = AppSearchController(
      searchService: FailedSearchService(),
    );

    await controller.performSearch('song');

    expect(controller.error, isNotNull);
    expect(controller.isLoading, isFalse);
    controller.dispose();
  });
}
