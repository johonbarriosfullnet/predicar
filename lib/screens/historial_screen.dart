import 'package:flutter/material.dart';
import 'package:predicar/services/database_helper.dart';

class HistorialScreen extends StatefulWidget {
  final int predicaId;
  final String nombrePredica;
  const HistorialScreen({required this.predicaId, required this.nombrePredica, Key? key}) : super(key: key);

  @override
  _HistorialScreenState createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  List<Map<String, dynamic>> historial = [];

  @override
  void initState() {
    super.initState();
    cargarHistorial();
  }

  void cargarHistorial() async {
    final data = await DatabaseHelper().obtenerHistorial(widget.predicaId);
    setState(() { historial = data; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text("Historial: ${widget.nombrePredica}"), backgroundColor: Colors.black87),
      body: historial.isEmpty 
        ? const Center(child: Text("Aún no se ha compartido esta prédica.", style: TextStyle(color: Colors.white)))
        : ListView.builder(
            itemCount: historial.length,
            itemBuilder: (_, i) {
              final item = historial[i];
              final fecha = DateTime.parse(item['fecha']);
              return ListTile(
                leading: const Icon(Icons.share, color: Colors.green),
                title: Text(item['lugar'], style: const TextStyle(color: Colors.white)),
                subtitle: Text("${fecha.day}/${fecha.month}/${fecha.year} - ${fecha.hour}:${fecha.minute}", style: const TextStyle(color: Colors.white70)),
              );
            },
          ),
    );
  }
}