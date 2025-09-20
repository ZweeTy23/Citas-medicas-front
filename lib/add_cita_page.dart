import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddCitaPage extends StatefulWidget {
  const AddCitaPage({super.key});

  @override
  State<AddCitaPage> createState() => _AddCitaPageState();
}

class _AddCitaPageState extends State<AddCitaPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _pacienteCtrl = TextEditingController();
  final TextEditingController _sintomasCtrl = TextEditingController();
  DateTime? _fechaSeleccionada;

  Future<void> _seleccionarFecha() async {
    DateTime hoy = DateTime.now();
    final DateTime? seleccionada = await showDatePicker(
      context: context,
      initialDate: hoy,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (seleccionada != null) {//hola
      setState(() {
        // Guardamos solo fecha (año, mes, día)
        _fechaSeleccionada = DateTime(
          seleccionada.year,
          seleccionada.month,
          seleccionada.day,
        );
      });
    }
  }

  Future<void> _guardarCita() async {
    if (_formKey.currentState!.validate() && _fechaSeleccionada != null) {
      await FirebaseFirestore.instance.collection('citas_prueba').add({
        'paciente': _pacienteCtrl.text,
        'sintoma': _sintomasCtrl.text,
        'fecha': Timestamp.fromDate(_fechaSeleccionada!),
        'creadoEn': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cita guardada con éxito")),
      );

      Navigator.pop(context); // Regresar
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Selecciona una fecha")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    String fechaTexto = _fechaSeleccionada == null
        ? "No seleccionada"
        : "${_fechaSeleccionada!.day}/${_fechaSeleccionada!.month}/${_fechaSeleccionada!.year}";

    return Scaffold(
      appBar: AppBar(title: const Text("Agendar Cita")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _pacienteCtrl,
                decoration: const InputDecoration(labelText: "Nombre del paciente"),
                validator: (v) => v!.isEmpty ? "Campo requerido" : null,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: Text("Fecha: $fechaTexto")),
                  ElevatedButton(
                    onPressed: _seleccionarFecha,
                    child: const Text("Seleccionar Fecha"),
                  ),
                ],
              ),
              TextFormField(
                controller: _sintomasCtrl,
                decoration: const InputDecoration(labelText: "Síntomas"),
                validator: (v) => v!.isEmpty ? "Campo requerido" : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _guardarCita,
                child: const Text("Guardar Cita"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
