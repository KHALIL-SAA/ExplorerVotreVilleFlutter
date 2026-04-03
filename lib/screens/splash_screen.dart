import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // ÉTAT DE L'ANIMATION
  bool _isAnimated = false;
  
  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _isAnimated = true;
          _opacity = 1.0;
        });
      }
    });
  }
  
  // NAVIGATION VERS L'ÉCRAN PRINCIPAL
  void _goToHome() {
    Navigator.pushReplacementNamed(context, '/home');
  }

  // CONSTRUCTION DE L'INTERFACE
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF1A237E),  // Bleu foncé
              Color(0xFF3949AB),  // Bleu moyen
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ICÔNE ANIMÉE
                AnimatedContainer(
                  duration: const Duration(milliseconds: 1000),
                  curve: Curves.easeInOut,
                  width: _isAnimated ? 150 : 50,
                  height: _isAnimated ? 150 : 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(_isAnimated ? 75 : 25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.location_city,
                    size: _isAnimated ? 80 : 30,
                    color: const Color(0xFF1A237E),
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // TITRE AVEC ANIMATION D'OPACITÉ
                // AnimatedOpacity pour le fade in
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 1500),
                  opacity: _opacity,
                  child: const Column(
                    children: [
                      Text(
                        'Explorez',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 2,
                        ),
                      ),
                      Text(
                        'Votre Ville',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w300,
                          color: Colors.white70,
                          letterSpacing: 4,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Sous-titre
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 2000),
                  opacity: _opacity,
                  child: const Text(
                    'Découvrez les meilleurs lieux autour de vous',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white60,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                
                const SizedBox(height: 80),
                
                // BOUTON "COMMENCER"
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 2500),
                  opacity: _opacity,
                  child: ElevatedButton(
                    onPressed: _goToHome,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1A237E),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 50,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 10,
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Commencer',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 10),
                        Icon(Icons.arrow_forward),
                      ],
                    ),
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
