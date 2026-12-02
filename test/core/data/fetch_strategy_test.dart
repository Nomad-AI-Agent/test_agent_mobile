import 'package:flutter_test/flutter_test.dart';
import 'package:test_agent_mobile/core/data/fetch_strategy.dart';
import 'package:test_agent_mobile/core/network/errors/api_error_model.dart';
import 'package:test_agent_mobile/core/network/errors/api_exception.dart';
import 'package:test_agent_mobile/core/network/api_result.dart';
import 'package:test_agent_mobile/core/network/connectivity/connectivity_service.dart';

class FakeConnectivity implements ConnectivityService {
  FakeConnectivity(this.online);
  bool online;

  @override
  Future<bool> get isConnected async => online;

  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

const _serverError = ApiErrorModel(
  message: 'Server down',
  type: ApiErrorType.badResponse,
  statusCode: 500,
);

/// A source over an in-memory "cache" that records network calls.
class TestSource {
  TestSource({this.cache, this.remote});

  List<String>? cache;
  ApiResult<List<String>>? remote;
  int fetches = 0;

  FetchSource<List<String>> get source => FetchSource(
    fetch: () async {
      fetches++;
      return remote!;
    },
    save: (data) async => cache = data,
    readCache: () async => cache,
    hasData: isNotEmptyList,
  );
}

void main() {
  group('NetworkFirstStrategy', () {
    test('online: returns network data and saves it to the cache', () async {
      final t = TestSource(remote: const ApiResult.success(['a', 'b']));
      final result = await NetworkFirstStrategy(
        FakeConnectivity(true),
      ).load(t.source);

      expect(result.data, ['a', 'b']);
      expect(result.fromCache, isFalse);
      expect(t.cache, ['a', 'b']);
    });

    test('online but request fails: falls back to the cache', () async {
      final t = TestSource(
        cache: ['cached'],
        remote: const ApiResult.error(_serverError),
      );
      final result = await NetworkFirstStrategy(
        FakeConnectivity(true),
      ).load(t.source);

      expect(result.data, ['cached']);
      expect(result.fromCache, isTrue);
    });

    test(
      'request fails and cache is empty: throws the request error',
      () async {
        final t = TestSource(
          cache: [],
          remote: const ApiResult.error(_serverError),
        );

        expect(
          () => NetworkFirstStrategy(FakeConnectivity(true)).load(t.source),
          throwsA(
            isA<ApiException>().having(
              (e) => e.message,
              'message',
              'Server down',
            ),
          ),
        );
      },
    );

    test('offline: uses the cache without calling the network', () async {
      final t = TestSource(cache: ['cached']);
      final result = await NetworkFirstStrategy(
        FakeConnectivity(false),
      ).load(t.source);

      expect(result.data, ['cached']);
      expect(t.fetches, 0);
    });

    test('offline with nothing cached: "No internet connection."', () async {
      final t = TestSource();

      expect(
        () => NetworkFirstStrategy(FakeConnectivity(false)).load(t.source),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'No internet connection.',
          ),
        ),
      );
    });
  });

  group('CacheFirstStrategy', () {
    test('cache has data: returns it without calling the network', () async {
      final t = TestSource(
        cache: ['cached'],
        remote: const ApiResult.success(['new']),
      );
      final strategy = CacheFirstStrategy(
        NetworkFirstStrategy(FakeConnectivity(true)),
      );
      final result = await strategy.load(t.source);

      expect(result.data, ['cached']);
      expect(t.fetches, 0);
    });

    test('cache empty: falls back to the network', () async {
      final t = TestSource(cache: [], remote: const ApiResult.success(['new']));
      final strategy = CacheFirstStrategy(
        NetworkFirstStrategy(FakeConnectivity(true)),
      );
      final result = await strategy.load(t.source);

      expect(result.data, ['new']);
      expect(t.fetches, 1);
    });
  });
}
