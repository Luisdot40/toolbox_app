import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class UniversidadesPage extends StatefulWidget {
  const UniversidadesPage({super.key});

  @override
  State<UniversidadesPage> createState() => _UniversidadesPageState();
}

class _UniversidadesPageState extends State<UniversidadesPage> {
  final TextEditingController _controller = TextEditingController();
  List<dynamic> _universidades = [];
  bool _loading = false;

  Future<void> _buscarUniversidades() async {
    final pais = _controller.text.trim();
    if (pais.isEmpty) return;

    setState(() {
      _loading = true;
      _universidades = [];
    });

    final url = Uri.parse('http://universities.hipolabs.com/search?country=$pais');
    final res = await http.get(url);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      setState(() {
        _universidades = data;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo obtener la lista de universidades')),
      );
    }
  }

  Future<void> _abrirUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo abrir $url')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo.shade50,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Buscar Universidades',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: _controller,
                decoration: InputDecoration(
                  labelText: 'Nombre del pais',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: _buscarUniversidades,
                  ),
                ),
                onSubmitted: (_) => _buscarUniversidades(),
              ),

              const SizedBox(height: 15),

              ElevatedButton.icon(
                onPressed: _buscarUniversidades,
                icon: const Icon(Icons.school),
                label: const Text('Buscar Universidades'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),

              const SizedBox(height: 20),

              if (_loading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_universidades.isEmpty)
                const Expanded(
                  child: Center(
                    child: Text('No hay resultados. Escribe un pais para comenzar.'),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    itemCount: _universidades.length,
                    itemBuilder: (context, i) {
                      final u = _universidades[i];
                      final nombre = u['name'];
                      final dominio = (u['domains'] as List).join(', ');
                      final web = (u['web_pages'] as List).first;

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 3,
                        child: ListTile(
                          leading: const Icon(Icons.account_balance, color: Colors.indigo),
                          title: Text(nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(dominio),
                          trailing: IconButton(
                            icon: const Icon(Icons.link, color: Colors.indigo),
                            onPressed: () => _abrirUrl(web),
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
