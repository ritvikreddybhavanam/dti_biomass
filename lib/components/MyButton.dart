import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MyButton extends StatelessWidget {
  final String BtnText;
  final VoidCallback onPressed;
  final Color BtnColor;

  const MyButton({
    super.key,
    required this.BtnText,
    required this.onPressed,
    required this.BtnColor,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(375, 51),
        side: BorderSide(color: Colors.black, width: 1),
        backgroundColor: BtnColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(
        BtnText,
        style: GoogleFonts.inter(
          fontWeight: FontWeight.bold,
          fontSize: 20,
          color: Colors.white,
        ),
      ),
    );
  }
}
