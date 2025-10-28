import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AcercaPage extends StatelessWidget {
  const AcercaPage({super.key});

  static const String _nombre   = 'Luis Pablo Laureano Montero';
  static const String _matricula = '2017-5551';
  static const String _rol      = 'Desarrollador JR';
  static const String _email    = 'Wandermontero@gmail.com';
  static const String _telefono = '+1 829 684 8019';
  static const String _whatsapp = '18296848019';
  static const String _github   = 'https://github.com/Luisdot40';

  Future<void> _open(Uri uri) async {
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      debugPrint('No se pudo abrir: $uri');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.blueGrey.shade50,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 8),
            Center(
              child: CircleAvatar(
                radius: 64,
                backgroundImage: const AssetImage('assets/images/foto2x2.jpeg'),
                backgroundColor: Colors.transparent,
              ),
            ),
            const SizedBox(height: 16),

            Center(
              child: Column(
                children: [
                  Text(_nombre, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text('Matricula: $_matricula', style: TextStyle(color: cs.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  Text(_rol, style: TextStyle(fontSize: 16)),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: const [
                Chip(label: Text('Flutter')),
                Chip(label: Text('Dart')),
                Chip(label: Text('HTML')),
                Chip(label: Text('UI/UX')),
                Chip(label: Text('CSS')),
                Chip(label: Text('REACT')),
                Chip(label: Text('IONIC')),
                Chip(label: Text('C#')),
              ],
            ),

            const SizedBox(height: 20),

            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Desarrollador apasionado por crear apps limpias, rapidas y utiles. '
                  'Me enfoco en buenas practicas, integracion de APIs y experiencias de usuario claras.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),

            const SizedBox(height: 24),

            Text('Contáctame', textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),

            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _open(Uri.parse('mailto:$_email?subject=Oportunidad%20laboral')),
                  icon: const Icon(Icons.email),
                  label: const Text('Email'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                ),
                OutlinedButton.icon(
                  onPressed: () => _open(Uri.parse('tel:$_telefono')),
                  icon: const Icon(Icons.call),
                  label: const Text('Llamar'),
                ),
                
                OutlinedButton.icon(
                  onPressed: () => _open(Uri.parse(_github)),
                  icon: const Icon(Icons.code),
                  label: const Text('GitHub'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _open(Uri.parse('https://wa.me/$_whatsapp?text=Hola%20Luis%2C%20vi%20tu%20app%20🙂')),
                  icon: const FaIcon(FontAwesomeIcons.whatsapp),
                  label: const Text('WhatsApp'),
                )
              ],
            ),

            const SizedBox(height: 28),

            Center(
              child: Text(
                'Disponible para proyectos y colaboraciones.',
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
