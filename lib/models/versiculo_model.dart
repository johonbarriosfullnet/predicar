class VersiculoModel {
  final String numero; // ✅ Ahora es String
  final String texto;

  VersiculoModel({
    required this.numero,
    required this.texto,
  });

  factory VersiculoModel.fromJson(Map<String, dynamic> json) {
    return VersiculoModel(
      numero: json['versiculo'] as String, // ✅ Era String, no int
      texto: json['texto'] as String,
    );
  }

  /// Clave única para favoritos
  String clave(String libro, String capituloTitulo) =>
      '$libro $capituloTitulo:${numero} $texto';
}