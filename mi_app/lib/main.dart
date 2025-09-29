import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:carousel_slider/carousel_slider.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const CarlitosTravelApp());
}

class CarlitosTravelApp extends StatelessWidget {
  const CarlitosTravelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Carlitos Travel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00C2C7),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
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
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey _aboutKey = GlobalKey();

  final List<String> _heroImages = const [
    'assets/images/hero/hero_1.JPEG',
    'assets/images/hero/hero_2.JPEG',
    'assets/images/hero/hero_3.JPEG',
    'assets/images/hero/hero_4.JPEG',
    'assets/images/hero/hero_5.JPEG',
    'assets/images/hero/hero_6.JPEG',
    'assets/images/hero/hero_7.JPEG',
    'assets/images/hero/hero_8.JPEG',
    'assets/images/hero/hero_9.JPEG',
  ];

  final List<_Destination> _destinations = const [
    _Destination(
      'Tokio',
      'Cultura y tecnología',
      'assets/images/destinations/tokyo.jpg',
    ),
    _Destination(
      'París',
      'Romanticismo y arte',
      'assets/images/destinations/paris.jpg',
    ),
  ];

  late Future<List<String>> _tripImagesFuture;

  @override
  void initState() {
    super.initState();
    _tripImagesFuture = _loadTripImages();
  }

  Future<List<String>> _loadTripImages() async {
    final manifestContent = await rootBundle.loadString('AssetManifest.json');
    final Map<String, dynamic> manifestMap = json.decode(manifestContent);
    final tripPaths =
        manifestMap.keys
            .where((path) => path.startsWith('assets/images/trips/'))
            .where(
              (path) =>
                  path.endsWith('.jpg') ||
                  path.endsWith('.png') ||
                  path.endsWith('.jpeg'),
            )
            .toList()
          ..sort();
    return tripPaths;
  }

  void _scrollToAbout() {
    Scrollable.ensureVisible(
      _aboutKey.currentContext!,
      duration: const Duration(seconds: 1),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: Image.asset('assets/logo/logo.jpg', height: 40),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Carlitos Travel",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.request_quote),
              title: const Text('Cotizaciones'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('Sobre nosotros'),
              onTap: () {
                Navigator.pop(context);
                _scrollToAbout();
              },
            ),
            ListTile(
              leading: const Icon(Icons.flight_takeoff),
              title: const Text('Nuestros viajes'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.contact_mail),
              title: const Text('Contáctanos'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            pinned: true, // AppBar siempre visible
            snap: false,
            leading: IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
            title: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.transparent,
                  child: Image.asset('assets/logo/logo.jpg', height: 22),
                ),
                const SizedBox(width: 8),
                const Text('Carlitos Travel'),
              ],
            ),
            actions: [
              IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: _HeroCarousel(images: _heroImages),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Destinos destacados',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text('Ver todos', style: TextStyle(color: Colors.blue)),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 210,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) =>
                    _DestinationCard(dest: _destinations[index]),
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemCount: _destinations.length,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: const Text(
                'Mis viajes por el mundo',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: FutureBuilder<List<String>>(
                future: _tripImagesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snapshot.hasError) {
                    return const Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Text(
                        'No se pudieron cargar las fotos. Revisa tus assets.',
                      ),
                    );
                  }
                  final paths = snapshot.data ?? [];
                  if (paths.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Text(
                        'Añade tus fotos a assets/images/trips/ y reinicia en modo debug.',
                      ),
                    );
                  }
                  return _TripsGrid(paths: paths);
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            key: _aboutKey,
            child: const AboutCarlosResponsiveSection(),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.explore),
        label: const Text('Explora el mundo'),
      ),
    );
  }
}

// ------------------ COMPONENTES ------------------

class _HeroCarousel extends StatefulWidget {
  final List<String> images;
  const _HeroCarousel({required this.images});

  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final sliderHeight = isMobile
        ? MediaQuery.of(context).size.height * 0.45
        : 240.0;

    return Column(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(24),
            bottomRight: Radius.circular(24),
          ),
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              CarouselSlider(
                items: widget.images.map((path) {
                  return Builder(
                    builder: (context) => Stack(
                      fit: StackFit.expand,
                      children: [
                        SizedBox(
                          height: sliderHeight,
                          child: Image.asset(
                            path,
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withOpacity(0.0),
                                Colors.black.withOpacity(0.55),
                              ],
                            ),
                          ),
                        ),
                        const Positioned(
                          left: 16,
                          right: 16,
                          bottom: 28,
                          child: Text(
                            'Descubre el mundo con Carlitos Travel',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                options: CarouselOptions(
                  height: sliderHeight,
                  viewportFraction: 1,
                  autoPlay: true,
                  autoPlayInterval: const Duration(seconds: 5),
                  onPageChanged: (i, _) => setState(() => _index = i),
                ),
              ),
              Positioned(
                bottom: 8,
                child: Row(
                  children: List.generate(widget.images.length, (i) {
                    return Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 3,
                        vertical: 8,
                      ),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == _index ? Colors.white : Colors.white38,
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DestinationCard extends StatelessWidget {
  final _Destination dest;
  const _DestinationCard({required this.dest});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {},
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Image.asset(
                  dest.imagePath,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dest.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dest.subtitle,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TripsGrid extends StatelessWidget {
  final List<String> paths;
  const _TripsGrid({required this.paths});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1,
      ),
      itemCount: paths.length,
      itemBuilder: (context, i) {
        final path = paths[i];
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(path, fit: BoxFit.cover),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.fullscreen,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Destination {
  final String title;
  final String subtitle;
  final String imagePath;
  const _Destination(this.title, this.subtitle, this.imagePath);
}

// ------------------ SOBRE NOSOTROS RESPONSIVE ------------------

class AboutCarlosResponsiveSection extends StatelessWidget {
  const AboutCarlosResponsiveSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    final bioTextStyle = kIsWeb
        ? GoogleFonts.lato(
            fontSize: 16,
            height: 1.5,
            fontWeight: FontWeight.w400,
            color: Colors.grey[900],
          )
        : TextStyle(
            fontSize: 16,
            height: 1.5,
            fontWeight: FontWeight.w400,
            color: Colors.grey[900],
          );

    final bioContent = SingleChildScrollView(
      child: Text(
        'Soy ingeniero de sistemas, especialista en bases de datos y magíster en Big Data e Inteligencia Artificial. Durante años trabajé en diversas empresas, liderando investigaciones y proyectos publicados en revistas científicas de renombre, pero pronto descubrí que la vida no se trata solo de horarios de oficina y contratos mal remunerados.\n\n'
        'Mi pasión por viajar comenzó con el fútbol, pero rápidamente se transformó en una fascinación por el mundo. Desde entonces, he recorrido más de 30 países:\n'
        '🇨🇴 Colombia\n'
        '🇪🇸 España\n'
        '🇺🇸 Estados Unidos\n'
        '🇵🇦 Panamá\n'
        '🇫🇷 Francia\n'
        '🇧🇪 Bélgica\n'
        '🇳🇱 Países Bajos\n'
        '🇩🇪 Alemania\n'
        '🇨🇿 República Checa\n'
        '🇮🇹 Italia\n'
        '🇬🇷 Grecia\n'
        '🇲🇽 México\n'
        '🇦🇷 Argentina\n'
        '🇭🇺 Hungría\n'
        '🇦🇹 Austria\n'
        '🇬🇧 Reino Unido\n'
        '🇵🇹 Portugal\n'
        '🇦🇪 Emiratos Árabes Unidos\n'
        '🇯🇵 Japón\n'
        '🇨🇭 Suiza\n'
        '🇲🇦 Marruecos\n'
        '🇵🇪 Perú\n'
        '🇨🇱 Chile\n'
        '🇰🇷 Corea del Sur\n'
        '🇮🇩 Indonesia\n'
        '🇲🇾 Malasia\n'
        '🇹🇭 Tailandia\n'
        '🇸🇬 Singapur\n'
        '🇨🇳 China\n'
        '🇪🇬 Egipto\n\n'
        'Hoy, trabajo de manera remota, lo que me permite seguir explorando el mundo mientras aplico mi experiencia en datos y tecnología. Creo firmemente que nuestro propósito real en la vida es vivir experiencias auténticas, conocer nuevas culturas, probar sabores distintos y conectar con personas alrededor del planeta. Esta filosofía es la que inspira mi agencia de viajes y la manera en que deseo acompañar a otros viajeros a descubrir el mundo.',
        textAlign: TextAlign.justify,
        style: bioTextStyle,
      ),
    );

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          isMobile
              ? Column(
                  children: [
                    ClipOval(
                      child: Image.asset(
                        'assets/images/biografia/biografia_01.JPEG',
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Carlos Fernando Tovar Yepes',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'CEO',
                      style: TextStyle(
                        fontSize: 16,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipOval(
                      child: Image.asset(
                        'assets/images/biografia/biografia_01.JPEG',
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Carlos Fernando Tovar Yepes',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'CEO',
                            style: TextStyle(
                              fontSize: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
          const SizedBox(height: 16),
          SizedBox(height: isMobile ? 300 : null, child: bioContent),
        ],
      ),
    );
  }
}
