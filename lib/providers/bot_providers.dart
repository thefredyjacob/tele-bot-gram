import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tdlib/td_api.dart' as td;
import '../services/tdlib_service.dart';

final tdlibServiceProvider = Provider<TdlibService>((ref) => TdlibService());

final botInfoProvider = FutureProvider<td.User?>((ref) async {
  final svc = ref.watch(tdlibServiceProvider);
  if (!svc.isAuthenticated) return null;
  return await svc.getMe();
});

final botCommandsProvider = FutureProvider<List<td.BotCommand>>((ref) async {
  final svc = ref.watch(tdlibServiceProvider);
  if (!svc.isAuthenticated) return [];
  return await svc.getCommands();
});
