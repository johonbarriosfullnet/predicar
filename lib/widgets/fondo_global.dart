import 'package:flutter/material.dart';

class FondoGlobal extends StatelessWidget {
  final Widget child;

  const FondoGlobal({required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        /// 🖼️ IMAGEN DE FONDO
        Positioned.fill(
          child: Image.asset("assets/images/fondo2.jpg", fit: BoxFit.cover),
        ),

        /// 🌑 OVERLAY OSCURO
        Positioned.fill(child: Container(color: Colors.black.withOpacity(0.7))),

        /// 📱 CONTENIDO
        child,
      ],
    );
  }
}
