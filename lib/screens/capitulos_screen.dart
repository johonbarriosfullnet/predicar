import 'package:flutter/material.dart';
import 'package:predicar/models/libro_model.dart.dart';
import 'package:predicar/screens/versversiculos_screen.dart';
import 'package:predicar/widgets/fondo_global.dart';

class CapitulosScreen extends StatelessWidget {
  final LibroModel libro;

  const CapitulosScreen({required this.libro, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FondoGlobal(
        child: SafeArea(
          child: Column(
            children: [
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
                        libro.nombre,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 9,
                    mainAxisSpacing: 9,
                    childAspectRatio: 1,
                  ),
                  itemCount: libro.capitulos.length,
                  itemBuilder: (_, i) {
                    final capitulo = libro.capitulos[i];
                    final imagen =
                        'assets/images/capitulos/${(i + 1).toString().toLowerCase()}.jpg';

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => VersiculosScreen(
                              libro: libro.nombre,
                              capitulo: capitulo,
                              imagen: imagen,
                            ),
                          ),
                        );
                      },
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
                                child: Image.asset(imagen, fit: BoxFit.cover),
                              ),

                              /// 🌑 CAPA OSCURA PARA CONTRASTE
                              Positioned.fill(
                                child: Container(
                                  color: Colors.black.withOpacity(
                                    0.5,
                                  ), // ✅ Más oscuro para mejor legibilidad
                                ),
                              ),

                              /// 📝 TÍTULO DEL CAPÍTULO
                              Positioned(
                                bottom: 8,
                                left: 8,
                                right: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.7),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    capitulo
                                        .titulo, // ✅ Ahora muestra el título
                                    textAlign: TextAlign.center,
                                    maxLines: 3, // ✅ Máximo 3 líneas
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize:
                                          12, // ✅ Más pequeño para que quepa
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontStyle: FontStyle.italic,
                                      height: 1.2,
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
        ),
      ),
    );
  }
}
