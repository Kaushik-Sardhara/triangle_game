import 'dart:math' as Math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:triangle_game/utils/widget/background_widget.dart';

import 'controller/three_player_controller.dart';

class ThreePlayerGame extends StatelessWidget {
  const ThreePlayerGame({super.key});

  @override
  Widget build(BuildContext context) {
    final ThreePlayerGameController controller = Get.put(ThreePlayerGameController());

    return BackGroundWidget(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(

          children: [
            SizedBox(height: 30,),
            // Modern App Bar
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: Image.asset(
                      "assets/ui/back1.png",
                      height: 52.r,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      "Triangle Game",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: controller.resetGame,
                    icon: Image.asset(
                      "assets/ui/reload1.png",
                      height: 50.r,
                    ),
                  ),
                ],
              ),
            ),

            // // Player Score Cards
            // Container(
            //   margin: const EdgeInsets.symmetric(horizontal: 16),
            //   height: 120,
            //   child: Obx(
            //         () => Row(
            //       children: List.generate(
            //         3,
            //             (index) => Expanded(
            //           child: Container(
            //             margin: const EdgeInsets.symmetric(horizontal: 4),
            //             decoration: BoxDecoration(
            //               gradient: LinearGradient(
            //                 begin: Alignment.topLeft,
            //                 end: Alignment.bottomRight,
            //                 colors: [
            //                   controller.playerColors[index].withValues(alpha: 0.8),
            //                   controller.playerColors[index].withValues(alpha: 0.6),
            //                 ],
            //               ),
            //               borderRadius: BorderRadius.circular(20),
            //               border: controller.currentPlayer.value == index + 1 ? Border.all(color: Colors.amber, width: 3) : null,
            //               boxShadow: [
            //                 BoxShadow(
            //                   color: controller.playerColors[index].withValues(alpha: 0.3),
            //                   blurRadius: 10,
            //                   offset: const Offset(0, 5),
            //                 ),
            //               ],
            //             ),
            //             child: Column(
            //               mainAxisAlignment: MainAxisAlignment.center,
            //               children: [
            //                 CircleAvatar(
            //                   backgroundColor: Colors.white,
            //                   radius: 20,
            //                   child: Icon(
            //                     Icons.person,
            //                     color: controller.playerColors[index],
            //                     size: 24,
            //                   ),
            //                 ),
            //                 const SizedBox(height: 8),
            //                 Text(
            //                   controller.playerNames[index],
            //                   style: const TextStyle(
            //                     color: Colors.white,
            //                     fontSize: 12,
            //                     fontWeight: FontWeight.bold,
            //                   ),
            //                 ),
            //                 Text(
            //                   "Score: ${controller.playerScores[index]}",
            //                   style: const TextStyle(
            //                     color: Colors.white70,
            //                     fontSize: 11,
            //                   ),
            //                 ),
            //               ],
            //             ),
            //           ),
            //         ),
            //       ),
            //     ),
            //   ),
            // ),
            // // Hearts Display
            // Container(
            //   margin: const EdgeInsets.all(16),
            //   padding: const EdgeInsets.all(16),
            //   decoration: BoxDecoration(
            //     color: Colors.white.withValues(alpha: 0.1),
            //     borderRadius: BorderRadius.circular(20),
            //     border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            //   ),
            //   child: Column(
            //     children: [
            //       const Text(
            //         "Hearts Remaining",
            //         style: TextStyle(
            //           color: Colors.white,
            //           fontSize: 16,
            //           fontWeight: FontWeight.bold,
            //         ),
            //       ),
            //       const SizedBox(height: 12),
            //       Obx(
            //             () => Row(
            //           children: List.generate(
            //             3,
            //                 (index) => Expanded(
            //               child: Column(
            //                 children: [
            //                   Text(
            //                     controller.playerNames[index],
            //                     style: const TextStyle(
            //                       color: Colors.white70,
            //                       fontSize: 12,
            //                     ),
            //                   ),
            //                   const SizedBox(height: 4),
            //                   Row(
            //                     mainAxisAlignment: MainAxisAlignment.center,
            //                     children: [
            //                       Icon(
            //                         Icons.favorite,
            //                         color: controller.playerColors[index],
            //                         size: 20,
            //                       ),
            //                       const SizedBox(width: 4),
            //                       Text(
            //                         "${controller.playerHearts[index]}",
            //                         style: const TextStyle(
            //                           color: Colors.white,
            //                           fontSize: 18,
            //                           fontWeight: FontWeight.bold,
            //                         ),
            //                       ),
            //                     ],
            //                   ),
            //                 ],
            //               ),
            //             ),
            //           ),
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
            // // Status Message
            // Container(
            //   margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            //   padding: const EdgeInsets.all(16),
            //   decoration: BoxDecoration(
            //     color: Colors.white.withValues(alpha: 0.1),
            //     borderRadius: BorderRadius.circular(16),
            //     border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            //   ),
            //   child: Obx(
            //         () => Text(
            //       controller.selectionStatus.value,
            //       style: const TextStyle(
            //         color: Colors.white,
            //         fontSize: 14,
            //         fontWeight: FontWeight.w500,
            //       ),
            //       textAlign: TextAlign.center,
            //     ),
            //   ),
            // ),
            // // Game Grid
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              height: 125,
              child: Obx(
                () => Column(
                  children: [
                    // Top row (Players 1 & 2)
                    Expanded(
                      child: Row(
                        children: List.generate(
                          2,
                          (index) {
                            int playerIndex = index;
                            return Expanded(
                              child: Stack(
                                children: [
                                  Container(
                                    width: Get.width,
                                    margin: EdgeInsets.only(
                                      left: 40,
                                      right: 4,
                                      top: 14,
                                      bottom: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Color(0xffeaddcc),
                                      borderRadius: BorderRadius.circular(16),
                                      border: controller.currentPlayer.value == index + 1
                                          ? Border.all(color: Color(0xffe76c2b), width: 3)
                                          : Border.all(
                                              color: Colors.white24,
                                              width: 3,
                                            ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: controller.playerColors[index].withValues(alpha: 0.3),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        CircleAvatar(
                                          backgroundColor: Colors.transparent,
                                          radius: 10,
                                          child: Icon(
                                            Icons.person,
                                            color: Colors.transparent,
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          "Hearts Remaining",
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Container(
                                          height: 20,
                                          margin: EdgeInsets.all(4),
                                          child: ListView.builder(
                                            itemCount: controller.playerHearts[playerIndex],
                                            scrollDirection: Axis.horizontal,
                                            itemBuilder: (context, index) {
                                              return Icon(
                                                Icons.favorite_rounded,
                                                color: controller.playerColors[playerIndex].withValues(alpha: 0.8),
                                                size: 15,
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.topLeft,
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
                                      child: Text(
                                        "${controller.playerNames[index]}",
                                        style: TextStyle(
                                          fontSize: 25,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  // color: Colors.white.withValues(alpha: 0.05),
                  // borderRadius: BorderRadius.circular(20),
                  // border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: ModernHexagonalGrid(controller: controller),
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              height: 125,
              child: Obx(
                () => Column(
                  children: [
                    // Top row (Players 1 & 2)
                    Expanded(
                      child: Row(
                        children: List.generate(
                          2,
                          (index) {
                            int playerIndex = index + 2;
                            return Expanded(
                              child: index == 1
                                  ? SizedBox()
                                  : Stack(
                                      children: [
                                        Container(
                                          width: Get.width,
                                          margin: EdgeInsets.only(
                                            left: 40,
                                            right: 4,
                                            top: 14,
                                            bottom: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Color(0xffeaddcc),
                                            borderRadius: BorderRadius.circular(16),
                                            border: controller.currentPlayer.value == playerIndex + 1
                                                ? Border.all(color: Color(0xffe76c2b), width: 3)
                                                : Border.all(
                                                    color: Colors.white24,
                                                    width: 3,
                                                  ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: controller.playerColors[index].withValues(alpha: 0.3),
                                                blurRadius: 8,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              CircleAvatar(
                                                backgroundColor: Colors.transparent,
                                                radius: 10,
                                                child: Icon(
                                                  Icons.person,
                                                  color: Colors.transparent,
                                                  size: 20,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                "Hearts Remaining",
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Container(
                                                height: 20,
                                                margin: EdgeInsets.all(4),
                                                child: ListView.builder(
                                                  itemCount: controller.playerHearts[playerIndex],
                                                  scrollDirection: Axis.horizontal,
                                                  itemBuilder: (context, index) {
                                                    return Icon(
                                                      Icons.favorite_rounded,
                                                      color: controller.playerColors[playerIndex].withValues(alpha: 0.8),
                                                      size: 15,
                                                    );
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Align(
                                          alignment: Alignment.topLeft,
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
                                            child: Text(
                                              controller.playerNames[playerIndex],
                                              style: TextStyle(
                                                fontSize: 25,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 30,),

            // Modern Control Buttons
            // Container(
            //   padding: const EdgeInsets.all(20),
            //   child: Row(
            //     children: [
            //       Expanded(
            //         child: Container(
            //           height: 56,
            //           decoration: BoxDecoration(
            //             gradient: const LinearGradient(
            //               colors: [Color(0xFFFF7043), Color(0xFFFF5722)],
            //             ),
            //             borderRadius: BorderRadius.circular(16),
            //             boxShadow: [
            //               BoxShadow(
            //                 color: Colors.orange.withValues(alpha: 0.3),
            //                 blurRadius: 10,
            //                 offset: const Offset(0, 5),
            //               ),
            //             ],
            //           ),
            //           child: ElevatedButton(
            //             onPressed: controller.resetGame,
            //             style: ElevatedButton.styleFrom(
            //               backgroundColor: Colors.transparent,
            //               shadowColor: Colors.transparent,
            //               shape: RoundedRectangleBorder(
            //                 borderRadius: BorderRadius.circular(16),
            //               ),
            //             ),
            //             child: const Row(
            //               mainAxisAlignment: MainAxisAlignment.center,
            //               children: [
            //                 Icon(Icons.refresh, color: Colors.white),
            //                 SizedBox(width: 8),
            //                 Text(
            //                   "New Game",
            //                   style: TextStyle(
            //                     color: Colors.white,
            //                     fontSize: 16,
            //                     fontWeight: FontWeight.bold,
            //                   ),
            //                 ),
            //               ],
            //             ),
            //           ),
            //         ),
            //       ),
            //       const SizedBox(width: 16),
            //       Expanded(
            //         child: Container(
            //           height: 56,
            //           decoration: BoxDecoration(
            //             gradient: const LinearGradient(
            //               colors: [Color(0xFF66BB6A), Color(0xFF4CAF50)],
            //             ),
            //             borderRadius: BorderRadius.circular(16),
            //             boxShadow: [
            //               BoxShadow(
            //                 color: Colors.green.withValues(alpha: 0.3),
            //                 blurRadius: 10,
            //                 offset: const Offset(0, 5),
            //               ),
            //             ],
            //           ),
            //           child: Obx(
            //                 () => ElevatedButton(
            //               onPressed: controller.selectedNumberSets.isNotEmpty ? controller.endGame : null,
            //               style: ElevatedButton.styleFrom(
            //                 backgroundColor: Colors.transparent,
            //                 shadowColor: Colors.transparent,
            //                 shape: RoundedRectangleBorder(
            //                   borderRadius: BorderRadius.circular(16),
            //                 ),
            //               ),
            //               child: const Row(
            //                 mainAxisAlignment: MainAxisAlignment.center,
            //                 children: [
            //                   Icon(Icons.flag, color: Colors.white),
            //                   SizedBox(width: 8),
            //                   Text(
            //                     "End Game",
            //                     style: TextStyle(
            //                       color: Colors.white,
            //                       fontSize: 16,
            //                       fontWeight: FontWeight.bold,
            //                     ),
            //                   ),
            //                 ],
            //               ),
            //             ),
            //           ),
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}

class ModernHexagonalGrid extends StatefulWidget {
  final ThreePlayerGameController controller;

  const ModernHexagonalGrid({Key? key, required this.controller}) : super(key: key);

  @override
  State<ModernHexagonalGrid> createState() => _ModernHexagonalGridState();
}

class _ModernHexagonalGridState extends State<ModernHexagonalGrid> {
  ui.Image? pillarImage;

  @override
  void initState() {
    super.initState();
    _loadPillarImage();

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

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return GestureDetector(
          onPanStart: widget.controller.handlePanStart,
          onPanUpdate: (details) => widget.controller.handlePanUpdate(details, size),
          onPanEnd: widget.controller.handlePanEnd,
          child: Obx(
            () => CustomPaint(
              size: Size.infinite,
              painter: ModernHexagonalPainter(
                selectedNumbers: widget.controller.selectedNumbers.toList(),
                selectedNumberSets: widget.controller.selectedNumberSets.toList(),
                playerTriangles: widget.controller.playerTriangles.toList(),
                isDragging: widget.controller.isDragging.value,
                currentDragPosition: widget.controller.currentDragPosition.value,
                currentPlayer: widget.controller.currentPlayer.value,
                playerColors: widget.controller.playerColors,
                controller: widget.controller,
                pillarImage: pillarImage,
              ),
            ),
          ),
        );
      },
    );
  }
}

class ModernHexagonalPainter extends CustomPainter {
  final List<int> selectedNumbers;
  final List<PlayerSelection> selectedNumberSets;
  final List<Triangle> playerTriangles;
  final bool isDragging;
  final Offset? currentDragPosition;
  final int currentPlayer;
  final List<Color> playerColors;
  final ThreePlayerGameController controller;
  final ui.Image? pillarImage;

  ModernHexagonalPainter({
    required this.selectedNumbers,
    required this.selectedNumberSets,
    required this.playerTriangles,
    required this.isDragging,
    required this.currentDragPosition,
    required this.currentPlayer,
    required this.playerColors,
    required this.controller,
    this.pillarImage,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Modern paint styles
    final basePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;

    final List<Paint> playerPaints = playerColors
        .map((color) => Paint()
          ..shader = LinearGradient(
            colors: [color, color.withValues(alpha: 0.7)],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
          ..style = PaintingStyle.fill)
        .toList();

    final borderPaint = Paint()
      ..color = Colors.transparent
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final dragPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          playerColors[currentPlayer - 1].withValues(alpha: 0.8),
          playerColors[currentPlayer - 1].withValues(alpha: 0.4),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));


    const double hexSize = 16.0;
    const double hexSpacing = hexSize * 2.2;
    final center = Offset(size.width / 2, size.height / 2);

    // Draw outer hexagonal border with glow effect
    outerHexagonalBorder(canvas, center, size);

    // Draw triangles with modern styling

    for (Triangle triangle in playerTriangles) {
      _drawModernTriangle(canvas, center, hexSpacing, triangle);
    }

    // Draw hexagons with modern styling
    for (int number = 1; number <= 37; number++) {
      PlayerSelection? selection = selectedNumberSets.firstWhere(
        (set) => set.numbers.contains(number),
        orElse: () => PlayerSelection(numbers: [], player: 0),
      );

      bool isSelected = selectedNumbers.contains(number) || selection.numbers.isNotEmpty;
      int selectedByPlayer = selection.player;

      Offset hexCenter = _getHexPosition(number, center, hexSpacing);

      Paint cellPaint = basePaint;
      if (selectedByPlayer > 0 && selectedByPlayer <= 3) {
        cellPaint = playerPaints[selectedByPlayer - 1];
      } else if (selectedNumbers.contains(number)) {
        cellPaint = playerPaints[currentPlayer - 1];
      } else if (isDragging && _isUnderDrag(number, center, hexSpacing)) {
        cellPaint = dragPaint;
      }

      // Draw modern hexagon with shadow
      _drawModernHexagon(canvas, hexCenter, hexSize, cellPaint, borderPaint, isSelected);

      // Draw number with modern styling
      if (pillarImage != null) {
        _drawPillarImage(canvas, hexCenter, hexSize, isSelected);
      } else {
        // Fallback to text if image not loaded
        _drawNumberText(canvas, hexCenter, number, isSelected);
      }
    }

    // Draw modern lines for selections
    for (var selection in selectedNumberSets) {
      _drawModernLineForSet(canvas, center, hexSpacing, selection);
    }

    // Draw modern drag indicator
    if (isDragging && currentDragPosition != null) {
      _drawModernDragIndicator(canvas, currentDragPosition!);
    }
  }
// Add this method as a class method (not inside the for loop)
  void _drawPillarImage(Canvas canvas, Offset center, double size, bool isSelected) {
    if (pillarImage == null) return;

    final paint = Paint();

    // Apply color filter if selected
    if (isSelected) {
      paint.colorFilter = ColorFilter.mode(
        Colors.white.withValues(alpha: 0.9),
        BlendMode.modulate,
      );
    } else {
      paint.colorFilter = ColorFilter.mode(
        Colors.white.withValues(alpha: 0.8),
        BlendMode.modulate,
      );
    }

    // Calculate image size
    double imageSize = size * 2; // Adjust this multiplier as needed

    Rect destRect = Rect.fromCenter(
      center: center,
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
  }

  // Add this method for text fallback
  void _drawNumberText(Canvas canvas, Offset center, int number, bool isSelected) {
    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    textPainter.text = TextSpan(
      text: number.toString(),
      style: TextStyle(
        color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.9),
        fontSize: 8,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
        shadows: isSelected
            ? [
          const Shadow(
            offset: Offset(1, 1),
            blurRadius: 2,
            color: Colors.black26,
          ),
        ]
            : null,
      ),
    );
    textPainter.layout();
    final textOffset = Offset(
      center.dx - textPainter.width / 2,
      center.dy - textPainter.height / 2,
    );
    textPainter.paint(canvas, textOffset);
  }

  void outerHexagonalBorder(Canvas canvas, Offset center, Size size) {
    final outerBorderPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withValues(alpha: 0.6),
          Colors.white.withValues(alpha: 0.3),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke;

    final glowPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    const double outerRadius = 36.0 * 1.8 * 3.5;

    // Draw glow effect
    _drawHexagon(canvas, center, outerRadius + 5, Paint(), glowPaint);

    // Draw main border
    _drawHexagon(canvas, center, outerRadius, Paint(), outerBorderPaint);
  }

  void _drawModernTriangle(Canvas canvas, Offset center, double spacing, Triangle triangle) {
    List<Offset> positions = triangle.vertices.map((number) => _getHexPosition(number, center, spacing)).toList();

    double centerX = (positions[0].dx + positions[1].dx + positions[2].dx) / 3;
    double centerY = (positions[0].dy + positions[1].dy + positions[2].dy) / 3;
    Offset triangleCenter = Offset(centerX, centerY);

    // Modern triangle with gradient
    final triangleFillPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          playerColors[triangle.player - 1].withValues(alpha: 0.4),
          playerColors[triangle.player - 1].withValues(alpha: 0.1),
        ],
      ).createShader(Rect.fromCenter(center: triangleCenter, width: 100, height: 100));

    final triangleBorderPaint = Paint()
      ..color = playerColors[triangle.player - 1]
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    path.moveTo(positions[0].dx, positions[0].dy);
    path.lineTo(positions[1].dx, positions[1].dy);
    path.lineTo(positions[2].dx, positions[2].dy);
    path.close();

    canvas.drawPath(path, triangleFillPaint);
    canvas.drawPath(path, triangleBorderPaint);

    _drawHeart(canvas, triangleCenter, triangle.player,triangle);
  }

  void _drawHeart(Canvas canvas, Offset center, int player, Triangle triangle) {
    final heartPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          playerColors[triangle.player - 1],
          playerColors[triangle.player - 1],
        ],
      ).createShader(Rect.fromCenter(center: center, width: 20, height: 20));

    final heartBorderPaint = Paint()
      ..color = playerColors[triangle.player - 1]
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final shadowPaint = Paint()
      ..color = Colors.black26
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    const double size = 10.0;
    final path = Path();

    // Modern heart shape
    path.moveTo(center.dx, center.dy + size * 0.3);
    path.cubicTo(center.dx - size * 0.5, center.dy - size * 0.2, center.dx - size, center.dy - size * 0.2, center.dx - size * 0.5,
        center.dy + size * 0.1);
    path.cubicTo(center.dx - size * 0.2, center.dy + size * 0.4, center.dx, center.dy + size * 0.8, center.dx, center.dy + size * 0.8);
    path.cubicTo(
        center.dx, center.dy + size * 0.8, center.dx + size * 0.2, center.dy + size * 0.4, center.dx + size * 0.5, center.dy + size * 0.1);
    path.cubicTo(
        center.dx + size, center.dy - size * 0.2, center.dx + size * 0.5, center.dy - size * 0.2, center.dx, center.dy + size * 0.3);

    // Draw shadow
    canvas.save();
    canvas.translate(1, 1);
    canvas.drawPath(path, shadowPaint);
    canvas.restore();

    // Draw heart
    canvas.drawPath(path, heartPaint);
    canvas.drawPath(path, heartBorderPaint);
  }

  void _drawModernHexagon(Canvas canvas, Offset center, double size, Paint fillPaint, Paint strokePaint, bool isSelected) {
    // Draw shadow for selected hexagons
    if (isSelected) {
      final shadowPaint = Paint()
        ..color = Colors.black26
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

      canvas.save();
      canvas.translate(2, 2);
      _drawHexagon(canvas, center, size, shadowPaint, Paint());
      canvas.restore();
    }

    // Draw main hexagon
    _drawHexagon(canvas, center, size, fillPaint, strokePaint);

    // Add inner glow for selected hexagons
    if (isSelected) {
      final glowPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke;

      _drawHexagon(canvas, center, size - 2, Paint(), glowPaint);
    }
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

  void _drawModernLineForSet(Canvas canvas, Offset center, double spacing, PlayerSelection selection) {
    if (selection.numbers.length < 2) return;

    final positions = selection.numbers.map((number) => _getHexPosition(number, center, spacing)).toList();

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

  Offset _getHexPosition(int number, Offset center, double spacing) {
    Map<int, HexPoint> hexMap = controller.createHexagonalMapping();
    HexPoint hex = hexMap[number] ?? HexPoint(0, 0, 0);

    double x = spacing * (3.0 / 2.0 * hex.q);
    double y = spacing * (Math.sqrt(3) / 2.0 * hex.q + Math.sqrt(3) * hex.r);

    return Offset(center.dx + x, center.dy + y);
  }

  bool _isUnderDrag(int number, Offset center, double spacing) {
    if (currentDragPosition == null) return false;

    Offset hexCenter = _getHexPosition(number, center, spacing);
    double distance = (currentDragPosition! - hexCenter).distance;
    return distance <= 30.0;
  }

  @override
  bool shouldRepaint(covariant ModernHexagonalPainter oldDelegate) {
    return oldDelegate.selectedNumbers != selectedNumbers ||
        oldDelegate.selectedNumberSets != selectedNumberSets ||
        oldDelegate.playerTriangles != playerTriangles ||
        oldDelegate.isDragging != isDragging ||
        oldDelegate.currentDragPosition != currentDragPosition ||
        oldDelegate.currentPlayer != currentPlayer;
  }
}
