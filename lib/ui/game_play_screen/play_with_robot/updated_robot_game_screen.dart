import 'dart:math' as Math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:triangle_game/utils/widget/background_widget.dart';

import 'controller/play_with_robot_controller.dart';

enum GameDifficulty {
  easy,
  medium,
  hard,
}

class PlayWithRobotScreen extends StatelessWidget {
  final GameDifficulty difficulty;

  const PlayWithRobotScreen({
    super.key,
    required this.difficulty,
  });

  @override
  Widget build(BuildContext context) {
    // Remove existing controller if it exists to ensure fresh state
    if (Get.isRegistered<PlayWithRobotGameController>()) {
      Get.delete<PlayWithRobotGameController>();
    }

    final PlayWithRobotGameController controller = Get.put(
      PlayWithRobotGameController(difficulty: difficulty),
      permanent: false,
    );

    return BackGroundWidget(
      child: Scaffold(
        body: BackdropFilter(
          filter: ui.ImageFilter.blur(
            sigmaX: 10,
            sigmaY: 10,
          ),
          child: Column(
            children: [
              SizedBox(height: 25),
              // Animated App Bar
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: 1),
                duration: Duration(milliseconds: 800),
                curve: Curves.elasticOut,
                builder: (context, double value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Container(
                      padding: EdgeInsets.only(top: 20, bottom: 20, right: 0, left: 0),
                      child: Row(
                        children: [
                          AnimatedContainer(
                            duration: Duration(milliseconds: 300),
                            child: IconButton(
                              onPressed: () {
                                // Clean up controller when going back
                                if (Get.isRegistered<PlayWithRobotGameController>()) {
                                  Get.delete<PlayWithRobotGameController>();
                                }
                                Get.back();
                              },
                              icon: TweenAnimationBuilder(
                                tween: Tween<double>(begin: 0, end: 1),
                                duration: Duration(milliseconds: 600),
                                curve: Curves.bounceOut,
                                builder: (context, double value, child) {
                                  return Transform.scale(
                                    scale: value,
                                    child: Image.asset(
                                      "assets/ui/back.png",
                                      height: 52.r,
                                    ),
                                  );
                                },
                              ),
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
                                    "Play vs Robot",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 30,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              Text(
                                  "${controller.difficultyName} Mode",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AnimatedContainer(
                            duration: Duration(milliseconds: 300),
                            child: IconButton(
                              onPressed: controller.resetGame,
                              icon: TweenAnimationBuilder(
                                tween: Tween<double>(begin: 0, end: 1),
                                duration: Duration(milliseconds: 600),
                                curve: Curves.bounceOut,
                                builder: (context, double value, child) {
                                  return Transform.rotate(
                                    angle: value * 2 * Math.pi,
                                    child: Transform.scale(
                                      scale: value,
                                      child: Image.asset(
                                        "assets/ui/reload.png",
                                        height: 50.r,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              // Animated Player Score Cards
              AnimatedRobotPlayerCards(controller: controller),

              // Game Grid
              Expanded(
                child: TweenAnimationBuilder(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: Duration(milliseconds: 1000),
                  curve: Curves.elasticOut,
                  builder: (context, double value, child) {
                    return Transform.scale(
                      scale: value,
                      child: Container(
                        margin: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.purple.withValues(alpha: 0.3),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: EnhancedRobotHexagonalGrid(controller: controller),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Game Status Display
              Obx(() => Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (controller.isRobotThinking.value)
                      Row(
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: controller.playerColors[1],
                            ),
                          ),
                          SizedBox(width: 8),
                          Text(
                            "Robot is thinking...",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      )
                    else
                      Text(
                        controller.currentPlayer.value == 1
                            ? "Your turn - Draw a line!"
                            : "Robot's turn",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              )),

              SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}

class AnimatedRobotPlayerCards extends StatelessWidget {
  final PlayWithRobotGameController controller;

  const AnimatedRobotPlayerCards({
    Key? key,
    required this.controller,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 125,
      child: TweenAnimationBuilder(
        tween: Tween<double>(begin: 0, end: 1),
        duration: Duration(milliseconds: 800),
        curve: Curves.elasticOut,
        builder: (context, double value, child) {
          return Transform.scale(
            scale: value,
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      // Human Player Card
                      Expanded(
                        child: AnimatedRobotPlayerCard(
                          controller: controller,
                          playerIndex: 0,
                          animationDelay: 0,
                          isRobot: false,
                        ),
                      ),
                      // Robot Player Card
                      Expanded(
                        child: AnimatedRobotPlayerCard(
                          controller: controller,
                          playerIndex: 1,
                          animationDelay: 200,
                          isRobot: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class AnimatedRobotPlayerCard extends StatefulWidget {
  final PlayWithRobotGameController controller;
  final int playerIndex;
  final int animationDelay;
  final bool isRobot;

  const AnimatedRobotPlayerCard({
    Key? key,
    required this.controller,
    required this.playerIndex,
    required this.animationDelay,
    required this.isRobot,
  }) : super(key: key);

  @override
  _AnimatedRobotPlayerCardState createState() => _AnimatedRobotPlayerCardState();
}

class _AnimatedRobotPlayerCardState extends State<AnimatedRobotPlayerCard> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _thinkingController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _thinkingAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );
    _thinkingController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _thinkingAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _thinkingController, curve: Curves.easeInOut),
    );

    _pulseController.repeat(reverse: true);

    Future.delayed(Duration(milliseconds: widget.animationDelay), () {
      if (mounted) _pulseController.forward();
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _thinkingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      bool isCurrentPlayer = widget.controller.currentPlayer.value == widget.playerIndex + 1;
      bool isRobotThinking = widget.isRobot && widget.controller.isRobotThinking.value;

      // Control thinking animation
      if (isRobotThinking) {
        _thinkingController.repeat(reverse: true);
      } else {
        _thinkingController.stop();
      }

      return Transform.scale(
        scale: isCurrentPlayer ? _pulseAnimation.value : 1.0,
        child: Stack(
          children: [
            AnimatedContainer(
              duration: Duration(milliseconds: 500),
              curve: Curves.elasticOut,
              width: Get.width,
              margin: EdgeInsets.only(
                left: 40,
                right: 4,
                top: 14,
                bottom: 4,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xffeaddcc),
                    Color(0xfff5e9d6),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: isCurrentPlayer || isRobotThinking
                    ? Border.all(color: Color(0xffe76c2b), width: 3)
                    : Border.all(color: Colors.white24, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: widget.controller.playerColors[widget.playerIndex].withValues(alpha: 0.4),
                    blurRadius: isCurrentPlayer || isRobotThinking ? 15 : 8,
                    offset: const Offset(0, 4),
                  ),
                  BoxShadow(
                    color: isCurrentPlayer || isRobotThinking
                        ? Colors.white.withValues(alpha: 0.3)
                        : Colors.transparent,
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 16),
                  // Robot thinking indicator or hearts label
                  if (isRobotThinking && widget.isRobot)
                    AnimatedBuilder(
                      animation: _thinkingAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: 1.0 + (_thinkingAnimation.value * 0.1),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.psychology,
                                color: widget.controller.playerColors[widget.playerIndex],
                                size: 16,
                              ),
                              SizedBox(width: 4),
                              ShaderMask(
                                shaderCallback: (bounds) => LinearGradient(
                                  colors: [Colors.black, Colors.grey.shade600],
                                ).createShader(bounds),
                                child: Text(
                                  "Thinking...",
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    )
                  else
                    ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        colors: [Colors.black, Colors.grey.shade600],
                      ).createShader(bounds),
                      child: Text(
                        "Hearts Remaining",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                  // Hearts display
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          widget.isRobot ? Icons.smart_toy : Icons.person,
                          color: widget.controller.playerColors[widget.playerIndex],
                        ),
                        Text(
                          "${widget.controller.playerHearts[widget.playerIndex]}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15.r,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.topLeft,
              child: TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: 1),
                duration: Duration(milliseconds: 600),
                curve: Curves.bounceOut,
                builder: (context, double value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Container(
                      width: Get.width - 100,
                      height: 60,
                      margin: EdgeInsets.only(right: 10, left: 20, top: 3),
                      padding: EdgeInsets.only(bottom: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage("assets/Rectangle.png"),
                          fit: BoxFit.contain,
                        ),
                      ),
                      child: ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: [Colors.white, Colors.blue.shade200],
                        ).createShader(bounds),
                        child: Text(
                          widget.controller.playerNames[widget.playerIndex],
                          style: TextStyle(
                            fontSize: 25,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    });
  }
}

class EnhancedRobotHexagonalGrid extends StatefulWidget {
  final PlayWithRobotGameController controller;

  const EnhancedRobotHexagonalGrid({Key? key, required this.controller}) : super(key: key);

  @override
  State<EnhancedRobotHexagonalGrid> createState() => _EnhancedRobotHexagonalGridState();
}

class _EnhancedRobotHexagonalGridState extends State<EnhancedRobotHexagonalGrid> with TickerProviderStateMixin {
  ui.Image? pillarImage;
  late AnimationController _selectionAnimationController;
  late AnimationController _wrongSelectionController;
  late AnimationController _correctSelectionController;
  late AnimationController _heartFlyController;
  late AnimationController _robotThinkingController;

  late Animation<double> _selectionAnimation;
  late Animation<double> _wrongSelectionAnimation;
  late Animation<double> _correctSelectionAnimation;
  late Animation<Offset> _heartFlyAnimation;
  late Animation<double> _robotThinkingAnimation;

  @override
  void initState() {
    super.initState();
    _loadPillarImage();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _selectionAnimationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _wrongSelectionController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );

    _correctSelectionController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    _heartFlyController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );

    _robotThinkingController = AnimationController(
      duration: Duration(milliseconds: 2000),
      vsync: this,
    );

    _selectionAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _selectionAnimationController, curve: Curves.elasticOut),
    );

    _wrongSelectionAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _wrongSelectionController, curve: Curves.elasticOut),
    );

    _correctSelectionAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _correctSelectionController, curve: Curves.bounceOut),
    );

    _heartFlyAnimation = Tween<Offset>(begin: Offset.zero, end: Offset(0, -2)).animate(
      CurvedAnimation(parent: _heartFlyController, curve: Curves.easeOutCubic),
    );

    _robotThinkingAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _robotThinkingController, curve: Curves.easeInOut),
    );
  }

  Future<void> _loadPillarImage() async {
    try {
      final ByteData data = await DefaultAssetBundle.of(context).load('assets/piller2.png');
      final Uint8List bytes = data.buffer.asUint8List();
      final ui.Codec codec = await ui.instantiateImageCodec(bytes);
      final ui.FrameInfo frameInfo = await codec.getNextFrame();

      setState(() {
        pillarImage = frameInfo.image;
      });
    } catch (e) {
      print('Error loading pillar image: $e');
    }
  }

  void _triggerSelectionAnimation() {
    _selectionAnimationController.forward().then((_) {
      _selectionAnimationController.reverse();
    });
  }

  void _triggerWrongSelectionAnimation() {
    _wrongSelectionController.forward().then((_) {
      _wrongSelectionController.reverse();
    });
  }

  void _triggerCorrectSelectionAnimation() {
    _correctSelectionController.forward().then((_) {
      _correctSelectionController.reverse();
    });

    _heartFlyController.forward().then((_) {
      _heartFlyController.reset();
    });
  }

  @override
  void dispose() {
    _selectionAnimationController.dispose();
    _wrongSelectionController.dispose();
    _correctSelectionController.dispose();
    _heartFlyController.dispose();
    _robotThinkingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return GestureDetector(
          onPanStart: (details) {
            // Only allow human interaction when it's human turn and robot is not thinking
            if (widget.controller.currentPlayer.value == 1 && !widget.controller.isRobotThinking.value) {
              widget.controller.handlePanStart(details);
            }
          },
          onPanUpdate: (details) {
            if (widget.controller.currentPlayer.value == 1 && !widget.controller.isRobotThinking.value) {
              widget.controller.handlePanUpdate(details, size);
            }
          },
          onPanEnd: (details) {
            if (widget.controller.currentPlayer.value == 1 && !widget.controller.isRobotThinking.value) {
              widget.controller.handlePanEnd(details);
              _triggerSelectionAnimation();
            }
          },
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _selectionAnimation,
              _wrongSelectionAnimation,
              _correctSelectionAnimation,
              _heartFlyAnimation,
              _robotThinkingAnimation,
            ]),
            builder: (context, child) {
              return Obx(() {
                // Control robot thinking animation
                if (widget.controller.isRobotThinking.value) {
                  _robotThinkingController.repeat(reverse: true);
                } else {
                  _robotThinkingController.stop();
                }

                return CustomPaint(
                  size: Size.infinite,
                  painter: EnhancedRobotHexagonalPainter(
                    selectedNumbers: widget.controller.selectedNumbers.toList(),
                    selectedNumberSets: widget.controller.selectedNumberSets.toList(),
                    playerTriangles: widget.controller.playerTriangles.toList(),
                    isDragging: widget.controller.isDragging.value,
                    currentDragPosition: widget.controller.currentDragPosition.value,
                    currentPlayer: widget.controller.currentPlayer.value,
                    playerColors: widget.controller.playerColors,
                    controller: widget.controller,
                    pillarImage: pillarImage,
                    selectionAnimation: _selectionAnimation.value,
                    wrongSelectionAnimation: _wrongSelectionAnimation.value,
                    correctSelectionAnimation: _correctSelectionAnimation.value,
                    heartFlyOffset: _heartFlyAnimation.value,
                    isRobotThinking: widget.controller.isRobotThinking.value,
                    robotThinkingAnimation: _robotThinkingAnimation.value,
                  ),
                );
              });
            },
          ),
        );
      },
    );
  }
}

class EnhancedRobotHexagonalPainter extends CustomPainter {
  final List<int> selectedNumbers;
  final List<PlayerSelection> selectedNumberSets;
  final List<Triangle> playerTriangles;
  final bool isDragging;
  final Offset? currentDragPosition;
  final int currentPlayer;
  final List<Color> playerColors;
  final PlayWithRobotGameController controller;
  final ui.Image? pillarImage;
  final double selectionAnimation;
  final double wrongSelectionAnimation;
  final double correctSelectionAnimation;
  final Offset heartFlyOffset;
  final bool isRobotThinking;
  final double robotThinkingAnimation;

  EnhancedRobotHexagonalPainter({
    required this.selectedNumbers,
    required this.selectedNumberSets,
    required this.playerTriangles,
    required this.isDragging,
    required this.currentDragPosition,
    required this.currentPlayer,
    required this.playerColors,
    required this.controller,
    this.pillarImage,
    required this.selectionAnimation,
    required this.wrongSelectionAnimation,
    required this.correctSelectionAnimation,
    required this.heartFlyOffset,
    required this.isRobotThinking,
    required this.robotThinkingAnimation,
  });

  static const double hexSize = 16.0;
  static const double hexSpacing = hexSize * 2.0;
  static const double hexDrawSize = 11.0;
  static const double dragDetectionRadius = 20.0; // Increased for better touch detection

  @override
  void paint(Canvas canvas, Size size) {
    final basePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.15),
          Colors.white.withValues(alpha: 0.05),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final List<Paint> playerPaints = playerColors
        .map((color) => Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: 0.8),
          color.withValues(alpha: 0.5),
          color.withValues(alpha: 0.3),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill)
        .toList();

    final center = Offset(size.width / 2, size.height / 2);

    // Draw animated outer hexagonal border with robot thinking effect
    _drawAnimatedOuterBorder(canvas, center, size);

    // Draw triangles with enhanced animations
    for (Triangle triangle in playerTriangles) {
      _drawEnhancedTriangle(canvas, center, triangle);
    }

    // Draw hexagons with enhanced animations
    for (int number = 1; number <= 37; number++) {
      PlayerSelection? selection = selectedNumberSets.firstWhere(
            (set) => set.numbers.contains(number),
        orElse: () => PlayerSelection(numbers: [], player: 0),
      );

      bool isSelected = selectedNumbers.contains(number) || selection.numbers.isNotEmpty;
      int selectedByPlayer = selection.player;

      Offset hexCenter = _getHexPosition(number, center);

      Paint cellPaint = basePaint;
      double animationScale = 1.0;

      if (selectedByPlayer > 0 && selectedByPlayer <= 2) {
        cellPaint = playerPaints[selectedByPlayer - 1];
        animationScale = 1.0 + (correctSelectionAnimation * 0.2);
      } else if (selectedNumbers.contains(number)) {
        cellPaint = playerPaints[currentPlayer - 1];
        animationScale = selectionAnimation;
      } else if (isDragging && _isUnderDrag(number, center) && currentPlayer == 1 && !isRobotThinking) {
        cellPaint = Paint()
          ..shader = RadialGradient(
            colors: [
              playerColors[currentPlayer - 1].withValues(alpha: 0.6),
              playerColors[currentPlayer - 1].withValues(alpha: 0.3),
            ],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
        animationScale = 1.1 + (selectionAnimation * 0.1);
      }

      // Add robot thinking glow effect
      if (isRobotThinking && currentPlayer == 2) {
        double glowIntensity = 0.3 + 0.3 * Math.sin(robotThinkingAnimation * Math.pi * 2);
        Paint robotGlowPaint = Paint()
          ..shader = RadialGradient(
            colors: [
              playerColors[1].withValues(alpha: 0.2 * glowIntensity),
              Colors.transparent,
            ],
            radius: 2.0,
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

        // Apply subtle glow to all hexagons during robot thinking
        _drawEnhancedHexagon(canvas, hexCenter, hexDrawSize + 2, robotGlowPaint, false, number);
      }

      // Add wrong selection shake effect
      Offset shakeOffset = Offset.zero;
      if (wrongSelectionAnimation > 0) {
        shakeOffset = Offset(
          Math.sin(wrongSelectionAnimation * 10) * 3 * wrongSelectionAnimation,
          0,
        );
      }

      _drawEnhancedHexagon(
        canvas,
        hexCenter + shakeOffset,
        hexDrawSize * animationScale,
        cellPaint,
        isSelected,
        number,
      );
    }

    // Draw modern lines for selections
    for (var selection in selectedNumberSets) {
      _drawModernLineForSet(canvas, center, selection);
    }

    // Draw flying hearts animation
    if (correctSelectionAnimation > 0) {
      _drawFlyingHearts(canvas, center);
    }

    // Draw drag indicator (only for human player)
    if (isDragging && currentDragPosition != null && currentPlayer == 1 && !isRobotThinking) {
      _drawModernDragIndicator(canvas, currentDragPosition!);
    }

    // Draw robot thinking indicator
    if (isRobotThinking) {
      _drawRobotThinkingEffect(canvas, center, size);
    }
  }

  void _drawRobotThinkingEffect(Canvas canvas, Offset center, Size size) {
    final thinkingPaint = Paint()
      ..color = playerColors[1].withValues(alpha: 0.3 * robotThinkingAnimation)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    // Draw pulsing circles around the grid
    for (int i = 0; i < 3; i++) {
      double radius = 50 + i * 30 + robotThinkingAnimation * 20;
      canvas.drawCircle(center, radius, thinkingPaint);
    }

    // Draw thinking particles
    for (int i = 0; i < 8; i++) {
      double angle = (i * Math.pi * 2 / 8) + (robotThinkingAnimation * Math.pi * 2);
      double distance = 80 + Math.sin(robotThinkingAnimation * Math.pi * 4) * 20;

      Offset particlePos = Offset(
        center.dx + Math.cos(angle) * distance,
        center.dy + Math.sin(angle) * distance,
      );

      final particlePaint = Paint()
        ..color = playerColors[1].withValues(alpha: robotThinkingAnimation * 0.8)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(particlePos, 3, particlePaint);
    }
  }

  void _drawModernDragIndicator(Canvas canvas, Offset position) {
    final indicatorPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          playerColors[currentPlayer - 1].withValues(alpha: 0.8),
          playerColors[currentPlayer - 1].withValues(alpha: 0.3),
        ],
      ).createShader(Rect.fromCenter(center: position, width: 30, height: 30));

    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(position, 12, indicatorPaint);
    canvas.drawCircle(position, 12, borderPaint);
  }

  void _drawAnimatedOuterBorder(Canvas canvas, Offset center, Size size) {
    final time = DateTime.now().millisecondsSinceEpoch / 1000.0;

    List<Color> borderColors = [
      Colors.purple.withValues(alpha: 0.8),
      Colors.blue.withValues(alpha: 0.8),
      Colors.cyan.withValues(alpha: 0.8),
      Colors.purple.withValues(alpha: 0.8),
    ];

    // Add robot thinking effect to border
    if (isRobotThinking) {
      borderColors = [
        playerColors[1].withValues(alpha: 0.8),
        playerColors[1].withValues(alpha: 0.6),
        playerColors[1].withValues(alpha: 0.4),
        playerColors[1].withValues(alpha: 0.8),
      ];
    }

    final outerBorderPaint = Paint()
      ..shader = SweepGradient(
        colors: borderColors,
        transform: GradientRotation(time + (isRobotThinking ? robotThinkingAnimation * Math.pi : 0)),
      ).createShader(Rect.fromCenter(center: center, width: 400, height: 400))
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;

    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.4),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCenter(center: center, width: 300, height: 300))
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    const double outerRadius = 38.0 * 1.6 * 3.5;

    // Draw animated glow with robot thinking effect
    canvas.save();
    double glowOffset = Math.sin(time) * 2;
    if (isRobotThinking) {
      glowOffset += Math.sin(robotThinkingAnimation * Math.pi * 4) * 3;
    }
    canvas.translate(glowOffset, Math.cos(time) * 2);
    _drawHexagon(canvas, center, outerRadius + 15, Paint(), glowPaint);
    canvas.restore();

    // Draw animated border
    _drawHexagon(canvas, center, outerRadius, Paint(), outerBorderPaint);
  }

  void _drawEnhancedTriangle(Canvas canvas, Offset center, Triangle triangle) {
    List<Offset> positions = triangle.vertices.map((number) => _getHexPosition(number, center)).toList();

    double centerX = (positions[0].dx + positions[1].dx + positions[2].dx) / 3;
    double centerY = (positions[0].dy + positions[1].dy + positions[2].dy) / 3;
    Offset triangleCenter = Offset(centerX, centerY);

    // Enhanced triangle with pulsing animation
    final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
    double pulse = 0.8 + 0.2 * Math.sin(time * 2);

    // Add robot thinking effect
    if (isRobotThinking && triangle.player == 2) {
      pulse += robotThinkingAnimation * 0.3;
    }

    final triangleFillPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          playerColors[triangle.player - 1].withValues(alpha: 0.6 * pulse),
          playerColors[triangle.player - 1].withValues(alpha: 0.02 * pulse),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCenter(center: triangleCenter, width: 120, height: 120));

    final triangleBorderPaint = Paint()
      ..color = playerColors[triangle.player - 1]
      ..strokeWidth = 3 + pulse
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, pulse * 2);

    final path = Path();
    path.moveTo(positions[0].dx, positions[0].dy);
    path.lineTo(positions[1].dx, positions[1].dy);
    path.lineTo(positions[2].dx, positions[2].dy);
    path.close();

    canvas.drawPath(path, triangleFillPaint);
    canvas.drawPath(path, triangleBorderPaint);

    // Draw animated heart with flying effect
    _drawAnimatedHeart(canvas, triangleCenter + heartFlyOffset * 50, triangle.player, triangle);
  }

  void _drawAnimatedHeart(Canvas canvas, Offset center, int player, Triangle triangle) {
    final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
    double bounce = 1.0 + 0.1 * Math.sin(time * 3);
    final rotation = Math.sin(time) * 0.1;

    // Add robot thinking effect
    if (isRobotThinking && player == 2) {
      bounce += robotThinkingAnimation * 0.2;
    }

    final heartPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          playerColors[triangle.player - 1],
          playerColors[triangle.player - 1],
          playerColors[triangle.player - 1],
        ],
      ).createShader(Rect.fromCenter(center: center, width: 20, height: 20));

    final heartGlowPaint = Paint()
      ..color = Colors.red.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final heartBorderPaint = Paint()
      ..color = playerColors[triangle.player - 1]
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    canvas.scale(bounce * (1.0 + correctSelectionAnimation * 0.5));

    const double size = 8.0;
    final path = Path();

    // Enhanced heart shape with more curves
    path.moveTo(0, size * 0.3);
    path.cubicTo(-size * 0.5, -size * 0.3, -size * 1.2, -size * 0.1, -size * 0.6, size * 0.2);
    path.cubicTo(-size * 0.2, size * 0.6, 0, size * 1.0, 0, size * 1.0);
    path.cubicTo(0, size * 1.0, size * 0.2, size * 0.6, size * 0.6, size * 0.2);
    path.cubicTo(size * 1.2, -size * 0.1, size * 0.5, -size * 0.3, 0, size * 0.3);

    // Draw heart glow
    canvas.drawPath(path, heartGlowPaint);
    // Draw heart fill
    canvas.drawPath(path, heartPaint);
    // Draw heart border
    canvas.drawPath(path, heartBorderPaint);

    canvas.restore();

    // Draw sparkle effects around heart
    if (correctSelectionAnimation > 0) {
      _drawHeartSparkles(canvas, center, correctSelectionAnimation);
    }
  }

  void _drawHeartSparkles(Canvas canvas, Offset center, double animation) {
    final sparklePaint = Paint()
      ..color = Colors.yellow.withValues(alpha: animation * 0.8)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 8; i++) {
      double angle = (i * Math.pi * 2) / 8;
      double distance = 20 + animation * 15;
      double sparkleSize = 3 + animation * 2;

      Offset sparklePos = Offset(
        center.dx + Math.cos(angle) * distance,
        center.dy + Math.sin(angle) * distance,
      );

      // Draw star-like sparkle
      canvas.drawLine(
        sparklePos + Offset(-sparkleSize, 0),
        sparklePos + Offset(sparkleSize, 0),
        sparklePaint,
      );
      canvas.drawLine(
        sparklePos + Offset(0, -sparkleSize),
        sparklePos + Offset(0, sparkleSize),
        sparklePaint,
      );
    }
  }

  void _drawEnhancedHexagon(Canvas canvas, Offset center, double size, Paint fillPaint, bool isSelected, int number) {
    final time = DateTime.now().millisecondsSinceEpoch / 1000.0;

    // Draw enhanced shadow for selected hexagons
    if (isSelected) {
      final shadowPaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

      canvas.save();
      canvas.translate(2, 2);
      _drawHexagon(canvas, center, size, shadowPaint, Paint());
      canvas.restore();
    }

    // Draw main hexagon
    _drawHexagon(canvas, center, size, fillPaint, Paint());

    // Add pulsing glow for selected hexagons
    if (isSelected) {
      final pulse = 0.7 + 0.3 * Math.sin(time * 4);
      final glowPaint = Paint()
        ..color = Colors.white.withValues(alpha: pulse * 0.4)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

      _drawHexagon(canvas, center, size + 2, Paint(), glowPaint);
    }

    // Draw pillar image or number with enhanced effects
    if (pillarImage != null) {
      _drawEnhancedPillarImage(canvas, center, size, isSelected, number);
    } else {
      _drawEnhancedNumberText(canvas, center, number, isSelected);
    }

    // Add selection ripple effect
    if (selectionAnimation > 1.0) {
      final ripplePaint = Paint()
        ..color = playerColors[currentPlayer - 1].withValues(
          alpha: (2.0 - selectionAnimation) * 0.5,
        )
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke;

      _drawHexagon(canvas, center, size * selectionAnimation, Paint(), ripplePaint);
    }
  }

  void _drawEnhancedPillarImage(Canvas canvas, Offset center, double size, bool isSelected, int number) {
    if (pillarImage == null) return;

    final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
    final paint = Paint();

    if (isSelected) {
      final glow = 0.8 + 0.2 * Math.sin(time * 5);
      paint.colorFilter = ColorFilter.mode(
        Colors.white.withValues(alpha: glow),
        BlendMode.modulate,
      );
    } else {
      paint.colorFilter = ColorFilter.mode(
        Colors.white.withValues(alpha: 0.8),
        BlendMode.modulate,
      );
    }

    double imageSize = size * 2.2;
    if (isSelected) {
      imageSize *= 1.1 + 0.1 * Math.sin(time * 4);
    }

    // Add robot thinking effect
    if (isRobotThinking && currentPlayer == 2) {
      imageSize *= 1.0 + robotThinkingAnimation * 0.05;
    }

    canvas.save();
    canvas.translate(center.dx, center.dy);
    if (isSelected) {
      canvas.rotate(Math.sin(time * 2) * 0.05);
    }

    Rect destRect = Rect.fromCenter(
      center: Offset.zero,
      width: imageSize,
      height: imageSize,
    );

    Rect srcRect = Rect.fromLTWH(
      0,
      0,
      pillarImage!.width.toDouble(),
      pillarImage!.height.toDouble(),
    );

    canvas.drawImageRect(pillarImage!, srcRect, destRect, paint);
    canvas.restore();
  }

  void _drawEnhancedNumberText(Canvas canvas, Offset center, int number, bool isSelected) {
    final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
    final float = Math.sin(time * 2 + number * 0.5) * 1;

    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    textPainter.text = TextSpan(
      text: number.toString(),
      style: TextStyle(
        color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.9),
        fontSize: isSelected ? 10 : 8,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
        shadows: [
          Shadow(
            offset: Offset(1, 1),
            blurRadius: isSelected ? 4 : 2,
            color: Colors.black.withValues(alpha: 0.6),
          ),
          if (isSelected)
            Shadow(
              offset: Offset.zero,
              blurRadius: 8,
              color: playerColors[currentPlayer - 1].withValues(alpha: 0.8),
            ),
        ],
      ),
    );

    textPainter.layout();
    final textOffset = Offset(
      center.dx - textPainter.width / 2,
      center.dy - textPainter.height / 2 + float,
    );
    textPainter.paint(canvas, textOffset);
  }

  void _drawModernLineForSet(Canvas canvas, Offset center, PlayerSelection selection) {
    if (selection.numbers.length < 2) return;

    final positions = selection.numbers.map((number) => _getHexPosition(number, center)).toList();

    // Modern line with gradient and glow
    final linePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          playerColors[selection.player - 1],
          playerColors[selection.player - 1].withValues(alpha: 0.8),
        ],
      ).createShader(Rect.fromPoints(positions.first, positions.last))
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final glowPaint = Paint()
      ..color = playerColors[selection.player - 1].withValues(alpha: 0.4)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final path = Path();
    path.moveTo(positions.first.dx, positions.first.dy);
    for (int i = 1; i < positions.length; i++) {
      path.lineTo(positions[i].dx, positions[i].dy);
    }

    // Draw glow
    canvas.drawPath(path, glowPaint);

    // Draw main line
    canvas.drawPath(path, linePaint);
  }

  void _drawFlyingHearts(Canvas canvas, Offset center) {
    final heartPositions = [
      center + Offset(-50, -30),
      center + Offset(50, -30),
      center + Offset(0, -60),
      center + Offset(-30, 40),
      center + Offset(30, 40),
    ];

    for (int i = 0; i < heartPositions.length; i++) {
      final heartCenter = heartPositions[i] + heartFlyOffset * (50 + i * 20);
      final scale = correctSelectionAnimation * (1.0 + i * 0.1);

      if (scale > 0) {
        _drawFlyingHeart(canvas, heartCenter, scale, i);
      }
    }
  }

  void _drawFlyingHeart(Canvas canvas, Offset center, double scale, int index) {
    final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
    final rotation = Math.sin(time * 3 + index) * 0.5;
    final alpha = (1.0 - correctSelectionAnimation).clamp(0.0, 1.0);

    final heartPaint = Paint()
      ..color = Colors.red.withValues(alpha: alpha * 0.8)
      ..style = PaintingStyle.fill;

    final glowPaint = Paint()
      ..color = Colors.red.withValues(alpha: alpha * 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    canvas.scale(scale * 0.5);

    const double size = 6.0;
    final path = Path();

    path.moveTo(0, size * 0.3);
    path.cubicTo(-size * 0.5, -size * 0.2, -size, -size * 0.2, -size * 0.5, size * 0.1);
    path.cubicTo(-size * 0.2, size * 0.4, 0, size * 0.8, 0, size * 0.8);
    path.cubicTo(0, size * 0.8, size * 0.2, size * 0.4, size * 0.5, size * 0.1);
    path.cubicTo(size, -size * 0.2, size * 0.5, -size * 0.2, 0, size * 0.3);

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, heartPaint);

    canvas.restore();
  }

  void _drawHexagon(Canvas canvas, Offset center, double size, Paint fillPaint, Paint strokePaint, {double rotation = 0.525}) {
    final path = Path();
    for (int i = 0; i < 6; i++) {
      double angle = (i * Math.pi * 2) / 6 + rotation;
      double x = center.dx + size * Math.cos(angle);
      double y = center.dy + size * Math.sin(angle);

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

  Offset _getHexPosition(int number, Offset center) {
    Map<int, HexPoint> hexMap = controller.createHexagonalMapping();
    HexPoint hex = hexMap[number] ?? HexPoint(0, 0, 0);

    double x = hexSpacing * (3.0 / 2.0 * hex.q);
    double y = hexSpacing * (Math.sqrt(3) / 2.0 * hex.q + Math.sqrt(3) * hex.r);

    return Offset(center.dx + x, center.dy + y);
  }

  bool _isUnderDrag(int number, Offset center) {
    if (currentDragPosition == null) return false;

    Offset hexCenter = _getHexPosition(number, center);
    double distance = (currentDragPosition! - hexCenter).distance;

    return distance <= dragDetectionRadius;
  }

  @override
  bool shouldRepaint(covariant EnhancedRobotHexagonalPainter oldDelegate) {
    return oldDelegate.selectedNumbers != selectedNumbers ||
        oldDelegate.selectedNumberSets != selectedNumberSets ||
        oldDelegate.playerTriangles != playerTriangles ||
        oldDelegate.isDragging != isDragging ||
        oldDelegate.currentDragPosition != currentDragPosition ||
        oldDelegate.currentPlayer != currentPlayer ||
        oldDelegate.selectionAnimation != selectionAnimation ||
        oldDelegate.wrongSelectionAnimation != wrongSelectionAnimation ||
        oldDelegate.correctSelectionAnimation != correctSelectionAnimation ||
        oldDelegate.heartFlyOffset != heartFlyOffset ||
        oldDelegate.isRobotThinking != isRobotThinking ||
        oldDelegate.robotThinkingAnimation != robotThinkingAnimation;
  }
}