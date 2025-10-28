import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';

class PokemonPage extends StatefulWidget {
  const PokemonPage({super.key});

  @override
  State<PokemonPage> createState() => _PokemonPageState();
}

class _PokemonPageState extends State<PokemonPage> {
  final TextEditingController _controller = TextEditingController(text: 'pikachu');

  bool _loading = false;
  String? _error;

  // Datos del Pokemon
  String? name;
  String? imageUrl;
  int? baseExp;
  List<String> abilities = [];
  String? cryUrl;

  final AudioPlayer _player = AudioPlayer();
  bool _playing = false;

  Future<void> _buscar() async {
    final input = _controller.text.trim().toLowerCase();
    if (input.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
      name = null;
      imageUrl = null;
      baseExp = null;
      abilities = [];
      cryUrl = null;
      _playing = false;
    });

    try {
      final url = Uri.parse('https://pokeapi.co/api/v2/pokemon/$input');
      final res = await http.get(url);

      if (res.statusCode != 200) {
        throw Exception('No encontrado (${res.statusCode})');
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;

      // Imagen 
      String? artwork;
      try {
        artwork = data['sprites']['other']['official-artwork']['front_default'] as String?;
      } catch (_) {}
      final front = (data['sprites']['front_default'] as String?);
      final img = artwork ?? front;

      // Habilidades
      final abs = (data['abilities'] as List)
          .map((e) => (e['ability']['name'] as String))
          .cast<String>()
          .toList();

      String? cry;
      try {
        cry = (data['cries']?['latest'] as String?) ?? (data['cries']?['legacy'] as String?);
      } catch (_) {}

      setState(() {
        name = data['name'] as String?;
        imageUrl = img;
        baseExp = (data['base_experience'] as num?)?.toInt();
        abilities = abs;
        cryUrl = cry;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
        _loading = false;
      });
    }
  }

  Future<void> _playCry() async {
    if (cryUrl == null) return;
    try {
      setState(() => _playing = true);
      await _player.stop();
      await _player.play(UrlSource(cryUrl!));
      _player.onPlayerComplete.listen((_) {
        if (mounted) setState(() => _playing = false);
      });
    } catch (_) {
      if (mounted) setState(() => _playing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo reproducir el sonido')),
      );
    }
  }

  Future<void> _stopCry() async {
    await _player.stop();
    if (mounted) setState(() => _playing = false);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _buscar(); 
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.yellow.shade50,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Pokedex',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _buscar(),
                    decoration: InputDecoration(
                      labelText: 'Nombre del Pokemon',
                      hintText: 'ej: pikachu, charizard, bulbasaur...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _buscar,
                  icon: const Icon(Icons.search),
                  label: const Text('Buscar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            if (_loading)
              const Center(child: Padding(
                padding: EdgeInsets.only(top: 40),
                child: CircularProgressIndicator(),
              )),

            if (_error != null && !_loading)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(_error!, style: TextStyle(color: Colors.red.shade700)),
              ),

            if (_error == null && !_loading && name != null)
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      if (imageUrl != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            imageUrl!,
                            height: 180,
                            fit: BoxFit.contain,
                          ),
                        )
                      else
                        Icon(Icons.catching_pokemon, color: cs.primary, size: 96),

                      const SizedBox(height: 12),
                      Text(
                        (name ?? '').toUpperCase(),
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      if (baseExp != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text('Experiencia base: $baseExp'),
                        ),
                      const SizedBox(height: 12),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: abilities.map((a) {
                          return Chip(
                            label: Text(a),
                            avatar: const Icon(Icons.bolt, size: 18),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            onPressed: (cryUrl != null && !_playing) ? _playCry : null,
                            icon: const Icon(Icons.volume_up),
                            label: const Text('Sonido'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.redAccent,
                              foregroundColor: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton.icon(
                            onPressed: _playing ? _stopCry : null,
                            icon: const Icon(Icons.stop),
                            label: const Text('Detener'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
