/*import 'package:flutter/material.dart';
import '../services/favoritos_service.dart';

class VersiculosScreen extends StatefulWidget {
  final String libro;
  final dynamic capitulo;
  final String imagen;

  const VersiculosScreen({
    required this.libro,
    required this.capitulo,
    required this.imagen,
    Key? key,
  }) : super(key: key);

  @override
  _VersiculosScreenState createState() => _VersiculosScreenState();
}

class _VersiculosScreenState extends State<VersiculosScreen> {
  Map<String, bool> favoritosMap = {};

  @override
  void initState() {
    super.initState();
    cargar();
  }

  void cargar() async {
    final versiculos = widget.capitulo['versiculos'];

    for (var v in versiculos) {
      final texto =
          "${widget.libro} ${widget.capitulo['capitulo']}:${v['versiculo']} ${v['texto']}";

      favoritosMap[texto] = await FavoritosService.esFavorito(texto);
    }

    setState(() {});
  }

  void toggle(String texto) async {
    bool esFav = favoritosMap[texto] ?? false;

    if (esFav) {
      await FavoritosService.eliminarFavorito(texto);
    } else {
      await FavoritosService.guardarFavorito(texto);
    }

    setState(() {
      favoritosMap[texto] = !esFav;
    });
  }

  /// 🔥 PARSER DE BLOQUES
  List<TextSpan> parseVersiculo(String texto) {
    List<TextSpan> spans = [];
    final defaultStyle = const TextStyle(color: Colors.white);

    final Map<String, TextStyle> estilosBloque = {
      'ε': const TextStyle(color: Colors.orange),
      'μ': const TextStyle(color: Colors.green),
      'φ': const TextStyle(color: Colors.red),
      'λ': const TextStyle(color: Colors.purple),
      'Ω': const TextStyle(color: Colors.amber),
      '‡': const TextStyle(color: Colors.blue),
      '₵': const TextStyle(color: Colors.pink),
      '₳': const TextStyle(color: Colors.teal),
    };

    final TextStyle estiloSubindice = const TextStyle(
      color: Colors.red,
      fontWeight: FontWeight.bold,
    );

    const subindices = '₀₁₂₃₄₅₆₇₈₉';

    String? simboloActivo;
    String buffer = '';

    void procesarBuffer() {
      if (buffer.isEmpty) return;

      spans.add(
        TextSpan(
          text: buffer,
          style: simboloActivo != null
              ? estilosBloque[simboloActivo]
              : defaultStyle,
        ),
      );
      buffer = '';
    }

    for (int i = 0; i < texto.length; i++) {
      String char = texto[i];

      if (subindices.contains(char)) {
        procesarBuffer();
        spans.add(TextSpan(text: char, style: estiloSubindice));
        continue;
      }

      if (estilosBloque.containsKey(char)) {
        procesarBuffer();
        simboloActivo = (simboloActivo == char) ? null : char;
        continue;
      }

      if (char == '\n') {
        procesarBuffer();
        spans.add(TextSpan(text: '\n', style: defaultStyle));
        continue;
      }

      buffer += char;
    }

    procesarBuffer();
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final versiculos = widget.capitulo['versiculos'];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          /// 🖼️ FONDO
          Positioned.fill(child: Image.asset(widget.imagen, fit: BoxFit.cover)),

          /// 🌑 OVERLAY
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.7)),
          ),

          SafeArea(
            child: Column(
              children: [
                /// 🔝 APPBAR
                Container(
                  height: 60,
                  margin: const EdgeInsets.all(10),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Text(
                          "${widget.capitulo['capitulo']}",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),

                /// 📖 CONTENIDO
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: versiculos.map<Widget>((v) {
                        final texto =
                            "${widget.libro} ${widget.capitulo['capitulo']}:${v['versiculo']} ${v['texto']}";

                        bool esFav = favoritosMap[texto] ?? false;

                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: 14,
                            left: 6,
                            right: 6,
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: esFav
                                  ? Colors.green.withOpacity(0.15)
                                  : Colors.transparent,

                              border: esFav
                                  ? Border.all(color: Colors.green, width: 1.2)
                                  : null,
                              /*color: esFav
                                  ? Colors.blueAccent.withOpacity(0.18)
                                  : Colors.transparent,

                              border: esFav
                                  ? Border.all(
                                      color: Colors.blueAccent,
                                      width: 1.2,
                                    )
                                  : null,*/
                            ),
                            child: Stack(
                              children: [
                                /// 📖 TEXTO
                                Padding(
                                  padding: const EdgeInsets.only(top: 35),
                                  child: RichText(
                                    textAlign: TextAlign.justify,
                                    text: TextSpan(
                                      style: const TextStyle(
                                        fontSize: 24,
                                        height: 1.4,
                                        color: Colors.white,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: "${v['versiculo']} ",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 22,
                                            color: Colors.amber,
                                          ),
                                        ),
                                        ...parseVersiculo(v['texto']),
                                      ],
                                    ),
                                  ),
                                ),

                                /// ⭐ ICONO FAVORITO
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.6),
                                      shape: BoxShape.circle,
                                    ),
                                    child: GestureDetector(
                                      onTap: () => toggle(texto),
                                      child: Icon(
                                        esFav ? Icons.star : Icons.star_border,
                                        color: esFav
                                            ? Colors.amber
                                            : Colors.white70,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}*/
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/favoritos_service.dart';

class VersiculosScreen extends StatefulWidget {
  final String libro;
  final dynamic capitulo;
  final String imagen;

  const VersiculosScreen({
    required this.libro,
    required this.capitulo,
    required this.imagen,
    Key? key,
  }) : super(key: key);

  @override
  _VersiculosScreenState createState() => _VersiculosScreenState();
}

class _VersiculosScreenState extends State<VersiculosScreen> {
  Map<String, bool> favoritosMap = {};

  @override
  void initState() {
    super.initState();
    cargar();
  }

  void cargar() async {
    final versiculos = widget.capitulo['versiculos'];

    for (var v in versiculos) {
      final texto =
          "${widget.libro} ${widget.capitulo['capitulo']}:${v['versiculo']} ${v['texto']}";

      favoritosMap[texto] = await FavoritosService.esFavorito(texto);
    }

    setState(() {});
  }

  void toggle(String texto) async {
    bool esFav = favoritosMap[texto] ?? false;

    if (esFav) {
      await FavoritosService.eliminarFavorito(texto);
    } else {
      await FavoritosService.guardarFavorito(texto);
    }

    setState(() {
      favoritosMap[texto] = !esFav;
    });
  }

  /// 🔥 PARSER DE BLOQUES
  List<TextSpan> parseVersiculo(String texto) {
    List<TextSpan> spans = [];
    final defaultStyle = const TextStyle(color: Colors.white);

    final Map<String, TextStyle> estilosBloque = {
      'ε': const TextStyle(
        color: Color.fromARGB(255, 251, 155, 11),
        fontWeight: FontWeight.bold,
        fontStyle: FontStyle.italic,
      ),
      'μ': const TextStyle(
        color: Color.fromARGB(255, 14, 194, 20),
        fontWeight: FontWeight.bold,
        fontStyle: FontStyle.italic,
      ),
      'φ': const TextStyle(
        color: Color.fromARGB(255, 243, 37, 37),
        fontWeight: FontWeight.bold,
        fontStyle: FontStyle.italic,
      ),
      'λ': const TextStyle(
        color: Color.fromARGB(255, 211, 19, 245),
        fontWeight: FontWeight.bold,
        fontStyle: FontStyle.italic,
      ),
      'Ω': const TextStyle(
        color: Colors.amber,
        fontWeight: FontWeight.bold,
        fontStyle: FontStyle.italic,
      ),
      '‡': const TextStyle(
        color: Colors.blue,
        fontWeight: FontWeight.bold,
        fontStyle: FontStyle.italic,
      ),
      '₵': const TextStyle(
        color: Colors.pink,
        fontWeight: FontWeight.bold,
        fontStyle: FontStyle.italic,
      ),
      '₳': const TextStyle(
        color: Colors.teal,
        fontWeight: FontWeight.bold,
        fontStyle: FontStyle.italic,
      ),
    };

    final TextStyle estiloSubindice = const TextStyle(
      color: Colors.red,
      fontWeight: FontWeight.bold,
    );

    const subindices = '₀₁₂₃₄₅₆₇₈₉';

    String? simboloActivo;
    String buffer = '';

    void procesarBuffer() {
      if (buffer.isEmpty) return;

      spans.add(
        TextSpan(
          text: buffer,
          style: simboloActivo != null
              ? estilosBloque[simboloActivo]
              : defaultStyle,
        ),
      );
      buffer = '';
    }

    for (int i = 0; i < texto.length; i++) {
      String char = texto[i];

      if (subindices.contains(char)) {
        procesarBuffer();
        spans.add(TextSpan(text: char, style: estiloSubindice));
        continue;
      }

      if (estilosBloque.containsKey(char)) {
        procesarBuffer();
        simboloActivo = (simboloActivo == char) ? null : char;
        continue;
      }

      if (char == '\n') {
        procesarBuffer();
        spans.add(TextSpan(text: '\n', style: defaultStyle));
        continue;
      }

      buffer += char;
    }

    procesarBuffer();
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final versiculos = widget.capitulo['versiculos'];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          /// 🖼️ FONDO
          Positioned.fill(child: Image.asset(widget.imagen, fit: BoxFit.cover)),

          /// 🌑 OVERLAY
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.7)),
          ),

          SafeArea(
            child: Column(
              children: [
                /// 🔝 APPBAR
                Container(
                  height: 60,
                  margin: const EdgeInsets.all(10),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Text(
                          "${widget.capitulo['capitulo']}",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),

                /// 📖 CONTENIDO
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: versiculos.map<Widget>((v) {
                        final texto =
                            "${widget.libro} ${widget.capitulo['capitulo']}:${v['versiculo']} ${v['texto']}";

                        bool esFav = favoritosMap[texto] ?? false;

                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: 14,
                            left: 6,
                            right: 6,
                          ),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(26),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(26),
                              onTap: () => toggle(texto), // 🔥 TODA LA CARD
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: esFav
                                      ? Colors.green.withOpacity(0.12)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(26),
                                  border: esFav
                                      ? Border.all(
                                          color: Colors.green,
                                          width: 1.2,
                                        )
                                      : null,
                                  boxShadow: esFav
                                      ? [
                                          BoxShadow(
                                            color: Colors.green.withOpacity(
                                              0.35,
                                            ),
                                            blurRadius: 12,
                                            spreadRadius: 1,
                                          ),
                                        ]
                                      : [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.3,
                                            ),
                                            blurRadius: 6,
                                          ),
                                        ],
                                ),
                                child: Stack(
                                  children: [
                                    /// 📖 TEXTO
                                    Padding(
                                      padding: const EdgeInsets.only(top: 35),
                                      child: RichText(
                                        textAlign: TextAlign.justify,
                                        text: TextSpan(
                                          style: GoogleFonts.montserrat(
                                            fontSize: 26,
                                            height: 1.4,
                                            color: Colors.white,
                                          ),
                                          children: [
                                            TextSpan(
                                              text: "${v['versiculo']} ",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 22,
                                                color: Colors.green,
                                              ),
                                            ),
                                            ...parseVersiculo(v['texto']),
                                          ],
                                        ),
                                      ),
                                    ),

                                    /// ⭐ FAVORITO (también funcional)
                                    Positioned(
                                      top: 0,
                                      right: 0,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.6),
                                          shape: BoxShape.circle,
                                        ),
                                        child: GestureDetector(
                                          onTap: () => toggle(texto),
                                          child: Icon(
                                            esFav
                                                ? Icons.star
                                                : Icons.star_border,
                                            color: esFav
                                                ? Colors.orange
                                                : Colors.white70,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
