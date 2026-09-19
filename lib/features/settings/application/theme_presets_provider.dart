import 'dart:convert';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/preferences_provider.dart';
import '../../../core/theme/theme.dart';
import '../domain/theme_preset.dart';

/// Alle Designs und das aktive. Das Standard-Design steht immer an Position 0.
class ThemePresets {
  const ThemePresets({required this.presets, required this.activeId});

  final List<ThemePreset> presets;
  final String activeId;

  ThemePreset get active =>
      presets.firstWhere((p) => p.id == activeId, orElse: () => presets.first);
}

/// Hält die Designs des Nutzers und speichert sie dauerhaft.
final themePresetsProvider =
    NotifierProvider<ThemePresetsNotifier, ThemePresets>(
      ThemePresetsNotifier.new,
    );

class ThemePresetsNotifier extends Notifier<ThemePresets> {
  static const _presetsKey = 'theme_presets';
  static const _activeKey = 'active_theme_id';

  // Der Name bleibt leer, weil der Screen ihn übersetzt anzeigt.
  static const _standard = ThemePreset(
    id: ThemePreset.defaultId,
    name: '',
    seed: AppTheme.seedColor,
  );

  @override
  ThemePresets build() {
    final prefs = ref.watch(preferencesProvider);
    final raw = prefs.getString(_presetsKey);
    final saved = raw == null
        ? const <ThemePreset>[]
        : (jsonDecode(raw) as List<Object?>)
              .map((e) => ThemePreset.fromJson(e as Map<String, Object?>))
              .toList();
    return ThemePresets(
      presets: [_standard, ...saved],
      activeId: prefs.getString(_activeKey) ?? ThemePreset.defaultId,
    );
  }

  Future<void> select(String id) async {
    state = ThemePresets(presets: state.presets, activeId: id);
    await ref.read(preferencesProvider).setString(_activeKey, id);
  }

  Future<ThemePreset> add(String name, Color seed) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return state.active;
    final preset = ThemePreset(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmed,
      seed: seed,
    );
    await _save([...state.presets, preset], activeId: preset.id);
    return preset;
  }

  Future<void> update(ThemePreset preset) async {
    final trimmed = preset.name.trim();
    if (preset.isDefault || trimmed.isEmpty) return;
    await _save([
      for (final p in state.presets)
        if (p.id == preset.id) preset.copyWith(name: trimmed) else p,
    ], activeId: state.activeId);
  }

  Future<void> remove(String id) async {
    if (id == ThemePreset.defaultId) return;
    await _save(
      state.presets.where((p) => p.id != id).toList(),
      activeId: state.activeId == id ? ThemePreset.defaultId : state.activeId,
    );
  }

  Future<void> _save(
    List<ThemePreset> presets, {
    required String activeId,
  }) async {
    state = ThemePresets(presets: presets, activeId: activeId);
    final prefs = ref.read(preferencesProvider);
    await prefs.setString(
      _presetsKey,
      jsonEncode([
        for (final p in presets)
          if (!p.isDefault) p.toJson(),
      ]),
    );
    await prefs.setString(_activeKey, activeId);
  }
}
