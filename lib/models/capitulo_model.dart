import 'versiculo_model.dart';

class CapituloModel {
  final String titulo; // ✅ Ahora es String (el título del capítulo)
  final List<VersiculoModel> versiculos;

  CapituloModel({
    required this.titulo,
    required this.versiculos,
  });

  factory CapituloModel.fromJson(Map<String, dynamic> json) {
    return CapituloModel(
      titulo: json['capitulo'] as String, // ✅ Era String, no int
      versiculos: (json['versiculos'] as List)
          .map((v) => VersiculoModel.fromJson(v))
          .toList(),
    );
  }
}