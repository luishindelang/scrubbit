import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env.dart';

/// Zugriff auf den Supabase-Client. Wird in `main.dart` initialisiert.
/// Repositories holen sich den Client hierüber, nie über `Supabase.instance`
/// direkt, damit er in Tests überschrieben werden kann.
final supabaseProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

/// [Env.hasSupabase] steht beim Bauen fest; Widgets lesen den Wert hierüber,
/// damit Tests ihn überschreiben können.
final hasSupabaseProvider = Provider<bool>((ref) => Env.hasSupabase);
