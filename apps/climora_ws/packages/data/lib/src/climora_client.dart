import 'package:data/src/env.dart';
import 'package:data/src/request_counter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class ClimoraClient {
  static Future<void> initialize() async {
    Env.assertConfigured();
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabasePublishableKey,
      httpClient: CountingHttpClient(),
    );
  }

  static SupabaseClient get instance => Supabase.instance.client;
}
