import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';
  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';
  static String get anthropicApiKey => dotenv.env['ANTHROPIC_API_KEY'] ?? '';

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  /// Show "What to expect today" packs that are still DRAFT (advisor review
  /// builds only). Leave unset or false for anything patients can install.
  static bool get showDraftContent {
    try {
      return (dotenv.env['SHOW_DRAFT_CONTENT'] ?? '').toLowerCase() == 'true';
    } catch (_) {
      return false;
    }
  }

  /// Beta build: hides everything the Scope Decision Note puts out of the beta
  /// (AI chat, community, vitals, labs, cycle tracker, caregiver view).
  /// On by default. Set BETA_LEAN=false to bring them back.
  static bool get betaLean {
    try {
      return (dotenv.env['BETA_LEAN'] ?? 'true').toLowerCase() != 'false';
    } catch (_) {
      return true;
    }
  }
}
