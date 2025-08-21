import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../../utils/colors.dart';
import '../../../components/space.dart';
import '../../../components/text_components.dart';
import '../Controller/controller.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with TickerProviderStateMixin {
  late AnimationController _masterController;
  late AnimationController _pulseController;
  late AnimationController _waveController;
  late AnimationController _particleController;
  late AnimationController _glowController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _rotationAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _waveAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();

    // Contrôleurs d'animation
    _masterController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _waveController = AnimationController(
      duration: const Duration(milliseconds: 4000),
      vsync: this,
    );

    _particleController = AnimationController(
      duration: const Duration(milliseconds: 8000),
      vsync: this,
    );

    _glowController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );

    // Animations sophistiquées
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _masterController, curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic))
    );

    _scaleAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
        CurvedAnimation(parent: _masterController, curve: const Interval(0.1, 0.8, curve: Curves.elasticOut))
    );

    _slideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
        CurvedAnimation(parent: _masterController, curve: const Interval(0.2, 0.9, curve: Curves.easeOutBack))
    );

    _rotationAnimation = Tween<double>(begin: -0.1, end: 0.0).animate(
        CurvedAnimation(parent: _masterController, curve: const Interval(0.0, 1.0, curve: Curves.elasticOut))
    );

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
        CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut)
    );

    _waveAnimation = Tween<double>(begin: 0.0, end: 2 * math.pi).animate(
        CurvedAnimation(parent: _waveController, curve: Curves.linear)
    );

    _glowAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
        CurvedAnimation(parent: _glowController, curve: Curves.easeInOut)
    );

    _startAnimations();
    time(context);
  }

  void _startAnimations() async {
    // Séquence d'animations orchestrée
    await Future.delayed(const Duration(milliseconds: 200));
    _masterController.forward();

    await Future.delayed(const Duration(milliseconds: 800));
    _pulseController.repeat(reverse: true);
    _waveController.repeat();
    _particleController.repeat();

    await Future.delayed(const Duration(milliseconds: 400));
    _glowController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _masterController.dispose();
    _pulseController.dispose();
    _waveController.dispose();
    _particleController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.5,
            colors: [
              mainColor.withOpacity(0.9),
              mainColor.withOpacity(0.7),
              const Color(0xFF1a1a2e),
              const Color(0xFF16213e),
              Colors.black87,
            ],
            stops: const [0.0, 0.3, 0.6, 0.8, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Particules magiques flottantes
            ...List.generate(30, (index) => _buildMagicParticle(index, size)),

            // Effet de vagues d'arrière-plan
            AnimatedBuilder(
              animation: _waveAnimation,
              builder: (context, child) {
                return CustomPaint(
                  size: size,
                  painter: WavePainter(
                    animation: _waveAnimation.value,
                    color: mainColor.withOpacity(0.1),
                  ),
                );
              },
            ),

            // Conteneur principal avec tous les effets
            Center(
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _fadeAnimation, _scaleAnimation, _slideAnimation,
                  _rotationAnimation, _glowAnimation
                ]),
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _slideAnimation.value),
                    child: Transform.scale(
                      scale: _scaleAnimation.value,
                      child: Transform.rotate(
                        angle: _rotationAnimation.value,
                        child: Opacity(
                          opacity: _fadeAnimation.value,
                          child: Container(
                            padding: const EdgeInsets.all(25.0),
                            margin: const EdgeInsets.symmetric(horizontal: 20.0),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.white.withOpacity(0.98),
                                  Colors.white.withOpacity(0.95),
                                  Colors.white.withOpacity(0.92),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(30.0),
                              border: Border.all(
                                color: mainColor.withOpacity(0.3),
                                width: 2.0,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.4),
                                  blurRadius: 30.0,
                                  spreadRadius: 0,
                                  offset: const Offset(0, 15),
                                ),
                                BoxShadow(
                                  color: mainColor.withOpacity(_glowAnimation.value * 0.6),
                                  blurRadius: 50.0,
                                  spreadRadius: 5.0,
                                  offset: const Offset(0, 0),
                                ),
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.8),
                                  blurRadius: 10.0,
                                  spreadRadius: -10.0,
                                  offset: const Offset(0, 0),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // En-tête avec icônes flottantes animées
                                _buildFloatingIconsHeader(),

                                h(30.0),

                                // Image principale avec effet holographique
                                _buildHolographicProfileImage(),

                                h(35.0),

                                // Titre avec effet néon et particules
                                _buildNeonTitle(),

                                h(15.0),

                                // Sous-titre avec animation de frappe
                                _buildTypewriterSubtitle(),

                                h(30.0),

                                // Section des fonctionnalités avec animations
                                _buildFeatureIcons(),

                                h(25.0),

                                // Barre de progression futuriste
                                _buildFuturisticProgressBar(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Informations de version avec effet de brillance
            _buildVersionInfo(),

            // Effet de particules dorées
            ...List.generate(15, (index) => _buildGoldenParticle(index, size)),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingIconsHeader() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Container(
          height: 60.0,
          child: Stack(
            children: [
              // Cercle d'arrière-plan avec pulsation
              Center(
                child: Container(
                  width: 100 * _pulseAnimation.value,
                  height: 100 * _pulseAnimation.value,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        mainColor.withOpacity(0.1),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              // Icônes en orbite
              ...List.generate(6, (index) => _buildOrbitingIcon(index)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOrbitingIcon(int index) {
    final icons = [
      Icons.school_outlined, Icons.book_outlined, Icons.edit_outlined,
      Icons.analytics_outlined, Icons.calendar_today_outlined, Icons.star_outline
    ];
    final colors = [
      Colors.blue, Colors.green, Colors.orange,
      Colors.purple, Colors.teal, Colors.amber
    ];

    return AnimatedBuilder(
      animation: _waveAnimation,
      builder: (context, child) {
        final angle = (_waveAnimation.value + (index * math.pi / 3));
        final radius = 40.0;
        final x = radius * math.cos(angle);
        final y = radius * math.sin(angle);

        return Transform.translate(
          offset: Offset(x, y),
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colors[index].withOpacity(0.8),
                    colors[index].withOpacity(0.4),
                  ],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: colors[index].withOpacity(0.4),
                    blurRadius: 10.0,
                    spreadRadius: 2.0,
                  ),
                ],
              ),
              child: Icon(
                icons[index],
                color: Colors.white,
                size: 18.0,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHolographicProfileImage() {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        return Container(
          width: 180.0,
          height: 180.0,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                mainColor.withOpacity(_glowAnimation.value),
                mainColor.withOpacity(_glowAnimation.value * 0.5),
                Colors.transparent,
              ],
              stops: const [0.7, 0.9, 1.0],
            ),
          ),
          child: Container(
            margin: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.8),
                width: 3.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: mainColor.withOpacity(_glowAnimation.value * 0.8),
                  blurRadius: 25.0,
                  spreadRadius: 5.0,
                ),
                BoxShadow(
                  color: Colors.white.withOpacity(0.6),
                  blurRadius: 15.0,
                  spreadRadius: -5.0,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(90.0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withOpacity(0.2),
                      Colors.transparent,
                      Colors.white.withOpacity(0.1),
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
                child: Image.asset(
                  "assets/images/man.png",
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNeonTitle() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15.0),
      child: Column(
        children: [
          Stack(
            children: [
              // Effet de lueur d'arrière-plan
              AnimatedBuilder(
                animation: _glowAnimation,
                builder: (context, child) {
                  return ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [
                        mainColor.withOpacity(_glowAnimation.value),
                        Colors.black87,
                        mainColor.withOpacity(_glowAnimation.value * 0.7),
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ).createShader(bounds),
                    child: TextComponents(
                      txt: "Carnet du Prof",
                      txtSize: 48.0,
                      fw: FontWeight.w900,
                      color: Colors.white,
                      Family: "Bold",
                      textAlign: TextAlign.center,
                    ),
                  );
                },
              ),
              // Reflet supérieur
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 25.0,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withOpacity(0.4),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          h(12.0),

          // Ligne décorative animée
          AnimatedBuilder(
            animation: _waveAnimation,
            builder: (context, child) {
              return Container(
                height: 2.0,
                width: 150.0 + (math.sin(_waveAnimation.value) * 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      mainColor,
                      Colors.amber,
                      mainColor,
                      Colors.transparent,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(1.0),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTypewriterSubtitle() {
    return AnimatedBuilder(
      animation: _masterController,
      builder: (context, child) {
        const fullText = "✨ Votre assistant pédagogique ✨";
        final progress = _masterController.value;
        final visibleLength = (fullText.length * progress).round();
        final visibleText = fullText.substring(0, visibleLength);

        return Container(
          height: 25.0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                visibleText,
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                  fontStyle: FontStyle.italic,
                  letterSpacing: 0.5,
                ),
              ),
              if (visibleLength < fullText.length)
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _pulseAnimation.value > 1.0 ? 2.0 - _pulseAnimation.value : _pulseAnimation.value,
                      child: Text(
                        "|",
                        style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                          color: mainColor,
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeatureIcons() {
    final features = [
      {'icon': Icons.assignment_outlined, 'label': 'Devoirs', 'color': Colors.blue},
      {'icon': Icons.grade_outlined, 'label': 'Notes', 'color': Colors.green},
      {'icon': Icons.schedule_outlined, 'label': 'Planning', 'color': Colors.orange},
      {'icon': Icons.analytics_outlined, 'label': 'Stats', 'color': Colors.purple},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: features.asMap().entries.map((entry) {
          final index = entry.key;
          final feature = entry.value;

          return TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: Duration(milliseconds: 1200 + (index * 200)),
            curve: Curves.elasticOut,
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            (feature['color'] as Color).withOpacity(0.8),
                            (feature['color'] as Color).withOpacity(0.4),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(15.0),
                        boxShadow: [
                          BoxShadow(
                            color: (feature['color'] as Color).withOpacity(0.4),
                            blurRadius: 8.0,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        feature['icon'] as IconData,
                        color: Colors.white,
                        size: 22.0,
                      ),
                    ),
                    h(8.0),
                    Text(
                      feature['label'] as String,
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFuturisticProgressBar() {
    return AnimatedBuilder(
      animation: _waveAnimation,
      builder: (context, child) {
        return Container(
          width: 200.0,
          height: 6.0,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3.0),
            gradient: LinearGradient(
              colors: [
                Colors.grey[300]!,
                Colors.grey[200]!,
              ],
            ),
          ),
          child: Stack(
            children: [
              Container(
                width: 200.0 * (0.3 + 0.7 * math.sin(_waveAnimation.value / 2)),
                height: 6.0,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3.0),
                  gradient: LinearGradient(
                    colors: [
                      mainColor,
                      mainColor.withOpacity(0.8),
                      Colors.amber,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: mainColor.withOpacity(0.5),
                      blurRadius: 4.0,
                      offset: const Offset(0, 0),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildVersionInfo() {
    return Positioned(
      bottom: 40.0,
      left: 0,
      right: 0,
      child: AnimatedBuilder(
        animation: _fadeAnimation,
        builder: (context, child) {
          return Opacity(
            opacity: _fadeAnimation.value * 0.8,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.1),
                        Colors.white.withOpacity(0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.stars,
                        color: Colors.amber,
                        size: 16.0,
                      ),
                      const SizedBox(width: 8.0),
                      Text(
                        "Version 1.0.0",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Icon(
                        Icons.stars,
                        color: Colors.amber,
                        size: 16.0,
                      ),
                    ],
                  ),
                ),
                h(10.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.favorite,
                      color: Colors.pink.withOpacity(0.7),
                      size: 14.0,
                    ),
                    const SizedBox(width: 5.0),
                    Text(
                      "Créé avec passion pour l'éducation",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12.0,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(width: 5.0),
                    Icon(
                      Icons.favorite,
                      color: Colors.pink.withOpacity(0.7),
                      size: 14.0,
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMagicParticle(int index, Size size) {
    final random = (index * 9876) % 1000;
    final particleSize = 1.5 + (random % 3);
    final left = (random % 100) / 100.0;
    final duration = 4000 + (random % 4000);
    final delay = (random % 2000);

    return Positioned(
      left: size.width * left,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: -20.0, end: size.height + 20),
        duration: Duration(milliseconds: duration),
        onEnd: () {
          if (mounted) {
            setState(() {});
          }
        },
        builder: (context, value, child) {
          return Transform.translate(
            offset: Offset(math.sin(value / 100) * 30, value),
            child: Container(
              width: particleSize,
              height: particleSize,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withOpacity(0.8),
                    mainColor.withOpacity(0.4),
                    Colors.transparent,
                  ],
                ),
                shape: BoxShape.circle,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGoldenParticle(int index, Size size) {
    final random = (index * 5432) % 1000;
    final left = (random % 100) / 100.0;
    final top = ((random * 7) % 100) / 100.0;

    return Positioned(
      left: size.width * left,
      top: size.height * top,
      child: AnimatedBuilder(
        animation: _glowAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: 0.5 + (_glowAnimation.value * 0.5),
            child: Container(
              width: 3.0,
              height: 3.0,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    Colors.amber.withOpacity(_glowAnimation.value),
                    Colors.orange.withOpacity(_glowAnimation.value * 0.5),
                    Colors.transparent,
                  ],
                ),
                shape: BoxShape.circle,
              ),
            ),
          );
        },
      ),
    );
  }
}

class WavePainter extends CustomPainter {
  final double animation;
  final Color color;

  WavePainter({required this.animation, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final path = Path();
    final waveHeight = 20.0;
    final waveLength = size.width / 4;

    for (int i = 0; i < 3; i++) {
      path.reset();
      final yOffset = size.height * (0.3 + i * 0.2);

      for (double x = 0; x <= size.width; x += 1) {
        final y = yOffset +
            waveHeight * math.sin((x / waveLength + animation + i) * 2 * math.pi);

        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant WavePainter oldDelegate) {
    return oldDelegate.animation != animation;
  }
}