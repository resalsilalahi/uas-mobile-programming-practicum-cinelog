import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  static String get tmdbToken => dotenv.env['TMDB_TOKEN'] ?? '';
  static String get mockApiBaseUrl => dotenv.env['MOCKAPI_BASE_URL'] ?? '';
}