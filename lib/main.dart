import 'package:flutter/material.dart';
import 'package:predicar/screens/favoritos_screen.dart';
import 'package:predicar/screens/libros_screen.dart';
import 'package:predicar/widgets/fondo_global.dart';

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
