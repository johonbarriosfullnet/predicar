import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:predicar/models/libro_model.dart.dart';


class PredicasService {
  static Future<LibroModel> cargarLibro(String nombre) async {
    final data = await rootBundle.loadString('assets/predicas/$nombre.json');
    final json = jsonDecode(data) as Map<String, dynamic>;
    return LibroModel.fromJson(json);
  }
}