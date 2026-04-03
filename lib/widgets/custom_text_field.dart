import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  
  final String labelText;
  
  final String? hintText;
  
  final String? errorText;
  
  final int maxLines;
  
  final TextInputType keyboardType;
  
  final IconData? prefixIcon;
  
  final bool isRequired;
  
  final bool enabled;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.labelText,
    this.hintText,
    this.errorText,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    this.prefixIcon,
    this.isRequired = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      enabled: enabled,
      decoration: InputDecoration(
        // Label avec * si obligatoire
        labelText: isRequired ? '$labelText *' : labelText,
        hintText: hintText,
        errorText: errorText,
        
        // Icône au début si fournie
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        
        // Style de la bordure
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        
        // Bordure quand le champ a le focus
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: Theme.of(context).primaryColor,
            width: 2,
          ),
        ),
        
        // Bordure en cas d'erreur
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
        
        // Remplissage du champ
        filled: true,
        fillColor: enabled 
          ? Theme.of(context).cardColor 
          : Colors.grey.withOpacity(0.1),
      ),
    );
  }
}
