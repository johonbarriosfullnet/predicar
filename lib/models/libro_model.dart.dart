import 'capitulo_model.dart';

class LibroModel {
  final String nombre;
  final List<CapituloModel> capitulos;

  LibroModel({
    required this.nombre,
    required this.capitulos,
  });

  factory LibroModel.fromJson(Map<String, dynamic> json) {
    return LibroModel(
      nombre: json['libro'] as String,
      capitulos: (json['capitulos'] as List)
          .map((c) => CapituloModel.fromJson(c))
          .toList(),
    );
  }
}