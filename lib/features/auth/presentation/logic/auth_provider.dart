import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/auth/token_store.dart';
import 'package:test_agent_mobile/core/network/network_providers.dart';
import 'package:test_agent_mobile/features/auth/data/datasource/auth_api.dart';
import 'package:test_agent_mobile/features/auth/data/datasource/auth_data_source.dart';
import 'package:test_agent_mobile/features/auth/data/repo_impl/auth_repo_impl.dart';

final authDataSourceProvider = Provider<AuthDataSourceImpl>((ref) {
  return AuthDataSourceImpl(apiService: AuthApi(ref.watch(dioProvider)));
});

final authRepoProvider = Provider<AuthRepoImpl>((ref) {
  return AuthRepoImpl(
    authDataSource: ref.watch(authDataSourceProvider),
    tokenStore: ref.watch(tokenStoreProvider),
  );
});
