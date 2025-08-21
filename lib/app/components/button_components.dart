import 'package:flutter/material.dart';

class ButtonComponent extends StatelessWidget {
  final String txtButton;
  final Color loginColor;
  final VoidCallback? onTap; // <-- le onTap

  ButtonComponent({
    required this.txtButton,
    this.loginColor = const Color(0xFFB8860B),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap, // <-- ici on appelle la fonction quand on tape
      child: Container(
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
          color: loginColor,
          borderRadius: BorderRadius.circular(7.0),
        ),
        padding: EdgeInsets.symmetric(vertical: 15.0),
        child: Center(
          child: Text(
            txtButton,
            style: TextStyle(
              color: Colors.white,
              fontSize: 17.0,
            ),
          ),
        ),
      ),
    );
  }
}
