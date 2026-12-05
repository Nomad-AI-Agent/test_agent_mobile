import 'package:easy_localization/easy_localization.dart';
import 'package:test_agent_mobile/core/l10n/locale_keys.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/network/errors/api_error_model.dart';
import 'package:test_agent_mobile/core/network/errors/api_exception.dart';
import 'package:test_agent_mobile/core/network/api_result.dart';
import 'package:test_agent_mobile/core/network/connectivity/connectivity_provider.dart';
import 'package:test_agent_mobile/core/network/errors/local_status_codes.dart';
import 'package:test_agent_mobile/core/network/connectivity/connectivity_service.dart';

/// Data plus where it came from.
class CachedData<T> {
  final T data;
  final bool fromCache;

  const CachedData(this.data, {required this.fromCache});
}

/// How to get one piece of data from the network and from the local cache.
class FetchSource<T> {
  const FetchSource({
    required this.fetch,
    required this.save,
    required this.readCache,
    this.hasData,
  });

  final Future<ApiResult<T>> Function() fetch;
  final Future<void> Function(T data) save;
  final Future<T?> Function() readCache;

  /// Whether cached data is usable (e.g. a non-empty list). Default: non-null.
  final bool Function(T data)? hasData;

  Future<T?> usableCache() async {
    final cached = await readCache();
    if (cached == null) return null;
    return (hasData?.call(cached) ?? true) ? cached : null;
  }
}

/// [FetchSource.hasData] for lists: an empty cache counts as "nothing cached".
bool isNotEmptyList<E>(List<E> list) => list.isNotEmpty;

/// Strategy pattern: *where* data comes from (network vs cache) is decided by
/// the strategy object, not hard-coded in each repository.
abstract class FetchStrategy {
  const FetchStrategy();

  Future<CachedData<T>> load<T>(FetchSource<T> source);
}

/// Network first, cache as fallback:
/// * offline → cached data, or "No internet connection.";
/// * online  → fetch, save, return;
/// * request fails → cached data if any, else the request's error.
class NetworkFirstStrategy extends FetchStrategy {
  const NetworkFirstStrategy(this.connectivity);

  final ConnectivityService connectivity;

  @override
  Future<CachedData<T>> load<T>(FetchSource<T> source) async {
    if (!await connectivity.isConnected) {
      final cached = await source.usableCache();
      if (cached != null) return CachedData(cached, fromCache: true);
      throw ApiException(
        ApiErrorModel(
          type: ApiErrorType.connectionError,
          message: LocaleKeys.errors_noInternet.tr(),
          statusCode: LocalStatusCodes.connectionError,
        ),
      );
    }

    final result = await source.fetch();
    return result.when(
      onSuccess: (data) async {
        await source.save(data);
        return CachedData(data, fromCache: false);
      },
      onError: (error) async {
        final cached = await source.usableCache();
        if (cached != null) return CachedData(cached, fromCache: true);
        throw ApiException(error);
      },
    );
  }
}

/// Cache first: answer instantly from the cache when it has usable data,
/// otherwise fall back to another strategy (network first).
class CacheFirstStrategy extends FetchStrategy {
  const CacheFirstStrategy(this.fallback);

  final FetchStrategy fallback;

  @override
  Future<CachedData<T>> load<T>(FetchSource<T> source) async {
    final cached = await source.usableCache();
    if (cached != null) return CachedData(cached, fromCache: true);
    return fallback.load(source);
  }
}

final networkFirstStrategyProvider = Provider<FetchStrategy>(
  (ref) => NetworkFirstStrategy(ref.watch(connectivityServiceProvider)),
);

final cacheFirstStrategyProvider = Provider<FetchStrategy>(
  (ref) => CacheFirstStrategy(ref.watch(networkFirstStrategyProvider)),
);
