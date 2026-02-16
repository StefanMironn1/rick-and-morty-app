import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';

import 'package:rick_and_morty_vassigment/services/api_service.dart';
import 'character_details.dart';

class HomePageCharacterTiles extends StatefulWidget {
  const HomePageCharacterTiles({super.key});

  @override
  State<HomePageCharacterTiles> createState() => _HomePageCharacterTilesState();
}

class _HomePageCharacterTilesState extends State<HomePageCharacterTiles> {
  List<Map<String, dynamic>> _characters = [];
  final _controller = ScrollController();

  bool _hasNext = true;
  bool _loadingMore = false;
  bool _loading = false;
  int _page = 1;
  String? _error;


  final Map<int, String> _firstSeenCache = {};

  @override
  void initState() {
    super.initState();
    _loadCharacters();
    _controller.addListener(() {
      if (_controller.position.pixels >=
          _controller.position.maxScrollExtent - 300) {
        _loadCharacters(loadMore: true);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadCharacters({bool loadMore = false}) async {
    if (loadMore) {
      if (_loadingMore || !_hasNext) return;
      setState(() => _loadingMore = true);
    } else {
      setState(() {
        _loading = true;
        _error = null;
        _page = 1;
        _hasNext = true;
        _characters = [];
      });
    }

    try {
      final data = await ApiService.fetchCharacters(page: _page);
      final results = (data['results'] as List).cast<Map<String, dynamic>>();

      final info = data['info'] as Map<String, dynamic>;
      final next = info['next'];


       // await Future.delayed(const Duration(milliseconds: 400));

      setState(() {
        _characters.addAll(results);
        _hasNext = next != null;
        _page += 1;
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  Future<String> _getFirstSeenEpisodeName(Map<String, dynamic> c) async {
    final id = c['id'] as int? ?? 0;
    if (id == 0) return 'Unknown';


    final cached = _firstSeenCache[id];
    if (cached != null) return cached;

    final episodes = (c['episode'] as List?)?.cast<String>() ?? [];
    if (episodes.isEmpty) return 'Unknown';

    final epUrl = episodes.first;

    try {
      final epData = await ApiService.fetchEpisodeByUrl(epUrl);
      final name = (epData['name'] as String?) ?? 'Unknown';

      _firstSeenCache[id] = name;
      return name;
    } catch (_) {
      return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF272b33), Color(0xFF272b34)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              children: [
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF272b34),
                        Color(0xFF000000),
                        Color(0xFF000000),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(40),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 10),
                      Text(
                        "Rick & Morty",
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 27,
                        ),
                      ),
                      const Spacer(),
                      Image.asset(
                        'assets/images/rick_morty_logo.jpg',
                        height: 60,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),


                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (_loading) {
                        return Center(
                          child: Lottie.asset(
                            'assets/loading_lotties/loading.json',
                            height: 300,
                            width: 300,
                            fit: BoxFit.cover,
                          ),
                        );
                      }

                      if (_error != null) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Colors.redAccent,
                                size: 60,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Something went wrong',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                child: Text(
                                  _error!,
                                  style: const TextStyle(color: Colors.white70),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: () {
                                  _loadCharacters();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF00B5CC),
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                ),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        );
                      }


                      return RefreshIndicator(
                        onRefresh: () async {
                          await _loadCharacters();
                        },

                        child: ListView.builder(
                          controller: _controller,
                          itemCount: _characters.length + (_loadingMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (_loadingMore && index == _characters.length) {
                              return const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(child: CircularProgressIndicator()),
                              );
                            }

                            final c = _characters[index];

                            final id = c['id'] as int? ?? 0;
                            final name = c['name'] as String? ?? 'Unknown';
                            final status = c['status'] as String? ?? '';
                            final imageUrl = c['image'] as String? ?? '';

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          CharacterDetails(id: id),
                                    ),
                                  );
                                },
                                child: Container(
                                  height: 190,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF3C3E44),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(16),
                                          bottomLeft: Radius.circular(16),
                                        ),
                                        child: Image.network(
                                          imageUrl,
                                          width: 120,
                                          height: double.infinity,
                                          fit: BoxFit.cover,

                                          loadingBuilder: (context, child, progress) {
                                            if (progress == null) return child;
                                            return const SizedBox(
                                              width: 120,
                                              child: Center(
                                                child: CircularProgressIndicator(strokeWidth: 2),
                                              ),
                                            );
                                          },

                                          errorBuilder: (context, error, stackTrace) {
                                            return const SizedBox(
                                              width: 120,
                                              child: Center(
                                                child: Icon(Icons.broken_image, color: Colors.white54),
                                              ),
                                            );
                                          },
                                        ),

                                      ),
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                            MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: GoogleFonts.poppins(
                                                  color: Colors.white,
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Row(
                                                children: [
                                                  Container(
                                                    width: 8,
                                                    height: 8,
                                                    decoration: BoxDecoration(
                                                      color: status == 'Alive'
                                                          ? Colors.green
                                                          : status == 'Dead'
                                                          ? Colors.red
                                                          : Colors.grey,
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    '$status - ${c['species'] ?? ''}',
                                                    style: GoogleFonts.poppins(
                                                      color: Colors.white70,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 12),
                                              Text(
                                                'Last known location:',
                                                style: GoogleFonts.poppins(
                                                  color: Colors.grey[400],
                                                  fontSize: 12,
                                                ),
                                              ),
                                              Text(
                                                (c['location']?['name']
                                                as String?) ??
                                                    '',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: GoogleFonts.poppins(
                                                  color: Colors.white,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                'First seen in:',
                                                style: GoogleFonts.poppins(
                                                  color: Colors.grey[400],
                                                  fontSize: 12,
                                                ),
                                              ),


                                              FutureBuilder<String>(
                                                future: _getFirstSeenEpisodeName(
                                                    c),
                                                builder: (context, snapshot) {
                                                  if (snapshot
                                                      .connectionState ==
                                                      ConnectionState.waiting) {
                                                    return Text(
                                                      'Loading...',
                                                      maxLines: 1,
                                                      overflow:
                                                      TextOverflow.ellipsis,
                                                      style: GoogleFonts.poppins(
                                                        color: Colors.white,
                                                      ),
                                                    );
                                                  }
                                                  return Text(
                                                    snapshot.data ?? 'Unknown',
                                                    maxLines: 1,
                                                    overflow:
                                                    TextOverflow.ellipsis,
                                                    style: GoogleFonts.poppins(
                                                      color: Colors.white,
                                                    ),
                                                  );
                                                },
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
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
