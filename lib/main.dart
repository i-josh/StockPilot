import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/config/env.dart';
import 'core/services/secure_session_storage.dart';

/// Routes all dart:io HTTP (supabase_flutter and dio) through an intercepting
/// proxy and trusts its certificate. Installed only when [Env.proxy] is set,
/// which never happens in a normal build.
class _ProxyHttpOverrides extends HttpOverrides {
  _ProxyHttpOverrides(this.proxy);
  final String proxy;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.findProxy = (uri) => 'PROXY $proxy';
    client.badCertificateCallback = (cert, host, port) => true;
    return client;
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();

  if (Env.proxy.isNotEmpty) {
    HttpOverrides.global = _ProxyHttpOverrides(Env.proxy);
  }

  if (!Env.isConfigured) {
    runApp(const ConfigurationErrorApp());
    return;
  }

  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabasePublishableKey,
    authOptions: FlutterAuthClientOptions(
      localStorage: SecureSessionStorage(),
      detectSessionInUri: false,
    ),
  );

  runApp(
    ProviderScope(
      // Failed requests surface to the user with a manual retry instead of
      // Riverpod's automatic retry.
      retry: (_, _) => null,
      child: const StockPilotApp(),
    ),
  );
}
