import 'package:flutter/material.dart';
import '../services/favoritos_service.dart';
import '../widgets/fondo_global.dart';

class FavoritosScreen extends StatefulWidget {
  @override
  _FavoritosScreenState createState() => _FavoritosScreenState();
}

class _FavoritosScreenState extends State<FavoritosScreen> {
  List<String> favoritos = [];

  @override
  void initState() {
    super.initState();
    cargar();
  }

  void cargar() async {
    favoritos = (await FavoritosService.obtenerFavoritos()).toList();
    setState(() {});
  }

  void borrarUno(String texto) async {
    await FavoritosService.eliminarFavorito(texto);
    cargar();
  }

  void borrarTodos() async {
    await FavoritosService.limpiarFavoritos();
    cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text("Favoritos ❤️"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(icon: Icon(Icons.delete_forever), onPressed: borrarTodos),
        ],
      ),
      body: FondoGlobal(
        child: favoritos.isEmpty
            ? Center(
                child: Text(
                  "No hay favoritos",
                  style: TextStyle(color: Colors.white),
                ),
              )
            : ListView.builder(
                itemCount: favoritos.length,
                itemBuilder: (_, i) {
                  return ListTile(
                    title: Text(
                      favoritos[i],
                      style: TextStyle(color: Colors.white),
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () => borrarUno(favoritos[i]),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
