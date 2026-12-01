import 'dart:convert';
import 'package:flutter/services.dart';

class PredicasService {
  static Future<Map<String, dynamic>> cargarLibro(String nombre) async {
    final data = await rootBundle.loadString('assets/predicas/$nombre.json');
    return json.decode(data);
  }
}
