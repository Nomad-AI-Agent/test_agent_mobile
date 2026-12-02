import 'package:test_agent_mobile/core/network/api_error_model.dart';
import 'package:test_agent_mobile/core/network/api_exception.dart';
import 'package:test_agent_mobile/core/network/api_result.dart';
import 'package:test_agent_mobile/core/network/local_status_codes.dart';
import 'package:test_agent_mobile/core/services/connectivity_service.dart';

/// Data plus where it came from.
class CachedData<T> {
  final T data;
  final bool fromCache;

  const CachedData(this.data, {required this.fromCache});
}

/// The one "network first, cache as fallback" policy used by repositories:
///
/// * offline → cached data, or a "No internet connection." error;
/// * online  → fetch, save to the cache, return it;
/// * request fails → cached data if there is any, else the request's error.
///
/// [hasData] decides whether cached data is usable (e.g. a non-empty list).
Future<CachedData<T>> networkWithCache<T>({
  required ConnectivityService connectivity,
  required Future<ApiResult<T>> Function() fetch,
  required Future<void> Function(T data) save,
  required Future<T?> Function() readCache,
  bool Function(T data)? hasData,
}) async {
  Future<T?> usableCache() async {
    final cached = await readCache();
    if (cached == null) return null;
    return (hasData?.call(cached) ?? true) ? cached : null;
  }

  if (!await connectivity.isConnected) {
    final cached = await usableCache();
    if (cached != null) return CachedData(cached, fromCache: true);
    throw const ApiException(
      ApiErrorModel(
        type: ApiErrorType.connectionError,
        message: 'No internet connection.',
        statusCode: LocalStatusCodes.connectionError,
      ),
    );
  }

  final result = await fetch();
  return result.when(
    onSuccess: (data) async {
      await save(data);
      return CachedData(data, fromCache: false);
    },
    onError: (error) async {
      final cached = await usableCache();
      if (cached != null) return CachedData(cached, fromCache: true);
      throw ApiException(error);
    },
  );
}

/// [hasData] for lists: an empty cache counts as "nothing cached".
bool isNotEmptyList<E>(List<E> list) => list.isNotEmpty;
