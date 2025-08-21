// import 'dart:math' as Math;
// import 'dart:typed_data';
// import 'dart:ui' as ui;
//
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
//
// import 'contr.dart';
//
// class BackgroundWidget extends StatelessWidget {
//   final Widget child;
//
//   const BackgroundWidget({Key? key, required this.child}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             Color(0xFF1A1A2E),
//             Color(0xFF16213E),
//           ],
//         ),
//       ),
//       child: child,
//     );
//   }
// }
//
// class FourPlayerGame extends StatelessWidget {
//   const FourPlayerGame({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final FourPlayerGameController controller = Get.put(FourPlayerGameController());
//
//     return BackgroundWidget(
//       child: Scaffold(
//         body: BackdropFilter(
//           filter: ui.ImageFilter.blur(
//             sigmaX: 10,
//             sigmaY: 10,
//           ),
//           child: Column(
//             children: [
//               const SizedBox(height: 25),
//               // Animated App Bar
//               TweenAnimationBuilder(
//                 tween: Tween<double>(begin: 0, end: 1),
//                 duration: const Duration(milliseconds: 800),
//                 curve: Curves.elasticOut,
//                 builder: (context, double value, child) {
//                   return Transform.scale(
//                     scale: value,
//                     child: Container(
//                       padding: const EdgeInsets.only(top: 20, bottom: 20, right: 0, left: 0),
//                       child: Row(
//                         children: [
//                           AnimatedContainer(
//                             duration: const Duration(milliseconds: 300),
//                             child: IconButton(
//                               onPressed: () => Get.back(),
//                               icon: TweenAnimationBuilder(
//                                 tween: Tween<double>(begin: 0, end: 1),
//                                 duration: const Duration(milliseconds: 600),
//                                 curve: Curves.bounceOut,
//                                 builder: (context, double value, child) {
//                                   return Transform.scale(
//                                     scale: value,
//                                     child: Image.asset(
//                                       "assets/ui/back.png",
//                                       height: 52.r,
//                                     ),
//                                   );
//                                 },
//                               ),
//                             ),
//                           ),
//                           Expanded(
//                             child: ShaderMask(
//                               shaderCallback: (bounds) => LinearGradient(
//                                 colors: [Colors.white, Colors.blue.shade200, Colors.purple.shade200],
//                               ).createShader(bounds),
//                               child: const Text(
//                                 "4 x 4",
//                                 textAlign: TextAlign.center,
//                                 style: TextStyle(
//                                   color: Colors.white,
//                                   fontSize: 30,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                           ),
//                           AnimatedContainer(
//                             duration: const Duration(milliseconds: 300),
//                             child: IconButton(
//                               onPressed: controller.resetGame,
//                               icon: TweenAnimationBuilder(
//                                 tween: Tween<double>(begin: 0, end: 1),
//                                 duration: const Duration(milliseconds: 600),
//                                 curve: Curves.bounceOut,
//                                 builder: (context, double value, child) {
//                                   return Transform.rotate(
//                                     angle: value * 2 * Math.pi,
//                                     child: Transform.scale(
//                                       scale: value,
//                                       child: Image.asset(
//                                         "assets/ui/reload.png",
//                                         height: 50.r,
//                                       ),
//                                     ),
//                                   );
//                                 },
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//
//               // Animated Player Score Cards - Top Row
//               AnimatedPlayerCards(controller: controller, isTopRow: true),
//
//               // Game Grid
//               Expanded(
//                 child: TweenAnimationBuilder(
//                   tween: Tween<double>(begin: 0, end: 1),
//                   duration: const Duration(milliseconds: 1000),
//                   curve: Curves.elasticOut,
//                   builder: (context, double value, child) {
//                     return Transform.scale(
//                       scale: value,
//                       child: Container(
//                         margin: const EdgeInsets.all(16),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withValues(alpha: 0.05),
//                           borderRadius: BorderRadius.circular(20),
//                           border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.purple.withValues(alpha: 0.3),
//                               blurRadius: 20,
//                               spreadRadius: 2,
//                             ),
//                           ],
//                         ),
//                         child: ClipRRect(
//                           borderRadius: BorderRadius.circular(20),
//                           child: EnhancedHexagonalGrid(controller: controller),
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//
//               // Animated Player Score Cards - Bottom Row
//               AnimatedPlayerCards(controller: controller, isTopRow: false),
//
//               const SizedBox(height: 25),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class AnimatedPlayerCards extends StatelessWidget {
//   final FourPlayerGameController controller;
//   final bool isTopRow;
//
//   const AnimatedPlayerCards({
//     Key? key,
//     required this.controller,
//     required this.isTopRow,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 16),
//       height: 125,
//       child: Obx(
//             () => TweenAnimationBuilder(
//           tween: Tween<double>(begin: 0, end: 1),
//           duration: const Duration(milliseconds: 800),
//           curve: Curves.elasticOut,
//           builder: (context, double value, child) {
//             return Transform.scale(
//               scale: value,
//               child: Column(
//                 children: [
//                   Expanded(
//                     child: Row(
//                       children: List.generate(
//                         2,
//                             (index) {
//                           int playerIndex = isTopRow ? index : index + 2;
//                           return Expanded(
//                             child: AnimatedPlayerCard(
//                               controller: controller,
//                               playerIndex: playerIndex,
//                               animationDelay: index * 200,
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }
//
// class AnimatedPlayerCard extends StatefulWidget {
//   final FourPlayerGameController controller;
//   final int playerIndex;
//   final int animationDelay;
//
//   const AnimatedPlayerCard({
//     Key? key,
//     required this.controller,
//     required this.playerIndex,
//     required this.animationDelay,
//   }) : super(key: key);
//
//   @override
//   _AnimatedPlayerCardState createState() => _AnimatedPlayerCardState();
// }
//
// class _AnimatedPlayerCardState extends State<AnimatedPlayerCard>
//     with TickerProviderStateMixin {
//   late AnimationController _pulseController;
//   late AnimationController _heartController;
//   late Animation<double> _pulseAnimation;
//   late Animation<double> _heartAnimation;
//
//   @override
//   void initState() {
//     super.initState();
//     _pulseController = AnimationController(
//       duration: const Duration(milliseconds: 1000),
//       vsync: this,
//     );
//     _heartController = AnimationController(
//       duration: const Duration(milliseconds: 300),
//       vsync: this,
//     );
//
//     _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
//       CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
//     );
//     _heartAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
//       CurvedAnimation(parent: _heartController, curve: Curves.elasticOut),
//     );
//
//     _pulseController.repeat(reverse: true);
//
//     Future.delayed(Duration(milliseconds: widget.animationDelay), () {
//       if (mounted) _pulseController.forward();
//     });
//
//     widget.controller.playerHearts.listen((hearts) {
//       if (hearts[widget.playerIndex] < _heartController.isAnimating ? 1 : hearts[widget.playerIndex]) {
//         _animateHeartRemoval();
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _pulseController.dispose();
//     _heartController.dispose();
//     super.dispose();
//   }
//
//   void _animateHeartRemoval() {
//     _heartController.forward().then((_) {
//       _heartController.reset();
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Obx(() {
//       bool isCurrentPlayer = widget.controller.currentPlayer.value == widget.playerIndex + 1;
//
//       return AnimatedBuilder(
//         animation: isCurrentPlayer ? _pulseAnimation : const AlwaysStoppedAnimation(1.0),
//         builder: (context, child) {
//           return Transform.scale(
//             scale: isCurrentPlayer ? _pulseAnimation.value : 1.0,
//             child: Stack(
//               children: [
//                 AnimatedContainer(
//                   duration: const Duration(milliseconds: 500),
//                   curve: Curves.elasticOut,
//                   width: Get.width,
//                   margin: const EdgeInsets.only(
//                     left: 40,
//                     right: 4,
//                     top: 14,
//                     bottom: 4,
//                   ),
//                   decoration: BoxDecoration(
//                     gradient: const LinearGradient(
//                       colors: [
//                         Color(0xffeaddcc),
//                         Color(0xfff5e9d6),
//                       ],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     borderRadius: BorderRadius.circular(16),
//                     border: isCurrentPlayer
//                         ? const Border.all(color: Color(0xffe76c2b), width: 3)
//                         : const Border.all(color: Colors.white24, width: 3),
//                     boxShadow: [
//                       BoxShadow(
//                         color: widget.controller.playerColors[widget.playerIndex].withValues(alpha: 0.4),
//                         blurRadius: isCurrentPlayer ? 15 : 8,
//                         offset: const Offset(0, 4),
//                       ),
//                       if (isCurrentPlayer)
//                         BoxShadow(
//                           color: Colors.white.withValues(alpha: 0.3),
//                           blurRadius: 20,
//                           spreadRadius: 2,
//                         ),
//                     ],
//                   ),
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       const SizedBox(height: 6),
//                       ShaderMask(
//                         shaderCallback: (bounds) => LinearGradient(
//                           colors: [Colors.black, Colors.grey.shade600],
//                         ).createShader(bounds),
//                         child: const Text(
//                           "Hearts Remaining",
//                           style: TextStyle(
//                             color: Colors.black,
//                             fontSize: 14,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                       AnimatedHeartsDisplay(
//                         controller: widget.controller,
//                         playerIndex: widget.playerIndex,
//                         onHeartRemoved: _animateHeartRemoval,
//                       ),
//                     ],
//                   ),
//                 ),
//                 Align(
//                   alignment: Alignment.topLeft,
//                   child: TweenAnimationBuilder(
//                     tween: Tween<double>(begin: 0, end: 1),
//                     duration: const Duration(milliseconds: 600),
//                     curve: Curves.bounceOut,
//                     builder: (context, double value, child) {
//                       return Transform.scale(
//                         scale: value,
//                         child: Container(
//                           width: Get.width - 100,
//                           height: 60,
//                           margin: const EdgeInsets.only(right: 10, left: 20, top: 3),
//                           padding: const EdgeInsets.only(bottom: 8),
//                           alignment: Alignment.center,
//                           decoration: const BoxDecoration(
//                             image: DecorationImage(
//                               image: AssetImage("assets/Rectangle.png"),
//                               fit: BoxFit.contain,
//                             ),
//                           ),
//                           child: ShaderMask(
//                             shaderCallback: (bounds) => LinearGradient(
//                               colors: [Colors.white, Colors.blue.shade200],
//                             ).createShader(bounds),
//                             child: Text(
//                               widget.controller.playerNames[widget.playerIndex],
//                               style: const TextStyle(
//                                 fontSize: 25,
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       );
//     });
//   }
// }
//
// class AnimatedHeartsDisplay extends StatefulWidget {
//   final FourPlayerGameController controller;
//   final int playerIndex;
//   final VoidCallback onHeartRemoved;
//
//   const AnimatedHeartsDisplay({
//     Key? key,
//     required this.controller,
//     required this.playerIndex,
//     required this.onHeartRemoved,
//   }) : super(key: key);
//
//   @override
//   _AnimatedHeartsDisplayState createState() => _AnimatedHeartsDisplayState();
// }
//
// class _AnimatedHeartsDisplayState extends State<AnimatedHeartsDisplay>
//     with TickerProviderStateMixin {
//   List<AnimationController> _heartControllers = [];
//   List<Animation<double>> _heartAnimations = [];
//
//   @override
//   void initState() {
//     super.initState();
//     _initializeHeartAnimations();
//     widget.controller.playerHearts.listen((hearts) {
//       if (hearts[widget.playerIndex] < _heartControllers.length) {
//         widget.onHeartRemoved();
//       }
//     });
//   }
//
//   void _initializeHeartAnimations() {
//     final heartCount = widget.controller.playerHearts[widget.playerIndex];
//     _heartControllers.clear();
//     _heartAnimations.clear();
//
//     for (int i = 0; i < heartCount; i++) {
//       final controller = AnimationController(
//         duration: const Duration(milliseconds: 800),
//         vsync: this,
//       );
//       final animation = Tween<double>(begin: 0, end: 1).animate(
//         CurvedAnimation(parent: controller, curve: Curves.elasticOut),
//       );
//
//       _heartControllers.add(controller);
//       _heartAnimations.add(animation);
//
//       Future.delayed(Duration(milliseconds: i * 100), () {
//         if (mounted) controller.forward();
//       });
//     }
//   }
//
//   @override
//   void dispose() {
//     for (var controller in _heartControllers) {
//       controller.dispose();
//     }
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Obx(() {
//       final heartCount = widget.controller.playerHearts[widget.playerIndex];
//
//       if (_heartControllers.length != heartCount) {
//         _initializeHeartAnimations();
//       }
//
//       return Container(
//         height: 20,
//         margin: const EdgeInsets.all(4),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: List.generate(
//             heartCount,
//                 (index) => AnimatedBuilder(
//               animation: index < _heartAnimations.length
//                   ? _heartAnimations[index]
//                   : const AlwaysStoppedAnimation(1.0),
//               builder: (context, child) {
//                 return Transform.scale(
//                   scale: index < _heartAnimations.length
//                       ? _heartAnimations[index].value
//                       : 1.0,
//                   child: Container(
//                     margin: const EdgeInsets.symmetric(horizontal: 1),
//                     child: ShaderMask(
//                       shaderCallback: (bounds) => LinearGradient(
//                         colors: [
//                           Colors.red.shade400,
//                           Colors.red.shade600,
//                           Colors.red.shade800,
//                         ],
//                       ).createShader(bounds),
//                       child: const Icon(
//                         Icons.favorite_rounded,
//                         color: Colors.white,
//                         size: 15,
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//         ),
//       );
//     });
//   }
// }
//
// class EnhancedHexagonalGrid extends StatefulWidget {
//   final FourPlayerGameController controller;
//
//   const EnhancedHexagonalGrid({Key? key, required this.controller}) : super(key: key);
//
//   @override
//   State<EnhancedHexagonalGrid> createState() => _EnhancedHexagonalGridState();
// }
//
// class _EnhancedHexagonalGridState extends State<EnhancedHexagonalGrid>
//     with TickerProviderStateMixin {
//   ui.Image? pillarImage;
//   late AnimationController _selectionAnimationController;
//   late AnimationController _wrongSelectionController;
//   late AnimationController _correctSelectionController;
//   late AnimationController _heartFlyController;
//
//   late Animation<double> _selectionAnimation;
//   late Animation<double> _wrongSelectionAnimation;
//   late Animation<double> _correctSelectionAnimation;
//   late Animation<Offset> _heartFlyAnimation;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadPillarImage();
//     _initializeAnimations();
//   }
//
//   void _initializeAnimations() {
//     _selectionAnimationController = AnimationController(
//       duration: const Duration(milliseconds: 300),
//       vsync: this,
//     );
//
//     _wrongSelectionController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );
//
//     _correctSelectionController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
//
//     _heartFlyController = AnimationController(
//       duration: const Duration(milliseconds: 1500),
//       vsync: this,
//     );
//
//     _selectionAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
//       CurvedAnimation(parent: _selectionAnimationController, curve: Curves.elasticOut),
//     );
//
//     _wrongSelectionAnimation = Tween<double>(begin: 0, end: 1).animate(
//       CurvedAnimation(parent: _wrongSelectionController, curve: Curves.elasticOut),
//     );
//
//     _correctSelectionAnimation = Tween<double>(begin: 0, end: 1).animate(
//       CurvedAnimation(parent: _correctSelectionController, curve: Curves.bounceOut),
//     );
//
//     _heartFlyAnimation = Tween<Offset>(begin: Offset.zero, end: const Offset(0, -2)).animate(
//       CurvedAnimation(parent: _heartFlyController, curve: Curves.easeOutCubic),
//     );
//   }
//
//   Future<void> _loadPillarImage() async {
//     try {
//       final ByteData data = await DefaultAssetBundle.of(context).load('assets/piller2.png');
//       final Uint8List bytes = data.buffer.asUint8List();
//       final ui.Codec codec = await ui.instantiateImageCodec(bytes);
//       final ui.FrameInfo frameInfo = await codec.getNextFrame();
//
//       setState(() {
//         pillarImage = frameInfo.image;
//       });
//     } catch (e) {
//       print('Error loading pillar image: $e');
//     }
//   }
//
//   void _triggerSelectionAnimation() {
//     _selectionAnimationController.forward().then((_) {
//       _selectionAnimationController.reverse();
//     });
//   }
//
//   void _triggerWrongSelectionAnimation() {
//     _wrongSelectionController.forward().then((_) {
//       _wrongSelectionController.reverse();
//     });
//   }
//
//   void _triggerCorrectSelectionAnimation() {
//     _correctSelectionController.forward().then((_) {
//       _correctSelectionController.reverse();
//     });
//
//     _heartFlyController.forward().then((_) {
//       _heartFlyController.reset();
//     });
//   }
//
//   @override
//   void dispose() {
//     _selectionAnimationController.dispose();
//     _wrongSelectionController.dispose();
//     _correctSelectionController.dispose();
//     _heartFlyController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final size = Size(constraints.maxWidth, constraints.maxHeight);
//         return GestureDetector(
//           onPanStart: widget.controller.handlePanStart,
//           onPanUpdate: (details) => widget.controller.handlePanUpdate(details, size),
//           onPanEnd: (details) {
//             widget.controller.handlePanEnd(details);
//             String status = widget.controller.selectionStatus.value.toLowerCase();
//             if (status.contains('valid selection')) {
//               _triggerCorrectSelectionAnimation();
//             } else if (status.contains('invalid') || status.contains('already selected')) {
//               _triggerWrongSelectionAnimation();
//             } else {
//               _triggerSelectionAnimation();
//             }
//           },
//           child: AnimatedBuilder(
//             animation: Listenable.merge([
//               _selectionAnimation,
//               _wrongSelectionAnimation,
//               _correctSelectionAnimation,
//               _heartFlyAnimation,
//             ]),
//             builder: (context, child) {
//               return Obx(
//                     () => CustomPaint(
//                   size: Size.infinite,
//                   painter: EnhancedHexagonalPainter(
//                     selectedNumbers: widget.controller.selectedNumbers.toList(),
//                     selectedNumberSets: widget.controller.selectedNumberSets.toList(),
//                     playerTriangles: widget.controller.playerTriangles.toList(),
//                     isDragging: widget.controller.isDragging.value,
//                     currentDragPosition: widget.controller.currentDragPosition.value,
//                     currentPlayer: widget.controller.currentPlayer.value,
//                     playerColors: widget.controller.playerColors,
//                     controller: widget.controller,
//                     pillarImage: pillarImage,
//                     selectionAnimation: _selectionAnimation.value,
//                     wrongSelectionAnimation: _wrongSelectionAnimation.value,
//                     correctSelectionAnimation: _correctSelectionAnimation.value,
//                     heartFlyOffset: _heartFlyAnimation.value,
//                   ),
//                 ),
//               );
//             },
//           ),
//         );
//       },
//     );
//   }
// }
//
// class EnhancedHexagonalPainter extends CustomPainter {
//   final List<int> selectedNumbers;
//   final List<PlayerSelection> selectedNumberSets;
//   final List<Triangle> playerTriangles;
//   final bool isDragging;
//   final Offset? currentDragPosition;
//   final int currentPlayer;
//   final List<Color> playerColors;
//   final FourPlayerGameController controller;
//   final ui.Image? pillarImage;
//   final double selectionAnimation;
//   final double wrongSelectionAnimation;
//   final double correctSelectionAnimation;
//   final Offset heartFlyOffset;
//
//   EnhancedHexagonalPainter({
//     required this.selectedNumbers,
//     required this.selectedNumberSets,
//     required this.playerTriangles,
//     required this.isDragging,
//     required this.currentDragPosition,
//     required this.currentPlayer,
//     required this.playerColors,
//     required this.controller,
//     this.pillarImage,
//     required this.selectionAnimation,
//     required this.wrongSelectionAnimation,
//     required this.correctSelectionAnimation,
//     required this.heartFlyOffset,
//   });
//
//   static const double hexSize = 16.0;
//   static const double hexSpacing = hexSize * 2.0;
//   static const double hexDrawSize = 11.0;
//   static const double dragDetectionRadius = 15.0;
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final basePaint = Paint()
//       ..shader = RadialGradient(
//         colors: [
//           Colors.white.withValues(alpha: 0.15),
//           Colors.white.withValues(alpha: 0.05),
//         ],
//       ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
//       ..style = PaintingStyle.fill;
//
//     final List<Paint> playerPaints = playerColors
//         .map((color) => Paint()
//       ..shader = RadialGradient(
//         colors: [
//           color.withValues(alpha: 0.8),
//           color.withValues(alpha: 0.5),
//           color.withValues(alpha: 0.3),
//         ],
//       ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
//       ..style = PaintingStyle.fill)
//         .toList();
//
//     final center = Offset(size.width / 2, size.height / 2);
//
//     // Draw animated outer hexagonal border
//     _drawAnimatedOuterBorder(canvas, center, size);
//
//     // Draw triangles with enhanced animations
//     for (Triangle triangle in playerTriangles) {
//       _drawEnhancedTriangle(canvas, center, triangle);
//     }
//
//     // Draw hexagons with enhanced animations
//     for (int number = 1; number <= 37; number++) {
//       PlayerSelection? selection = selectedNumberSets.firstWhere(
//             (set) => set.numbers.contains(number),
//         orElse: () => PlayerSelection(numbers: [], player: 0),
//       );
//
//       bool isSelected = selectedNumbers.contains(number) || selection.numbers.isNotEmpty;
//       int selectedByPlayer = selection.player;
//
//       Offset hexCenter = _getHexPosition(number, center);
//
//       Paint cellPaint = basePaint;
//       double animationScale = 1.0;
//
//       if (selectedByPlayer > 0 && selectedByPlayer <= 4) {
//         cellPaint = playerPaints[selectedByPlayer - 1];
//         animationScale = 1.0 + (correctSelectionAnimation * 0.2);
//       } else if (selectedNumbers.contains(number)) {
//         cellPaint = playerPaints[currentPlayer - 1];
//         animationScale = selectionAnimation;
//       } else if (isDragging && _isUnderDrag(number, center)) {
//         cellPaint = Paint()
//           ..shader = RadialGradient(
//             colors: [
//               playerColors[currentPlayer - 1].withValues(alpha: 0.6),
//               playerColors[currentPlayer - 1].withValues(alpha: 0.3),
//             ],
//           ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
//         animationScale = 1.1 + (selectionAnimation * 0.1);
//       }
//
//       // Add wrong selection shake effect
//       Offset shakeOffset = Offset.zero;
//       if (wrongSelectionAnimation > 0) {
//         shakeOffset = Offset(
//           Math.sin(wrongSelectionAnimation * 10) * 3 * wrongSelectionAnimation,
//           0,
//         );
//       }
//
//       _drawEnhancedHexagon(
//         canvas,
//         hexCenter + shakeOffset,
//         hexDrawSize * animationScale,
//         cellPaint,
//         isSelected,
//         number,
//       );
//     }
//
//     // Draw rubber band lines for selections
//     for (var selection in selectedNumberSets) {
//       _drawRubberBandLine(canvas, center, selection);
//     }
//
//     // Draw animated drag indicator
//     if (isDragging && currentDragPosition != null) {
//       _drawAnimatedDragIndicator(canvas, currentDragPosition!);
//     }
//
//     // Draw flying hearts animation
//     if (correctSelectionAnimation > 0) {
//       _drawFlyingHearts(canvas, center);
//     }
//   }
//
//   void _drawAnimatedOuterBorder(Canvas canvas, Offset center, Size size) {
//     final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
//
//     final outerBorderPaint = Paint()
//       ..shader = SweepGradient(
//         colors: [
//           Colors.purple.withValues(alpha: 0.8),
//           Colors.blue.withValues(alpha: 0.8),
//           Colors.cyan.withValues(alpha: 0.8),
//           Colors.purple.withValues(alpha: 0.8),
//         ],
//         transform: GradientRotation(time),
//       ).createShader(Rect.fromCenter(center: center, width: 400, height: 400))
//       ..strokeWidth = 6
//       ..style = PaintingStyle.stroke;
//
//     final glowPaint = Paint()
//       ..shader = RadialGradient(
//         colors: [
//           Colors.white.withValues(alpha: 0.4),
//           Colors.transparent,
//         ],
//       ).createShader(Rect.fromCenter(center: center, width: 300, height: 300))
//       ..strokeWidth = 12
//       ..style = PaintingStyle.stroke
//       ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
//
//     const double outerRadius = 38.0 * 1.6 * 3.5;
//
//     // Draw animated glow
//     canvas.save();
//     canvas.translate(Math.sin(time) * 2, Math.cos(time) * 2);
//     _drawHexagon(canvas, center, outerRadius + 15, Paint(), glowPaint);
//     canvas.restore();
//
//     // Draw animated border
//     _drawHexagon(canvas, center, outerRadius, Paint(), outerBorderPaint);
//   }
//
//   void _drawEnhancedTriangle(Canvas canvas, Offset center, Triangle triangle) {
//     List<Offset> positions = triangle.vertices.map((number) => _getHexPosition(number, center)).toList();
//
//     double centerX = (positions[0].dx + positions[1].dx + positions[2].dx) / 3;
//     double centerY = (positions[0].dy + positions[1].dy + positions[2].dy) / 3;
//     Offset triangleCenter = Offset(centerX, centerY);
//
//     // Enhanced triangle with pulsing animation
//     final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
//     final pulse = 0.8 + 0.2 * Math.sin(time * 2);
//
//     final triangleFillPaint = Paint()
//       ..shader = RadialGradient(
//         colors: [
//           playerColors[triangle.player - 1].withValues(alpha: 0.6 * pulse),
//           playerColors[triangle.player - 1].withValues(alpha: 0.2 * pulse),
//           Colors.transparent,
//         ],
//       ).createShader(Rect.fromCenter(center: triangleCenter, width: 120, height: 120));
//
//     final triangleBorderPaint = Paint()
//       ..color = playerColors[triangle.player - 1]
//       ..strokeWidth = 3 + pulse
//       ..style = PaintingStyle.stroke
//       ..strokeJoin = StrokeJoin.round
//       ..maskFilter = MaskFilter.blur(BlurStyle.normal, pulse * 2);
//
//     final path = Path();
//     path.moveTo(positions[0].dx, positions[0].dy);
//     path.lineTo(positions[1].dx, positions[1].dy);
//     path.lineTo(positions[2].dx, positions[2].dy);
//     path.close();
//
//     canvas.drawPath(path, triangleFillPaint);
//     canvas.drawPath(path, triangleBorderPaint);
//
//     // Draw animated heart with flying effect
//     _drawAnimatedHeart(canvas, triangleCenter + heartFlyOffset * 50, triangle.player, triangle);
//   }
//
//   void _drawAnimatedHeart(Canvas canvas, Offset center, int player, Triangle triangle) {
//     final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
//     final bounce = 1.0 + 0.1 * Math.sin(time * 3);
//     final rotation = Math.sin(time) * 0.1;
//
//     final heartPaint = Paint()
//       ..shader = RadialGradient(
//         colors: [
//           Colors.red.shade300,
//           Colors.red.shade500,
//           Colors.red.shade700,
//         ],
//       ).createShader(Rect.fromCenter(center: center, width: 20, height: 20));
//
//     final heartGlowPaint = Paint()
//       ..color = Colors.red.withValues(alpha: 0.5)
//       ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
//
//     final heartBorderPaint = Paint()
//       ..color = playerColors[player - 1]
//       ..strokeWidth = 1.5
//       ..style = PaintingStyle.stroke;
//
//     canvas.save();
//     canvas.translate(center.dx, center.dy);
//     canvas.rotate(rotation);
//     canvas.scale(bounce * (1.0 + correctSelectionAnimation * 0.5));
//
//     const double size = 8.0;
//     final path = Path();
//
//     // Enhanced heart shape with more curves
//     path.moveTo(0, size * 0.3);
//     path.cubicTo(-size * 0.5, -size * 0.3, -size * 1.2, -size * 0.1, -size * 0.6, size * 0.2);
//     path.cubicTo(-size * 0.2, size * 0.6, 0, size * 1.0, 0, size * 1.0);
//     path.cubicTo(0, size * 1.0, size * 0.2, size * 0.6, size * 0.6, size * 0.2);
//     path.cubicTo(size * 1.2, -size * 0.1, size * 0.5, -size * 0.3, 0, size * 0.3);
//
//     // Draw heart glow
//     canvas.drawPath(path, heartGlowPaint);
//     // Draw heart fill
//     canvas.drawPath(path, heartPaint);
//     // Draw heart border
//     canvas.drawPath(path, heartBorderPaint);
//
//     canvas.restore();
//
//     // Draw sparkle effects around heart
//     if (correctSelectionAnimation > 0) {
//       _drawHeartSparkles(canvas, center, correctSelectionAnimation);
//     }
//   }
//
//   void _drawHeartSparkles(Canvas canvas, Offset center, double animation) {
//     final sparklePaint = Paint()
//       ..color = Colors.yellow.withValues(alpha: animation * 0.8)
//       ..strokeWidth = 2
//       ..strokeCap = StrokeCap.round;
//
//     for (int i = 0; i < 8; i++) {
//       double angle = (i * Math.pi * 2) / 8;
//       double distance = 20 + animation * 15;
//       double sparkleSize = 3 + animation * 2;
//
//       Offset sparklePos = Offset(
//         center.dx + Math.cos(angle) * distance,
//         center.dy + Math.sin(angle) * distance,
//       );
//
//       // Draw star-like sparkle
//       canvas.drawLine(
//         sparklePos + Offset(-sparkleSize, 0),
//         sparklePos + Offset(sparkleSize, 0),
//         sparklePaint,
//       );
//       canvas.drawLine(
//         sparklePos + Offset(0, -sparkleSize),
//         sparklePos + Offset(0, sparkleSize),
//         sparklePaint,
//       );
//     }
//   }
//
//   void _drawEnhancedHexagon(Canvas canvas, Offset center, double size, Paint fillPaint, bool isSelected, int number) {
//     final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
//
//     // Draw enhanced shadow for selected hexagons
//     if (isSelected) {
//       final shadowPaint = Paint()
//         ..color = Colors.black.withValues(alpha: 0.4)
//         ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
//
//       canvas.save();
//       canvas.translate(2, 2);
//       _drawHexagon(canvas, center, size, shadowPaint, Paint());
//       canvas.restore();
//     }
//
//     // Draw main hexagon
//     _drawHexagon(canvas, center, size, fillPaint, Paint());
//
//     // Add pulsing glow for selected hexagons
//     if (isSelected) {
//       final pulse = 0.7 + 0.3 * Math.sin(time * 4);
//       final glowPaint = Paint()
//         ..color = Colors.white.withValues(alpha: pulse * 0.4)
//         ..strokeWidth = 2
//         ..style = PaintingStyle.stroke
//         ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
//
//       _drawHexagon(canvas, center, size + 2, Paint(), glowPaint);
//     }
//
//     // Draw pillar image or number with enhanced effects
//     if (pillarImage != null) {
//       _drawEnhancedPillarImage(canvas, center, size, isSelected, number);
//     } else {
//       _drawEnhancedNumberText(canvas, center, number, isSelected);
//     }
//
//     // Add selection ripple effect
//     if (selectionAnimation > 1.0) {
//       final ripplePaint = Paint()
//         ..color = playerColors[currentPlayer - 1].withValues(
//           alpha: (2.0 - selectionAnimation) * 0.5,
//         )
//         ..strokeWidth = 3
//         ..style = PaintingStyle.stroke;
//
//       _drawHexagon(canvas, center, size * selectionAnimation, Paint(), ripplePaint);
//     }
//   }
//
//   void _drawEnhancedPillarImage(Canvas canvas, Offset center, double size, bool isSelected, int number) {
//     if (pillarImage == null) return;
//
//     final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
//     final paint = Paint();
//
//     if (isSelected) {
//       final glow = 0.8 + 0.2 * Math.sin(time * 5);
//       paint.colorFilter = ColorFilter.mode(
//         Colors.white.withValues(alpha: glow),
//         BlendMode.modulate,
//       );
//     } else {
//       paint.colorFilter = ColorFilter.mode(
//         Colors.white.withValues(alpha: 0.8),
//         BlendMode.modulate,
//       );
//     }
//
//     double imageSize = size * 2.2;
//     if (isSelected) {
//       imageSize *= 1.1 + 0.1 * Math.sin(time * 4);
//     }
//
//     canvas.save();
//     canvas.translate(center.dx, center.dy);
//     if (isSelected) {
//       canvas.rotate(Math.sin(time * 2) * 0.05);
//     }
//
//     Rect destRect = Rect.fromCenter(
//       center: Offset.zero,
//       width: imageSize,
//       height: imageSize,
//     );
//
//     Rect srcRect = Rect.fromLTWH(
//       0,
//       0,
//       pillarImage!.width.toDouble(),
//       pillarImage!.height.toDouble(),
//     );
//
//     canvas.drawImageRect(pillarImage!, srcRect, destRect, paint);
//     canvas.restore();
//
//     // Draw floating number above pillar
//     _drawFloatingNumber(canvas, center + Offset(0, -size * 1.5), number, isSelected);
//   }
//
//   void _drawFloatingNumber(Canvas canvas, Offset center, int number, bool isSelected) {
//     final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
//     final float = Math.sin(time * 2 + number * 0.5) * 2;
//
//     final textPainter = TextPainter(
//       textAlign: TextAlign.center,
//       textDirection: TextDirection.ltr,
//     );
//
//     textPainter.text = TextSpan(
//       text: number.toString(),
//       style: TextStyle(
//         color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.9),
//         fontSize: isSelected ? 10 : 8,
//         fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
//         shadows: [
//           Shadow(
//             offset: const Offset(1, 1),
//             blurRadius: isSelected ? 4 : 2,
//             color: Colors.black.withValues(alpha: 0.6),
//           ),
//           if (isSelected)
//             Shadow(
//               offset: Offset.zero,
//               blurRadius: 8,
//               color: playerColors[currentPlayer - 1].withValues(alpha: 0.8),
//             ),
//         ],
//       ),
//     );
//
//     textPainter.layout();
//     final textOffset = Offset(
//       center.dx - textPainter.width / 2,
//       center.dy - textPainter.height / 2 + float,
//     );
//     textPainter.paint(canvas, textOffset);
//   }
//
//   void _drawEnhancedNumberText(Canvas canvas, Offset center, int number, bool isSelected) {
//     final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
//     final float = Math.sin(time * 2 + number * 0.5) * 1;
//
//     final textPainter = TextPainter(
//       textAlign: TextAlign.center,
//       textDirection: TextDirection.ltr,
//     );
//
//     textPainter.text = TextSpan(
//       text: number.toString(),
//       style: TextStyle(
//         color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.9),
//         fontSize: isSelected ? 10 : 8,
//         fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
//         shadows: [
//           Shadow(
//             offset: const Offset(1, 1),
//             blurRadius: isSelected ? 4 : 2,
//             color: Colors.black.withValues(alpha: 0.6),
//           ),
//           if (isSelected)
//             Shadow(
//               offset: Offset.zero,
//               blurRadius: 8,
//               color: playerColors[currentPlayer - 1].withValues(alpha: 0.8),
//             ),
//         ],
//       ),
//     );
//
//     textPainter.layout();
//     final textOffset = Offset(
//       center.dx - textPainter.width / 2,
//       center.dy - textPainter.height / 2 + float,
//     );
//     textPainter.paint(canvas, textOffset);
//   }
//
//   void _drawRubberBandLine(Canvas canvas, Offset center, PlayerSelection selection) {
//     if (selection.numbers.length < 2) return;
//
//     final positions = selection.numbers.map((number) => _getHexPosition(number, center)).toList();
//     final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
//
//     // Create rubber band effect with sine waves
//     final path = Path();
//     path.moveTo(positions.first.dx, positions.first.dy);
//
//     for (int i = 1; i < positions.length; i++) {
//       final start = positions[i - 1];
//       final end = positions[i];
//       final distance = (end - start).distance;
//
//       // Create wavy rubber band effect
//       final controlOffset = distance * 0.2 * Math.sin(time * 3 + i);
//       final perpendicular = Offset(
//         -(end.dy - start.dy) / distance,
//         (end.dx - start.dx) / distance,
//       );
//
//       final control1 = Offset(
//         start.dx + (end.dx - start.dx) * 0.3 + perpendicular.dx * controlOffset,
//         start.dy + (end.dy - start.dy) * 0.3 + perpendicular.dy * controlOffset,
//       );
//
//       final control2 = Offset(
//         start.dx + (end.dx - start.dx) * 0.7 - perpendicular.dx * controlOffset,
//         start.dy + (end.dy - start.dy) * 0.7 - perpendicular.dy * controlOffset,
//       );
//
//       path.cubicTo(control1.dx, control1.dy, control2.dx, control2.dy, end.dx, end.dy);
//     }
//
//     // Enhanced rubber band paint with animation
//     final stretch = 1.0 + 0.1 * Math.sin(time * 4);
//     final rubberBandPaint = Paint()
//       ..shader = LinearGradient(
//         colors: [
//           playerColors[selection.player - 1].withValues(alpha: 0.8),
//           playerColors[selection.player - 1].withValues(alpha: 0.6),
//           playerColors[selection.player - 1].withValues(alpha: 0.8),
//         ],
//         stops: [0.0, 0.5, 1.0],
//       ).createShader(Rect.fromPoints(positions.first, positions.last))
//       ..strokeWidth = 4 * stretch
//       ..style = PaintingStyle.stroke
//       ..strokeCap = StrokeCap.round
//       ..strokeJoin = StrokeJoin.round;
//
//     final glowPaint = Paint()
//       ..color = playerColors[selection.player - 1].withValues(alpha: 0.4)
//       ..strokeWidth = 8 * stretch
//       ..style = PaintingStyle.stroke
//       ..strokeCap = StrokeCap.round
//       ..strokeJoin = StrokeJoin.round
//       ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
//
//     // Draw glow
//     canvas.drawPath(path, glowPaint);
//     // Draw main rubber band
//     canvas.drawPath(path, rubberBandPaint);
//
//     // Add animated dots along the rubber band
//     _drawRubberBandDots(canvas, path, selection.player, time);
//   }
//
//   void _drawRubberBandDots(Canvas canvas, Path path, int player, double time) {
//     final pathMetrics = path.computeMetrics().toList();
//     if (pathMetrics.isEmpty) return;
//
//     final totalLength = pathMetrics.first.length;
//     const dotCount = 8;
//
//     for (int i = 0; i < dotCount; i++) {
//       final distance = (totalLength / dotCount) * i + (time * 20) % (totalLength / dotCount);
//       final tangent = pathMetrics.first.getTangentForOffset(distance % totalLength);
//
//       if (tangent != null) {
//         final dotPaint = Paint()
//           ..color = playerColors[player - 1].withValues(alpha: 0.8)
//           ..style = PaintingStyle.fill;
//
//         final size = 2 + Math.sin(time * 5 + i) * 1;
//         canvas.drawCircle(tangent.position, size, dotPaint);
//       }
//     }
//   }
//
//   void _drawAnimatedDragIndicator(Canvas canvas, Offset position) {
//     final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
//     final pulse = 0.8 + 0.4 * Math.sin(time * 6);
//     final rotate = time * 2;
//
//     // Outer pulsing ring
//     final outerPaint = Paint()
//       ..shader = RadialGradient(
//         colors: [
//           playerColors[currentPlayer - 1].withValues(alpha: pulse * 0.6),
//           playerColors[currentPlayer - 1].withValues(alpha: pulse * 0.2),
//           Colors.transparent,
//         ],
//       ).createShader(Rect.fromCenter(center: position, width: 40, height: 40));
//
//     canvas.drawCircle(position, 15 * pulse, outerPaint);
//
//     // Inner rotating indicator
//     canvas.save();
//     canvas.translate(position.dx, position.dy);
//     canvas.rotate(rotate);
//
//     final innerPaint = Paint()
//       ..color = Colors.white.withValues(alpha: 0.9)
//       ..strokeWidth = 3
//       ..strokeCap = StrokeCap.round;
//
//     for (int i = 0; i < 6; i++) {
//       double angle = (i * Math.pi * 2) / 6;
//       double startRadius = 5;
//       double endRadius = 10;
//
//       Offset start = Offset(Math.cos(angle) * startRadius, Math.sin(angle) * startRadius);
//       Offset end = Offset(Math.cos(angle) * endRadius, Math.sin(angle) * endRadius);
//
//       canvas.drawLine(start, end, innerPaint);
//     }
//
//     canvas.restore();
//
//     // Center dot
//     final centerPaint = Paint()
//       ..color = playerColors[currentPlayer - 1]
//       ..style = PaintingStyle.fill;
//
//     canvas.drawCircle(position, 3, centerPaint);
//   }
//
//   void _drawFlyingHearts(Canvas canvas, Offset center) {
//     final heartPositions = [
//       center + const Offset(-50, -30),
//       center + const Offset(50, -30),
//       center + const Offset(0, -60),
//       center + const Offset(-30, 40),
//       center + const Offset(30, 40),
//     ];
//
//     for (int i = 0; i < heartPositions.length; i++) {
//       final heartCenter = heartPositions[i] + heartFlyOffset * (50 + i * 20);
//       final scale = correctSelectionAnimation * (1.0 + i * 0.1);
//
//       if (scale > 0) {
//         _drawFlyingHeart(canvas, heartCenter, scale, i);
//       }
//     }
//   }
//
//   void _drawFlyingHeart(Canvas canvas, Offset center, double scale, int index) {
//     final time = DateTime.now().millisecondsSinceEpoch / 1000.0;
//     final rotation = Math.sin(time * 3 + index) * 0.5;
//     final alpha = (1.0 - correctSelectionAnimation).clamp(0.0, 1.0);
//
//     final heartPaint = Paint()
//       ..color = Colors.red.withValues(alpha: alpha * 0.8)
//       ..style = PaintingStyle.fill;
//
//     final glowPaint = Paint()
//       ..color = Colors.red.withValues(alpha: alpha * 0.4)
//       ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
//
//     canvas.save();
//     canvas.translate(center.dx, center.dy);
//     canvas.rotate(rotation);
//     canvas.scale(scale * 0.5);
//
//     const double size = 6.0;
//     final path = Path();
//
//     path.moveTo(0, size * 0.3);
//     path.cubicTo(-size * 0.5, -size * 0.2, -size, -size * 0.2, -size * 0.5, size * 0.1);
//     path.cubicTo(-size * 0.2, size * 0.4, 0, size * 0.8, 0, size * 0.8);
//     path.cubicTo(0, size * 0.8, size * 0.2, size * 0.4, size * 0.5, size * 0.1);
//     path.cubicTo(size, -size * 0.2, size * 0.5, -size * 0.2, 0, size * 0.3);
//
//     canvas.drawPath(path, glowPaint);
//     canvas.drawPath(path, heartPaint);
//
//     canvas.restore();
//   }
//
//   void _drawHexagon(Canvas canvas, Offset center, double size, Paint fillPaint, Paint strokePaint, {double rotation = 0.525}) {
//     final path = Path();
//     for (int i = 0; i < 6; i++) {
//       double angle = (i * Math.pi * 2) / 6 + rotation;
//       double x = center.dx + size * Math.cos(angle);
//       double y = center.dy + size * Math.sin(angle);
//
//       if (i == 0) {
//         path.moveTo(x, y);
//       } else {
//         path.lineTo(x, y);
//       }
//     }
//     path.close();
//
//     canvas.drawPath(path, fillPaint);
//     canvas.drawPath(path, strokePaint);
//   }
//
//   Offset _getHexPosition(int number, Offset center) {
//     Map<int, HexPoint> hexMap = controller.createHexagonalMapping();
//     HexPoint hex = hexMap[number] ?? HexPoint(0, 0, 0);
//
//     double x = hexSpacing * (3.0 / 2.0 * hex.q);
//     double y = hexSpacing * (Math.sqrt(3) / 2.0 * hex.q + Math.sqrt(3) * hex.r);
//
//     return Offset(center.dx + x, center.dy + y);
//   }
//
//   bool _isUnderDrag(int number, Offset center) {
//     if (currentDragPosition == null) return false;
//
//     Offset hexCenter = _getHexPosition(number, center);
//     double distance = (currentDragPosition! - hexCenter).distance;
//
//     return distance <= dragDetectionRadius;
//   }
//
//   @override
//   bool shouldRepaint(covariant EnhancedHexagonalPainter oldDelegate) {
//     return oldDelegate.selectedNumbers != selectedNumbers ||
//         oldDelegate.selectedNumberSets != selectedNumberSets ||
//         oldDelegate.playerTriangles != playerTriangles ||
//         oldDelegate.isDragging != isDragging ||
//         oldDelegate.currentDragPosition != currentDragPosition ||
//         oldDelegate.currentPlayer != currentPlayer ||
//         oldDelegate.selectionAnimation != selectionAnimation ||
//         oldDelegate.wrongSelectionAnimation != wrongSelectionAnimation ||
//         oldDelegate.correctSelectionAnimation != correctSelectionAnimation ||
//         oldDelegate.heartFlyOffset != heartFlyOffset;
//   }
// }