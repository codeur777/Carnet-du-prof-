import 'package:carnet_du_prof/app/modules/login/View/login.dart';
import 'package:carnet_du_prof/app/modules/inscription/View/inscription.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../../utils/colors.dart';
import '../../../components/space.dart';
import '../../../components/text_components.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with TickerProviderStateMixin {
  late AnimationController _titleController;
  late AnimationController _imageController;
  late AnimationController _buttonsController;
  late AnimationController _floatingController;
  late AnimationController _pulseController;

  late Animation<double> _titleFadeAnimation;
  late Animation<double> _titleSlideAnimation;
  late Animation<double> _subtitleAnimation;
  late Animation<double> _imageScaleAnimation;
  late Animation<double> _imageRotateAnimation;
  late Animation<double> _button1Animation;
  late Animation<double> _button2Animation;
  late Animation<double> _floatingAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // Controllers
    _titleController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _imageController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _buttonsController = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    );

    _floatingController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    // Animations
    _titleFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _titleController, curve: Curves.easeOutCubic),
    );

    _titleSlideAnimation = Tween<double>(begin: -50.0, end: 0.0).animate(
      CurvedAnimation(parent: _titleController, curve: Curves.elasticOut),
    );

    _subtitleAnimation = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _titleController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOutBack),
      ),
    );

    _imageScaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _imageController, curve: Curves.elasticOut),
    );

    _imageRotateAnimation = Tween<double>(begin: -0.2, end: 0.0).animate(
      CurvedAnimation(parent: _imageController, curve: Curves.easeOutCubic),
    );

    _button1Animation = Tween<double>(begin: 100.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _buttonsController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    _button2Animation = Tween<double>(begin: 100.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _buttonsController,
        curve: const Interval(0.4, 1.0, curve: Curves.easeOutBack),
      ),
    );

    _floatingAnimation = Tween<double>(begin: 0.0, end: 2 * math.pi).animate(
      CurvedAnimation(parent: _floatingController, curve: Curves.linear),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Démarrer les animations
    _startAnimations();
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _titleController.forward();

    await Future.delayed(const Duration(milliseconds: 500));
    _imageController.forward();

    await Future.delayed(const Duration(milliseconds: 800));
    _buttonsController.forward();

    // Animations continues
    _floatingController.repeat();
    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _imageController.dispose();
    _buttonsController.dispose();
    _floatingController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                goldColor,
                goldColor.withOpacity(0.9),
                goldColor.withOpacity(0.8),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
          child: Stack(
            children: [
              // Particules flottantes en arrière-plan
              ...List.generate(20, (index) => _buildFloatingParticle(index)),

              // Contenu principal
              SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      h(20.0),
                      _buildAnimatedTitle(),
                      h(10.0),
                      _buildAnimatedSubtitle(),
                      h(40.0),
                      _buildAnimatedImage(),
                      h(40.0),
                      _buildAnimatedButtons(context),
                      h(40.0),
                      _buildFloatingInfo(),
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

  Widget _buildAnimatedTitle() {
    return AnimatedBuilder(
      animation: _titleController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _titleSlideAnimation.value),
          child: Opacity(
            opacity: _titleFadeAnimation.value,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: Column(
                children: [
                  // Effet de lueur derrière le titre
                  Stack(
                    children: [
                      // Ombre colorée
                      Transform.translate(
                        offset: const Offset(2, 2),
                        child: TextComponents(
                          txt: "Bienvenue dans",
                          txtSize: 22.0,
                          fw: FontWeight.w600,
                          textAlign: TextAlign.center,
                          Family: "Bold",
                          color: Colors.black26,
                        ),
                      ),
                      // Texte principal
                      TextComponents(
                        txt: "Bienvenue dans",
                        txtSize: 22.0,
                        fw: FontWeight.w600,
                        textAlign: TextAlign.center,
                        Family: "Bold",
                        color: Colors.black,
                      ),
                    ],
                  ),
                  h(5.0),
                  // Titre principal avec gradient
                  ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [
                        mainColor,
                        mainColor.withOpacity(0.8),
                        Colors.black,
                        mainColor,
                      ],
                      stops: const [0.0, 0.3, 0.7, 1.0],
                    ).createShader(bounds),
                    child: TextComponents(
                      txt: "Carnet du Prof",
                      txtSize: 28.0,
                      fw: FontWeight.w900,
                      textAlign: TextAlign.center,
                      Family: "Bold",
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedSubtitle() {
    return AnimatedBuilder(
      animation: _subtitleAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _subtitleAnimation.value),
          child: Opacity(
            opacity: _titleFadeAnimation.value,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 8.0),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20.0),
                border: Border.all(
                  color: Colors.black.withOpacity(0.3),
                  width: 1.0,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_stories,
                    color: Colors.black,
                    size: 18.0,
                  ),
                  const SizedBox(width: 8.0),
                  TextComponents(
                    txt: "Votre carnet partout et pour tout",
                    txtSize: 16.0,
                    fw: FontWeight.w500,
                    color: Colors.black,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedImage() {
    return AnimatedBuilder(
      animation: _imageController,
      builder: (context, child) {
        return Transform.scale(
          scale: _imageScaleAnimation.value,
          child: Transform.rotate(
            angle: _imageRotateAnimation.value,
            child: AnimatedBuilder(
              animation: _floatingAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, math.sin(_floatingAnimation.value) * 10),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25.0),
                      boxShadow: [
                        BoxShadow(
                          color: mainColor.withOpacity(0.3),
                          blurRadius: 20.0,
                          spreadRadius: 3.0,
                          offset: const Offset(0, 10),
                        ),
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 15.0,
                          spreadRadius: -5.0,
                          offset: const Offset(0, -5),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(25.0),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.black.withOpacity(0.1),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                            child: Image.asset(
                              "assets/images/education.png",
                              scale: 2,
                            ),
                          ),
                        ),
                        // Effet de brillance
                        AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            return Positioned(
                              top: 0,
                              right: 0,
                              child: Container(
                                width: 40.0,
                                height: 40.0,
                                decoration: BoxDecoration(
                                  gradient: RadialGradient(
                                    colors: [
                                      Colors.black.withOpacity(0.6 * _pulseAnimation.value),
                                      Colors.transparent,
                                    ],
                                  ),
                                  borderRadius: const BorderRadius.only(
                                    topRight: Radius.circular(25.0),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedButtons(BuildContext context) {
    return Column(
      children: [
        // Bouton S'inscrire
        AnimatedBuilder(
          animation: _button1Animation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(_button1Animation.value, 0),
              child: Opacity(
                opacity: 1.0 - (_button1Animation.value / 100).clamp(0.1 , 0.3),
                child: _buildEnhancedButton(
                  context: context,
                  text: "S'inscrire",
                  icon: Icons.person_add_alt_1,
                  color: mainColor,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const Inscription()),
                  ),
                  isPrimary: true,
                ),
              ),
            );
          },
        ),
        h(20.0),
        // Bouton Se connecter
        AnimatedBuilder(
          animation: _button2Animation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(-_button2Animation.value, 0),
              child: Opacity(
                opacity: 1.0 - (_button2Animation.value / 100).clamp(0.1 , 0.3),
                child: _buildEnhancedButton(
                  context: context,
                  text: "Se connecter",
                  icon: Icons.login,
                  color: loginButtonColor,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const Login()),
                  ),
                  isPrimary: false,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEnhancedButton({
    required BuildContext context,
    required String text,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    required bool isPrimary,
  }) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final scale = isPrimary ? _pulseAnimation.value : 1.0;
        return Transform.scale(
          scale: scale,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.85,
            height: 55.0,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(27.5),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        color,
                        color.withOpacity(0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(27.5),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 2.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.4),
                        blurRadius: 10.0,
                        offset: const Offset(0, 4),
                      ),
                      BoxShadow(
                        color: Colors.white.withOpacity(0.2),
                        blurRadius: 10.0,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          icon,
                          color: Colors.white,
                          size: 20.0,
                        ),
                        const SizedBox(width: 10.0),
                        Text(
                          text,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16.0,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFloatingInfo() {
    return AnimatedBuilder(
      animation: _buttonsController,
      builder: (context, child) {
        return Opacity(
          opacity: _buttonsController.value * 0.7,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 10.0),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.15),
              borderRadius: BorderRadius.circular(15.0),
              border: Border.all(
                color: Colors.black.withOpacity(0.2),
                width: 1.0,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildInfoItem(Icons.cloud_sync, "Sync"),
                _buildInfoItem(Icons.security, "Sécurisé"),
                _buildInfoItem(Icons.speed, "Rapide"),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoItem(IconData icon, String label) {
    return AnimatedBuilder(
      animation: _floatingAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, math.sin(_floatingAnimation.value + icon.hashCode) * 2),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: Colors.black,
                  size: 16.0,
                ),
              ),
              const SizedBox(height: 4.0),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 10.0,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFloatingParticle(int index) {
    final size = MediaQuery.of(context).size;
    final random = (index * 123) % 1000;
    final left = (random % 100) / 100.0;
    final particleSize = 2.0 + (random % 3);

    return Positioned(
      left: size.width * left,
      child: AnimatedBuilder(
        animation: _floatingAnimation,
        builder: (context, child) {
          final yOffset = math.sin(_floatingAnimation.value + index) * 20;
          final opacity = (math.sin(_floatingAnimation.value * 2 + index) + 1) / 2;

          return Transform.translate(
            offset: Offset(
              math.sin(_floatingAnimation.value + index * 0.5) * 10,
              yOffset,
            ),
            child: Opacity(
              opacity: opacity * 0.4,
              child: Container(
                width: particleSize,
                height: particleSize,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 4.0,
                      spreadRadius: 1.0,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}