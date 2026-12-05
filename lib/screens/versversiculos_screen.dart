import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/favoritos_service.dart';
import '../models/capitulo_model.dart';

class VersiculosScreen extends StatefulWidget {
  final String libro;
  final CapituloModel capitulo;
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
  Map<int, String> textosModificados = {};

  final Map<String, Color> coloresMap = {
    'ε': const Color.fromARGB(255, 251, 155, 11),
    'μ': const Color.fromARGB(255, 14, 194, 20),
    'φ': const Color.fromARGB(255, 243, 37, 37),
    'λ': const Color.fromARGB(255, 211, 19, 245),
    'Ω': Colors.amber,
    '‡': Colors.blue,
    '₵': Colors.pink,
    '₳': Colors.teal,
  };

  @override
  void initState() {
    super.initState();
    cargar();
  }

  void cargar() async {
    final versiculos = widget.capitulo.versiculos;
    final prefs = await SharedPreferences.getInstance();

    for (int i = 0; i < versiculos.length; i++) {
      var v = versiculos[i];
      final texto = "${widget.libro} ${widget.capitulo.titulo}:${v.numero} ${v.texto}";
      favoritosMap[texto] = await FavoritosService.esFavorito(texto);

      String keyMod = "mod_${widget.libro}_${widget.capitulo.titulo}_${v.numero}";
      String? guardado = prefs.getString(keyMod);
      if (guardado != null) {
        textosModificados[i] = guardado;
      }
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

  void _abrirEditor(int index) {
    var v = widget.capitulo.versiculos[index];
    String textoActual = textosModificados[index] ?? v.texto;
    TextEditingController controller = TextEditingController(text: textoActual);

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1A1A1A),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text("Editar versículo", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("Selecciona texto y toca un color", style: TextStyle(color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 10),
                    Container(
                      constraints: const BoxConstraints(maxHeight: 300),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: TextField(
                        controller: controller,
                        maxLines: null,
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: coloresMap.entries.map((entry) {
                        return GestureDetector(
                          onTap: () {
                            String simbolo = entry.key;
                            Color color = entry.value;
                            TextSelection seleccion = controller.selection;
                            
                            if (seleccion.isValid && !seleccion.isCollapsed) {
                              String texto = controller.text;
                              String seleccionado = texto.substring(seleccion.start, seleccion.end);
                              
                              String nuevoTexto = texto.substring(0, seleccion.start) +
                                  simbolo + seleccionado + simbolo +
                                  texto.substring(seleccion.end);
                              
                              controller.text = nuevoTexto;
                              controller.selection = TextSelection.collapsed(offset: seleccion.end + 2);
                              setDialogState(() {});
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Primero selecciona texto"), duration: Duration(seconds: 1)),
                              );
                            }
                          },
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: entry.value.withOpacity(0.2),
                              border: Border.all(color: entry.value, width: 2),
                            ),
                            child: Center(
                              child: Text(
                                entry.key,
                                style: TextStyle(color: entry.value, fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: const Text("Cancelar", style: TextStyle(color: Colors.white54)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  onPressed: () async {
                    String nuevoTexto = controller.text;
                    final prefs = await SharedPreferences.getInstance();
                    String keyMod = "mod_${widget.libro}_${widget.capitulo.titulo}_${v.numero}";
                    await prefs.setString(keyMod, nuevoTexto);
                    
                    setState(() {
                      textosModificados[index] = nuevoTexto;
                    });
                    Navigator.pop(dialogCtx);
                  },
                  child: const Text("Guardar", style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  List<TextSpan> parseVersiculo(String texto) {
    List<TextSpan> spans = [];
    final defaultStyle = const TextStyle(color: Colors.white);
    final TextStyle estiloSubindice = const TextStyle(color: Colors.red, fontWeight: FontWeight.bold);
    const subindices = '₀₁₂₃₄₅₆₇₈₉';
    String? simboloActivo;
    String buffer = '';

    void procesarBuffer() {
      if (buffer.isEmpty) return;
      Color? colorActivo = coloresMap[simboloActivo];
      spans.add(
        TextSpan(
          text: buffer,
          style: colorActivo != null
              ? TextStyle(color: colorActivo, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic)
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
      if (coloresMap.containsKey(char)) {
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
    final versiculos = widget.capitulo.versiculos;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(child: Image.asset(widget.imagen, fit: BoxFit.cover)),
          Positioned.fill(child: Container(color: Colors.black.withOpacity(0.7))),
          SafeArea(
            child: Column(
              children: [
                Container(
                  height: 60,
                  margin: const EdgeInsets.all(10),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(color: Colors.black.withOpacity(0.3), borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    children: [
                      IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
                      Expanded(child: Text("${widget.capitulo.titulo}", textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: versiculos.asMap().entries.map<Widget>((entry) {
                        int index = entry.key;
                        var v = entry.value;
                        String textoParaMostrar = textosModificados[index] ?? v.texto;
                        final textoCompleto = "${widget.libro} ${widget.capitulo.titulo}:${v.numero} $textoParaMostrar";
                        bool esFav = favoritosMap[textoCompleto] ?? false;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14, left: 6, right: 6),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(26),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: esFav ? Colors.green.withOpacity(0.12) : Colors.transparent,
                                borderRadius: BorderRadius.circular(26),
                                border: esFav ? Border.all(color: Colors.green, width: 1.2) : null,
                                boxShadow: esFav
                                    ? [BoxShadow(color: Colors.green.withOpacity(0.35), blurRadius: 12, spreadRadius: 1)]
                                    : [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 6)],
                              ),
                              child: Stack(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 35),
                                    child: RichText(
                                      textAlign: TextAlign.justify,
                                      text: TextSpan(
                                        style: GoogleFonts.montserrat(fontSize: 26, height: 1.4, color: Colors.white),
                                        children: [
                                          TextSpan(text: "${v.numero} ", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.green)),
                                          ...parseVersiculo(textoParaMostrar),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), shape: BoxShape.circle),
                                          child: GestureDetector(
                                            onTap: () => _abrirEditor(index),
                                            child: const Icon(Icons.edit, color: Colors.white70, size: 20),
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), shape: BoxShape.circle),
                                          child: GestureDetector(
                                            onTap: () => toggle(textoCompleto),
                                            child: Icon(esFav ? Icons.star : Icons.star_border, color: esFav ? Colors.orange : Colors.white70, size: 20),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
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