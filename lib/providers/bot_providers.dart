import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdlib/tdlib.dart' as td;

import '../services/tdlib_service.dart';

final tdlibServiceProvider = Provider<TdlibService>((ref) {
  final service = TdlibService();
  ref.onDispose(service.dispose);
  return service;
});

final botInfoProvider = FutureProvider<td.User?>((ref) async {
  final service = ref.watch(tdlibServiceProvider);
  if (!service.isAuthenticated) return null;
  return service.getMe();
});

final botCommandsProvider = FutureProvider<List<td.BotCommand>>((ref) async {
  final service = ref.watch(tdlibServiceProvider);
  if (!service.isAuthenticated) return const [];
  return service.getCommands();
});
