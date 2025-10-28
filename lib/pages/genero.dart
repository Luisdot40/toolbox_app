import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class GeneroPage extends StatefulWidget {
  const GeneroPage({super.key});

  @override
  State<GeneroPage> createState() => _GeneroPageState();
}

class _GeneroPageState extends State<GeneroPage> {
  final TextEditingController _controller = TextEditingController();
  String? _genero;
  double? _probabilidad;
  bool _isLoading = false;

  Future<void> _predecirGenero() async {
    final nombre = _controller.text.trim();
    if (nombre.isEmpty) return;

    setState(() {
      _isLoading = true;
      _genero = null;
    });

    final url = Uri.parse('https://api.genderize.io/?name=$nombre');
    final res = await http.get(url);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      setState(() {
        _genero = data['gender'];
        _probabilidad = (data['probability'] ?? 0) * 100;
        _isLoading = false;
      });
    } else {
      setState(() {
        _genero = 'error';
        _isLoading = false;
      });
    }
  }

  Color _getColor() {
    if (_genero == 'male') return Colors.blue.shade200;
    if (_genero == 'female') return Colors.pink.shade200;
    return Colors.grey.shade200;
  }

  IconData _getIcon() {
    if (_genero == 'male') return Icons.male;
    if (_genero == 'female') return Icons.female;
    return Icons.person_outline;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _getColor(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Predicción de Genero',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: _controller,
                decoration: InputDecoration(
                  labelText: 'Escribe un nombre',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: _predecirGenero,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              ElevatedButton.icon(
                icon: const Icon(Icons.analytics),
                label: const Text('Predecir'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _predecirGenero,
              ),
              const SizedBox(height: 30),

              if (_isLoading)
                const CircularProgressIndicator()
              else if (_genero != null)
                Card(
                  elevation: 4,
                  color: Colors.white.withOpacity(0.9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(_getIcon(), size: 60, color: Colors.teal),
                        const SizedBox(height: 10),
                        Text(
                          _genero == 'male'
                              ? 'Género: Masculino 👨'
                              : _genero == 'female'
                                  ? 'Género: Femenino 👩'
                                  : 'Género no identificado',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        if (_probabilidad != null)
                          Text(
                            'Confianza: ${_probabilidad!.toStringAsFixed(1)}%',
                            style: const TextStyle(color: Colors.grey),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
