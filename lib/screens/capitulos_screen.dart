import 'package:flutter/material.dart';
import 'package:predicar/screens/versversiculos_screen.dart';
import '../widgets/fondo_global.dart';

class CapitulosScreen extends StatelessWidget {
  final dynamic libro;

  const CapitulosScreen({required this.libro, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final capitulos = libro['capitulos'];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FondoGlobal(
        child: SafeArea(
          child: Column(
            children: [
              /// 🔥 APPBAR PERSONALIZADO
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
                    /// 🔙 BOTÓN ATRÁS
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),

                    /// 📘 TÍTULO DEL LIBRO
                    Expanded(
                      child: Text(
                        libro['libro'],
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

              /// 🔘 GRID DE CAPÍTULOS CON IMAGEN
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 9,
                    mainAxisSpacing: 9,
                    childAspectRatio: 1,
                  ),
                  itemCount: capitulos.length,
                  itemBuilder: (_, i) {
                    final numeroCapitulo = capitulos[i]['capitulo'];
                    final imagen = 'assets/images/capitulos/${numeroCapitulo.toString().toLowerCase()}.jpg';

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => VersiculosScreen(
                              libro: libro['libro'],
                              capitulo: capitulos[i],
                              imagen: imagen, // 👈 NUEVO
                            ),
                          ),
                        );
                      },

                      /// 🔥 CARD CON IMAGEN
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
                                  'assets/images/capitulos/${numeroCapitulo.toString().toLowerCase()}.jpg',
                                  fit: BoxFit.cover,
                                ),
                              ),

                              /// 🌑 CAPA OSCURA PARA CONTRASTE
                              Positioned.fill(
                                child: Container(
                                  color: Colors.black.withOpacity(0.3),
                                ),
                              ),

                              /// 🔢 NÚMERO DEL CAPÍTULO ABAJO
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
                                      "$numeroCapitulo",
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
        ),
      ),
    );
  }
}