// import 'dart:math' as Math;
// import 'package:flutter/material.dart';
// import 'package:triangle_game/utils/widget/background_widget.dart';
//
// class FourPlayerGame extends StatefulWidget {
//   const FourPlayerGame({super.key});
//
//   @override
//   State<FourPlayerGame> createState() => _GamePlayScreenState();
// }
//
// class _GamePlayScreenState extends State<FourPlayerGame> with TickerProviderStateMixin {
//   List<PlayerSelection> selectedNumberSets = [];
//   List<Triangle> playerTriangles = [];
//   String selectionStatus = "Player 1's turn - Drag to select 4 numbers in a line";
//   int currentPlayer = 1;
//   List<int> playerScores = [0, 0, 0, 0];
//   List<int> playerHearts = [10, 10, 10, 10];
//
//   // Animation controllers
//   late AnimationController _pulseController;
//   late AnimationController _rotationController;
//   late AnimationController _scoreController;
//
//   // Modern color scheme
//   List<Color> playerColors = [
//     const Color(0xFF6C5CE7), // Purple
//     const Color(0xFFE84393), // Pink
//     const Color(0xFF00D2D3), // Cyan
//     const Color(0xFFFD79A8), // Light Pink
//   ];
//
//   List<Gradient> playerGradients = [
//     const LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFF74B9FF)]),
//     const LinearGradient(colors: [Color(0xFFE84393), Color(0xFFFF6B9D)]),
//     const LinearGradient(colors: [Color(0xFF00D2D3), Color(0xFF55EFC4)]),
//     const LinearGradient(colors: [Color(0xFFFD79A8), Color(0xFFFFBE76)]),
//   ];
//
//   List<String> playerNames = [
//     "PLAYER 1",
//     "PLAYER 2",
//     "PLAYER 3",
//     "PLAYER 4"
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//     _pulseController = AnimationController(
//       duration: const Duration(seconds: 2),
//       vsync: this,
//     )..repeat(reverse: true);
//
//     _rotationController = AnimationController(
//       duration: const Duration(seconds: 20),
//       vsync: this,
//     )..repeat();
//
//     _scoreController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );
//   }
//
//   @override
//   void dispose() {
//     _pulseController.dispose();
//     _rotationController.dispose();
//     _scoreController.dispose();
//     super.dispose();
//   }
//
//   void _onSelectionChanged(List<int> numbers) {
//     setState(() {
//       if (numbers.length == 4) {
//         if (_isValidLine(numbers)) {
//           if (!selectedNumberSets.any((selection) =>
//               selection.numbers.length == 4 &&
//               selection.numbers.toSet().containsAll(numbers))) {
//
//             selectedNumberSets.add(PlayerSelection(
//               numbers: List.from(numbers),
//               player: currentPlayer,
//             ));
//
//             playerScores[currentPlayer - 1]++;
//             _scoreController.forward().then((_) => _scoreController.reset());
//
//             _checkForTriangles();
//
//             currentPlayer = currentPlayer >= 4 ? 1 : currentPlayer + 1;
//             selectionStatus = "✨ Great move! ${playerNames[currentPlayer - 1]}'s turn";
//           } else {
//             selectionStatus = "⚠️ Line already taken! ${playerNames[currentPlayer - 1]}'s turn";
//           }
//         } else {
//           selectionStatus = "❌ Invalid line. ${playerNames[currentPlayer - 1]} - Try again!";
//         }
//       } else if (numbers.isNotEmpty) {
//         selectionStatus = "🎯 ${playerNames[currentPlayer - 1]} - ${numbers.length}/4 selected: ${numbers.join(', ')}";
//       } else {
//         selectionStatus = "🎮 ${playerNames[currentPlayer - 1]}'s turn - Drag to select 4 numbers";
//       }
//     });
//   }
//
//   void _checkForTriangles() {
//     List<PlayerSelection> allLines = selectedNumberSets.toList();
//     List<Triangle> newTriangles = [];
//
//     newTriangles.addAll(_findTrianglesFromAllLines(allLines));
//
//     for (Triangle newTriangle in newTriangles) {
//       if (!playerTriangles.any((existing) =>
//           existing.vertices.toSet().containsAll(newTriangle.vertices.toSet()))) {
//         playerTriangles.add(newTriangle);
//
//         if (playerHearts[newTriangle.player - 1] > 0) {
//           playerHearts[newTriangle.player - 1]--;
//         }
//       }
//     }
//
//     if (playerHearts.any((hearts) => hearts == 0)) {
//       Future.delayed(const Duration(milliseconds: 500), () {
//         _showGameEndDialog();
//       });
//     }
//   }
//
//   List<Triangle> _findTrianglesFromAllLines(List<PlayerSelection> allLines) {
//     List<Triangle> triangles = [];
//
//     for (int i = 0; i < allLines.length - 2; i++) {
//       for (int j = i + 1; j < allLines.length - 1; j++) {
//         for (int k = j + 1; k < allLines.length; k++) {
//           List<int> line1 = allLines[i].numbers;
//           List<int> line2 = allLines[j].numbers;
//           List<int> line3 = allLines[k].numbers;
//
//           List<int>? triangleVertices = _getTriangleFromLines(line1, line2, line3);
//
//           if (triangleVertices != null && _isValidTriangle(triangleVertices)) {
//             triangles.add(Triangle(vertices: triangleVertices, player: currentPlayer));
//           }
//         }
//       }
//     }
//     return triangles;
//   }
//
//   List<int>? _getTriangleFromLines(List<int> line1, List<int> line2, List<int> line3) {
//     Set<int> allNumbers = {...line1, ...line2, ...line3};
//     List<int> vertices = [];
//
//     for (int number in allNumbers) {
//       int count = 0;
//       if (line1.contains(number)) count++;
//       if (line2.contains(number)) count++;
//       if (line3.contains(number)) count++;
//
//       if (count == 2) {
//         vertices.add(number);
//       }
//     }
//
//     if (vertices.length == 3) {
//       return vertices;
//     }
//
//     return null;
//   }
//
//   bool _isValidTriangle(List<int> numbers) {
//     if (numbers.length != 3) return false;
//
//     List<HexPoint> points = numbers.map((n) => _numberToHexPoint(n)).toList();
//
//     int dx1 = points[1].q - points[0].q;
//     int dy1 = points[1].r - points[0].r;
//     int dx2 = points[2].q - points[0].q;
//     int dy2 = points[2].r - points[0].r;
//
//     int crossProduct = dx1 * dy2 - dy1 * dx2;
//
//     if (crossProduct == 0) return false;
//
//     for (int i = 0; i < 3; i++) {
//       for (int j = i + 1; j < 3; j++) {
//         int dq = (points[i].q - points[j].q).abs();
//         int dr = (points[i].r - points[j].r).abs();
//         int ds = (points[i].s - points[j].s).abs();
//
//         int distance = (dq + dr + ds) ~/ 2;
//
//         if (distance != 1) {
//           return false;
//         }
//       }
//     }
//
//     return true;
//   }
//
//   void _showGameEndDialog() {
//     String winner = _getWinner();
//     List<String> results = [];
//     for (int i = 0; i < 4; i++) {
//       results.add("${playerNames[i]}: ${playerScores[i]} lines, ${10 - playerHearts[i]} triangles");
//     }
//
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => Dialog(
//         backgroundColor: Colors.transparent,
//         child: Container(
//           padding: const EdgeInsets.all(24),
//           decoration: BoxDecoration(
//             gradient: const LinearGradient(
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//               colors: [
//                 Color(0xFF667EEA),
//                 Color(0xFF764BA2),
//               ],
//             ),
//             borderRadius: BorderRadius.circular(24),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.3),
//                 blurRadius: 20,
//                 offset: const Offset(0, 10),
//               ),
//             ],
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Icon(
//                 Icons.emoji_events,
//                 size: 64,
//                 color: Colors.amber,
//               ),
//               const SizedBox(height: 16),
//               Text(
//                 "GAME OVER!",
//                 style: TextStyle(
//                   fontSize: 28,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                   letterSpacing: 2,
//                 ),
//               ),
//               const SizedBox(height: 12),
//               Text(
//                 winner,
//                 style: const TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.amber,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 20),
//               Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Column(
//                   children: results.map((result) => Padding(
//                     padding: const EdgeInsets.symmetric(vertical: 4),
//                     child: Text(
//                       result,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 14,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   )).toList(),
//                 ),
//               ),
//               const SizedBox(height: 24),
//               ElevatedButton(
//                 onPressed: () {
//                   Navigator.of(context).pop();
//                   _resetGame();
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.amber,
//                   foregroundColor: Colors.black,
//                   padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(25),
//                   ),
//                 ),
//                 child: const Text(
//                   "NEW GAME",
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 16,
//                     letterSpacing: 1,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   bool _isValidLine(List<int> numbers) {
//     if (numbers.length != 4) return false;
//
//     List<HexPoint> points = numbers.map((n) => _numberToHexPoint(n)).toList();
//
//     points.sort((a, b) {
//       if (a.q != b.q) return a.q.compareTo(b.q);
//       if (a.r != b.r) return a.r.compareTo(b.r);
//       return a.s.compareTo(b.s);
//     });
//
//     return _isHexagonalLine(points);
//   }
//
//   HexPoint _numberToHexPoint(int number) {
//     Map<int, HexPoint> hexMap = _createHexagonalMapping();
//     return hexMap[number] ?? HexPoint(0, 0, 0);
//   }
//
//   Map<int, HexPoint> _createHexagonalMapping() {
//     Map<int, HexPoint> map = {};
//     int number = 1;
//
//     // Center hex
//     map[number++] = HexPoint(0, 0, 0);
//
//     // Ring 1 (6 hexes)
//     List<HexPoint> ring1 = [
//       HexPoint(1, -1, 0), HexPoint(1, 0, -1), HexPoint(0, 1, -1),
//       HexPoint(-1, 1, 0), HexPoint(-1, 0, 1), HexPoint(0, -1, 1)
//     ];
//     for (var point in ring1) {
//       map[number++] = point;
//     }
//
//     // Ring 2 (12 hexes)
//     List<HexPoint> ring2 = [
//       HexPoint(2, -2, 0), HexPoint(2, -1, -1), HexPoint(2, 0, -2),
//       HexPoint(1, 1, -2), HexPoint(0, 2, -2), HexPoint(-1, 2, -1),
//       HexPoint(-2, 2, 0), HexPoint(-2, 1, 1), HexPoint(-2, 0, 2),
//       HexPoint(-1, -1, 2), HexPoint(0, -2, 2), HexPoint(1, -2, 1)
//     ];
//     for (var point in ring2) {
//       map[number++] = point;
//     }
//
//     // Ring 3 (18 hexes)
//     List<HexPoint> ring3 = [
//       HexPoint(3, -3, 0), HexPoint(3, -2, -1), HexPoint(3, -1, -2),
//       HexPoint(3, 0, -3), HexPoint(2, 1, -3), HexPoint(1, 2, -3),
//       HexPoint(0, 3, -3), HexPoint(-1, 3, -2), HexPoint(-2, 3, -1),
//       HexPoint(-3, 3, 0), HexPoint(-3, 2, 1), HexPoint(-3, 1, 2),
//       HexPoint(-3, 0, 3), HexPoint(-2, -1, 3), HexPoint(-1, -2, 3),
//       HexPoint(0, -3, 3), HexPoint(1, -3, 2), HexPoint(2, -3, 1)
//     ];
//     for (var point in ring3) {
//       map[number++] = point;
//     }
//
//     return map;
//   }
//
//   bool _isHexagonalLine(List<HexPoint> points) {
//     if (points.length != 4) return false;
//
//     for (int i = 1; i < points.length; i++) {
//       int dq = points[i].q - points[i - 1].q;
//       int dr = points[i].r - points[i - 1].r;
//       int ds = points[i].s - points[i - 1].s;
//
//       if (i == 1) continue;
//
//       int prevDq = points[i - 1].q - points[i - 2].q;
//       int prevDr = points[i - 1].r - points[i - 2].r;
//       int prevDs = points[i - 1].s - points[i - 2].s;
//
//       if (dq != prevDq || dr != prevDr || ds != prevDs) {
//         return false;
//       }
//     }
//     return true;
//   }
//
//   void _resetGame() {
//     setState(() {
//       selectedNumberSets.clear();
//       playerTriangles.clear();
//       currentPlayer = 1;
//       playerScores = [0, 0, 0, 0];
//       playerHearts = [10, 10, 10, 10];
//       selectionStatus = "🎮 Player 1's turn - Drag to select 4 numbers in a line";
//     });
//   }
//
//   String _getWinner() {
//     List<int> playersWithZeroHearts = [];
//     for (int i = 0; i < 4; i++) {
//       if (playerHearts[i] == 0) {
//         playersWithZeroHearts.add(i + 1);
//       }
//     }
//
//     if (playersWithZeroHearts.length == 1) {
//       return "🎉 ${playerNames[playersWithZeroHearts[0] - 1]} WINS! 🎉";
//     } else if (playersWithZeroHearts.length > 1) {
//       String winners = playersWithZeroHearts.map((p) => playerNames[p - 1]).join(" & ");
//       return "🎉 $winners WIN! 🎉";
//     } else {
//       int maxScore = playerScores.reduce(Math.max);
//       List<int> topPlayers = [];
//       for (int i = 0; i < 4; i++) {
//         if (playerScores[i] == maxScore) {
//           topPlayers.add(i + 1);
//         }
//       }
//
//       if (topPlayers.length == 1) {
//         return "🎉 ${playerNames[topPlayers[0] - 1]} WINS! 🎉";
//       } else {
//         String winners = topPlayers.map((p) => playerNames[p - 1]).join(" & ");
//         return "🤝 $winners TIE! 🤝";
//       }
//     }
//   }
//
//   Widget _buildModernPlayerCard(int playerIndex) {
//     bool isActive = currentPlayer == playerIndex + 1;
//
//     return AnimatedBuilder(
//       animation: isActive ? _pulseController : const AlwaysStoppedAnimation(0),
//       builder: (context, child) {
//         return AnimatedContainer(
//           duration: const Duration(milliseconds: 300),
//           margin: const EdgeInsets.all(6),
//           decoration: BoxDecoration(
//             gradient: playerGradients[playerIndex],
//             borderRadius: BorderRadius.circular(20),
//             boxShadow: [
//               if (isActive)
//                 BoxShadow(
//                   color: playerColors[playerIndex].withOpacity(0.6),
//                   blurRadius: 15 + (5 * _pulseController.value),
//                   spreadRadius: 2,
//                 ),
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.2),
//                 blurRadius: 10,
//                 offset: const Offset(0, 4),
//               ),
//             ],
//             border: isActive ? Border.all(
//               color: Colors.white,
//               width: 3,
//             ) : null,
//           ),
//           child: Container(
//             padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(20),
//               gradient: LinearGradient(
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//                 colors: [
//                   Colors.white.withOpacity(0.2),
//                   Colors.white.withOpacity(0.05),
//                 ],
//               ),
//             ),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       isActive ? Icons.play_circle_filled : Icons.person,
//                       color: Colors.white,
//                       size: 16,
//                     ),
//                     const SizedBox(width: 4),
//                     Expanded(
//                       child: Text(
//                         playerNames[playerIndex],
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 11,
//                           fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
//                           letterSpacing: 0.5,
//                         ),
//                         textAlign: TextAlign.center,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 8),
//                 AnimatedBuilder(
//                   animation: _scoreController,
//                   builder: (context, child) {
//                     return Transform.scale(
//                       scale: 1.0 + (0.2 * _scoreController.value),
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.9),
//                           borderRadius: BorderRadius.circular(15),
//                         ),
//                         child: Text(
//                           "SCORE: ${playerScores[playerIndex]}",
//                           style: TextStyle(
//                             color: playerColors[playerIndex],
//                             fontSize: 12,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildModernHeartGrid(int playerIndex) {
//     bool isActive = currentPlayer == playerIndex + 1;
//
//     return Container(
//       margin: const EdgeInsets.all(6),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             Colors.white.withOpacity(0.9),
//             Colors.white.withOpacity(0.7),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(16),
//         border: isActive ? Border.all(
//           color: playerColors[playerIndex],
//           width: 2,
//         ) : null,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.1),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           Text(
//             "LIVES",
//             style: TextStyle(
//               color: playerColors[playerIndex],
//               fontSize: 10,
//               fontWeight: FontWeight.bold,
//               letterSpacing: 1,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Expanded(
//             child: GridView.builder(
//               itemCount: playerHearts[playerIndex],
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 5,
//                 mainAxisSpacing: 3,
//                 crossAxisSpacing: 3,
//               ),
//               itemBuilder: (context, index) {
//                 return TweenAnimationBuilder(
//                   duration: Duration(milliseconds: 200 + (index * 50)),
//                   tween: Tween<double>(begin: 0, end: 1),
//                   builder: (context, double value, child) {
//                     return Transform.scale(
//                       scale: value,
//                       child: Container(
//                         decoration: BoxDecoration(
//                           gradient: RadialGradient(
//                             colors: [
//                               playerColors[playerIndex],
//                               playerColors[playerIndex].withOpacity(0.7),
//                             ],
//                           ),
//                           shape: BoxShape.circle,
//                           boxShadow: [
//                             BoxShadow(
//                               color: playerColors[playerIndex].withOpacity(0.3),
//                               blurRadius: 4,
//                               spreadRadius: 1,
//                             ),
//                           ],
//                         ),
//                         child: const Icon(
//                           Icons.favorite,
//                           color: Colors.white,
//                           size: 10,
//                         ),
//                       ),
//                     );
//                   },
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: const BoxDecoration(
//         gradient: RadialGradient(
//           center: Alignment.center,
//           radius: 1.2,
//           colors: [
//             Color(0xFF1A1A2E),
//             Color(0xFF16213E),
//             Color(0xFF0F3460),
//           ],
//         ),
//       ),
//       child: Scaffold(
//         backgroundColor: Colors.transparent,
//         appBar: PreferredSize(
//           preferredSize: const Size.fromHeight(80),
//           child: Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topCenter,
//                 end: Alignment.bottomCenter,
//                 colors: [
//                   Colors.black.withOpacity(0.3),
//                   Colors.transparent,
//                 ],
//               ),
//             ),
//             child: AppBar(
//               backgroundColor: Colors.transparent,
//               elevation: 0,
//               centerTitle: true,
//               title: AnimatedBuilder(
//                 animation: _rotationController,
//                 builder: (context, child) {
//                   return Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Transform.rotate(
//                         angle: _rotationController.value * 2 * Math.pi,
//                         child: const Icon(
//                           Icons.auto_awesome,
//                           color: Colors.amber,
//                           size: 32,
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       const Text(
//                         "TRIANGLE MASTERS",
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 24,
//                           fontWeight: FontWeight.bold,
//                           letterSpacing: 2,
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Transform.rotate(
//                         angle: -_rotationController.value * 2 * Math.pi,
//                         child: const Icon(
//                           Icons.auto_awesome,
//                           color: Colors.amber,
//                           size: 32,
//                         ),
//                       ),
//                     ],
//                   );
//                 },
//               ),
//             ),
//           ),
//         ),
//         body: Column(
//           children: [
//             // Modern Player Cards
//             Container(
//               margin: const EdgeInsets.all(12),
//               child: Column(
//                 children: [
//                   Row(
//                     children: [
//                       Expanded(child: _buildModernPlayerCard(0)),
//                       Expanded(child: _buildModernPlayerCard(1)),
//                     ],
//                   ),
//                   Row(
//                     children: [
//                       Expanded(child: _buildModernPlayerCard(2)),
//                       Expanded(child: _buildModernPlayerCard(3)),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//
//             // Modern Hearts Display
//             Container(
//               height: 140,
//               margin: const EdgeInsets.symmetric(horizontal: 12),
//               child: Column(
//                 children: [
//                   Expanded(
//                     child: Row(
//                       children: [
//                         Expanded(child: _buildModernHeartGrid(0)),
//                         Expanded(child: _buildModernHeartGrid(1)),
//                       ],
//                     ),
//                   ),
//                   Expanded(
//                     child: Row(
//                       children: [
//                         Expanded(child: _buildModernHeartGrid(2)),
//                         Expanded(child: _buildModernHeartGrid(3)),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             // Modern Status Message
//             Container(
//               margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [
//                     playerColors[currentPlayer - 1].withOpacity(0.8),
//                     playerColors[currentPlayer - 1].withOpacity(0.6),
//                   ],
//                 ),
//                 borderRadius: BorderRadius.circular(20),
//                 boxShadow: [
//                   BoxShadow(
//                     color: playerColors[currentPlayer - 1].withOpacity(0.3),
//                     blurRadius: 12,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Row(
//                 children: [
//                   AnimatedBuilder(
//                     animation: _pulseController,
//                     builder: (context, child) {
//                       return Transform.scale(
//                         scale: 1.0 + (0.1 * _pulseController.value),
//                         child: Icon(
//                           Icons.psychology,
//                           color: Colors.white,
//                           size: 24,
//                         ),
//                       );
//                     },
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Text(
//                       selectionStatus,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 14,
//                         fontWeight: FontWeight.w600,
//                         letterSpacing: 0.5,
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             // Modern Hexagonal Game Grid
//             Expanded(
//               child: Container(
//                 margin: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(30),
//                   gradient: RadialGradient(
//                     colors: [
//                       Colors.white.withOpacity(0.1),
//                       Colors.white.withOpacity(0.05),
//                     ],
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.3),
//                       blurRadius: 20,
//                       spreadRadius: 2,
//                     ),
//                   ],
//                 ),
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(30),
//                   child: HexagonalGrid(
//                     onSelectionChanged: _onSelectionChanged,
//                     selectedNumberSets: selectedNumberSets,
//                     playerTriangles: playerTriangles,
//                     currentPlayer: currentPlayer,
//                     playerColors: playerColors,
//                   ),
//                 ),
//               ),
//             ),
//
//             // Modern Game Controls
//             Container(
//               margin: const EdgeInsets.all(16),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: [
//                   _buildModernButton(
//                     onPressed: _resetGame,
//                     icon: Icons.refresh,
//                     label: "NEW GAME",
//                     gradient: const LinearGradient(colors: [Color(0xFFFF6B6B), Color(0xFFEE5A52)]),
//                   ),
//                   _buildModernButton(
//                     onPressed: selectedNumberSets.isNotEmpty ? () {
//                       String results = "";
//                       for (int i = 0; i < 4; i++) {
//                         results += "${playerNames[i]}: ${playerScores[i]} lines, ${10 - playerHearts[i]} triangles\n";
//                       }
//
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(
//                           content: Container(
//                             padding: const EdgeInsets.all(8),
//                             child: Text(
//                               "🎮 Current Status 🎮\n${_getWinner()}\n$results",
//                               style: const TextStyle(
//                                 fontWeight: FontWeight.w600,
//                                 fontSize: 14,
//                               ),
//                             ),
//                           ),
//                           backgroundColor: const Color(0xFF667EEA),
//                           behavior: SnackBarBehavior.floating,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(16),
//                           ),
//                           duration: const Duration(seconds: 4),
//                         ),
//                       );
//                     } : null,
//                     icon: Icons.leaderboard,
//                     label: "SHOW STATS",
//                     gradient: const LinearGradient(colors: [Color(0xFF4ECDC4), Color(0xFF44A08D)]),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildModernButton({
//     required VoidCallback? onPressed,
//     required IconData icon,
//     required String label,
//     required Gradient gradient,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         gradient: gradient,
//         borderRadius: BorderRadius.circular(25),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.3),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: onPressed,
//           borderRadius: BorderRadius.circular(25),
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(
//                   icon,
//                   color: Colors.white,
//                   size: 20,
//                 ),
//                 const SizedBox(width: 8),
//                 Text(
//                   label,
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 14,
//                     fontWeight: FontWeight.bold,
//                     letterSpacing: 1,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class PlayerSelection {
//   final List<int> numbers;
//   final int player;
//
//   PlayerSelection({required this.numbers, required this.player});
// }
//
// class Triangle {
//   final List<int> vertices;
//   final int player;
//
//   Triangle({required this.vertices, required this.player});
// }
//
// class HexPoint {
//   final int q, r, s;
//
//   HexPoint(this.q, this.r, this.s);
//
//   @override
//   bool operator ==(Object other) {
//     if (identical(this, other)) return true;
//     return other is HexPoint && other.q == q && other.r == r && other.s == s;
//   }
//
//   @override
//   int get hashCode => q.hashCode ^ r.hashCode ^ s.hashCode;
// }
//
// // =============== Modern Hexagonal Grid Widget ===============
//
// class HexagonalGrid extends StatefulWidget {
//   final Function(List<int>)? onSelectionChanged;
//   final List<PlayerSelection> selectedNumberSets;
//   final List<Triangle> playerTriangles;
//   final int currentPlayer;
//   final List<Color> playerColors;
//
//   const HexagonalGrid({
//     Key? key,
//     this.onSelectionChanged,
//     required this.selectedNumberSets,
//     required this.playerTriangles,
//     required this.currentPlayer,
//     required this.playerColors,
//   }) : super(key: key);
//
//   @override
//   State<HexagonalGrid> createState() => _HexagonalGridState();
// }
//
// class _HexagonalGridState extends State<HexagonalGrid> with TickerProviderStateMixin {
//   List<int> selectedNumbers = [];
//   List<int> dragPath = [];
//   bool isDragging = false;
//   Offset? currentDragPosition;
//   late AnimationController _glowController;
//   late AnimationController _rippleController;
//
//   @override
//   void initState() {
//     super.initState();
//     _glowController = AnimationController(
//       duration: const Duration(seconds: 2),
//       vsync: this,
//     )..repeat(reverse: true);
//
//     _rippleController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
//   }
//
//   @override
//   void dispose() {
//     _glowController.dispose();
//     _rippleController.dispose();
//     super.dispose();
//   }
//
//   void _handlePanStart(DragStartDetails details) {
//     setState(() {
//       isDragging = true;
//       dragPath.clear();
//       selectedNumbers.clear();
//       currentDragPosition = details.localPosition;
//     });
//     _updateSelectionFromPosition(details.localPosition);
//     _rippleController.forward().then((_) => _rippleController.reset());
//   }
//
//   void _handlePanUpdate(DragUpdateDetails details) {
//     setState(() {
//       currentDragPosition = details.localPosition;
//     });
//     _updateSelectionFromPosition(details.localPosition);
//   }
//
//   void _handlePanEnd(DragEndDetails details) {
//     setState(() {
//       isDragging = false;
//       currentDragPosition = null;
//     });
//
//     if (widget.onSelectionChanged != null) {
//       widget.onSelectionChanged!(selectedNumbers);
//     }
//   }
//
//   void _updateSelectionFromPosition(Offset position) {
//     final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
//     if (renderBox == null) return;
//
//     final Size size = renderBox.size;
//     final center = Offset(size.width / 2, size.height / 2);
//
//     int? number = _getNumberAtPosition(position, center, size);
//
//     if (number != null && number >= 1 && number <= 37) {
//       if (!dragPath.contains(number)) {
//         setState(() {
//           dragPath.add(number);
//           selectedNumbers = dragPath.take(4).toList();
//         });
//       }
//     }
//   }
//
//   int? _getNumberAtPosition(Offset position, Offset center, Size size) {
//     const double hexSize = 18.0;
//     const double hexSpacing = hexSize * 2.2;
//
//     for (int number = 1; number <= 37; number++) {
//       Offset hexCenter = _getHexPosition(number, center, hexSpacing);
//       double distance = (position - hexCenter).distance;
//
//       if (distance <= hexSize) {
//         return number;
//       }
//     }
//     return null;
//   }
//
//   Offset _getHexPosition(int number, Offset center, double spacing) {
//     Map<int, HexPoint> hexMap = _createHexagonalMapping();
//     HexPoint hex = hexMap[number] ?? HexPoint(0, 0, 0);
//
//     double x = spacing * (3.0 / 2.0 * hex.q);
//     double y = spacing * (Math.sqrt(3) / 2.0 * hex.q + Math.sqrt(3) * hex.r);
//
//     return Offset(center.dx + x, center.dy + y);
//   }
//
//   Map<int, HexPoint> _createHexagonalMapping() {
//     Map<int, HexPoint> map = {};
//     int number = 1;
//
//     // Center hex
//     map[number++] = HexPoint(0, 0, 0);
//
//     // Ring 1 (6 hexes)
//     List<HexPoint> ring1 = [
//       HexPoint(1, -1, 0), HexPoint(1, 0, -1), HexPoint(0, 1, -1),
//       HexPoint(-1, 1, 0), HexPoint(-1, 0, 1), HexPoint(0, -1, 1)
//     ];
//     for (var point in ring1) {
//       map[number++] = point;
//     }
//
//     // Ring 2 (12 hexes)
//     List<HexPoint> ring2 = [
//       HexPoint(2, -2, 0), HexPoint(2, -1, -1), HexPoint(2, 0, -2),
//       HexPoint(1, 1, -2), HexPoint(0, 2, -2), HexPoint(-1, 2, -1),
//       HexPoint(-2, 2, 0), HexPoint(-2, 1, 1), HexPoint(-2, 0, 2),
//       HexPoint(-1, -1, 2), HexPoint(0, -2, 2), HexPoint(1, -2, 1)
//     ];
//     for (var point in ring2) {
//       map[number++] = point;
//     }
//
//     // Ring 3 (18 hexes)
//     List<HexPoint> ring3 = [
//       HexPoint(3, -3, 0), HexPoint(3, -2, -1), HexPoint(3, -1, -2),
//       HexPoint(3, 0, -3), HexPoint(2, 1, -3), HexPoint(1, 2, -3),
//       HexPoint(0, 3, -3), HexPoint(-1, 3, -2), HexPoint(-2, 3, -1),
//       HexPoint(-3, 3, 0), HexPoint(-3, 2, 1), HexPoint(-3, 1, 2),
//       HexPoint(-3, 0, 3), HexPoint(-2, -1, 3), HexPoint(-1, -2, 3),
//       HexPoint(0, -3, 3), HexPoint(1, -3, 2), HexPoint(2, -3, 1)
//     ];
//     for (var point in ring3) {
//       map[number++] = point;
//     }
//
//     return map;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onPanStart: _handlePanStart,
//       onPanUpdate: _handlePanUpdate,
//       onPanEnd: _handlePanEnd,
//       child: CustomPaint(
//         size: Size.infinite,
//         painter: ModernHexagonalPainter(
//           selectedNumbers: selectedNumbers,
//           selectedNumberSets: widget.selectedNumberSets,
//           playerTriangles: widget.playerTriangles,
//           isDragging: isDragging,
//           currentDragPosition: currentDragPosition,
//           currentPlayer: widget.currentPlayer,
//           playerColors: widget.playerColors,
//           glowAnimation: _glowController,
//           rippleAnimation: _rippleController,
//         ),
//       ),
//     );
//   }
// }
//
// class ModernHexagonalPainter extends CustomPainter {
//   final List<int> selectedNumbers;
//   final List<PlayerSelection> selectedNumberSets;
//   final List<Triangle> playerTriangles;
//   final bool isDragging;
//   final Offset? currentDragPosition;
//   final int currentPlayer;
//   final List<Color> playerColors;
//   final Animation<double> glowAnimation;
//   final Animation<double> rippleAnimation;
//
//   ModernHexagonalPainter({
//     required this.selectedNumbers,
//     required this.selectedNumberSets,
//     required this.playerTriangles,
//     required this.isDragging,
//     required this.currentDragPosition,
//     required this.currentPlayer,
//     required this.playerColors,
//     required this.glowAnimation,
//     required this.rippleAnimation,
//   });
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     const double hexSize = 18.0;
//     const double hexSpacing = hexSize * 2.2;
//     final center = Offset(size.width / 2, size.height / 2);
//
//     // Draw outer glow border
//     _drawModernBorder(canvas, center, size);
//
//     // Draw triangles with modern effects
//     for (Triangle triangle in playerTriangles) {
//       _drawModernTriangle(canvas, center, hexSpacing, triangle);
//     }
//
//     // Draw each hex with modern styling
//     for (int number = 1; number <= 37; number++) {
//       _drawModernHex(canvas, center, hexSpacing, number);
//     }
//
//     // Draw modern lines for selections
//     for (var selection in selectedNumberSets) {
//       _drawModernLine(canvas, center, hexSpacing, selection);
//     }
//
//     // Draw current selection line
//     if (selectedNumbers.length >= 2) {
//       _drawCurrentSelectionLine(canvas, center, hexSpacing);
//     }
//
//     // Draw drag effects
//     if (isDragging && currentDragPosition != null) {
//       _drawDragEffects(canvas);
//     }
//   }
//
//   void _drawModernBorder(Canvas canvas, Offset center, Size size) {
//     final borderPaint = Paint()
//       ..shader = LinearGradient(
//         colors: [
//           Colors.cyan.withOpacity(0.8),
//           Colors.purple.withOpacity(0.8),
//           Colors.pink.withOpacity(0.8),
//         ],
//       ).createShader(Rect.fromCircle(center: center, radius: 200))
//       ..strokeWidth = 3
//       ..style = PaintingStyle.stroke;
//
//     final glowPaint = Paint()
//       ..shader = RadialGradient(
//         colors: [
//           Colors.cyan.withOpacity(0.3 * glowAnimation.value),
//           Colors.transparent,
//         ],
//       ).createShader(Rect.fromCircle(center: center, radius: 220))
//       ..strokeWidth = 8
//       ..style = PaintingStyle.stroke;
//
//     const double outerRadius = 34.0 * 1.8 * 3.8;
//
//     // Draw glow
//     _drawHexagon(canvas, center, outerRadius + 10, Paint(), glowPaint);
//
//     // Draw main border
//     _drawHexagon(canvas, center, outerRadius, Paint(), borderPaint);
//   }
//
//   void _drawModernTriangle(Canvas canvas, Offset center, double spacing, Triangle triangle) {
//     List<Offset> positions = triangle.vertices.map((number) =>
//         _getHexPosition(number, center, spacing)).toList();
//
//     double centerX = (positions[0].dx + positions[1].dx + positions[2].dx) / 3;
//     double centerY = (positions[0].dy + positions[1].dy + positions[2].dy) / 3;
//     Offset triangleCenter = Offset(centerX, centerY);
//
//     // Create gradient paint
//     final trianglePaint = Paint()
//       ..shader = RadialGradient(
//         colors: [
//           playerColors[triangle.player - 1].withOpacity(0.4),
//           playerColors[triangle.player - 1].withOpacity(0.1),
//         ],
//         radius: 50,
//       ).createShader(Rect.fromCircle(center: triangleCenter, radius: 50))
//       ..style = PaintingStyle.fill;
//
//     final triangleBorderPaint = Paint()
//       ..color = playerColors[triangle.player - 1]
//       ..strokeWidth = 3
//       ..style = PaintingStyle.stroke
//       ..maskFilter = MaskFilter.blur(BlurStyle.outer, 2);
//
//     final path = Path();
//     path.moveTo(positions[0].dx, positions[0].dy);
//     path.lineTo(positions[1].dx, positions[1].dy);
//     path.lineTo(positions[2].dx, positions[2].dy);
//     path.close();
//
//     canvas.drawPath(path, trianglePaint);
//     canvas.drawPath(path, triangleBorderPaint);
//
//     // Draw modern heart with glow
//     _drawModernHeart(canvas, triangleCenter, triangle.player);
//   }
//
//   void _drawModernHeart(Canvas canvas, Offset center, int player) {
//     // Heart glow
//     final heartGlowPaint = Paint()
//       ..color = playerColors[player - 1].withOpacity(0.5 * glowAnimation.value)
//       ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
//
//     // Heart main
//     final heartPaint = Paint()
//       ..shader = RadialGradient(
//         colors: [
//           Colors.white,
//           playerColors[player - 1],
//         ],
//         radius: 0.8,
//       ).createShader(Rect.fromCircle(center: center, radius: 12));
//
//     const double size = 10.0;
//     final path = Path();
//
//     // Enhanced heart shape
//     path.moveTo(center.dx, center.dy + size * 0.3);
//     path.cubicTo(
//         center.dx - size * 0.5, center.dy - size * 0.3,
//         center.dx - size * 1.2, center.dy - size * 0.1,
//         center.dx - size * 0.5, center.dy + size * 0.2
//     );
//     path.cubicTo(
//         center.dx - size * 0.2, center.dy + size * 0.5,
//         center.dx, center.dy + size * 0.9,
//         center.dx, center.dy + size * 0.9
//     );
//     path.cubicTo(
//         center.dx, center.dy + size * 0.9,
//         center.dx + size * 0.2, center.dy + size * 0.5,
//         center.dx + size * 0.5, center.dy + size * 0.2
//     );
//     path.cubicTo(
//         center.dx + size * 1.2, center.dy - size * 0.1,
//         center.dx + size * 0.5, center.dy - size * 0.3,
//         center.dx, center.dy + size * 0.3
//     );
//
//     // Draw glow first, then heart
//     canvas.drawPath(path, heartGlowPaint);
//     canvas.drawPath(path, heartPaint);
//   }
//
//   void _drawModernHex(Canvas canvas, Offset center, double spacing, int number) {
//     PlayerSelection? selection = selectedNumberSets.firstWhere(
//       (set) => set.numbers.contains(number),
//       orElse: () => PlayerSelection(numbers: [], player: 0),
//     );
//
//     bool isSelected = selectedNumbers.contains(number) || selection.numbers.isNotEmpty;
//     bool isCurrentSelection = selectedNumbers.contains(number);
//     int selectedByPlayer = selection.player;
//
//     Offset hexCenter = _getHexPosition(number, center, spacing);
//
//     // Base hex paint with gradient
//     Paint cellPaint;
//     if (selectedByPlayer > 0 && selectedByPlayer <= 4) {
//       cellPaint = Paint()
//         ..shader = RadialGradient(
//           colors: [
//             playerColors[selectedByPlayer - 1].withOpacity(0.9),
//             playerColors[selectedByPlayer - 1].withOpacity(0.6),
//           ],
//         ).createShader(Rect.fromCircle(center: hexCenter, radius: 25));
//     } else if (isCurrentSelection) {
//       cellPaint = Paint()
//         ..shader = RadialGradient(
//           colors: [
//             playerColors[currentPlayer - 1].withOpacity(0.8),
//             playerColors[currentPlayer - 1].withOpacity(0.4),
//           ],
//         ).createShader(Rect.fromCircle(center: hexCenter, radius: 25));
//     } else {
//       cellPaint = Paint()
//         ..shader = RadialGradient(
//           colors: [
//             Colors.white.withOpacity(0.15),
//             Colors.white.withOpacity(0.05),
//           ],
//         ).createShader(Rect.fromCircle(center: hexCenter, radius: 25));
//     }
//
//     // Border paint with glow effect
//     Paint borderPaint = Paint()
//       ..color = isSelected ? Colors.white : Colors.white.withOpacity(0.3)
//       ..strokeWidth = isSelected ? 2.5 : 1.5
//       ..style = PaintingStyle.stroke;
//
//     if (isSelected) {
//       borderPaint.maskFilter = const MaskFilter.blur(BlurStyle.outer, 1);
//     }
//
//     // Draw hexagon
//     _drawHexagon(canvas, hexCenter, 18.0, cellPaint, borderPaint);
//
//     // Draw number with modern styling
//     final textPainter = TextPainter(
//       text: TextSpan(
//         text: number.toString(),
//         style: TextStyle(
//           color: isSelected ? Colors.white : Colors.white.withOpacity(0.9),
//           fontSize: isSelected ? 12 : 11,
//           fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
//           shadows: isSelected ? [
//             const Shadow(
//               color: Colors.black54,
//               offset: Offset(1, 1),
//               blurRadius: 2,
//             ),
//           ] : null,
//         ),
//       ),
//       textAlign: TextAlign.center,
//       textDirection: TextDirection.ltr,
//     );
//
//     textPainter.layout();
//     final textOffset = Offset(
//       hexCenter.dx - textPainter.width / 2,
//       hexCenter.dy - textPainter.height / 2,
//     );
//     textPainter.paint(canvas, textOffset);
//
//     // Add selection glow for current selection
//     if (isCurrentSelection) {
//       final glowPaint = Paint()
//         ..color = playerColors[currentPlayer - 1].withOpacity(0.3 * glowAnimation.value)
//         ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
//       _drawHexagon(canvas, hexCenter, 22.0, glowPaint, Paint());
//     }
//   }
//
//   void _drawModernLine(Canvas canvas, Offset center, double spacing, PlayerSelection selection) {
//     if (selection.numbers.length < 2) return;
//
//     final positions = selection.numbers.map((number) =>
//         _getHexPosition(number, center, spacing)).toList();
//
//     // Create gradient line
//     final linePaint = Paint()
//       ..shader = LinearGradient(
//         colors: [
//           playerColors[selection.player - 1].withOpacity(0.9),
//           playerColors[selection.player - 1].withOpacity(0.7),
//           playerColors[selection.player - 1].withOpacity(0.9),
//         ],
//         stops: const [0.0, 0.5, 1.0],
//       ).createShader(Rect.fromPoints(positions.first, positions.last))
//       ..strokeWidth = 5
//       ..style = PaintingStyle.stroke
//       ..strokeCap = StrokeCap.round;
//
//     // Glow effect
//     final glowPaint = Paint()
//       ..color = playerColors[selection.player - 1].withOpacity(0.4)
//       ..strokeWidth = 8
//       ..style = PaintingStyle.stroke
//       ..strokeCap = StrokeCap.round
//       ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
//
//     final path = Path();
//     path.moveTo(positions.first.dx, positions.first.dy);
//     for (int i = 1; i < positions.length; i++) {
//       path.lineTo(positions[i].dx, positions[i].dy);
//     }
//
//     canvas.drawPath(path, glowPaint);
//     canvas.drawPath(path, linePaint);
//   }
//
//   void _drawCurrentSelectionLine(Canvas canvas, Offset center, double spacing) {
//     final positions = selectedNumbers.map((number) =>
//         _getHexPosition(number, center, spacing)).toList();
//
//     final linePaint = Paint()
//       ..color = playerColors[currentPlayer - 1].withOpacity(0.8)
//       ..strokeWidth = 4
//       ..style = PaintingStyle.stroke
//       ..strokeCap = StrokeCap.round;
//
//     final path = Path();
//     path.moveTo(positions.first.dx, positions.first.dy);
//     for (int i = 1; i < positions.length; i++) {
//       path.lineTo(positions[i].dx, positions[i].dy);
//     }
//
//     canvas.drawPath(path, linePaint);
//   }
//
//   void _drawDragEffects(Canvas canvas) {
//     if (currentDragPosition == null) return;
//
//     // Ripple effect
//     final ripplePaint = Paint()
//       ..color = playerColors[currentPlayer - 1].withOpacity(0.3 * (1 - rippleAnimation.value))
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 2;
//
//     canvas.drawCircle(
//       currentDragPosition!,
//       20 + (30 * rippleAnimation.value),
//       ripplePaint,
//     );
//
//     // Central dot
//     final dotPaint = Paint()
//       ..color = playerColors[currentPlayer - 1]
//       ..style = PaintingStyle.fill;
//
//     canvas.drawCircle(currentDragPosition!, 8, dotPaint);
//   }
//
//   void _drawHexagon(Canvas canvas, Offset center, double size, Paint fillPaint, Paint strokePaint) {
//     final path = Path();
//     for (int i = 0; i < 6; i++) {
//       double angle = (i * Math.pi * 2) / 6;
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
//     if (fillPaint.color != Colors.transparent && fillPaint.shader != null) {
//       canvas.drawPath(path, fillPaint);
//     }
//     if (strokePaint.strokeWidth > 0) {
//       canvas.drawPath(path, strokePaint);
//     }
//   }
//
//   Offset _getHexPosition(int number, Offset center, double spacing) {
//     Map<int, HexPoint> hexMap = _createHexagonalMapping();
//     HexPoint hex = hexMap[number] ?? HexPoint(0, 0, 0);
//
//     double x = spacing * (3.0 / 2.0 * hex.q);
//     double y = spacing * (Math.sqrt(3) / 2.0 * hex.q + Math.sqrt(3) * hex.r);
//
//     return Offset(center.dx + x, center.dy + y);
//   }
//
//   Map<int, HexPoint> _createHexagonalMapping() {
//     Map<int, HexPoint> map = {};
//     int number = 1;
//
//     map[number++] = HexPoint(0, 0, 0);
//
//     List<HexPoint> ring1 = [
//       HexPoint(1, -1, 0), HexPoint(1, 0, -1), HexPoint(0, 1, -1),
//       HexPoint(-1, 1, 0), HexPoint(-1, 0, 1), HexPoint(0, -1, 1)
//     ];
//     for (var point in ring1) {
//       map[number++] = point;
//     }
//
//     List<HexPoint> ring2 = [
//       HexPoint(2, -2, 0), HexPoint(2, -1, -1), HexPoint(2, 0, -2),
//       HexPoint(1, 1, -2), HexPoint(0, 2, -2), HexPoint(-1, 2, -1),
//       HexPoint(-2, 2, 0), HexPoint(-2, 1, 1), HexPoint(-2, 0, 2),
//       HexPoint(-1, -1, 2), HexPoint(0, -2, 2), HexPoint(1, -2, 1)
//     ];
//     for (var point in ring2) {
//       map[number++] = point;
//     }
//
//     List<HexPoint> ring3 = [
//       HexPoint(3, -3, 0), HexPoint(3, -2, -1), HexPoint(3, -1, -2),
//       HexPoint(3, 0, -3), HexPoint(2, 1, -3), HexPoint(1, 2, -3),
//       HexPoint(0, 3, -3), HexPoint(-1, 3, -2), HexPoint(-2, 3, -1),
//       HexPoint(-3, 3, 0), HexPoint(-3, 2, 1), HexPoint(-3, 1, 2),
//       HexPoint(-3, 0, 3), HexPoint(-2, -1, 3), HexPoint(-1, -2, 3),
//       HexPoint(0, -3, 3), HexPoint(1, -3, 2), HexPoint(2, -3, 1)
//     ];
//     for (var point in ring3) {
//       map[number++] = point;
//     }
//
//     return map;
//   }
//
//   @override
//   bool shouldRepaint(covariant ModernHexagonalPainter oldDelegate) {
//     return oldDelegate.selectedNumbers != selectedNumbers ||
//         oldDelegate.selectedNumberSets != selectedNumberSets ||
//         oldDelegate.playerTriangles != playerTriangles ||
//         oldDelegate.isDragging != isDragging ||
//         oldDelegate.currentDragPosition != currentDragPosition ||
//         oldDelegate.currentPlayer != currentPlayer ||
//         oldDelegate.glowAnimation.value != glowAnimation.value ||
//         oldDelegate.rippleAnimation.value != rippleAnimation.value;
//   }
// }