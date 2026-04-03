import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  
  final String title;
  
  final String? message;
  
  final Widget? action;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min, // ← Utilise le minimum d'espace
          children: [
            // Icône (réduite)
            Icon(
              icon,
              size: 48, // ← Réduit de 80 à 48
              color: Colors.grey[400],
            ),
            
            const SizedBox(height: 12), // ← Réduit de 24 à 12
            
            // Titre
            Text(
              title,
              style: TextStyle(
                fontSize: 16, // ← Réduit de 20 à 16
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
            
            // Message détaillé si fourni
            if (message != null) ...[
              const SizedBox(height: 8), // ← Réduit de 12 à 8
              Text(
                message!,
                style: TextStyle(
                  fontSize: 14, // ← Réduit de 16 à 14
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
                maxLines: 2, // ← Limite à 2 lignes
                overflow: TextOverflow.ellipsis,
              ),
            ],
            
            // Bouton d'action si fourni
            if (action != null) ...[
              const SizedBox(height: 16), // ← Réduit de 24 à 16
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
