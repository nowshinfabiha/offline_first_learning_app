
import 'package:flutter/material.dart';


class SplashContent extends StatelessWidget {
  const SplashContent({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          fit: StackFit.expand,
          children: [
            // Background
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFCFBFF),
                    Color(0xFFF1EEFF),
                    Color(0xFFEAE5FF),
                  ],
                ),
              ),
            ),

            // Bottom decorative waves
            const Positioned.fill(
              child: CustomPaint(
                painter: _SplashWavePainter(),
              ),
            ),

            // Logo and app name
            Positioned(
              top: constraints.maxHeight * 0.25,
              left: 24,
              right: 24,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) {
                      return const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF6045E8),
                          Color(0xFF3922C5),
                        ],
                      ).createShader(bounds);
                    },
                    child: const Icon(
                      Icons.school_rounded,
                      size: 96,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Learning Hub',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.0,
                      color: Color(0xFF17143A),
                    ),
                  ),
                ],
              ),
            ),

            // Loading indicator
            Positioned(
              bottom: 30,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 64,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFFFF)
                        .withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 30,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE7E0FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SplashWavePainter extends CustomPainter {
  const _SplashWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    // First wave
    final firstWave = Path()
      ..moveTo(0, height * 0.70)
      ..cubicTo(
        width * 0.22,
        height * 0.75,
        width * 0.30,
        height * 0.91,
        width * 0.52,
        height * 0.84,
      )
      ..cubicTo(
        width * 0.72,
        height * 0.77,
        width * 0.82,
        height * 0.64,
        width,
        height * 0.70,
      )
      ..lineTo(width, height)
      ..lineTo(0, height)
      ..close();

    canvas.drawPath(
      firstWave,
      Paint()..color = const Color(0xFFDAD2FF),
    );

    // Second wave
    final secondWave = Path()
      ..moveTo(0, height * 0.79)
      ..cubicTo(
        width * 0.20,
        height * 0.83,
        width * 0.35,
        height * 0.99,
        width * 0.58,
        height * 0.91,
      )
      ..cubicTo(
        width * 0.78,
        height * 0.83,
        width * 0.87,
        height * 0.75,
        width,
        height * 0.80,
      )
      ..lineTo(width, height)
      ..lineTo(0, height)
      ..close();

    canvas.drawPath(
      secondWave,
      Paint()..color = const Color(0xFF9075F2),
    );

    // Third wave
    final thirdWave = Path()
      ..moveTo(0, height * 0.88)
      ..cubicTo(
        width * 0.22,
        height * 0.96,
        width * 0.35,
        height * 0.83,
        width * 0.58,
        height * 0.90,
      )
      ..cubicTo(
        width * 0.78,
        height * 0.96,
        width * 0.87,
        height * 0.86,
        width,
        height * 0.88,
      )
      ..lineTo(width, height)
      ..lineTo(0, height)
      ..close();

    canvas.drawPath(
      thirdWave,
      Paint()..color = const Color(0xFF4F35D9),
    );

    // Bottom solid fill
    canvas.drawRect(
      Rect.fromLTWH(
        0,
        height * 0.96,
        width,
        height * 0.04,
      ),
      Paint()..color = const Color(0xFF4F35D9),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
