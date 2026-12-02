import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_agent_mobile/core/network/connectivity/connectivity_provider.dart';

/// Calls [refresh] whenever the device comes back online after being offline.
/// Use inside a provider/notifier `build`; the listener is removed with it.
void refreshOnReconnect(Ref ref, void Function() refresh) {
  bool? wasConnected;
  ref.listen<AsyncValue<bool>>(connectivityStreamProvider, (previous, next) {
    final isConnected = next.value;
    if (isConnected == null) return;
    if (wasConnected == false && isConnected) refresh();
    wasConnected = isConnected;
  });
}
