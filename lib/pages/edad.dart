import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class EdadPage extends StatefulWidget {
  const EdadPage({super.key});

  @override
  State<EdadPage> createState() => _EstimarEdadPageState();
}

class _EstimarEdadPageState extends State<EdadPage> {
  final TextEditingController _nameCtrl = TextEditingController();
  int? _edad;
  String? _categoria;
  String? _imagen;

  Future<void> _calcularEdad() async {
    final nombre = _nameCtrl.text.trim();
    if (nombre.isEmpty) return;

    final url = Uri.parse('https://api.agify.io/?name=$nombre');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final edad = data['age'] ?? 0;

      String categoria;
      String imagen;

      if (edad < 18) {
        categoria = 'Joven';
        imagen = 'assets/images/edad/joven.jpg';
      } else if (edad < 60) {
        categoria = 'Adulto';
        imagen = 'assets/images/edad/adulto.jpg';
      } else {
        categoria = 'Anciano';
        imagen = 'assets/images/edad/anciano.jpg';
      }

      setState(() {
        _edad = edad;
        _categoria = categoria;
        _imagen = imagen;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Estimar Edad',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                TextField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Escribe un nombre',                    
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                ElevatedButton.icon(
                  onPressed: _calcularEdad,
                  icon: const Icon(Icons.calculate),
                  label: const Text('Calcular'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 12,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                if (_edad != null) ...[
                  Text(
                    'Edad estimada: $_edad años',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Categoria: $_categoria',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_imagen != null)
                    Image.asset(
                      _imagen!,
                      height: 160,
                      fit: BoxFit.cover,
                    ),
                ] else
                  const Text(
                    'Escribe un nombre y presiona Calcular.',
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
