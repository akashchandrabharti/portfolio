import 'dart:ui';
import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const PortfolioApp());
}

// Opens Gmail compose in the browser — works on every device, no mail app needed.
String _gmailComposeUrl({
  required String to,
  String subject = '',
  String body = '',
}) {
  return Uri.https('mail.google.com', '/mail/', {
    'view': 'cm',
    'fs': '1',
    'tf': '1',
    'to': to,
    if (subject.isNotEmpty) 'su': subject,
    if (body.isNotEmpty) 'body': body,
  }).toString();
}

class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();
  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData(
      colorSchemeSeed: const Color(0xFF6366F1),
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0A0A0F),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );

    final interTextTheme = GoogleFonts.interTextTheme(baseTheme.textTheme);

    return MaterialApp(
      title: 'Akash Chandra Bharti | MERN Stack Developer',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const _AppScrollBehavior(),
      theme: baseTheme.copyWith(
        textTheme: interTextTheme.copyWith(
          displayLarge: GoogleFonts.plusJakartaSans(
            textStyle: interTextTheme.displayLarge,
          ),
          displayMedium: GoogleFonts.plusJakartaSans(
            textStyle: interTextTheme.displayMedium,
          ),
          displaySmall: GoogleFonts.plusJakartaSans(
            textStyle: interTextTheme.displaySmall,
          ),
          headlineLarge: GoogleFonts.plusJakartaSans(
            textStyle: interTextTheme.headlineLarge,
          ),
          headlineMedium: GoogleFonts.plusJakartaSans(
            textStyle: interTextTheme.headlineMedium,
          ),
          headlineSmall: GoogleFonts.plusJakartaSans(
            textStyle: interTextTheme.headlineSmall,
          ),
          titleLarge: GoogleFonts.plusJakartaSans(
            textStyle: interTextTheme.titleLarge,
          ),
          titleMedium: GoogleFonts.plusJakartaSans(
            textStyle: interTextTheme.titleMedium,
          ),
        ),
      ),
      home: const PortfolioHomePage(),
    );
  }
}

// --- URL LAUNCHER HELPER ---
Future<void> _launchUrl(String url) async {
  final Uri uri = Uri.parse(url);
  if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    debugPrint('Could not launch $url');
  }
}

// --- SCROLL-REVEAL ENTRANCE ANIMATION ---
class _ScrollReveal extends StatefulWidget {
  final Widget child;
  final ScrollController scrollController;
  final Duration duration;
  final double offsetY;

  const _ScrollReveal({
    required this.child,
    required this.scrollController,
    this.duration = const Duration(milliseconds: 620),
    this.offsetY = 26,
  });

  @override
  State<_ScrollReveal> createState() => _ScrollRevealState();
}

class _ScrollRevealState extends State<_ScrollReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  bool _hasRevealed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(curve);
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY),
      end: Offset.zero,
    ).animate(curve);

    widget.scrollController.addListener(_checkVisibility);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
  }

  void _checkVisibility() {
    if (_hasRevealed || !mounted) return;
    final renderObject = context.findRenderObject();
    if (renderObject is RenderBox && renderObject.hasSize) {
      final viewportHeight = MediaQuery.sizeOf(context).height;
      final top = renderObject.localToGlobal(Offset.zero).dy;
      if (top < viewportHeight * 0.88) {
        _hasRevealed = true;
        _controller.forward();
        widget.scrollController.removeListener(_checkVisibility);
      }
    }
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_checkVisibility);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Opacity(
        opacity: _opacity.value,
        child: Transform.translate(offset: _slide.value, child: child),
      ),
      child: widget.child,
    );
  }
}

class PortfolioHomePage extends StatefulWidget {
  const PortfolioHomePage({super.key});

  @override
  State<PortfolioHomePage> createState() => _PortfolioHomePageState();
}

class _PortfolioHomePageState extends State<PortfolioHomePage> {
  final ScrollController _scrollController = ScrollController();
  int _activeSection = 0;

  final List<GlobalKey> _sectionKeys = List.generate(6, (_) => GlobalKey());

  void _scrollToSection(int index) {
    if (!_scrollController.hasClients) return;
    final sectionContext = _sectionKeys[index].currentContext;
    if (sectionContext == null) return;
    final renderObject = sectionContext.findRenderObject();
    if (renderObject is! RenderBox) return;
    final sectionTop = renderObject.localToGlobal(Offset.zero).dy;
    final target = (sectionTop + _scrollController.offset - 68)
        .clamp(0.0, _scrollController.position.maxScrollExtent)
        .toDouble();
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final viewportHeight = _scrollController.position.viewportDimension;

    for (int i = _sectionKeys.length - 1; i >= 0; i--) {
      final context = _sectionKeys[i].currentContext;
      if (context != null) {
        final renderObject = context.findRenderObject();
        if (renderObject is RenderBox && renderObject.hasSize) {
          final position = renderObject.localToGlobal(Offset.zero);
          if (position.dy <= viewportHeight * 0.3) {
            if (_activeSection != i) {
              setState(() => _activeSection = i);
            }
            break;
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 820;
    const navItems = [
      'About',
      'Experience',
      'Projects',
      'Skills',
      'Education',
      'Contact',
    ];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(68),
        child: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF0A0A0F).withValues(alpha: 0.8),
                border: Border(
                  bottom: BorderSide(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),
              child: AppBar(
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                title: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            theme.colorScheme.primary,
                            theme.colorScheme.secondary,
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        'Akash Chandra Bharti',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                          fontSize: isWide ? 18 : 15,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                centerTitle: false,
                actions: isWide
                    ? [
                        for (int i = 0; i < navItems.length; i++)
                          _NavButton(
                            text: navItems[i],
                            isActive: _activeSection == i,
                            onTap: () => _scrollToSection(i),
                          ),
                        const SizedBox(width: 24),
                      ]
                    : null,
              ),
            ),
          ),
        ),
      ),
      drawer: isWide
          ? null
          : Drawer(
              backgroundColor: const Color(0xFF101018),
              child: SafeArea(
                child: ListView(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                      child: Text(
                        'Akash Chandra Bharti',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const Divider(),
                    for (int i = 0; i < navItems.length; i++)
                      ListTile(
                        selected: _activeSection == i,
                        title: Text(navItems[i]),
                        onTap: () {
                          Navigator.pop(context);
                          _scrollToSection(i);
                        },
                      ),
                  ],
                ),
              ),
            ),
      body: RawScrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        thickness: 8,
        radius: const Radius.circular(8),
        thumbColor: theme.colorScheme.primary.withValues(alpha: 0.55),
        trackColor: Colors.white.withValues(alpha: 0.04),
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Column(
            children: [
              const SizedBox(height: 68),
              _ScrollReveal(
                scrollController: _scrollController,
                offsetY: 16,
                child: HeroSection(
                  key: _sectionKeys[0],
                  onExploreProjects: () => _scrollToSection(2),
                  onContact: () => _scrollToSection(5),
                ),
              ),
              _ScrollReveal(
                scrollController: _scrollController,
                child: ExperienceSection(key: _sectionKeys[1]),
              ),
              _ScrollReveal(
                scrollController: _scrollController,
                child: ProjectsSection(key: _sectionKeys[2]),
              ),
              _ScrollReveal(
                scrollController: _scrollController,
                child: SkillsSection(key: _sectionKeys[3]),
              ),
              _ScrollReveal(
                scrollController: _scrollController,
                child: EducationSection(key: _sectionKeys[4]),
              ),
              _ScrollReveal(
                scrollController: _scrollController,
                child: ContactSection(key: _sectionKeys[5]),
              ),
              const _FooterSection(),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final String text;
  final bool isActive;
  final VoidCallback onTap;

  const _NavButton({
    required this.text,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              color: isActive
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: isActive ? 20 : 0,
            height: 2,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ],
      ),
    );
  }
}

// --- HERO SECTION ---
class HeroSection extends StatelessWidget {
  final VoidCallback onExploreProjects;
  final VoidCallback onContact;
  const HeroSection({
    super.key,
    required this.onExploreProjects,
    required this.onContact,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isDesktop = screenWidth >= 920;
    final isCompact = screenWidth < 600;

    final leftColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF10B981).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: const Color(0xFF10B981).withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF10B981),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Open to Web Developer Roles',
                style: TextStyle(
                  color: const Color(0xFF6EE7B7),
                  fontSize: isCompact ? 11 : 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.secondary,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: theme.colorScheme.primary.withValues(alpha: 0.3),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/profile.jpg',
                  width: isCompact ? 64 : 84,
                  height: isCompact ? 64 : 84,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) => Container(
                    width: isCompact ? 64 : 84,
                    height: isCompact ? 64 : 84,
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.person,
                      size: isCompact ? 32 : 42,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: isCompact ? 16 : 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, I\'m',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Akash Chandra Bharti',
                    style:
                        (isCompact
                                ? theme.textTheme.headlineMedium
                                : theme.textTheme.displaySmall)
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.8,
                              height: 1.15,
                            ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'MERN Stack Developer building complete web applications',
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Computer Science diploma graduate with hands-on MERN stack training '
          'at Techpile Technology, Lucknow. I build responsive React.js '
          'frontends and Node.js & Express.js backends end-to-end, and I\'m '
          'looking for a role where my creativity and skills can grow along '
          'with the team. Off the keyboard, I compose music.',
          style: theme.textTheme.bodyLarge?.copyWith(
            height: 1.7,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: isCompact ? 16 : 24,
          runSpacing: 12,
          children: const [
            _HeroStat(value: 'MERN', label: 'Full-Stack Focus'),
            _HeroStat(value: '2', label: 'Full-Stack Projects'),
            _HeroStat(value: '45 Days', label: 'Industry Training'),
          ],
        ),
        const SizedBox(height: 32),
        isCompact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _GradientButton(
                    onPressed: onContact,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.send_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('Contact Me'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _OutlineButton(
                    onPressed: () =>
                        _launchUrl('https://github.com/akashchandrabharti'),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.code_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('GitHub'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _OutlineButton(
                    onPressed: () => _launchUrl(
                      'https://www.linkedin.com/in/akash-chandra-bharti-0a5269345',
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.link_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('LinkedIn'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _OutlineButton(
                    onPressed: () => _launchUrl(
                      _gmailComposeUrl(
                        to: 'akashkumar721166@gmail.com',
                        subject: 'Portfolio Inquiry',
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.email_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Email Me'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _OutlineButton(
                    onPressed: () => _launchUrl('tel:+919670129605'),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.phone_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('Call Me'),
                      ],
                    ),
                  ),
                ],
              )
            : Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  _GradientButton(
                    onPressed: onContact,
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.send_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('Contact Me'),
                      ],
                    ),
                  ),
                  _OutlineButton(
                    onPressed: () =>
                        _launchUrl('https://github.com/akashchandrabharti'),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.code_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('GitHub'),
                      ],
                    ),
                  ),
                  _OutlineButton(
                    onPressed: () => _launchUrl(
                      'https://www.linkedin.com/in/akash-chandra-bharti-0a5269345',
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.link_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('LinkedIn'),
                      ],
                    ),
                  ),
                  _OutlineButton(
                    onPressed: () => _launchUrl(
                      _gmailComposeUrl(
                        to: 'akashkumar721166@gmail.com',
                        subject: 'Portfolio Inquiry',
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.email_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Email Me'),
                      ],
                    ),
                  ),
                  _OutlineButton(
                    onPressed: () => _launchUrl('tel:+919670129605'),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.phone_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('Call Me'),
                      ],
                    ),
                  ),
                ],
              ),
      ],
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 16 : 24,
        vertical: isCompact ? 40 : 72,
      ),
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0.6, -0.4),
          radius: 1.1,
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.14),
            Colors.transparent,
          ],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 6, child: leftColumn),
                    const SizedBox(width: 48),
                    Expanded(
                      flex: 5,
                      child: _HeroDeviceShowcase(
                        onViewProjects: onExploreProjects,
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    leftColumn,
                    const SizedBox(height: 44),
                    _HeroDeviceShowcase(onViewProjects: onExploreProjects),
                  ],
                ),
        ),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String value;
  final String label;
  const _HeroStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _HeroDeviceShowcase extends StatefulWidget {
  final VoidCallback onViewProjects;
  const _HeroDeviceShowcase({required this.onViewProjects});

  @override
  State<_HeroDeviceShowcase> createState() => _HeroDeviceShowcaseState();
}

class _HeroDeviceShowcaseState extends State<_HeroDeviceShowcase> {
  int _selectedIndex = 0;

  static const _demos = [
    (
      name: 'Quirex',
      badge: 'Major Project • Full-Stack',
      accent: Color(0xFF6366F1),
      metric: 'React.js + Node.js & Express.js',
      screenTitle: 'Quirex Real Estate',
      screenSub: 'Property listings • Built end-to-end solo',
      chips: ['React.js', 'Node.js', 'Express.js'],
    ),
    (
      name: 'Attendance',
      badge: 'Minor Project • Full-Stack',
      accent: Color(0xFF10B981),
      metric: 'HTML & CSS + PHP',
      screenTitle: 'Online Attendance System',
      screenSub: 'Attendance records • PHP backend',
      chips: ['HTML', 'CSS', 'PHP'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 600;
    final demo = _demos[_selectedIndex];

    return Container(
      padding: EdgeInsets.all(isCompact ? 16 : 22),
      decoration: BoxDecoration(
        color: const Color(0xFF12121B),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: demo.accent.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: demo.accent.withValues(alpha: 0.14),
            blurRadius: 36,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (int i = 0; i < _demos.length; i++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: i < _demos.length - 1 ? 8 : 0,
                    ),
                    child: InkWell(
                      onTap: () => setState(() => _selectedIndex = i),
                      borderRadius: BorderRadius.circular(10),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.symmetric(
                          vertical: 9,
                          horizontal: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _selectedIndex == i
                              ? _demos[i].accent.withValues(alpha: 0.18)
                              : Colors.white.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _selectedIndex == i
                                ? _demos[i].accent
                                : Colors.transparent,
                          ),
                        ),
                        child: Text(
                          _demos[i].name,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isCompact ? 11 : 12.5,
                            fontWeight: _selectedIndex == i
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: _selectedIndex == i
                                ? Colors.white
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: Container(
              key: ValueKey(_selectedIndex),
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF0A0A10),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.1),
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: demo.accent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          demo.badge,
                          style: TextStyle(
                            color: demo.accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.wifi_rounded,
                            size: 14,
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.battery_full_rounded,
                            size: 14,
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          demo.accent.withValues(alpha: 0.25),
                          demo.accent.withValues(alpha: 0.06),
                        ],
                      ),
                      border: Border.all(
                        color: demo.accent.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          demo.metric,
                          style: TextStyle(
                            color: demo.accent,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          demo.screenTitle,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          demo.screenSub,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.white.withValues(alpha: 0.75),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final chip in demo.chips)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            chip,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox.shrink(),
              TextButton.icon(
                onPressed: widget.onViewProjects,
                icon: const Text('View Project Details'),
                label: const Icon(Icons.arrow_downward_rounded, size: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Widget child;
  const _GradientButton({required this.onPressed, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            child: DefaultTextStyle(
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14.5,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Widget child;
  const _OutlineButton({required this.onPressed, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        side: BorderSide(color: theme.colorScheme.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: DefaultTextStyle(
        style: TextStyle(
          color: theme.colorScheme.onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 14.5,
        ),
        child: child,
      ),
    );
  }
}

// --- EXPERIENCE SECTION ---
class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 16 : 24,
        vertical: isCompact ? 48 : 80,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(title: 'Training & Experience'),
              SizedBox(height: 40),
              _ExperienceCard(
                title: 'MERN Stack Development Trainee',
                company: 'Techpile Technology Pvt. Ltd.',
                period: '45 Days • Summer Training',
                location: 'Lucknow, India',
                points: [
                  'Completed a 45-day intensive summer training on the MERN stack — MongoDB, Express.js, React.js and Node.js.',
                  'Built user interfaces with React.js and server-side logic with Node.js & Express.js.',
                  'Worked with MongoDB for database design and data handling in full-stack project flows.',
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExperienceCard extends StatefulWidget {
  final String title, company, period, location;
  final List<String> points;

  const _ExperienceCard({
    required this.title,
    required this.company,
    required this.period,
    required this.location,
    required this.points,
  });

  @override
  State<_ExperienceCard> createState() => _ExperienceCardState();
}

class _ExperienceCardState extends State<_ExperienceCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 600;

    final headerDetails = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          widget.company,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );

    final periodBadge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        widget.period,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _isHovered ? -3 : 0, 0),
        padding: EdgeInsets.all(isCompact ? 16 : 24),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isHovered
                ? theme.colorScheme.primary.withValues(alpha: 0.5)
                : theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ]
              : const [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isCompact) ...[
              headerDetails,
              const SizedBox(height: 10),
              periodBadge,
            ] else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: headerDetails),
                  const SizedBox(width: 12),
                  periodBadge,
                ],
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  widget.location,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            for (final point in widget.points)
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 8, right: 12),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        point,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// --- PROJECTS SECTION ---
enum ProjectKind { companyProduction, personal }

class ProjectData {
  final String title;
  final String roleLabel;
  final ProjectKind kind;
  final Color accentColor;
  final String description;
  final String problem;
  final String architecture;
  final List<String> highlights;
  final List<String> tags;
  final String? primaryLink;
  final String? primaryLinkLabel;
  final IconData? primaryLinkIcon;
  final List<String> assetPaths;
  final List<String> assetLabels;

  const ProjectData({
    required this.title,
    required this.roleLabel,
    required this.kind,
    required this.accentColor,
    required this.description,
    required this.problem,
    required this.architecture,
    required this.highlights,
    required this.tags,
    this.primaryLink,
    this.primaryLinkLabel,
    this.primaryLinkIcon,
    this.assetPaths = const [],
    this.assetLabels = const [],
  });
}

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key});

  static const List<ProjectData> projects = [
    ProjectData(
      title: 'Quirex (Real Estate Platform)',
      roleLabel: 'Major Project • Solo Full-Stack',
      kind: ProjectKind.personal,
      accentColor: Color(0xFF6366F1),
      description:
          'Real-estate web platform developed individually as my major diploma project — a React.js frontend backed by a Node.js & Express.js server.',
      problem:
          'Property information is usually scattered and hard to browse. Quirex brings listings into one web platform where properties can be presented and explored easily.',
      architecture:
          'Component-based React.js frontend talking to a Node.js & Express.js backend, developed end-to-end individually as a full-stack developer.',
      highlights: [
        'Developed the complete application individually as the major project.',
        'Built the frontend in React.js with a reusable, component-based UI.',
        'Implemented the backend server and API endpoints with Node.js & Express.js.',
      ],
      tags: ['React.js', 'Node.js', 'Express.js', 'JavaScript'],
    ),
    ProjectData(
      title: 'Online Attendance System',
      roleLabel: 'Minor Project • Solo Full-Stack',
      kind: ProjectKind.personal,
      accentColor: Color(0xFF10B981),
      description:
          'Web-based attendance system developed individually as my minor diploma project, with an HTML & CSS interface and a PHP backend.',
      problem:
          'Paper attendance registers are slow to maintain and hard to search. An online system makes recording and reviewing attendance simple.',
      architecture:
          'HTML & CSS frontend with server-side attendance handling in PHP, built end-to-end individually as a full-stack developer.',
      highlights: [
        'Built solo as the minor diploma project.',
        'Designed and implemented the interface with HTML & CSS.',
        'Handled attendance logic on the server with PHP.',
      ],
      tags: ['HTML', 'CSS', 'PHP'],
    ),
  ];

  void _openCaseStudy(BuildContext context, ProjectData project) {
    showDialog<void>(
      context: context,
      builder: (context) => _ProjectCaseStudyDialog(project: project),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 16 : 24,
        vertical: isCompact ? 48 : 80,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            theme.colorScheme.primary.withValues(alpha: 0.05),
            Colors.transparent,
          ],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle(title: 'Featured Projects'),
              const SizedBox(height: 12),
              Text(
                'Full-stack projects designed and developed individually during my diploma. Click any card for details.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 40),
              LayoutBuilder(
                builder: (context, constraints) {
                  final bool isDesktop = constraints.maxWidth > 720;
                  final double cardWidth = isDesktop
                      ? (constraints.maxWidth - 24) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: 24,
                    runSpacing: 24,
                    children: [
                      for (final p in projects)
                        SizedBox(
                          width: cardWidth,
                          child: _ProjectCard(
                            project: p,
                            onTap: () => _openCaseStudy(context, p),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectCard extends StatefulWidget {
  final ProjectData project;
  final VoidCallback onTap;

  const _ProjectCard({required this.project, required this.onTap});

  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = widget.project;
    final isCompact = MediaQuery.sizeOf(context).width < 600;
    final isCompany = p.kind == ProjectKind.companyProduction;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, _isHovered ? -4 : 0, 0),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: _isHovered
                  ? p.accentColor.withValues(alpha: 0.65)
                  : theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: p.accentColor.withValues(alpha: 0.16),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ]
                : const [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _ProjectDeviceBanner(project: p),
              Padding(
                padding: EdgeInsets.all(isCompact ? 16 : 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: p.accentColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: p.accentColor.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isCompany
                                ? Icons.verified_rounded
                                : Icons.person_outline_rounded,
                            size: 13,
                            color: p.accentColor,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            p.roleLabel,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: p.accentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      p.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      p.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        height: 1.6,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tag in p.tags)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: p.accentColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: p.accentColor.withValues(alpha: 0.28),
                              ),
                            ),
                            child: Text(
                              tag,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: p.accentColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              'View Case Study',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: p.accentColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.open_in_new_rounded,
                              size: 16,
                              color: p.accentColor,
                            ),
                          ],
                        ),
                        if (p.primaryLink != null)
                          IconButton(
                            tooltip: p.primaryLinkLabel ?? 'Open Project',
                            onPressed: () => _launchUrl(p.primaryLink!),
                            icon: Icon(
                              p.primaryLinkIcon ?? Icons.link_rounded,
                              size: 20,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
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

class _ProjectDeviceBanner extends StatefulWidget {
  final ProjectData project;
  const _ProjectDeviceBanner({required this.project});

  @override
  State<_ProjectDeviceBanner> createState() => _ProjectDeviceBannerState();
}

class _ProjectDeviceBannerState extends State<_ProjectDeviceBanner> {
  int _primaryIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 600;
    final paths = widget.project.assetPaths;
    final hasMultiple = paths.length > 1;
    final currentPath = paths.isNotEmpty
        ? paths[_primaryIndex % paths.length]
        : null;
    final secondPath = hasMultiple
        ? paths[(_primaryIndex + 1) % paths.length]
        : null;

    return Container(
      height: isCompact ? 150 : 192,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            widget.project.accentColor.withValues(alpha: 0.24),
            const Color(0xFF0E0E16),
          ],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: -30,
            right: -20,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.project.accentColor.withValues(alpha: 0.14),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 28),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final showDualFrames =
                    hasMultiple && constraints.maxWidth >= 280;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _PhoneFrame(
                      accentColor: widget.project.accentColor,
                      assetPath: currentPath,
                      fallbackTitle: widget.project.title,
                    ),
                    if (showDualFrames && secondPath != null) ...[
                      const SizedBox(width: 14),
                      _PhoneFrame(
                        accentColor: widget.project.accentColor,
                        assetPath: secondPath,
                        fallbackTitle: 'App Screen',
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
          if (hasMultiple)
            Positioned(
              bottom: 8,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < paths.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: InkWell(
                          onTap: () => setState(() => _primaryIndex = i),
                          borderRadius: BorderRadius.circular(999),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _primaryIndex == i
                                  ? widget.project.accentColor
                                  : Colors.black.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.16),
                              ),
                            ),
                            child: Text(
                              i < widget.project.assetLabels.length
                                  ? widget.project.assetLabels[i]
                                  : 'Screen ${i + 1}',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PhoneFrame extends StatelessWidget {
  final Color accentColor;
  final String? assetPath;
  final String fallbackTitle;

  const _PhoneFrame({
    required this.accentColor,
    required this.assetPath,
    required this.fallbackTitle,
  });

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      width: isCompact ? 90 : 118,
      height: isCompact ? 120 : 159,
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A12),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.18),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
        child: Column(
          children: [
            Container(
              height: 14,
              color: const Color(0xFF0A0A12),
              alignment: Alignment.center,
              child: Container(
                width: 28,
                height: 3.5,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Expanded(
              child: assetPath != null
                  ? Image.asset(
                      assetPath!,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      gaplessPlayback: true,
                      errorBuilder: (context, error, stackTrace) =>
                          _SimulatedScreenContent(
                            accentColor: accentColor,
                            title: fallbackTitle,
                          ),
                    )
                  : _SimulatedScreenContent(
                      accentColor: accentColor,
                      title: fallbackTitle,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SimulatedScreenContent extends StatelessWidget {
  final Color accentColor;
  final String title;

  const _SimulatedScreenContent({
    required this.accentColor,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      color: const Color(0xFF12121D),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 44,
            width: double.infinity,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: LinearGradient(
                colors: [
                  accentColor.withValues(alpha: 0.45),
                  accentColor.withValues(alpha: 0.15),
                ],
              ),
            ),
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 8,
            width: 72,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 8,
            width: 52,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const Spacer(),
          Container(
            height: 22,
            width: double.infinity,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectCaseStudyDialog extends StatelessWidget {
  final ProjectData project;
  const _ProjectCaseStudyDialog({required this.project});

  void _openFullScreenAsset(BuildContext context, String path, int index) {
    final isCompact = MediaQuery.sizeOf(context).width < 600;
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black.withValues(alpha: 0.92),
        insetPadding: EdgeInsets.all(isCompact ? 12 : 20),
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              minScale: 0.8,
              maxScale: 4.0,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  path,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      'Unable to load Media ${index + 1}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: IconButton.filled(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 600;
    return Dialog(
      backgroundColor: const Color(0xFF12121B),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isCompact ? 16 : 20),
        side: BorderSide(color: project.accentColor.withValues(alpha: 0.4)),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isCompact ? double.infinity : 680,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isCompact ? 20 : 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: project.accentColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            project.roleLabel,
                            style: TextStyle(
                              color: project.accentColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          project.title,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                project.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  height: 1.6,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (project.assetPaths.isNotEmpty) ...[
                const SizedBox(height: 20),
                Row(
                  children: [
                    Text(
                      'Screenshots & Showcase',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: project.accentColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '(Click to enlarge)',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 220,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: project.assetPaths.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final path = project.assetPaths[index];
                      return InkWell(
                        onTap: () => _openFullScreenAsset(context, path, index),
                        borderRadius: BorderRadius.circular(12),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 124,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0A0A12),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.14),
                              ),
                            ),
                            child: Image.asset(
                              path,
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                              errorBuilder: (_, __, ___) =>
                                  _SimulatedScreenContent(
                                    accentColor: project.accentColor,
                                    title: 'Screen ${index + 1}',
                                  ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 22),
              _CaseStudyBlock(
                title: 'Problem Statement',
                body: project.problem,
                accent: project.accentColor,
              ),
              const SizedBox(height: 16),
              _CaseStudyBlock(
                title: 'Architecture & Technical Approach',
                body: project.architecture,
                accent: project.accentColor,
              ),
              const SizedBox(height: 18),
              Text(
                'Key Highlights',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: project.accentColor,
                ),
              ),
              const SizedBox(height: 10),
              for (final item in project.highlights)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 17,
                        color: project.accentColor,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                  if (project.primaryLink != null) ...[
                    const SizedBox(width: 12),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: project.accentColor,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _launchUrl(project.primaryLink!),
                      icon: Icon(
                        project.primaryLinkIcon ?? Icons.link_rounded,
                        size: 18,
                      ),
                      label: Text(project.primaryLinkLabel ?? 'Open Project'),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CaseStudyBlock extends StatelessWidget {
  final String title;
  final String body;
  final Color accent;

  const _CaseStudyBlock({
    required this.title,
    required this.body,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: accent,
            ),
          ),
          const SizedBox(height: 6),
          Text(body, style: theme.textTheme.bodyMedium?.copyWith(height: 1.55)),
        ],
      ),
    );
  }
}

// --- SKILLS SECTION ---
class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  final Map<String, List<String>> skillCategories = const {
    'Frontend': [
      'React.js',
      'JavaScript',
      'HTML & CSS',
      'Bootstrap',
      'Tailwind CSS',
    ],
    'Backend': [
      'Node.js',
      'Express.js',
      'PHP',
      'REST APIs',
      'MongoDB',
    ],
    'Tools': [
      'Git',
      'GitHub',
      'VS Code',
    ],
    'Languages': [
      'Hindi',
      'English',
    ],
  };

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 16 : 24,
        vertical: isCompact ? 48 : 80,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle(title: 'Technical Skills'),
              const SizedBox(height: 40),
              LayoutBuilder(
                builder: (context, constraints) {
                  final bool isDesktop = constraints.maxWidth > 600;
                  final double cardWidth = isDesktop
                      ? (constraints.maxWidth - 24) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: 24,
                    runSpacing: 24,
                    children: [
                      for (final entry in skillCategories.entries)
                        SizedBox(
                          width: cardWidth,
                          child: _SkillCategoryCard(
                            title: entry.key,
                            skills: entry.value,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkillCategoryCard extends StatelessWidget {
  final String title;
  final List<String> skills;
  const _SkillCategoryCard({required this.title, required this.skills});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      padding: EdgeInsets.all(isCompact ? 16 : 24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final skill in skills)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    skill,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- EDUCATION SECTION ---
class EducationSection extends StatelessWidget {
  const EducationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 640;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 16 : 24,
        vertical: isCompact ? 48 : 72,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(title: 'Education'),
              SizedBox(height: 36),
              _EducationCard(
                degree: 'Diploma in Computer Science Engineering',
                institution: 'Mahamaya IT Polytechnic, Maharajganj',
                period: '2023 – 2026',
                gpa: '72%',
                icon: Icons.school_rounded,
                highlights: ['BTEUP Board'],
              ),
              SizedBox(height: 20),
              _EducationCard(
                degree: 'Class 10th (High School)',
                institution: 'Jairam UMV Siuri Ibrahimpatti, Ballia',
                period: '2022',
                gpa: '65%',
                icon: Icons.menu_book_rounded,
                highlights: ['UP Board'],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EducationCard extends StatefulWidget {
  final String degree;
  final String institution;
  final String period;
  final String gpa;
  final IconData icon;
  final List<String> highlights;

  const _EducationCard({
    required this.degree,
    required this.institution,
    required this.period,
    required this.gpa,
    required this.icon,
    this.highlights = const [],
  });

  @override
  State<_EducationCard> createState() => _EducationCardState();
}

class _EducationCardState extends State<_EducationCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 640;

    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(widget.icon, color: theme.colorScheme.primary, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.degree,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.institution,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final badges = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            widget.period,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF10B981).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: const Color(0xFF10B981).withValues(alpha: 0.35),
            ),
          ),
          child: Text(
            widget.gpa,
            style: theme.textTheme.bodySmall?.copyWith(
              color: const Color(0xFF6EE7B7),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _isHovered ? -3 : 0, 0),
        width: double.infinity,
        padding: EdgeInsets.all(isCompact ? 16 : 24),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isHovered
                ? theme.colorScheme.primary.withValues(alpha: 0.5)
                : theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ]
              : const [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isCompact) ...[
              header,
              const SizedBox(height: 12),
              badges,
            ] else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: header),
                  const SizedBox(width: 12),
                  badges,
                ],
              ),
            if (widget.highlights.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  for (final label in widget.highlights)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        label,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// --- CONTACT SECTION ---
class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  Future<void> _copyToClipboard(
    BuildContext context,
    String label,
    String value,
  ) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied to clipboard ($value)'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 16 : 24,
        vertical: isCompact ? 48 : 80,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            theme.colorScheme.primary.withValues(alpha: 0.1),
          ],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle(title: 'Get In Touch'),
              const SizedBox(height: 24),
              Text(
                'Currently open to web developer roles and interesting collaborations. Feel free to reach out!',
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.7),
              ),
              const SizedBox(height: 40),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _ContactCard(
                    icon: Icons.email_rounded,
                    label: 'Email',
                    value: 'akashkumar721166@gmail.com',
                    onTap: () => _launchUrl(
                      _gmailComposeUrl(
                        to: 'akashkumar721166@gmail.com',
                        subject: 'Portfolio Inquiry',
                      ),
                    ),
                    onCopy: () => _copyToClipboard(
                      context,
                      'Email',
                      'akashkumar721166@gmail.com',
                    ),
                  ),
                  _ContactCard(
                    icon: Icons.phone_rounded,
                    label: 'Phone',
                    value: '+91 9670129605',
                    onTap: () => _launchUrl('tel:+919670129605'),
                    onCopy: () =>
                        _copyToClipboard(context, 'Phone', '+91 9670129605'),
                  ),
                  _ContactCard(
                    icon: Icons.code_rounded,
                    label: 'GitHub',
                    value: 'akashchandrabharti',
                    onTap: () =>
                        _launchUrl('https://github.com/akashchandrabharti'),
                  ),
                  _ContactCard(
                    icon: Icons.link_rounded,
                    label: 'LinkedIn',
                    value: 'akash-chandra-bharti',
                    onTap: () => _launchUrl(
                      'https://www.linkedin.com/in/akash-chandra-bharti-0a5269345',
                    ),
                  ),
                  _ContactCard(
                    icon: Icons.location_on_rounded,
                    label: 'Location',
                    value: 'Mau, Uttar Pradesh 221603',
                    onTap: () => _launchUrl(
                      'https://www.google.com/maps/search/?api=1&query=Mau+Uttar+Pradesh+221603',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 36),
              const _ContactFormCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactCard extends StatefulWidget {
  final IconData icon;
  final String label, value;
  final VoidCallback onTap;
  final VoidCallback? onCopy;

  const _ContactCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.onCopy,
  });

  @override
  State<_ContactCard> createState() => _ContactCardState();
}

class _ContactCardState extends State<_ContactCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 600;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, _isHovered ? -3 : 0, 0),
          padding: EdgeInsets.all(isCompact ? 14 : 18),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isHovered
                  ? theme.colorScheme.primary.withValues(alpha: 0.5)
                  : theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : const [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  widget.icon,
                  size: 22,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 14),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.value,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.onCopy != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Copy ${widget.label}',
                  onPressed: widget.onCopy,
                  icon: Icon(
                    Icons.copy_rounded,
                    size: 17,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactFormCard extends StatefulWidget {
  const _ContactFormCard();

  @override
  State<_ContactFormCard> createState() => _ContactFormCardState();
}

class _ContactFormCardState extends State<_ContactFormCard> {
  // ── CONFIG ─────────────────────────────────────────────────────────────
  // Get your FREE key at https://web3forms.com (enter your email, key
  // arrives by mail). Replace the placeholder below with that key.
  // Until then, "Send Message" safely opens Gmail compose instead.
  static const String _web3FormsAccessKey = '0aed8188-62a4-4678-a194-ac7d27e9f6bb';
  static const String _recipientEmail = 'akashkumar721166@gmail.com';
  static const String _endpoint = 'https://api.web3forms.com/submit';

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();

  bool _isSubmitting = false;
  bool _isSubmitted = false;
  bool _usedEmailFallback = false;
  String? _submittedName;
  String? _errorMessage;
  DateTime? _lastAttempt;

  static final RegExp _emailRegex = RegExp(
    r'^[\w\.\+\-]+@([\w\-]+\.)+[\w\-]{2,}$',
  );

  bool get _keyConfigured =>
      _web3FormsAccessKey.trim().isNotEmpty &&
      _web3FormsAccessKey.trim() != 'PASTE_YOUR_REAL_KEY_HERE';

  @override
  void initState() {
    super.initState();
    for (final c in [_nameController, _emailController, _messageController]) {
      c.addListener(_clearErrorOnEdit);
    }
  }

  void _clearErrorOnEdit() {
    if (_errorMessage != null && !_isSubmitting) {
      setState(() => _errorMessage = null);
    }
  }

  @override
  void dispose() {
    for (final c in [_nameController, _emailController, _messageController]) {
      c.removeListener(_clearErrorOnEdit);
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _openGmailFallback({
    required String name,
    required String email,
    required String message,
  }) async {
    final url = _gmailComposeUrl(
      to: _recipientEmail,
      subject: 'Portfolio Inquiry from $name',
      body: 'Name: $name\nEmail: $email\n\n$message',
    );
    if (await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    )) {
      if (!mounted) return;
      _nameController.clear();
      _emailController.clear();
      _messageController.clear();
      setState(() {
        _isSubmitting = false;
        _isSubmitted = true;
        _usedEmailFallback = true;
        _submittedName = name;
        _errorMessage = null;
      });
    } else if (mounted) {
      setState(() {
        _isSubmitting = false;
        _errorMessage =
            'Could not open Gmail. Please email $_recipientEmail directly.';
      });
    }
  }

  Future<void> _submitForm() async {
    FocusScope.of(context).unfocus();

    final now = DateTime.now();
    if (_lastAttempt != null &&
        now.difference(_lastAttempt!) < const Duration(seconds: 20)) {
      setState(() {
        _errorMessage =
            'Please wait a few seconds before sending another message.';
      });
      return;
    }

    setState(() {
      _errorMessage = null;
      _usedEmailFallback = false;
    });

    if (!_formKey.currentState!.validate()) return;

    final senderName = _nameController.text.trim();
    final senderEmail = _emailController.text.trim();
    final messageText = _messageController.text.trim();

    // No key yet → open Gmail compose pre-filled to you.
    if (!_keyConfigured) {
      await _openGmailFallback(
        name: senderName,
        email: senderEmail,
        message: messageText,
      );
      return;
    }

    setState(() => _isSubmitting = true);
    _lastAttempt = now;

    try {
      final response = await http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'access_key': _web3FormsAccessKey.trim(),
              'name': senderName,
              'email': senderEmail,
              'subject': 'Portfolio Inquiry from $senderName',
              'from_name': 'Portfolio Contact Form',
              'message': messageText,
              'botcheck': '',
            }),
          )
          .timeout(const Duration(seconds: 12));

      final decoded = jsonDecode(response.body);
      final isSuccess =
          decoded is Map<String, dynamic> && decoded['success'] == true;

      if (response.statusCode == 429) {
        throw Exception('Too many attempts. Please try again a little later.');
      }
      if (!isSuccess || response.statusCode != 200) {
        String reason = 'Submission failed (HTTP ${response.statusCode}).';
        if (decoded is Map<String, dynamic>) {
          final body = decoded['body'];
          reason =
              (decoded['message'] ?? (body is Map ? body['message'] : null))
                  ?.toString() ??
              reason;
        }
        throw Exception(reason);
      }

      if (!mounted) return;
      _nameController.clear();
      _emailController.clear();
      _messageController.clear();
      setState(() {
        _isSubmitting = false;
        _isSubmitted = true;
        _usedEmailFallback = false;
        _submittedName = senderName;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Thanks, $senderName! Your message has been sent.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage =
            'The server took too long to respond. Check your connection and retry, or use the Gmail fallback below.';
      });
    } on http.ClientException {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage =
            'Network error — could not reach the server. Retry or use the Gmail fallback below.';
      });
    } on FormatException {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage =
            'Unexpected response from the server. Please retry or use the Gmail fallback below.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage =
            '${e.toString().replaceFirst('Exception: ', '')} You can retry or use the Gmail fallback below.';
      });
    }
  }

  void _resetForm() {
    setState(() {
      _isSubmitted = false;
      _usedEmailFallback = false;
      _submittedName = null;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 680;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isCompact ? 16 : 24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: _isSubmitted
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      color: theme.colorScheme.primary,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _usedEmailFallback ? 'Gmail Opened' : 'Message Sent',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _usedEmailFallback
                      ? 'Thank you${_submittedName != null && _submittedName!.isNotEmpty ? ', $_submittedName' : ''}! Gmail opened with your message ready — just press Send there to deliver it to $_recipientEmail.'
                      : 'Thank you${_submittedName != null && _submittedName!.isNotEmpty ? ', $_submittedName' : ''}! Your note has been delivered and I will get back to you soon.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.6,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: _resetForm,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Send Another Message'),
                ),
              ],
            )
          : Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Send a Direct Message',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Have a role, freelance project, or question? Drop a message below.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_errorMessage != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.errorContainer.withValues(
                          alpha: 0.45,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: theme.colorScheme.error.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onErrorContainer,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 28,
                                height: 28,
                                child: IconButton(
                                  padding: EdgeInsets.zero,
                                  iconSize: 16,
                                  tooltip: 'Dismiss',
                                  onPressed: () => setState(() {
                                    _errorMessage = null;
                                  }),
                                  icon: Icon(
                                    Icons.close_rounded,
                                    color: theme.colorScheme.onErrorContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => _openGmailFallback(
                              name: _nameController.text.trim().isNotEmpty
                                  ? _nameController.text.trim()
                                  : 'Visitor',
                              email: _emailController.text.trim(),
                              message: _messageController.text.trim(),
                            ),
                            icon: const Icon(
                              Icons.mail_outline_rounded,
                              size: 18,
                            ),
                            label: const Text('Open in Gmail (Fallback)'),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (!isCompact)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildNameField()),
                        const SizedBox(width: 16),
                        Expanded(child: _buildEmailField()),
                      ],
                    )
                  else ...[
                    _buildNameField(),
                    const SizedBox(height: 16),
                    _buildEmailField(),
                  ],
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _messageController,
                    enabled: !_isSubmitting,
                    maxLines: 4,
                    maxLength: 2000,
                    textInputAction: TextInputAction.newline,
                    decoration: const InputDecoration(
                      labelText: 'Message',
                      hintText: 'Tell me about your project or opportunity...',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (trimmed.isEmpty) return 'Please enter a message.';
                      if (trimmed.length < 10) {
                        return 'Message should be at least 10 characters.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: isCompact ? double.infinity : null,
                        height: 48,
                        child: FilledButton.icon(
                          onPressed: _isSubmitting ? null : _submitForm,
                          icon: _isSubmitting
                              ? SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: theme.colorScheme.onPrimary,
                                  ),
                                )
                              : const Icon(Icons.send_rounded, size: 18),
                          label: Text(
                            _isSubmitting ? 'Sending...' : 'Send Message',
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _isSubmitting
                            ? null
                            : () => _openGmailFallback(
                                name: _nameController.text.trim().isNotEmpty
                                    ? _nameController.text.trim()
                                    : 'Visitor',
                                email: _emailController.text.trim(),
                                message: _messageController.text.trim(),
                              ),
                        icon: const Icon(Icons.open_in_new_rounded, size: 16),
                        label: const Text('Or email directly'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      enabled: !_isSubmitting,
      maxLength: 60,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(
        labelText: 'Your Name',
        hintText: 'Jane Doe',
        prefixIcon: Icon(Icons.person_outline_rounded),
        border: OutlineInputBorder(),
        counterText: '',
      ),
      validator: (value) {
        final trimmed = value?.trim() ?? '';
        if (trimmed.isEmpty) return 'Please enter your name.';
        if (trimmed.length < 2) return 'Name must be at least 2 characters.';
        return null;
      },
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      enabled: !_isSubmitting,
      maxLength: 254,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(
        labelText: 'Email Address',
        hintText: 'jane@example.com',
        prefixIcon: Icon(Icons.email_outlined),
        border: OutlineInputBorder(),
        counterText: '',
      ),
      validator: (value) {
        final trimmed = value?.trim() ?? '';
        if (trimmed.isEmpty) return 'Please enter your email address.';
        if (!_emailRegex.hasMatch(trimmed)) {
          return 'Please enter a valid email address.';
        }
        return null;
      },
    );
  }
}

// --- FOOTER ---
class _FooterSection extends StatelessWidget {
  const _FooterSection();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 16 : 24,
        vertical: 28,
      ),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: 12,
            children: [
              Text(
                '© 2026 Akash Chandra Bharti • MERN Stack Developer',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                'Mau, Uttar Pradesh, India',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- REUSABLE COMPONENTS ---
class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 4,
          width: 60,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}
