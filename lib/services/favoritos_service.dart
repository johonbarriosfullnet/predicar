import 'package:shared_preferences/shared_preferences.dart';

class FavoritosService {
  static Future<void> guardarFavorito(String texto) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favoritos = prefs.getStringList('favoritos') ?? [];

    if (!favoritos.contains(texto)) {
      favoritos.add(texto);
      await prefs.setStringList('favoritos', favoritos);
    }
  }

  static Future<List<String>> obtenerFavoritos() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('favoritos') ?? [];
  }

  static Future<void> eliminarFavorito(String texto) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favoritos = prefs.getStringList('favoritos') ?? [];
    favoritos.remove(texto);
    await prefs.setStringList('favoritos', favoritos);
  }

  static Future<void> limpiarFavoritos() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('favoritos');
  }

  static Future<bool> esFavorito(String texto) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favoritos = prefs.getStringList('favoritos') ?? [];
    return favoritos.contains(texto);
  }
}
