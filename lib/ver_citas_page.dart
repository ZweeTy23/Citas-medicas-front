import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VerCitasPage extends StatelessWidget {
  const VerCitasPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Lista de Citas")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('citas_prueba') // << cambia al nombre real de tu colección
            .orderBy('creadoEn', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Error al cargar las citas"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final citas = snapshot.data!.docs;

          if (citas.isEmpty) {
            return const Center(child: Text("No hay citas guardadas"));
          }

          return ListView.builder(
            itemCount: citas.length,
            itemBuilder: (context, index) {
              final cita = citas[index].data() as Map<String, dynamic>;

              // Fecha (Timestamp)
              DateTime fecha = (cita['fecha'] as Timestamp).toDate();

              // Formateo manual dd/MM/yyyy
              String dia = fecha.day.toString().padLeft(2, '0');
              String mes = fecha.month.toString().padLeft(2, '0');
              String anio = fecha.year.toString();
              String fechaFormateada = "$dia/$mes/$anio";

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(cita['paciente'] ?? "Sin nombre"),
                  subtitle: Text("📅 $fechaFormateada\n${cita['sintoma']}"),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
