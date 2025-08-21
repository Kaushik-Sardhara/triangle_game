import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:triangle_game/ui/game_play_screen/play_with_robot/updated_robot_game_screen.dart';
import 'package:triangle_game/utils/widget/background_widget.dart';

class RoboGameHomeScreen extends StatelessWidget {
  const RoboGameHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BackGroundWidget(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Stack(
            children: [
              // Animated background elements
              Positioned.fill(
                child: CustomPaint(
                  painter: HomeBackgroundPainter(),
                ),
              ),

              Column(
                children: [
                  // App Bar with title
                  TweenAnimationBuilder(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: Duration(milliseconds: 800),
                    curve: Curves.elasticOut,
                    builder: (context, double value, child) {
                      return Transform.scale(
                        scale: value,
                        child: Container(
                          padding: EdgeInsets.only(top: 20, bottom: 20),
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: TweenAnimationBuilder(
                                  tween: Tween<double>(begin: 0, end: 1),
                                  duration: Duration(milliseconds: 600),
                                  curve: Curves.bounceOut,
                                  builder: (context, double value, child) {
                                    return Transform.scale(
                                      scale: value,
                                      child: Image.asset(
                                        "assets/ui/back.png",
                                        height: 40,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  children: [
                                    ShaderMask(
                                      shaderCallback: (bounds) => LinearGradient(
                                        colors: [Colors.white, Colors.blue.shade200, Colors.purple.shade200],
                                      ).createShader(bounds),
                                      child: Text(
                                        "TRIANGLE",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 4,
                                        ),
                                      ),
                                    ),
                                    ShaderMask(
                                      shaderCallback: (bounds) => LinearGradient(
                                        colors: [Colors.white, Colors.blue.shade200, Colors.purple.shade200],
                                      ).createShader(bounds),
                                      child: Text(
                                        "GAME",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 48), // Balance the back button space
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  // Subtitle
                  TweenAnimationBuilder(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: Duration(milliseconds: 1000),
                    curve: Curves.elasticOut,
                    builder: (context, double value, child) {
                      return Transform.scale(
                        scale: value,
                        child: Column(
                          children: [
                            SizedBox(height: 16),
                            Text(
                              "Choose Your Challenge",
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                shadows: [
                                  Shadow(
                                    blurRadius: 4,
                                    color: Colors.black.withValues(alpha: 0.5),
                                    offset: Offset(1, 1),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  // Difficulty buttons
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 32),
                      child: TweenAnimationBuilder(
                        tween: Tween<double>(begin: 0, end: 1),
                        duration: Duration(milliseconds: 1200),
                        curve: Curves.elasticOut,
                        builder: (context, double value, child) {
                          return Transform.scale(
                            scale: value,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Easy Mode
                                AnimatedDifficultyButton(
                                  title: "EASY",
                                  subtitle: "Relaxed robot opponent",
                                  description: "Robot thinks for 1 second\nMakes some random moves",
                                  color: Colors.green,
                                  icon: Icons.sentiment_satisfied,
                                  delay: 0,
                                  onTap: () => _startGame(context, GameDifficulty.easy),
                                ),
                                SizedBox(height: 24),
                                // Medium Mode
                                AnimatedDifficultyButton(
                                  title: "MEDIUM",
                                  subtitle: "Balanced challenge",
                                  description: "Robot thinks for 1.5 seconds\nGood strategic gameplay",
                                  color: Colors.orange,
                                  icon: Icons.sentiment_neutral,
                                  delay: 200,
                                  onTap: () => _startGame(context, GameDifficulty.medium),
                                ),
                                SizedBox(height: 24),
                                // Hard Mode
                                AnimatedDifficultyButton(
                                  title: "HARD",
                                  subtitle: "Ultimate challenge",
                                  description: "Robot thinks for 2 seconds\nOptimal strategic moves",
                                  color: Colors.red,
                                  icon: Icons.sentiment_very_dissatisfied,
                                  delay: 400,
                                  onTap: () => _startGame(context, GameDifficulty.hard),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // Footer with instructions
                  TweenAnimationBuilder(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: Duration(milliseconds: 1500),
                    curve: Curves.elasticOut,
                    builder: (context, double value, child) {
                      return Transform.scale(
                        scale: value,
                        child: Container(
                          padding: EdgeInsets.all(24),
                          child: Column(
                            children: [
                              ShaderMask(
                                shaderCallback: (bounds) => LinearGradient(
                                  colors: [Colors.white, Colors.blue.shade200],
                                ).createShader(bounds),
                                child: Text(
                                  "How to Play:",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                "Drag to select 4 numbers in a line • Form triangles to win hearts\nFirst to lose all hearts wins the game!",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startGame(BuildContext context, GameDifficulty difficulty) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlayWithRobotScreen(difficulty: difficulty),
      ),
    );
  }
}

class AnimatedDifficultyButton extends StatefulWidget {
  final String title;
  final String subtitle;
  final String description;
  final Color color;
  final IconData icon;
  final int delay;
  final VoidCallback onTap;

  const AnimatedDifficultyButton({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.color,
    required this.icon,
    required this.delay,
    required this.onTap,
  }) : super(key: key);

  @override
  _AnimatedDifficultyButtonState createState() => _AnimatedDifficultyButtonState();
}

class _AnimatedDifficultyButtonState extends State<AnimatedDifficultyButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0, 0.7, curve: Curves.elasticOut),
      ),
    );

    _glowAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.5, 1, curve: Curves.easeInOut),
      ),
    );

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.forward();
    });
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
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.4 * _glowAnimation.value),
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: GestureDetector(
              onTap: widget.onTap,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      widget.color.withValues(alpha: 0.15),
                      widget.color.withValues(alpha: 0.05),
                    ],
                  ),
                  border: Border.all(
                      color: widget.color.withValues(alpha: 0.5 + 0.3 * _glowAnimation.value),
                      width: 2
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    // Icon with pulsing effect
                    AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: widget.color.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: widget.color.withValues(alpha: 0.4 * _glowAnimation.value),
                            blurRadius: 10,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Icon(
                        widget.icon,
                        color: widget.color,
                        size: 32,
                      ),
                    ),
                    SizedBox(width: 16),
                    // Text Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) => LinearGradient(
                              colors: [Colors.white, widget.color.withValues(alpha: 0.8)],
                            ).createShader(bounds),
                            child: Text(
                              widget.title,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            widget.subtitle,
                            style: TextStyle(
                              color: widget.color,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            widget.description,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Arrow with bounce animation
                    TweenAnimationBuilder(
                      tween: Tween<double>(begin: 0, end: 1),
                      duration: Duration(milliseconds: 800),
                      curve: Curves.elasticOut,
                      builder: (context, double value, child) {
                        return Transform.scale(
                          scale: value,
                          child: Icon(
                            Icons.arrow_forward_ios,
                            color: widget.color,
                            size: 20,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class HomeBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final time = DateTime.now().millisecondsSinceEpoch / 1000.0;

    // Draw gradient background
    final gradient = RadialGradient(
      center: Alignment.topRight,
      radius: 1.5,
      colors: [
        Colors.purple.withValues(alpha: 0.2),
        Colors.blue.withValues(alpha: 0.1),
        Colors.transparent,
      ],
    );

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final paint = Paint()..shader = gradient.createShader(rect);
    canvas.drawRect(rect, paint);

    // Draw floating hexagons in background
    final hexPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final hexFillPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.02)
      ..style = PaintingStyle.fill;

    // Draw multiple hexagons at different positions
    for (int i = 0; i < 15; i++) {
      double x = size.width * (0.1 + 0.8 * (i % 5) / 5);
      double y = size.height * (0.1 + 0.8 * (i % 3) / 3);

      // Add subtle animation to hexagons
      double pulse = 0.9 + 0.1 * sin(time * 2 + i);
      double hexSize = 15 * pulse;

      _drawHexagon(
          canvas,
          Offset(x, y),
          hexSize,
          hexFillPaint,
          hexPaint,
          rotation: time * 0.5
      );
    }

    // Draw some subtle connecting lines
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 8; i++) {
      double x1 = size.width * 0.2;
      double y1 = size.height * (0.1 + 0.1 * i);
      double x2 = size.width * 0.8;
      double y2 = size.height * (0.1 + 0.1 * i);

      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), linePaint);
    }
  }

  void _drawHexagon(Canvas canvas, Offset center, double size, Paint fillPaint, Paint strokePaint, {double rotation = 0.525}) {
    final path = Path();
    for (int i = 0; i < 6; i++) {
      double angle = (i * pi * 2) / 6 + rotation;
      double x = center.dx + size * cos(angle);
      double y = center.dy + size * sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}