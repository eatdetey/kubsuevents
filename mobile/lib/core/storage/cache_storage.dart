import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

/// Лёгкий key-value кэш поверх Hive. Хранит ТОЛЬКО JSON-строки.
/// Доступ к Hive нигде, кроме этого класса, не допускается (RULE 1).
class CacheStorage {
  CacheStorage._();

  static const String _boxName = 'app_cache';
  static Box<String>? _box;

  /// Инициализация Hive и открытие бокса. Вызывается из main().
  static Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<String>(_boxName);
  }

  Box<String> get _safeBox {
    final box = _box;
    if (box == null) {
      throw StateError('CacheStorage не инициализирован. Вызовите init().');
    }
    return box;
  }

  static final CacheStorage instance = CacheStorage._();

  Future<void> put(String key, String jsonValue) =>
      _safeBox.put(key, jsonValue);

  Future<String?> get(String key) async => _safeBox.get(key);

  Future<void> delete(String key) => _safeBox.delete(key);

  Future<void> clear() => _safeBox.clear();

  /// Сохраняет значение с TTL: { data, expiresAt }.
  Future<void> putWithExpiry(String key, String jsonValue, Duration ttl) {
    final wrapper = jsonEncode({
      'data': jsonValue,
      'expiresAt': DateTime.now().add(ttl).toIso8601String(),
    });
    return _safeBox.put(key, wrapper);
  }

  /// Возвращает значение, только если оно не протухло; иначе удаляет и null.
  Future<String?> getIfFresh(String key) async {
    final raw = _safeBox.get(key);
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return null;
      final expiresAt = DateTime.tryParse(map['expiresAt']?.toString() ?? '');
      if (expiresAt == null || DateTime.now().isAfter(expiresAt)) {
        await delete(key);
        return null;
      }
      return map['data'] as String?;
    } catch (_) {
      return null;
    }
  }
}
