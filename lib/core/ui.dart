import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


class AppUI {
  static const Color primary = Color.fromARGB(255, 22, 84, 150);
  static const Color border = Color(0xFFE5E7EB);
  static const Color textDark = Color(0xFF111827);
  static const Color textMute = Color(0xFF6B7280);
  static const Color softBg = Color(0xFFF7F8FA);
  static const String kFont = 'Cairo';

  static TextStyle t(double s, FontWeight w, Color c, {double? h}) => TextStyle(
        fontSize: s,
        fontWeight: w,
        color: c,
        height: h,
        fontFamily: kFont,
      );

  static const List<BoxShadow> liteShadow = [
    BoxShadow(color: Color(0x0F000000), blurRadius: 10, offset: Offset(0, 6)),
  ];
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppUI.border),
        boxShadow: AppUI.liteShadow,
      ),
      child: child,
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool loading;
  const PrimaryButton({super.key, required this.text, this.onPressed, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppUI.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : Text(text, style: AppUI.t(14, FontWeight.w900, Colors.white)),
      ),
    );
  }
}

void appSnack(String msg, {bool ok = false}) {
  // بسيط وواضح
  Get.snackbar(
    ok ? 'تم' : 'تنبيه',
    msg,
    snackPosition: SnackPosition.BOTTOM,
    margin: const EdgeInsets.all(12),
    backgroundColor: ok ? const Color(0xFFECFDF3) : const Color(0xFFFFF1F2),
    colorText: AppUI.textDark,
    borderRadius: 14,
  );
}
