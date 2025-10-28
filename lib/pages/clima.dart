import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ClimaPage extends StatefulWidget {
  const ClimaPage({super.key});

  @override
  State<ClimaPage> createState() => _ClimaPageState();
}

class _ClimaPageState extends State<ClimaPage> {
  bool _loading = false;
  String? _error;

  // Datos actuales
  double? temp;               
  double? feels;              
  int? humidity;              
  double? wind;               
  double? precip;             
  int? code;                  
  bool? isDay;                
  double? tmax;               
  double? tmin;               
  String? dateStr;            

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  Future<void> _fetchWeather() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    // Coordenadas de Santo Domingo
    const lat = 18.4861;
    const lon = -69.9312;

    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$lat&longitude=$lon'
      '&current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,precipitation,weather_code,wind_speed_10m'
      '&daily=temperature_2m_max,temperature_2m_min'
      '&timezone=America%2FSanto_Domingo',
    );

    try {
      final res = await http.get(url);
      if (res.statusCode != 200) {
        throw Exception('HTTP ${res.statusCode}');
      }
      final data = jsonDecode(res.body);

      final current = data['current'] as Map<String, dynamic>;
      final daily   = data['daily'] as Map<String, dynamic>;

      setState(() {
        temp     = (current['temperature_2m'] as num?)?.toDouble();
        feels    = (current['apparent_temperature'] as num?)?.toDouble();
        humidity = (current['relative_humidity_2m'] as num?)?.toInt();
        wind     = (current['wind_speed_10m'] as num?)?.toDouble();
        precip   = (current['precipitation'] as num?)?.toDouble();
        code     = (current['weather_code'] as num?)?.toInt();
        isDay    = (current['is_day'] as num?) == 1;

        final dates = (daily['time'] as List).cast<String>();
        final tmaxs = (daily['temperature_2m_max'] as List).cast<num>();
        final tmins = (daily['temperature_2m_min'] as List).cast<num>();

        if (dates.isNotEmpty) {
          dateStr = dates.first;
          tmax = tmaxs.first.toDouble();
          tmin = tmins.first.toDouble();
        }

        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'No se pudo obtener el clima. $e';
        _loading = false;
      });
    }
  }

  String _desc(int? code) {
    if (code == null) return 'Sin datos';
    if (code == 0) return 'Cielo despejado';
    if ([1, 2, 3].contains(code)) return 'Parcialmente nublado';
    if ([45, 48].contains(code)) return 'Niebla';
    if ([51, 53, 55].contains(code)) return 'Llovizna';
    if ([56, 57].contains(code)) return 'Llovizna helada';
    if ([61, 63, 65].contains(code)) return 'Lluvia';
    if ([66, 67].contains(code)) return 'Lluvia helada';
    if ([71, 73, 75, 77].contains(code)) return 'Nieve';
    if ([80, 81, 82].contains(code)) return 'Chubascos';
    if ([85, 86].contains(code)) return 'Chubascos de nieve';
    if (code == 95) return 'Tormenta';
    if ([96, 99].contains(code)) return 'Tormenta con granizo';
    return 'Condición desconocida';
  }

  IconData _icon(int? code, bool? isDay) {
    final day = (isDay ?? true);
    if (code == null) return Icons.help_outline;
    if (code == 0) return day ? Icons.wb_sunny : Icons.nightlight_round;
    if ([1, 2, 3].contains(code)) return Icons.cloud;
    if ([45, 48].contains(code)) return Icons.blur_on;
    if ([51, 53, 55, 61, 63, 65, 80, 81, 82].contains(code)) return Icons.umbrella;
    if ([66, 67].contains(code)) return Icons.ac_unit;
    if ([71, 73, 75, 77, 85, 86].contains(code)) return Icons.ac_unit;
    if ([95, 96, 99].contains(code)) return Icons.thunderstorm;
    return Icons.wb_cloudy;
    }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchWeather,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Clima en Santo Domingo',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              if (dateStr != null)
                Text(
                  'Fecha: $dateStr',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: cs.onSurfaceVariant),
                ),
              const SizedBox(height: 16),

              if (_loading)
                const Center(child: Padding(
                  padding: EdgeInsets.only(top: 40.0),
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

              if (_error == null && !_loading && temp != null)
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Icon(_icon(code, isDay), size: 64, color: Colors.teal),
                        const SizedBox(height: 8),
                        Text(
                          _desc(code),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 20,
                          runSpacing: 12,
                          children: [
                            _kv('Temp', '${temp!.toStringAsFixed(1)} °C'),
                            _kv('Sensacion', '${(feels ?? temp)!.toStringAsFixed(1)} °C'),
                            _kv('Humedad', '${humidity ?? 0} %'),
                            _kv('Viento', '${(wind ?? 0).toStringAsFixed(0)} km/h'),
                            _kv('Precip.', '${(precip ?? 0).toStringAsFixed(1)} mm'),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (tmax != null && tmin != null)
                          Text('Max ${tmax!.toStringAsFixed(1)}°  ·  Min ${tmin!.toStringAsFixed(1)}°'),
                        const SizedBox(height: 12),
                        TextButton.icon(
                          onPressed: _fetchWeather,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Actualizar'),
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

  Widget _kv(String k, String v) {
    return Column(
      children: [
        Text(k, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(v, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
