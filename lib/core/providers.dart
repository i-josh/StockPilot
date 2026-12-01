import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'database/app_database.dart';

final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

/// Result wrapper that tells the UI whether data came from the local cache.
class CachedResult<T> {
  const CachedResult({
    required this.data,
    required this.isFromCache,
    this.lastSyncedAt,
  });

  final T data;
  final bool isFromCache;
  final DateTime? lastSyncedAt;
}
