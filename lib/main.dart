import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:predicar/screens/favoritos_screen.dart';
import 'package:predicar/screens/libros_screen.dart';
import 'package:predicar/services/database_helper.dart';
import 'package:predicar/widgets/fondo_global.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  runApp(BibliaApp());
}

class BibliaApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'prédicas de Johon',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int index = 0;

  final screens = [LibrosScreen(), FavoritosScreen()];

  initState() {
    super.initState();
    Future<void> migrarDatosIniciales() async {
      final db = await DatabaseHelper().database;

      // Verificar si ya hay datos
      final count = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM predicas'),
      );
      if (count! > 0) return; // Ya está migrado, no hacer nada

      // Leer tus JSONs actuales (ejemplo con salvación.json)
      final data = await rootBundle.loadString(
        'assets/predicas/salvación.json',
      );
      final json = jsonDecode(data);

      // Insertar Prédica
      int predicaId = await db.insert('predicas', {
        'nombre': json['libro'],
        'archivo_original': 'salvación.json',
      });

      // Insertar Capítulos y Versículos
      for (var cap in json['capitulos']) {
        int capId = await db.insert('capitulos', {
          'predica_id': predicaId,
          'titulo': cap['capitulo'],
        });

        for (var ver in cap['versiculos']) {
          await db.insert('versiculos', {
            'capitulo_id': capId,
            'numero': ver['versiculo'],
            'texto': ver['texto'], // El texto original
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,

      body: FondoGlobal(child: screens[index]),

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black.withOpacity(0.3),
        elevation: 0,
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: "Biblia"),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: "Favoritos",
          ),
        ],
      ),
    );
  }
}
