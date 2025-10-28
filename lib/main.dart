import 'package:flutter/material.dart';
import 'package:toolbox_app/pages/about.dart';
import 'pages/portada.dart';
import 'pages/genero.dart';
import 'pages/edad.dart';
import 'pages/universidades.dart';
import 'pages/clima.dart';
import 'pages/pokedex.dart';
import 'pages/noticias.dart';

void main() => runApp(const ToolsApp());

class ToolsApp extends StatelessWidget {
  const ToolsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Toolbox App',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: const Color(0xFFF6F8F8),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final List<Widget> _views = const [
    PortadaPage(),
    GeneroPage(),
    EdadPage(),
    UniversidadesPage(),
    ClimaPage(),
    PokemonPage(),
    NoticiasWpPage(),
    AcercaPage()
  ];

  void _onItemSelected(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Toolbox App'), backgroundColor: Colors.teal),
      drawer: AppDrawer(
        selectedIndex: _selectedIndex,
        onItemSelected: _onItemSelected,
      ),
      body: _views[_selectedIndex],
    );
  }
}

class AppDrawer extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const AppDrawer({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  static final List<Map<String, dynamic>> _menuItems = [
    {'title': 'Portada', 'icon': Icons.home},
    {'title': 'Predecir Genero', 'icon': Icons.wc},
    {'title': 'Estimar Edad', 'icon': Icons.cake},
    {'title': 'Universidades', 'icon': Icons.school},
    {'title': 'Clima en RD', 'icon': Icons.cloud},
    {'title': 'Pokedex', 'icon': Icons.catching_pokemon},
    {'title': 'Noticias', 'icon': Icons.rss_feed},
    {'title': 'Acerca de', 'icon': Icons.info},
  ];

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.teal),
            child: Center(
              child: Text(
                'TOOLBOX APP',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          ...List.generate(_menuItems.length, (index) {
            final item = _menuItems[index];
            final selected = selectedIndex == index;
            return ListTile(
              leading: Icon(item['icon'], color: selected ? Colors.teal : Colors.grey[700]),
              title: Text(
                item['title'],
                style: TextStyle(
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  color: selected ? Colors.teal[800] : Colors.black,
                ),
              ),
              selected: selected,
              selectedTileColor: Colors.teal.withOpacity(0.1),
              onTap: () {
                Navigator.pop(context);           
                onItemSelected(index);            
              },
            );
          }),
        ],
      ),
    );
  }
}
