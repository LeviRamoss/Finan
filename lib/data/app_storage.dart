import 'package:shared_preferences/shared_preferences.dart';

/// Abstração de armazenamento chave-valor.
///
/// O app usa [PrefsStorage] (shared_preferences). Os testes usam
/// [MemoryStorage], o que deixa os testes rápidos e independentes de plugin.
abstract class AppStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

class PrefsStorage implements AppStorage {
  SharedPreferences? _prefs;

  Future<SharedPreferences> get _instance async =>
      _prefs ??= await SharedPreferences.getInstance();

  @override
  Future<String?> read(String key) async => (await _instance).getString(key);

  @override
  Future<void> write(String key, String value) async {
    await (await _instance).setString(key, value);
  }

  @override
  Future<void> remove(String key) async {
    await (await _instance).remove(key);
  }
}

class MemoryStorage implements AppStorage {
  MemoryStorage([Map<String, String>? inicial]) : _dados = {...?inicial};

  final Map<String, String> _dados;

  @override
  Future<String?> read(String key) async => _dados[key];

  @override
  Future<void> write(String key, String value) async => _dados[key] = value;

  @override
  Future<void> remove(String key) async => _dados.remove(key);
}
