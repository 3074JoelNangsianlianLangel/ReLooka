
import 'package:flutter/material.dart';

class BrandLogo extends StatelessWidget {
  final double width;
  final double height;

  const BrandLogo({
    super.key,
    this.width = 110,
    this.height = 66,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'ReLooka',
      child: Image.asset(
        'assets/images/relooka_logo.png',
        width: width,
        height: height,
        fit: BoxFit.contain,
        alignment: Alignment.center,
      ),
    );
  }
}


