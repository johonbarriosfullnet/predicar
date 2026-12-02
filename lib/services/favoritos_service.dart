import 'package:shared_preferences/shared_preferences.dart';

class FavoritosService {
  static const String _key = 'favoritos';

  // 🔥 CACHÉ EN MEMORIA: se carga 1 sola vez
  static Set<String>? _cache;

  /// Carga los favoritos desde disco UNA sola vez
  static Future<Set<String>> _cargarCache() async {
    if (_cache != null) return _cache!;
    final prefs = await SharedPreferences.getInstance();
    _cache = (prefs.getStringList(_key) ?? []).toSet();
    return _cache!;
  }

  /// 🔥 Devuelve TODOS los favoritos (1 sola llamada a disco)
  static Future<Set<String>> obtenerFavoritos() async {
    return await _cargarCache();
  }

  /// 🔥 Verifica si un texto es favorito (O(1), sin tocar disco)
  static Future<bool> esFavorito(String texto) async {
    final cache = await _cargarCache();
    return cache.contains(texto);
  }

  static Future<void> guardarFavorito(String texto) async {
    final cache = await _cargarCache();
    if (cache.add(texto)) {
      await _persistir();
    }
  }

  static Future<void> eliminarFavorito(String texto) async {
    final cache = await _cargarCache();
    if (cache.remove(texto)) {
      await _persistir();
    }
  }

  static Future<void> limpiarFavoritos() async {
    _cache?.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  /// Escribe la cache actualizada a disco
  static Future<void> _persistir() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _cache!.toList());
  }
}