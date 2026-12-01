import 'package:flutter/material.dart';
import '../data/libros.dart';
import '../services/predicas_service.dart';
import 'capitulos_screen.dart';
import 'package:google_fonts/google_fonts.dart';

class LibrosScreen extends StatefulWidget {
  @override
  _LibrosScreenState createState() => _LibrosScreenState();
}

class _LibrosScreenState extends State<LibrosScreen> {
  List filtrados = [];

  void buscar(String texto) {
    filtrados = librosBiblia
        .where((l) => l['nombre']!.toLowerCase().contains(texto.toLowerCase()))
        .toList();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final data = filtrados.isEmpty ? librosBiblia : filtrados;

    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 10),

          /// 🔥 TITULO
          Text(
            "Prédicas de Johon Barrios",
            style: GoogleFonts.courgette(
              fontSize: 26,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),

          /// 🔍 BUSCADOR
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextField(
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Buscar temas...",
                hintStyle: const TextStyle(color: Colors.white70),
                prefixIcon: const Icon(Icons.search, color: Colors.white),
                filled: true,
                fillColor: Colors.white.withOpacity(0.15),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: buscar,
            ),
          ),

          /// 📚 GRID DE LIBROS
          Expanded(
            child: GridView.builder(
              //padding: const EdgeInsets.all(12),
              padding: const EdgeInsets.symmetric(
                horizontal: 28, // 🔥 AQUÍ ESTÁ LA CLAVE
                vertical: 12,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 25,
                mainAxisSpacing: 25,
                childAspectRatio:
                    0.75, // 👈 mejor proporción para imagen + texto
              ),
              itemCount: data.length,
              itemBuilder: (_, i) {
                return GestureDetector(
                  onTap: () async {
                    final libroData = await PredicasService.cargarLibro(
                      data[i]['archivo']!,
                    );

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CapitulosScreen(libro: libroData),
                      ),
                    );
                  },

                  /// 🔥 TARJETA CON IMAGEN + TEXTO
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 6,
                          offset: const Offset(2, 3),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Stack(
                        children: [
                          /// 🖼️ IMAGEN DE FONDO
                          Positioned.fill(
                            child: Image.asset(
                              'assets/images/libros/${data[i]['nombre'].toString().toLowerCase()}.png',
                              fit: BoxFit.cover,
                            ),
                          ),

                          /// 📝 NOMBRE ABAJO
                          Positioned(
                            bottom: 6,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  data[i]['nombre']!,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
