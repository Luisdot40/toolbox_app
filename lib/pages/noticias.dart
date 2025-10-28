import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class NoticiasWpPage extends StatefulWidget {
  const NoticiasWpPage({super.key});

  @override
  State<NoticiasWpPage> createState() => _NoticiasWpPageState();
}

class _NoticiasWpPageState extends State<NoticiasWpPage> {
  static const String baseUrl = 'https://techcrunch.com';

  bool _loading = false;
  String? _error;

  String? siteName;
  String? siteIconUrl;

  List<_WpPost> posts = [];

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
      posts = [];
      siteName = null;
      siteIconUrl = null;
    });

    try {
      final idxRes = await http.get(Uri.parse('$baseUrl/wp-json'));
      if (idxRes.statusCode != 200) {
        throw Exception(
          'No se pudo leer $baseUrl/wp-json (HTTP ${idxRes.statusCode})',
        );
      }
      final idx = jsonDecode(idxRes.body) as Map<String, dynamic>;
      siteName = idx['name'] as String?;
      siteIconUrl = idx['site_icon_url'] as String?;

      final postsRes = await http.get(
        Uri.parse(
          '$baseUrl/wp-json/wp/v2/posts?per_page=3&_fields=title,excerpt,link',
        ),
      );
      if (postsRes.statusCode != 200) {
        throw Exception(
          'No se pudo leer /wp-json/wp/v2/posts (HTTP ${postsRes.statusCode})',
        );
      }
      final list = jsonDecode(postsRes.body) as List<dynamic>;
      posts = list.map((e) {
        final m = e as Map<String, dynamic>;
        final title = (m['title']?['rendered'] ?? '').toString();
        final excerpt = (m['excerpt']?['rendered'] ?? '').toString();
        final link = (m['link'] ?? '').toString();
        return _WpPost(
          title: _stripHtml(title),
          excerpt: _stripHtml(excerpt),
          link: link,
        );
      }).toList();
    } catch (e) {
      _error = 'Error: $e';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  static String _stripHtml(String html) {
    final t = html.replaceAll(RegExp(r'<[^>]+>'), '');
    return t
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#8217;', '’')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .trim();
  }

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('No se pudo abrir $url')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetch,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Noticias TechCrunch',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              if (_loading)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: Center(child: CircularProgressIndicator()),
                ),

              if (_error != null && !_loading)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _error!,
                    style: TextStyle(color: Colors.red.shade700),
                  ),
                ),

              if (_error == null && !_loading)
                Column(
                  children: [
                    if (siteIconUrl != null)
                      CircleAvatar(
                        radius: 32,
                        backgroundImage: NetworkImage(siteIconUrl!),
                        backgroundColor: Colors.transparent,
                      ),
                    const SizedBox(height: 8),
                    Text(
                      siteName ?? 'TechCrunch',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

              const SizedBox(height: 16),

              if (_error == null && !_loading && posts.isNotEmpty)
                ...posts.map(
                  (p) => Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            p.excerpt,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: cs.onSurfaceVariant),
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () => _open(p.link),
                              icon: const Icon(Icons.open_in_new),
                              label: const Text('Visitar noticia'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (_error == null && !_loading && posts.isEmpty)
                const Text('Sin publicaciones disponibles.'),
            ],
          ),
        ),
      ),
    );
  }
}

class _WpPost {
  final String title;
  final String excerpt;
  final String link;
  _WpPost({required this.title, required this.excerpt, required this.link});
}
