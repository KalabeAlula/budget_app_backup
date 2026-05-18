import 'package:budget_app/app.dart';
import 'package:dynamic_path_url_strategy/dynamic_path_url_strategy.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart' as flutter_dotenv;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_links/app_links.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await flutter_dotenv.dotenv.load(fileName: ".env");
  await Supabase.initialize(
    url: flutter_dotenv.dotenv.env['SUPABASE_URL'] ?? 'https://your-project-url.supabase.co',
    anonKey: flutter_dotenv.dotenv.env['SUPABASE_ANON_KEY'] ?? 'your-anon-key',
  );
  final appLinks = AppLinks();

  appLinks.uriLinkStream.listen((uri) {
    if (kDebugMode) {
      print('URI: ${uri.toString()}');
    }
  });
  
  MapboxOptions.setAccessToken(flutter_dotenv.dotenv.env['MAPBOX_ACCESS_TOKEN'] ?? '');
  
  runApp(const ProviderScope(child: App()));
}
