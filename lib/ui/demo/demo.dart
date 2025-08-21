// import 'dart:math' as math;
//
// import 'package:flutter/material.dart';
// import 'package:triangle_game/utils/widget/background_widget.dart';
//
// class GamePlayScreen extends StatefulWidget {
//   const GamePlayScreen({super.key});
//
//   @override
//   State<GamePlayScreen> createState() => _GamePlayScreenState();
// }
//
// class _GamePlayScreenState extends State<GamePlayScreen> with TickerProviderStateMixin {
//   List<PlayerSelection> selectedNumberSets = [];
//   List<Triangle> playerTriangles = [];
//   String selectionStatus = "Player 1's turn - Tap a number to see hints or drag to select";
//   int currentPlayer = 1;
//   int player1Score = 0;
//   int player2Score = 0;
//   int player1Hearts = 10;
//   int player2Hearts = 10;
//
//   // Hint system variables
//
//   List<List<int>> hintLines = [];
//   int? hintStartNumber;
//   bool showHints = false;
//
//   // Animation controllers for better UX
//
//   late AnimationController _scoreAnimationController;
//   late AnimationController _heartAnimationController;
//   late AnimationController _hintAnimationController;
//   late Animation<double> _scoreAnimation;
//   late Animation<double> _heartAnimation;
//   late Animation<double> _hintAnimation;
//
//   @override
//   void initState() {
//     super.initState();
//     _scoreAnimationController = AnimationController(
//       duration: const Duration(milliseconds: 500),
//       vsync: this,
//     );
//     _heartAnimationController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
//     _hintAnimationController = AnimationController(
//       duration: const Duration(milliseconds: 300),
//       vsync: this,
//     );
//
//     _scoreAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
//       CurvedAnimation(parent: _scoreAnimationController, curve: Curves.elasticOut),
//     );
//     _heartAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
//       CurvedAnimation(parent: _heartAnimationController, curve: Curves.bounceOut),
//     );
//     _hintAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _hintAnimationController, curve: Curves.easeOutBack),
//     );
//   }
//
//   @override
//   void dispose() {
//     _scoreAnimationController.dispose();
//     _heartAnimationController.dispose();
//     _hintAnimationController.dispose();
//     super.dispose();
//   }
//
//   void _showHintsForNumber(int startNumber) {
//     setState(() {
//       hintStartNumber = startNumber;
//       hintLines = _getAllPossibleLinesFromNumber(startNumber);
//       showHints = true;
//       selectionStatus = "💡 Found ${hintLines.length} possible endpoints from $startNumber - Drag to select";
//     });
//     // ... rest of the method remains the same
//   }
//   void _hideHints() {
//     _hintAnimationController.reverse().then((_) {
//       setState(() {
//         showHints = false;
//         hintLines.clear();
//         hintStartNumber = null;
//         selectionStatus = "Player $currentPlayer's turn - Tap a number to see hints or drag to select";
//       });
//     });
//   }
//
//   List<List<int>> _getAllPossibleLinesFromNumber(int startNumber) {
//     Set<int> possibleEndNumbers = {};
//
//     // Get all possible 4-number combinations that include the start number
//     for (int i = 1; i <= 37; i++) {
//       if (i == startNumber) continue;
//
//       for (int j = 1; j <= 37; j++) {
//         if (j == startNumber || j == i) continue;
//
//         for (int k = 1; k <= 37; k++) {
//           if (k == startNumber || k == i || k == j) continue;
//
//           List<int> testLine = [startNumber, i, j, k];
//
//           // Check if this forms a valid line
//           if (_isValidLine(testLine)) {
//             // Check if this line hasn't been selected before
//             bool lineAlreadyExists = selectedNumberSets.any((selection) =>
//             selection.numbers.length == 4 &&
//                 _listsEqual(selection.numbers.toSet(), testLine.toSet())
//             );
//
//             if (!lineAlreadyExists) {
//               // Only store the last number (k) as a possible endpoint
//               possibleEndNumbers.add(k);
//             }
//           }
//         }
//       }
//     }
//
//     // Convert to list of lists (each containing just the start and end numbers)
//     return possibleEndNumbers.map((end) => [startNumber, end]).toList();
//   }
//   void _onSelectionChanged(List<int> numbers) {
//     // Hide hints when dragging starts
//     if (showHints && numbers.isNotEmpty) {
//       _hideHints();
//     }
//
//     setState(() {
//       if (numbers.length == 4) {
//         if (_isValidLine(numbers)) {
//           // Check if this line hasn't been selected before
//           bool lineAlreadyExists = selectedNumberSets.any((selection) =>
//           selection.numbers.length == 4 &&
//               _listsEqual(selection.numbers.toSet(), numbers.toSet())
//           );
//
//           if (!lineAlreadyExists) {
//             selectedNumberSets.add(PlayerSelection(
//               numbers: List.from(numbers),
//               player: currentPlayer,
//             ));
//
//             // Update score with animation
//             if (currentPlayer == 1) {
//               player1Score++;
//             } else {
//               player2Score++;
//             }
//             _scoreAnimationController.forward().then((_) {
//               _scoreAnimationController.reverse();
//             });
//
//             // Check for triangles after each move
//             _checkForTriangles();
//
//             // Switch to next player
//             currentPlayer = currentPlayer == 1 ? 2 : 1;
//             selectionStatus = "Great move! Player $currentPlayer's turn";
//           } else {
//             selectionStatus = "⚠️ Line already selected! Player $currentPlayer's turn";
//           }
//         } else {
//           selectionStatus = "❌ Invalid selection. Player $currentPlayer - Select 4 numbers in a straight line.";
//         }
//       } else if (numbers.isNotEmpty) {
//         selectionStatus = "Player $currentPlayer - Selected ${numbers.length}/4 numbers: ${numbers.join(', ')}";
//       } else {
//         selectionStatus = "Player $currentPlayer's turn - Tap a number to see hints or drag to select";
//       }
//     });
//   }
//
//   void _onNumberTapped(int number) {
//     if (showHints && hintStartNumber == number) {
//       _hideHints();
//     } else {
//       _showHintsForNumber(number);
//     }
//   }
//
//   bool _listsEqual(Set<int> set1, Set<int> set2) {
//     return set1.length == set2.length && set1.containsAll(set2);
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
//           _listsEqual(existing.vertices.toSet(), newTriangle.vertices.toSet()))) {
//         playerTriangles.add(newTriangle);
//
//         // Animate heart loss
//         _heartAnimationController.forward().then((_) {
//           _heartAnimationController.reverse();
//         });
//
//         if (newTriangle.player == 1 && player1Hearts > 0) {
//           player1Hearts--;
//         } else if (newTriangle.player == 2 && player2Hearts > 0) {
//           player2Hearts--;
//         }
//       }
//     }
//
//     if (player1Hearts == 0 || player2Hearts == 0) {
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
//     String winner = player1Hearts == 0 ? "Player 2" : "Player 1";
//     String loser = player1Hearts == 0 ? "Player 1" : "Player 2";
//
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         backgroundColor: Colors.white,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(20),
//         ),
//         title: Row(
//           children: [
//             Icon(
//               Icons.emoji_events,
//               color: Colors.amber,
//               size: 30,
//             ),
//             const SizedBox(width: 10),
//             Text(
//               "🎉 Game Over!",
//               style: TextStyle(
//                 fontSize: 22,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.deepPurple,
//               ),
//             ),
//           ],
//         ),
//         content: Container(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 "$winner Wins! 🏆",
//                 style: TextStyle(
//                   fontSize: 24,
//                   fontWeight: FontWeight.bold,
//                   color: winner == "Player 1" ? Colors.blue : Colors.red,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 16),
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade100,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Column(
//                   children: [
//                     Text(
//                       "Final Stats:",
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.grey.shade700,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text("Player 1 Lines:", style: TextStyle(color: Colors.blue)),
//                         Text("$player1Score", style: TextStyle(fontWeight: FontWeight.bold)),
//                       ],
//                     ),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text("Player 2 Lines:", style: TextStyle(color: Colors.red)),
//                         Text("$player2Score", style: TextStyle(fontWeight: FontWeight.bold)),
//                       ],
//                     ),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text("Player 1 Triangles:", style: TextStyle(color: Colors.blue)),
//                         Text("${10 - player1Hearts}", style: TextStyle(fontWeight: FontWeight.bold)),
//                       ],
//                     ),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text("Player 2 Triangles:", style: TextStyle(color: Colors.red)),
//                         Text("${10 - player2Hearts}", style: TextStyle(fontWeight: FontWeight.bold)),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//         actions: [
//           Container(
//             width: double.infinity,
//             child: ElevatedButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 _resetGame();
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.deepPurple,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(vertical: 15),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//               child: const Text(
//                 "🎮 New Game",
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//               ),
//             ),
//           ),
//         ],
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
//       player1Score = 0;
//       player2Score = 0;
//       player1Hearts = 10;
//       player2Hearts = 10;
//       showHints = false;
//       hintLines.clear();
//       hintStartNumber = null;
//       selectionStatus = "Player 1's turn - Tap a number to see hints or drag to select";
//     });
//
//     _hintAnimationController.reset();
//   }
//
//   String _getWinner() {
//     if (player1Hearts == 0 && player2Hearts == 0) {
//       return "It's a Tie! 🤝";
//     } else if (player1Hearts == 0) {
//       return "Player 2 Wins! 🏆";
//     } else if (player2Hearts == 0) {
//       return "Player 1 Wins! 🏆";
//     } else {
//       if (player1Score > player2Score) {
//         return "Player 1 Leads! 📈";
//       } else if (player2Score > player1Score) {
//         return "Player 2 Leads! 📈";
//       } else {
//         return "It's Tied! ⚖️";
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BackGroundWidget(
//       child: Scaffold(
//         backgroundColor: Colors.transparent,
//         appBar: AppBar(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           centerTitle: true,
//           title: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [Colors.deepPurple, Colors.purple.shade300],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//               borderRadius: BorderRadius.circular(25),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withValues(alpha:0.3),
//                   blurRadius: 10,
//                   offset: const Offset(0, 4),
//                 ),
//               ],
//             ),
//             child: const Text(
//               "🔺 Triangle Master",
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 24,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//           actions: [
//             if (showHints)
//               IconButton(
//                 icon: Icon(Icons.close, color: Colors.white),
//                 onPressed: _hideHints,
//                 tooltip: "Hide hints",
//               ),
//           ],
//         ),
//         body: Column(
//           children: [
//             // Status Display
//             Container(
//               margin: const EdgeInsets.all(16),
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [
//                     Colors.white.withValues(alpha:0.9),
//                     Colors.white.withValues(alpha:0.7),
//                   ],
//                 ),
//                 borderRadius: BorderRadius.circular(15),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withValues(alpha:0.1),
//                     blurRadius: 8,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: Text(
//                 selectionStatus,
//                 style: TextStyle(
//                   color: currentPlayer == 1 ? Colors.blue.shade700 : Colors.red.shade700,
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ),
//
//             // Score Display
//             AnimatedBuilder(
//               animation: _scoreAnimation,
//               builder: (context, child) {
//                 return Transform.scale(
//                   scale: _scoreAnimation.value,
//                   child: Container(
//                     margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: Container(
//                             padding: const EdgeInsets.all(16),
//                             decoration: BoxDecoration(
//                               gradient: LinearGradient(
//                                 colors: [Colors.blue.shade400, Colors.blue.shade600],
//                                 begin: Alignment.topLeft,
//                                 end: Alignment.bottomRight,
//                               ),
//                               borderRadius: BorderRadius.circular(15),
//                               border: currentPlayer == 1
//                                   ? Border.all(color: Colors.white, width: 3)
//                                   : null,
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.blue.withValues(alpha:0.3),
//                                   blurRadius: 8,
//                                   offset: const Offset(0, 4),
//                                 ),
//                               ],
//                             ),
//                             child: Column(
//                               children: [
//                                 Text(
//                                   "👤 Player 1",
//                                   style: const TextStyle(
//                                     color: Colors.white,
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 4),
//                                 Text(
//                                   "Lines: $player1Score",
//                                   style: const TextStyle(
//                                     color: Colors.white,
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: Container(
//                             padding: const EdgeInsets.all(16),
//                             decoration: BoxDecoration(
//                               gradient: LinearGradient(
//                                 colors: [Colors.red.shade400, Colors.red.shade600],
//                                 begin: Alignment.topLeft,
//                                 end: Alignment.bottomRight,
//                               ),
//                               borderRadius: BorderRadius.circular(15),
//                               border: currentPlayer == 2
//                                   ? Border.all(color: Colors.white, width: 3)
//                                   : null,
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.red.withValues(alpha:0.3),
//                                   blurRadius: 8,
//                                   offset: const Offset(0, 4),
//                                 ),
//                               ],
//                             ),
//                             child: Column(
//                               children: [
//                                 Text(
//                                   "👤 Player 2",
//                                   style: const TextStyle(
//                                     color: Colors.white,
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 4),
//                                 Text(
//                                   "Lines: $player2Score",
//                                   style: const TextStyle(
//                                     color: Colors.white,
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             ),
//
//             // Hearts Display
//             AnimatedBuilder(
//               animation: _heartAnimation,
//               builder: (context, child) {
//                 return Transform.scale(
//                   scale: _heartAnimation.value,
//                   child: Container(
//                     height: 120,
//                     margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: Container(
//                             margin: const EdgeInsets.only(right: 6),
//                             padding: const EdgeInsets.all(12),
//                             decoration: BoxDecoration(
//                               gradient: LinearGradient(
//                                 colors: [
//                                   Colors.white.withValues(alpha:0.9),
//                                   Colors.white.withValues(alpha:0.7),
//                                 ],
//                                 begin: Alignment.topCenter,
//                                 end: Alignment.bottomCenter,
//                               ),
//                               borderRadius: BorderRadius.circular(15),
//                               border: currentPlayer == 1
//                                   ? Border.all(color: Colors.blue, width: 3)
//                                   : null,
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.black.withValues(alpha:0.1),
//                                   blurRadius: 8,
//                                   offset: const Offset(0, 2),
//                                 ),
//                               ],
//                             ),
//                             child: Column(
//                               children: [
//                                 Text(
//                                   "💙 P1 Hearts",
//                                   style: TextStyle(
//                                     color: Colors.blue.shade700,
//                                     fontSize: 12,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 8),
//                                 Expanded(
//                                   child: GridView.builder(
//                                     itemCount: player1Hearts,
//                                     shrinkWrap: true,
//                                     physics: const NeverScrollableScrollPhysics(),
//                                     gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                                       crossAxisCount: 5,
//                                       mainAxisSpacing: 4,
//                                       crossAxisSpacing: 4,
//                                     ),
//                                     itemBuilder: (context, index) {
//                                       return Container(
//                                         decoration: BoxDecoration(
//                                           color: Colors.blue.shade400,
//                                           borderRadius: BorderRadius.circular(8),
//                                           boxShadow: [
//                                             BoxShadow(
//                                               color: Colors.blue.withValues(alpha:0.3),
//                                               blurRadius: 4,
//                                               offset: const Offset(0, 2),
//                                             ),
//                                           ],
//                                         ),
//                                         child: const Icon(
//                                           Icons.favorite,
//                                           color: Colors.white,
//                                           size: 12,
//                                         ),
//                                       );
//                                     },
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                         Expanded(
//                           child: Container(
//                             margin: const EdgeInsets.only(left: 6),
//                             padding: const EdgeInsets.all(12),
//                             decoration: BoxDecoration(
//                               gradient: LinearGradient(
//                                 colors: [
//                                   Colors.white.withValues(alpha:0.9),
//                                   Colors.white.withValues(alpha:0.7),
//                                 ],
//                                 begin: Alignment.topCenter,
//                                 end: Alignment.bottomCenter,
//                               ),
//                               borderRadius: BorderRadius.circular(15),
//                               border: currentPlayer == 2
//                                   ? Border.all(color: Colors.red, width: 3)
//                                   : null,
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.black.withValues(alpha:0.1),
//                                   blurRadius: 8,
//                                   offset: const Offset(0, 2),
//                                 ),
//                               ],
//                             ),
//                             child: Column(
//                               children: [
//                                 Text(
//                                   "❤️ P2 Hearts",
//                                   style: TextStyle(
//                                     color: Colors.red.shade700,
//                                     fontSize: 12,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 8),
//                                 Expanded(
//                                   child: GridView.builder(
//                                     itemCount: player2Hearts,
//                                     shrinkWrap: true,
//                                     physics: const NeverScrollableScrollPhysics(),
//                                     gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                                       crossAxisCount: 5,
//                                       mainAxisSpacing: 4,
//                                       crossAxisSpacing: 4,
//                                     ),
//                                     itemBuilder: (context, index) {
//                                       return Container(
//                                         decoration: BoxDecoration(
//                                           color: Colors.red.shade400,
//                                           borderRadius: BorderRadius.circular(8),
//                                           boxShadow: [
//                                             BoxShadow(
//                                               color: Colors.red.withValues(alpha:0.3),
//                                               blurRadius: 4,
//                                               offset: const Offset(0, 2),
//                                             ),
//                                           ],
//                                         ),
//                                         child: const Icon(
//                                           Icons.favorite,
//                                           color: Colors.white,
//                                           size: 12,
//                                         ),
//                                       );
//                                     },
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             ),
//
//             // Hexagonal Game Grid
//             Expanded(
//               child: Container(
//                 margin: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(20),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withValues(alpha:0.2),
//                       blurRadius: 15,
//                       offset: const Offset(0, 5),
//                     ),
//                   ],
//                 ),
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(20),
//                   child: HexagonalGrid(
//                     onSelectionChanged: _onSelectionChanged,
//                     onNumberTapped: _onNumberTapped,
//                     selectedNumberSets: selectedNumberSets,
//                     playerTriangles: playerTriangles,
//                     currentPlayer: currentPlayer,
//                     hintLines: hintLines,
//                     hintStartNumber: hintStartNumber,
//                     showHints: showHints,
//                     hintAnimation: _hintAnimation,
//                   ),
//                 ),
//               ),
//             ),
//
//             // Game Controls
//             Container(
//               padding: const EdgeInsets.all(16),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: Container(
//                       margin: const EdgeInsets.only(right: 8),
//                       child: ElevatedButton.icon(
//                         onPressed: _resetGame,
//                         icon: const Icon(Icons.refresh, size: 20),
//                         label: const Text("New Game"),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.orange.shade500,
//                           foregroundColor: Colors.white,
//                           padding: const EdgeInsets.symmetric(vertical: 15),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           elevation: 5,
//                         ),
//                       ),
//                     ),
//                   ),
//                   if (showHints)
//                     Expanded(
//                       child: Container(
//                         margin: const EdgeInsets.symmetric(horizontal: 4),
//                         child: ElevatedButton.icon(
//                           onPressed: _hideHints,
//                           icon:  Icon(Icons.highlight_off_rounded, size: 20),
//                           label: const Text("Hide Hints"),
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.grey.shade600,
//                             foregroundColor: Colors.white,
//                             padding: const EdgeInsets.symmetric(vertical: 15),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             elevation: 5,
//                           ),
//                         ),
//                       ),
//                     ),
//                   Expanded(
//                     child: Container(
//                       margin: const EdgeInsets.only(left: 8),
//                       child: ElevatedButton.icon(
//                         onPressed: selectedNumberSets.isNotEmpty
//                             ? () {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(
//                               content: Container(
//                                 padding: const EdgeInsets.all(8),
//                                 child: Column(
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     Text(
//                                       "🎮 ${_getWinner()}",
//                                       style: const TextStyle(
//                                         fontSize: 18,
//                                         fontWeight: FontWeight.bold,
//                                         color: Colors.white,
//                                       ),
//                                     ),
//                                     const SizedBox(height: 8),
//                                     Text(
//                                       "Player 1: $player1Score lines, ${10-player1Hearts} triangles\nPlayer 2: $player2Score lines, ${10-player2Hearts} triangles",
//                                       style: const TextStyle(color: Colors.white),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               backgroundColor: Colors.green.shade600,
//                               duration: const Duration(seconds: 4),
//                               behavior: SnackBarBehavior.floating,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                             ),
//                           );
//                         }
//                             : null,
//                         icon: const Icon(Icons.flag, size: 20),
//                         label: const Text("End Game"),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: selectedNumberSets.isNotEmpty
//                               ? Colors.green.shade500
//                               : Colors.grey.shade400,
//                           foregroundColor: Colors.white,
//                           padding: const EdgeInsets.symmetric(vertical: 15),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           elevation: selectedNumberSets.isNotEmpty ? 5 : 0,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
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
// // =============== Hexagonal Grid Widget ===============
//
// class HexagonalGrid extends StatefulWidget {
//   final Function(List<int>)? onSelectionChanged;
//   final Function(int)? onNumberTapped;
//   final List<PlayerSelection> selectedNumberSets;
//   final List<Triangle> playerTriangles;
//   final int currentPlayer;
//   final List<List<int>> hintLines;
//   final int? hintStartNumber;
//   final bool showHints;
//   final Animation<double> hintAnimation;
//
//   const HexagonalGrid({
//     Key? key,
//     this.onSelectionChanged,
//     this.onNumberTapped,
//     required this.selectedNumberSets,
//     required this.playerTriangles,
//     required this.currentPlayer,
//     required this.hintLines,
//     this.hintStartNumber,
//     required this.showHints,
//     required this.hintAnimation,
//   }) : super(key: key);
//
//   @override
//   State<HexagonalGrid> createState() => _HexagonalGridState();
// }
//
// class _HexagonalGridState extends State<HexagonalGrid> {
//   List<int> selectedNumbers = [];
//   List<int> dragPath = [];
//   bool isDragging = false;
//   Offset? currentDragPosition;
//
//   void _handleTap(TapDownDetails details) {
//     final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
//     if (renderBox == null) return;
//
//     final Size size = renderBox.size;
//     final center = Offset(size.width / 2, size.height / 2);
//
//     int? number = _getNumberAtPosition(details.localPosition, center, size);
//
//     if (number != null && number >= 1 && number <= 37) {
//       widget.onNumberTapped?.call(number);
//     }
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
//     const double hexSize = 12;
//     const double hexSpacing = hexSize * 2.3;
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
//     double y = spacing * (math.sqrt(3) / 2.0 * hex.q + math.sqrt(3) * hex.r);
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
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             Colors.indigo.shade900,
//             Colors.purple.shade900,
//             Colors.deepPurple.shade800,
//           ],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//       ),
//       child: GestureDetector(
//         onTapDown: _handleTap,
//         onPanStart: _handlePanStart,
//         onPanUpdate: _handlePanUpdate,
//         onPanEnd: _handlePanEnd,
//         child: CustomPaint(
//           size: Size.infinite,
//           painter: HexagonalPainter(
//             selectedNumbers: selectedNumbers,
//             selectedNumberSets: widget.selectedNumberSets,
//             playerTriangles: widget.playerTriangles,
//             isDragging: isDragging,
//             currentDragPosition: currentDragPosition,
//             currentPlayer: widget.currentPlayer,
//             hintLines: widget.hintLines,
//             hintStartNumber: widget.hintStartNumber,
//             showHints: widget.showHints,
//             hintAnimation: widget.hintAnimation,
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class HexagonalPainter extends CustomPainter {
//   final List<int> selectedNumbers;
//   final List<PlayerSelection> selectedNumberSets;
//   final List<Triangle> playerTriangles;
//   final bool isDragging;
//   final Offset? currentDragPosition;
//   final int currentPlayer;
//   final List<List<int>> hintLines;
//   final int? hintStartNumber;
//   final bool showHints;
//   final Animation<double> hintAnimation;
//
//   HexagonalPainter({
//     required this.selectedNumbers,
//     required this.selectedNumberSets,
//     required this.playerTriangles,
//     required this.isDragging,
//     required this.currentDragPosition,
//     required this.currentPlayer,
//     required this.hintLines,
//     this.hintStartNumber,
//     required this.showHints,
//     required this.hintAnimation,
//   });
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     // Enhanced paint styles with gradients and shadows
//     final paint = Paint()
//       ..shader = LinearGradient(
//         colors: [Colors.grey.shade600, Colors.grey.shade800],
//         begin: Alignment.topLeft,
//         end: Alignment.bottomRight,
//       ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
//
//     final player1Paint = Paint()
//       ..shader = LinearGradient(
//         colors: [Colors.blue.shade400, Colors.blue.shade700],
//         begin: Alignment.topLeft,
//         end: Alignment.bottomRight,
//       ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
//
//     final player2Paint = Paint()
//       ..shader = LinearGradient(
//         colors: [Colors.red.shade400, Colors.red.shade700],
//         begin: Alignment.topLeft,
//         end: Alignment.bottomRight,
//       ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
//
//     final borderPaint = Paint()
//       ..color = Colors.white.withValues(alpha:0.8)
//       ..strokeWidth = 2
//       ..style = PaintingStyle.stroke;
//
//     final shadowPaint = Paint()
//       ..color = Colors.black.withValues(alpha:0.3)
//       ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
//
//     final dragPaint = Paint()
//       ..shader = LinearGradient(
//         colors: currentPlayer == 1
//             ? [Colors.blue.shade300, Colors.blue.shade500]
//             : [Colors.red.shade300, Colors.red.shade500],
//         begin: Alignment.topLeft,
//         end: Alignment.bottomRight,
//       ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
//
//     // Hint paint with animation
//     final hintPaint = Paint()
//       ..color = Colors.yellow.withValues(alpha: 0.3 * hintAnimation.value)
//       ..strokeWidth = 3 * hintAnimation.value
//       ..strokeCap = StrokeCap.round;
//
//     final hintBorderPaint = Paint()
//       ..color = Colors.yellow.withValues(alpha: 0.8 * hintAnimation.value)
//       ..strokeWidth = 2 * hintAnimation.value
//       ..style = PaintingStyle.stroke;
//
//     final textPainter = TextPainter(
//       textAlign: TextAlign.center,
//       textDirection: TextDirection.ltr,
//     );
//
//     const double hexSize = 11;
//     const double hexSpacing = hexSize * 2.6;
//     final center = Offset(size.width / 2, size.height / 2);
//
//     // Draw outer glow effect
//     _drawHexagonalBorderGlow(canvas, center, size);
//
//     // Draw hexagonal border with enhanced styling
//     _drawHexagonalBorder(canvas, center, size);
//
//     // Draw hint lines first (so they appear behind everything else)
//     if (showHints && hintLines.isNotEmpty) {
//       for (List<int> hintLine in hintLines) {
//         _drawHintLine(canvas, center, hexSpacing, hintLine, hintPaint);
//       }
//     }
//
//     // Draw triangles with enhanced effects
//     for (Triangle triangle in playerTriangles) {
//       _drawTriangleWithHeart(canvas, center, hexSpacing, triangle);
//     }
//
//     // Draw connection lines for selected sets
//     for (var selection in selectedNumberSets) {
//       _drawConnectionLines(canvas, center, hexSpacing, selection);
//     }
//
//     // Draw connection lines for current selection
//     if (isDragging && selectedNumbers.length > 1) {
//       _drawCurrentSelectionLines(canvas, center, hexSpacing);
//     }
//
//     // Draw each hex with enhanced styling
//     for (int number = 1; number <= 37; number++) {
//       PlayerSelection? selection = selectedNumberSets.cast<PlayerSelection?>().firstWhere(
//             (set) => set?.numbers.contains(number) ?? false,
//         orElse: () => null,
//       );
//
//       bool isSelected = selectedNumbers.contains(number) || (selection?.numbers.isNotEmpty ?? false);
//       bool isPlayer1Selected = selection?.player == 1;
//       bool isPlayer2Selected = selection?.player == 2;
//       bool isHintStart = showHints && hintStartNumber == number;
//       bool isInHintLine = showHints && hintLines.any((line) => line.contains(number));
//
//       Offset hexCenter = _getHexPosition(number, center, hexSpacing);
//
//       Paint cellPaint = paint;
//       if (isPlayer1Selected) {
//         cellPaint = player1Paint;
//       } else if (isPlayer2Selected) {
//         cellPaint = player2Paint;
//       } else if (selectedNumbers.contains(number)) {
//         cellPaint = currentPlayer == 1 ? player1Paint : player2Paint;
//       } else if (isDragging && _isUnderDrag(number, center, hexSpacing)) {
//         cellPaint = dragPaint;
//       }
//
//       // Draw shadow first
//       _drawHexagon(canvas, Offset(hexCenter.dx + 2, hexCenter.dy + 2), hexSize, shadowPaint, Paint());
//
//       // Draw hexagon with enhanced styling
//       _drawHexagon(canvas, hexCenter, hexSize, cellPaint, borderPaint);
//
//       // Add hint highlighting
//       if (isHintStart) {
//         // Pulsing effect for the starting number
//         final hintStartPaint = Paint()
//           ..color = Colors.yellow.withValues(alpha: 0.6 * hintAnimation.value)
//           ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
//         _drawHexagon(canvas, hexCenter, hexSize + (3 * hintAnimation.value), hintStartPaint, Paint());
//
//         // Border for start number
//         final hintStartBorderPaint = Paint()
//           ..color = Colors.yellow.withValues(alpha: 0.9 * hintAnimation.value)
//           ..strokeWidth = 3 * hintAnimation.value
//           ..style = PaintingStyle.stroke;
//         _drawHexagon(canvas, hexCenter, hexSize, Paint(), hintStartBorderPaint);
//       } else if (isInHintLine) {
//         // Subtle glow for numbers in hint lines
//         _drawHexagon(canvas, hexCenter, hexSize, Paint(), hintBorderPaint);
//       }
//
//       // Add inner glow for selected hexes
//       if (isSelected || selectedNumbers.contains(number)) {
//         final glowPaint = Paint()
//           ..color = (isPlayer1Selected || (selectedNumbers.contains(number) && currentPlayer == 1))
//               ? Colors.blue.withValues(alpha:0.4)
//               : Colors.red.withValues(alpha:0.4)
//           ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
//         _drawHexagon(canvas, hexCenter, hexSize - 2, glowPaint, Paint());
//       }
//
//       // Draw number with better styling
//       Color textColor = Colors.white.withValues(alpha:0.9);
//       if (isHintStart) {
//         textColor = Colors.yellow;
//       } else if (isSelected) {
//         textColor = Colors.white;
//       }
//
//       textPainter.text = TextSpan(
//         text: number.toString(),
//         style: TextStyle(
//           color: textColor,
//           fontSize: isHintStart ? 10 : 8,
//           fontWeight: isHintStart ? FontWeight.w900 : FontWeight.bold,
//           shadows: [
//             Shadow(
//               color: Colors.black.withValues(alpha:0.5),
//               blurRadius: 2,
//               offset: const Offset(1, 1),
//             ),
//           ],
//         ),
//       );
//       textPainter.layout();
//       final textOffset = Offset(
//         hexCenter.dx - textPainter.width / 2,
//         hexCenter.dy - textPainter.height / 2,
//       );
//       textPainter.paint(canvas, textOffset);
//     }
//
//     // Enhanced drag indicator
//     if (isDragging && currentDragPosition != null) {
//       final dragIndicatorPaint = Paint()
//         ..shader = RadialGradient(
//           colors: currentPlayer == 1
//               ? [Colors.blue.shade300, Colors.blue.shade600]
//               : [Colors.red.shade300, Colors.red.shade600],
//           stops: const [0.0, 1.0],
//         ).createShader(Rect.fromCircle(center: currentDragPosition!, radius: 12));
//
//       // Pulsing effect
//       canvas.drawCircle(currentDragPosition!, 12, dragIndicatorPaint);
//       canvas.drawCircle(currentDragPosition!, 12, Paint()
//         ..color = Colors.white.withValues(alpha:0.3)
//         ..style = PaintingStyle.stroke
//         ..strokeWidth = 2);
//     }
//
//     // Draw hint counter if hints are shown
//     if (showHints && hintLines.isNotEmpty) {
//       _drawHintCounter(canvas, size);
//     }
//   }
//
//   void _drawHintLine(Canvas canvas, Offset center, double spacing, List<int> hintLine, Paint hintPaint) {
//     if (hintLine.length != 2) return;
//
//     // Only draw the endpoint circle
//     Offset endPos = _getHexPosition(hintLine[1], center, spacing);
//
//     // Draw a pulsing circle at the endpoint
//     final endPointPaint = Paint()
//       ..color = Colors.yellow.withAlpha((0.6 * hintAnimation.value * 255).toInt())
//       ..style = PaintingStyle.fill;
//
//     final endPointBorderPaint = Paint()
//       ..color = Colors.yellow.withAlpha((0.9 * hintAnimation.value * 255).toInt())
//       ..strokeWidth = 2 * hintAnimation.value
//       ..style = PaintingStyle.stroke;
//
//     canvas.drawCircle(endPos, 12 * hintAnimation.value, endPointPaint);
//     canvas.drawCircle(endPos, 12 * hintAnimation.value, endPointBorderPaint);
//   }
//
//   void _drawHintCounter(Canvas canvas, Size size) {
//     final textPainter = TextPainter(
//       text: TextSpan(
//         text: "💡 ${hintLines.length} hints",
//         style: TextStyle(
//           color: Colors.yellow.withValues(alpha: hintAnimation.value),
//           fontSize: 16,
//           fontWeight: FontWeight.bold,
//           shadows: [
//             Shadow(
//               color: Colors.black.withValues(alpha: 0.7),
//               blurRadius: 4,
//               offset: const Offset(2, 2),
//             ),
//           ],
//         ),
//       ),
//       textAlign: TextAlign.center,
//       textDirection: TextDirection.ltr,
//     );
//
//     textPainter.layout();
//     final offset = Offset(
//       size.width - textPainter.width - 20,
//       20,
//     );
//
//     // Draw background
//     final backgroundPaint = Paint()
//       ..color = Colors.black.withValues(alpha: 0.5 * hintAnimation.value)
//       ..style = PaintingStyle.fill;
//
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(offset.dx - 8, offset.dy - 4, textPainter.width + 16, textPainter.height + 8),
//         const Radius.circular(8),
//       ),
//       backgroundPaint,
//     );
//
//     textPainter.paint(canvas, offset);
//   }
//
//   void _drawConnectionLines(Canvas canvas, Offset center, double spacing, PlayerSelection selection) {
//     if (selection.numbers.length < 2) return;
//
//     final linePaint = Paint()
//       ..color = (selection.player == 1 ? Colors.blue : Colors.red).withValues(alpha:0.8)
//       ..strokeWidth = 4
//       ..strokeCap = StrokeCap.round
//       ..shader = LinearGradient(
//         colors: selection.player == 1
//             ? [Colors.blue.shade300, Colors.blue.shade600]
//             : [Colors.red.shade300, Colors.red.shade600],
//       ).createShader(Rect.fromLTWH(0, 0, 1000, 1000));
//
//     for (int i = 0; i < selection.numbers.length - 1; i++) {
//       Offset start = _getHexPosition(selection.numbers[i], center, spacing);
//       Offset end = _getHexPosition(selection.numbers[i + 1], center, spacing);
//
//       canvas.drawLine(start, end, linePaint);
//     }
//   }
//
//   void _drawCurrentSelectionLines(Canvas canvas, Offset center, double spacing) {
//     final linePaint = Paint()
//       ..color = (currentPlayer == 1 ? Colors.blue : Colors.red).withValues(alpha:0.6)
//       ..strokeWidth = 3
//       ..strokeCap = StrokeCap.round;
//
//     for (int i = 0; i < selectedNumbers.length - 1; i++) {
//       Offset start = _getHexPosition(selectedNumbers[i], center, spacing);
//       Offset end = _getHexPosition(selectedNumbers[i + 1], center, spacing);
//
//       canvas.drawLine(start, end, linePaint);
//     }
//   }
//
//   void _drawTriangleWithHeart(Canvas canvas, Offset center, double spacing, Triangle triangle) {
//     List<Offset> positions = triangle.vertices.map((number) => _getHexPosition(number, center, spacing)).toList();
//
//     double centerX = (positions[0].dx + positions[1].dx + positions[2].dx) / 3;
//     double centerY = (positions[0].dy + positions[1].dy + positions[2].dy) / 3;
//     Offset triangleCenter = Offset(centerX, centerY);
//
//     // Enhanced triangle with gradient and glow
//     final trianglePaint = Paint()
//       ..shader = RadialGradient(
//         colors: triangle.player == 1
//             ? [Colors.blue.withValues(alpha:0.4), Colors.blue.withValues(alpha:0.1)]
//             : [Colors.red.withValues(alpha:0.4), Colors.red.withValues(alpha:0.1)],
//         stops: const [0.0, 1.0],
//       ).createShader(Rect.fromCenter(center: triangleCenter, width: 100, height: 100));
//
//     final triangleBorderPaint = Paint()
//       ..color = triangle.player == 1 ? Colors.blue.shade400 : Colors.red.shade400
//       ..strokeWidth = 3
//       ..style = PaintingStyle.stroke
//       ..strokeCap = StrokeCap.round;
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
//     _drawEnhancedHeart(canvas, triangleCenter, triangle.player);
//   }
//
//   void _drawEnhancedHeart(Canvas canvas, Offset center, int player) {
//     final heartPaint = Paint()
//       ..shader = RadialGradient(
//         colors: player == 1
//             ? [Colors.blue.shade300, Colors.blue.shade700]
//             : [Colors.red.shade300, Colors.red.shade700],
//         stops: const [0.0, 1.0],
//       ).createShader(Rect.fromCircle(center: center, radius: 12));
//
//     final heartBorderPaint = Paint()
//       ..color = Colors.white
//       ..strokeWidth = 2
//       ..style = PaintingStyle.stroke;
//
//     // Enhanced heart shape
//     final path = Path();
//     const double size = 10.0;
//
//     path.moveTo(center.dx, center.dy + size * 0.3);
//     path.cubicTo(
//         center.dx - size * 0.5, center.dy - size * 0.3,
//         center.dx - size, center.dy - size * 0.1,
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
//         center.dx + size, center.dy - size * 0.1,
//         center.dx + size * 0.5, center.dy - size * 0.3,
//         center.dx, center.dy + size * 0.3
//     );
//
//     canvas.drawPath(path, heartPaint);
//     canvas.drawPath(path, heartBorderPaint);
//   }
//
//   void _drawHexagonalBorderGlow(Canvas canvas, Offset center, Size size) {
//     final glowPaint = Paint()
//       ..color = Colors.white.withValues(alpha:0.1)
//       ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 8;
//
//     const double outerRadius = 15.0 * 2.6 * 3.8;
//     _drawHexagon(canvas, center, outerRadius, Paint(), glowPaint);
//   }
//
//   void _drawHexagonalBorder(Canvas canvas, Offset center, Size size, {double angle = -0.55}) {
//     canvas.save();
//     canvas.translate(center.dx, center.dy);
//     canvas.rotate(angle);
//     canvas.translate(-center.dx, -center.dy);
//
//     final borderPaint = Paint()
//       ..shader = LinearGradient(
//         colors: [Colors.white, Colors.white.withValues(alpha: 0.6)],
//         begin: Alignment.topLeft,
//         end: Alignment.bottomRight,
//       ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
//       ..strokeWidth = 5
//       ..style = PaintingStyle.stroke;
//
//     const double outerRadius = 20.0 * 2.6 * 3.8;
//     _drawHexagon(canvas, center, outerRadius, Paint(), borderPaint);
//
//     canvas.restore();
//   }
//
//   void _drawHexagon(Canvas canvas, Offset center, double size, Paint fillPaint, Paint strokePaint) {
//     final path = Path();
//     for (int i = 0; i < 6; i++) {
//       double angle = (i * math.pi * 2) / 6;
//       double x = center.dx + size * math.cos(angle);
//       double y = center.dy + size * math.sin(angle);
//
//       if (i == 0) {
//         path.moveTo(x, y);
//       } else {
//         path.lineTo(x, y);
//       }
//     }
//     path.close();
//
//     if (fillPaint.color != Colors.transparent) {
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
//     double y = spacing * (math.sqrt(3) / 2.0 * hex.q + math.sqrt(3) * hex.r);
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
//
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
//     return map;
//   }
//
//   bool _isUnderDrag(int number, Offset center, double spacing) {
//     if (currentDragPosition == null) return false;
//
//     Offset hexCenter = _getHexPosition(number, center, spacing);
//     double distance = (currentDragPosition! - hexCenter).distance;
//     return distance <= 30.0;
//   }
//
//   @override
//   bool shouldRepaint(covariant HexagonalPainter oldDelegate) {
//     return oldDelegate.selectedNumbers != selectedNumbers ||
//         oldDelegate.selectedNumberSets != selectedNumberSets ||
//         oldDelegate.playerTriangles != playerTriangles ||
//         oldDelegate.isDragging != isDragging ||
//         oldDelegate.currentDragPosition != currentDragPosition ||
//         oldDelegate.currentPlayer != currentPlayer ||
//         oldDelegate.hintLines != hintLines ||
//         oldDelegate.hintStartNumber != hintStartNumber ||
//         oldDelegate.showHints != showHints ||
//         oldDelegate.hintAnimation.value != hintAnimation.value;
//   }
// }