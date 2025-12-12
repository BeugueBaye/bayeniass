import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:provider/provider.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeNotifier()),
        ChangeNotifierProvider(create: (_) => LanguageNotifier()),
      ],
      child: const BayeNiassApp(),
    ),
  );
}

/* ---------------- Theme Notifier ---------------- */
class ThemeNotifier extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.light;
  ThemeMode get mode => _mode;
  void toggle() {
    _mode = _mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }
}

/* ---------------- Language Notifier ---------------- */
class LanguageNotifier extends ChangeNotifier {
  String _lang = 'fr';
  String get lang => _lang;
  void toggle() {
    _lang = _lang == 'fr' ? 'ar' : 'fr';
    notifyListeners();
  }
  bool get isArabic => _lang == 'ar';
}

/* ---------------- App ---------------- */
class BayeNiassApp extends StatelessWidget {
  const BayeNiassApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeNotifier = Provider.of<ThemeNotifier>(context);
    final langNotifier = Provider.of<LanguageNotifier>(context);

    return MaterialApp(
      title: "BAYE NIASS",
      debugShowCheckedModeBanner: false,
      themeMode: themeNotifier.mode,
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.grey.shade50,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 1,
        ),
        cardColor: Colors.white,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 1,
        ),
        cardColor: Colors.grey.shade900,
      ),
      home: Directionality(
        textDirection: langNotifier.isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: const SplashScreen(),
      ),
    );
  }
}

/* ---------------- SplashScreen ---------------- */
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    );
    _scaleAnim = Tween<double>(begin: 0.7, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _controller.repeat(reverse: true);

    Timer(const Duration(milliseconds: 2500), () {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const HomePage(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Opacity(
              opacity: _fadeAnim.value,
              child: Transform.scale(scale: _scaleAnim.value, child: child),
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/splash.png',
                width: 180,
                height: 180,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 12),
              Text(
                "RECUEIL DE POÈMES",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade700,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "مجمع القصائد",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.green.shade700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ---------------- Models ---------------- */
class Verse {
  final String text;
  final String translation;
  final String textAr;
  final String translationAr;
  final String? audio;

  Verse({
    required this.text,
    required this.translation,
    required this.textAr,
    required this.translationAr,
    this.audio,
  });

  factory Verse.fromJson(Map<String, dynamic> json) => Verse(
    text: json['text'] ?? '',
    translation: json['translation'] ?? '',
    textAr: json['textAr'] ?? '',
    translationAr: json['translationAr'] ?? '',
    audio: json['audio'],
  );
}

class Poem {
  final int id;
  final String title;
  final String excerpt;
  final String titleAr;
  final String excerptAr;
  final String image;
  final String? author;
  final String? authorAr;
  final List<Verse> verses;

  Poem({
    required this.id,
    required this.title,
    required this.excerpt,
    required this.titleAr,
    required this.excerptAr,
    required this.image,
    this.author,
    this.authorAr,
    required this.verses,
  });

  factory Poem.fromJson(Map<String, dynamic> json) => Poem(
    id: json['id'],
    title: json['title'] ?? '',
    excerpt: json['excerpt'] ?? '',
    titleAr: json['titleAr'] ?? '',
    excerptAr: json['excerptAr'] ?? '',
    image: json['image'] ?? 'assets/images/default.png',
    author: json['author'],
    authorAr: json['authorAr'],
    verses: (json['verses'] as List).map((v) => Verse.fromJson(v)).toList(),
  );
}

/* ---------------- HomePage ---------------- */
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Poem>> _poemsFuture;

  @override
  void initState() {
    super.initState();
    _poemsFuture = _loadPoems();
  }

  Future<List<Poem>> _loadPoems() async {
    final data = await rootBundle.loadString('assets/data/poemes.json');
    final List list = json.decode(data);
    return list.map((e) => Poem.fromJson(e)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageNotifier>(context);

    return Directionality(
      textDirection: lang.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(lang.isArabic ? "القصائد" : "BAYE NIASS"),
          actions: [
            Consumer<ThemeNotifier>(builder: (context, tn, _) {
              return IconButton(
                icon: Icon(tn.mode == ThemeMode.light
                    ? Icons.dark_mode
                    : Icons.light_mode),
                tooltip: 'Changer le thème',
                onPressed: tn.toggle,
              );
            }),
            Consumer<LanguageNotifier>(builder: (context, ln, _) {
              return IconButton(
                icon: const Icon(Icons.language),
                tooltip: 'Changer la langue',
                onPressed: ln.toggle,
              );
            }),
          ],
        ),
        body: FutureBuilder<List<Poem>>(
          future: _poemsFuture,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snap.hasData || snap.data!.isEmpty) {
              return const Center(child: Text('Aucun poème trouvé.'));
            }
            final poems = snap.data!;
            return GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.7,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12),
              itemCount: poems.length,
              itemBuilder: (context, index) {
                final p = poems[index];
                return InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => DetailPage(poem: p)));
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    elevation: 8,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          height: 90,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.green.shade200.withOpacity(0.85),
                                Colors.teal.shade100.withOpacity(0.85),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(20),
                                topRight: Radius.circular(20)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                lang.isArabic ? p.titleAr : p.title,
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                lang.isArabic ? p.excerptAr : p.excerpt,
                                style: const TextStyle(
                                    fontSize: 14, color: Colors.black87),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.only(
                                bottomLeft: Radius.circular(20),
                                bottomRight: Radius.circular(20),
                              ),
                              image: DecorationImage(
                                image: AssetImage(p.image),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.green.shade50.withOpacity(0.85),
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(20),
                              bottomRight: Radius.circular(20),
                            ),
                          ),
                          child: Text(
                            lang.isArabic ? p.authorAr ?? 'المؤلف' : p.author ?? 'Auteur',
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/* ---------------- DetailPage ---------------- */
class DetailPage extends StatefulWidget {
  final Poem poem;
  const DetailPage({super.key, required this.poem});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final AudioPlayer _player = AudioPlayer();
  final ScrollController _scrollController = ScrollController();
  bool _isPlaying = false;
  int? _currentVerseIndex;
  int _sequenceId = 0;
  final Map<int, GlobalKey> _blockKeys = {};

  @override
  void dispose() {
    _player.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _playSequence(int startIndex) async {
    if (!mounted) return;
    final int myId = ++_sequenceId;
    setState(() => _isPlaying = true);
    final verses = widget.poem.verses;

    for (int i = startIndex; i < verses.length; i++) {
      if (!mounted || myId != _sequenceId || !_isPlaying) break;
      final v = verses[i];
      if (v.audio != null) {
        try {
          await _player.stop();
          await _player.play(AssetSource('audio/${v.audio!}'));
          if (!mounted || myId != _sequenceId) break;
          setState(() => _currentVerseIndex = i);
          _scrollToBlock(i ~/ 2, alignTop: true);
          await _player.onPlayerComplete.first;
        } catch (_) {}
      } else {
        setState(() => _currentVerseIndex = i);
        _scrollToBlock(i ~/ 2, alignTop: true);
        await Future.delayed(const Duration(milliseconds: 150));
      }
    }

    if (mounted && myId == _sequenceId) {
      setState(() {
        _isPlaying = false;
        _currentVerseIndex = null;
      });
    }
  }

  Future<void> _startFromVerse(int index) async {
    await _player.stop();
    await _playSequence(index);
  }

  void _scrollToBlock(int blockIndex, {bool alignTop = false}) {
    final key = _blockKeys.putIfAbsent(blockIndex, () => GlobalKey());
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
      alignment: alignTop ? 0.0 : 0.5,
    );
  }

  Future<void> _playAll() async => _startFromVerse(0);

  @override
  Widget build(BuildContext context) {
    final verses = widget.poem.verses;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lang = Provider.of<LanguageNotifier>(context);

    return Directionality(
      textDirection: lang.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(lang.isArabic ? widget.poem.titleAr : widget.poem.title),
          actions: [
            Consumer<ThemeNotifier>(builder: (context, tn, _) {
              return IconButton(
                icon: Icon(tn.mode == ThemeMode.light
                    ? Icons.dark_mode
                    : Icons.light_mode),
                tooltip: 'Changer le thème',
                onPressed: tn.toggle,
              );
            }),
            Consumer<LanguageNotifier>(builder: (context, ln, _) {
              return IconButton(
                icon: const Icon(Icons.language),
                tooltip: 'Changer la langue',
                onPressed: ln.toggle,
              );
            }),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: ListView(
            controller: _scrollController,
            children: [
              ...List.generate((verses.length / 2).ceil(), (blockIndex) {
                final i = blockIndex * 2;
                final first = verses[i];
                final second = (i + 1 < verses.length) ? verses[i + 1] : null;
                final isCurrentBlock = _currentVerseIndex == i ||
                    (second != null && _currentVerseIndex == i + 1);
                final key = _blockKeys.putIfAbsent(blockIndex, () => GlobalKey());

                return Container(
                  key: key,
                  child: InkWell(
                    onTap: () async => _startFromVerse(i),
                    borderRadius: BorderRadius.circular(12),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isCurrentBlock
                            ? (isDark
                            ? Colors.blueGrey.shade700
                            : Colors.blueGrey.shade100)
                            : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 6,
                              offset: const Offset(0, 4))
                        ],
                        border: Border.all(
                            color: isCurrentBlock
                                ? Colors.blueGrey
                                : (isDark
                                ? Colors.grey.shade800
                                : Colors.grey.shade300)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(lang.isArabic ? first.textAr : first.text,
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.color)),
                          const SizedBox(height: 6),
                          Text(lang.isArabic ? first.translationAr : first.translation,
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.color)),
                          if (second != null) ...[
                            const Divider(height: 18),
                            Text(lang.isArabic ? second.textAr : second.text,
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.color)),
                            const SizedBox(height: 6),
                            Text(lang.isArabic ? second.translationAr : second.translation,
                                style: TextStyle(
                                    fontSize: 14,
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.color)),
                          ]
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 80),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            if (_isPlaying) {
              await _player.pause();
              setState(() => _isPlaying = false);
            } else {
              if (_currentVerseIndex != null) {
                await _player.resume();
                setState(() => _isPlaying = true);
              } else {
                await _playAll();
              }
            }
          },
          icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
          label: Text(_isPlaying
              ? (lang.isArabic ? 'إيقاف مؤقت' : 'Pause')
              : (lang.isArabic ? 'تشغيل الكل' : 'Lire')),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }
}
