import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_theme.dart';

// ── Shared UI helpers used across all screens ──────────────────────────────────

Widget buildLabel(String text) {
  return Text(
    text.toUpperCase(),
    style: GoogleFonts.sora(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: C.text2,
        letterSpacing: 0.8),
  );
}

Widget buildAlert(String message, {required bool isError}) {
  final color = isError ? C.red : C.green;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: color.withValues(alpha: 0.3)),
    ),
    child: Row(
      children: [
        Icon(
          isError
              ? Icons.error_outline_rounded
              : Icons.check_circle_outline_rounded,
          color: color,
          size: 16,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            style: GoogleFonts.sora(fontSize: 13, color: color),
          ),
        ),
      ],
    ),
  );
}

Widget buildPrimaryButton({
  required String label,
  required bool isLoading,
  required VoidCallback onPressed,
}) {
  return SizedBox(
    height: 48,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [C.accent, Color(0xFF3B6BE0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
              color: C.accent.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8)),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2))
            : Text(label,
                style: GoogleFonts.sora(
                    fontSize: 14, fontWeight: FontWeight.w600)),
      ),
    ),
  );
}

Widget buildSmallButton(String label, VoidCallback onPressed) {
  return OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      foregroundColor: C.accent2,
      side: const BorderSide(color: C.accent),
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      textStyle: GoogleFonts.sora(
          fontSize: 13, fontWeight: FontWeight.w600),
    ),
    child: Text(label),
  );
}

// ── Brand gradient text ────────────────────────────────────────────────────────
Widget buildBrandLogo({double fontSize = 16}) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Text('🔬', style: TextStyle(fontSize: 20)),
      const SizedBox(width: 8),
      ShaderMask(
        shaderCallback: (b) => const LinearGradient(
          colors: [C.accent2, C.teal],
        ).createShader(b),
        child: Text(
          'C-LIAN',
          style: GoogleFonts.sora(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: Colors.white),
        ),
      ),
    ],
  );
}

// ── Radial gradient background painter ────────────────────────────────────────
class BgGradientPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.6, 0),
        radius: 0.8,
        colors: [C.accent.withValues(alpha: 0.08), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final p2 = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.6, -0.6),
        radius: 0.7,
        colors: [C.teal.withValues(alpha: 0.06), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), p1);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), p2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
