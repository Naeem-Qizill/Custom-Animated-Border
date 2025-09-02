import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.blue),
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: AnimatedGradientBorderContainer(
          borderWidth: -30,
          borderRadius: 20,
          child: Padding(
            padding: const EdgeInsets.all(200.0),
            child: Text(
              "Animated Border",
              style: TextStyle(fontSize: 50, fontWeight: FontWeight.bold,color:Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

class AnimatedGradientBorderContainer extends StatefulWidget {
  final Widget child;
  final double borderWidth;
  final double borderRadius;

  const AnimatedGradientBorderContainer({
    super.key,
    required this.child,
    this.borderWidth = 1,
    this.borderRadius = 16,
  });

  @override
  State<AnimatedGradientBorderContainer> createState() =>
      _AnimatedGradientBorderContainerState();
}

class _AnimatedGradientBorderContainerState
    extends State<AnimatedGradientBorderContainer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  final List<Color> colors = [
    Colors.red,
    Colors.orange,
    Colors.pink,
    Colors.green,
    Colors.blue,
    Colors.red, // repeat first color for smooth looping
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _GradientBorderPainter(
            animationValue: _controller.value,
            borderWidth: widget.borderWidth,
            borderRadius: widget.borderRadius,
            colors: colors,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(widget.borderRadius),
            ),
            child: widget.child,
          ),
        );
      },
    );
  }
}

class _GradientBorderPainter extends CustomPainter {
  final double animationValue;
  final double borderWidth;
  final double borderRadius;
  final List<Color> colors;

  _GradientBorderPainter({
    required this.animationValue,
    required this.borderWidth,
    required this.borderRadius,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final sweepGradient = SweepGradient(
      startAngle: 0,
      endAngle: math.pi * 2,
      colors: colors,
      stops: List.generate(colors.length, (i) => i / (colors.length - 1)),
      transform: GradientRotation(animationValue * 2 * math.pi),
    );

    final paint = Paint()
      ..shader = sweepGradient.createShader(rect)
      ..style = PaintingStyle.fill;

    // Outer border shape
    final outer = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));

    // Inner shape (cutout)
    final inner = RRect.fromRectAndRadius(
      rect.deflate(borderWidth),
      Radius.circular(borderRadius - borderWidth).clamp(),
    );

    final borderPath = Path()
      ..addRRect(outer)
      ..addRRect(inner)
      ..fillType = PathFillType.evenOdd; // subtract inner from outer

    canvas.drawPath(borderPath, paint);
  }

  @override
  bool shouldRepaint(covariant _GradientBorderPainter oldDelegate) =>
      oldDelegate.animationValue != animationValue ||
      oldDelegate.borderWidth != borderWidth;
}
