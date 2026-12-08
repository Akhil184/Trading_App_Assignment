
import 'dart:async';

import 'package:flutter/material.dart';

class PriceFlashText extends StatefulWidget {
  final int pricePaise;
  final String formattedPrice;
  final TextStyle? textStyle;
  final bool showBackground;

  const PriceFlashText({
    super.key,
    required this.pricePaise,
    required this.formattedPrice,
    this.textStyle,
    this.showBackground = true,
  });

  @override
  State<PriceFlashText> createState() =>
      _PriceFlashTextState();
}

class _PriceFlashTextState extends State<PriceFlashText> {
  Timer? _flashTimer;

  Color _flashColor = Colors.transparent;

  @override
  void didUpdateWidget(covariant PriceFlashText oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.pricePaise > oldWidget.pricePaise) {
      _showFlash(Colors.green);
    } else if (widget.pricePaise < oldWidget.pricePaise) {
      _showFlash(Colors.red);
    }
  }

  void _showFlash(Color color) {
    _flashTimer?.cancel();

    setState(() {
      _flashColor = color.withValues(alpha: 0.16);
    });

    _flashTimer = Timer(
      const Duration(milliseconds: 550),
          () {
        if (!mounted) return;

        setState(() {
          _flashColor = Colors.transparent;
        });
      },
    );
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: widget.showBackground
          ? const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 3,
      )
          : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: widget.showBackground
            ? _flashColor
            : Colors.transparent,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        widget.formattedPrice,
        style: widget.textStyle,
      ),
    );
  }
}
