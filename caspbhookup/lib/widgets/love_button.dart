import 'package:flutter/material.dart';

class LoveButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final double? fontSize;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final TextStyle? textStyle; // <-- Add this!

  const LoveButton({
    required this.text,
    required this.onPressed,
    this.fontSize,
    this.height,
    this.padding,
    this.textStyle, // <-- Add this!
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Compose the text style
    final TextStyle mergedStyle = textStyle ??
        TextStyle(
          fontSize: fontSize ?? 17,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.4,
        );

    return Material(
      elevation: 7,
      shadowColor: Colors.redAccent.withOpacity(0.31),
      borderRadius: const BorderRadius.horizontal(
        left: Radius.circular(26),
        right: Radius.circular(26),
      ),
      color: Colors.transparent,
      child: SizedBox(
        height: height ?? 48,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            elevation: 0, // Material gives the elevation
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
            padding: padding ?? const EdgeInsets.symmetric(vertical: 12, horizontal: 28),
            textStyle: mergedStyle,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.horizontal(
                left: Radius.circular(26),
                right: Radius.circular(26),
              ),
            ),
          ),
          child: Text(
            text,
            style: mergedStyle,
            overflow: TextOverflow.ellipsis, // prevent wrapping
          ),
        ),
      ),
    );
  }
}
