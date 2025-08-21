// import 'dart:math' as Math;
// import 'dart:async';
//
// import 'package:flutter/material.dart';
// import 'package:triangle_game/utils/widget/background_widget.dart';
//
// class RobotGameScreen extends StatefulWidget {
//   const RobotGameScreen({super.key});
//
//   @override
//   State<RobotGameScreen> createState() => _RobotGameScreenState();
// }
//
// class _RobotGameScreenState extends State<RobotGameScreen> {
//   List<PlayerSelection> selectedNumberSets = [];
//   List<Triangle> playerTriangles = [];
//   String selectionStatus = "Player 1's turn - Drag to select 4 numbers in a line";
//   int currentPlayer = 1; // 1 for Human Player, 2 for Robot
//   int player1Score = 0;
//   int robotScore = 0;
//   int player1Hearts = 4;
//   int robotHearts = 4;
//   bool isRobotThinking = false;
//
//   void _onSelectionChanged(List<int> numbers) {
//     if (currentPlayer != 1 || isRobotThinking) return; // Only allow human moves
//
//     setState(() {
//       if (numbers.length == 4) {
//         if (_isValidLine(numbers)) {
//           if (!selectedNumberSets.any((selection) => selection.numbers.length == 4 && selection.numbers.toSet().containsAll(numbers))) {
//             selectedNumberSets.add(PlayerSelection(
//               numbers: List.from(numbers),
//               player: currentPlayer,
//             ));
//
//             player1Score++;
//             _checkForTriangles();
//
//             if (player1Hearts > 0 && robotHearts > 0) {
//               currentPlayer = 2; // Switch to robot
//               selectionStatus = "Robot is thinking...";
//               _makeRobotMove();
//             }
//           } else {
//             selectionStatus = "Line already selected! Try again";
//           }
//         } else {
//           selectionStatus = "Invalid selection. Select 4 numbers in a straight line.";
//         }
//       } else if (numbers.isNotEmpty) {
//         selectionStatus = "Selected ${numbers.length}/4 numbers: ${numbers.join(', ')}";
//       } else {
//         selectionStatus = "Your turn - Drag to select 4 numbers in a line";
//       }
//     });
//   }
//
//   void _makeRobotMove() {
//     setState(() {
//       isRobotThinking = true;
//     });
//
//     // Add delay to make robot seem like it's thinking
//     Timer(Duration(milliseconds: 1500), () {
//       List<int>? robotLine = _calculateRobotMove();
//
//       if (robotLine != null) {
//         setState(() {
//           selectedNumberSets.add(PlayerSelection(
//             numbers: robotLine,
//             player: 2,
//           ));
//
//           robotScore++;
//           _checkForTriangles();
//
//           if (player1Hearts > 0 && robotHearts > 0) {
//             currentPlayer = 1; // Switch back to human
//             selectionStatus = "Your turn - Drag to select 4 numbers in a line";
//           }
//           isRobotThinking = false;
//         });
//       } else {
//         setState(() {
//           selectionStatus = "Robot couldn't find a valid move!";
//           isRobotThinking = false;
//         });
//       }
//     });
//   }
//
//   List<int>? _calculateRobotMove() {
//     // Robot AI Strategy:
//     // 1. First priority: Complete a triangle if possible
//     // 2. Second priority: Block human from completing a triangle
//     // 3. Third priority: Make a strategic move
//
//     List<List<int>> allPossibleLines = _getAllPossibleLines();
//     List<List<int>> availableLines = allPossibleLines.where((line) =>
//     !selectedNumberSets.any((selection) =>
//         selection.numbers.toSet().containsAll(line.toSet()))).toList();
//
//     if (availableLines.isEmpty) return null;
//
//     // Strategy 1: Try to complete a triangle
//     for (List<int> line in availableLines) {
//       // Simulate adding this line
//       List<PlayerSelection> tempSelections = List.from(selectedNumberSets);
//       tempSelections.add(PlayerSelection(numbers: line, player: 2));
//
//       if (_wouldFormTriangle(tempSelections, 2)) {
//         return line;
//       }
//     }
//
//     // Strategy 2: Block human from completing a triangle
//     for (List<int> line in availableLines) {
//       // Simulate human adding this line
//       List<PlayerSelection> tempSelections = List.from(selectedNumberSets);
//       tempSelections.add(PlayerSelection(numbers: line, player: 1));
//
//       if (_wouldFormTriangle(tempSelections, 1)) {
//         return line; // Block this move
//       }
//     }
//
//     // Strategy 3: Make a strategic move
//     // Prefer lines that create more opportunities or are in center
//     List<int> bestLine = _getBestStrategicLine(availableLines);
//     return bestLine;
//   }
//
//   bool _wouldFormTriangle(List<PlayerSelection> selections, int player) {
//     List<PlayerSelection> allLines = selections.toList();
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
//             return true;
//           }
//         }
//       }
//     }
//     return false;
//   }
//
//   List<int> _getBestStrategicLine(List<List<int>> availableLines) {
//     // Score lines based on strategic value
//     List<int> bestLine = availableLines.first;
//     int bestScore = -1;
//
//     for (List<int> line in availableLines) {
//       int score = _scoreStrategicValue(line);
//       if (score > bestScore) {
//         bestScore = score;
//         bestLine = line;
//       }
//     }
//
//     return bestLine;
//   }
//
//   int _scoreStrategicValue(List<int> line) {
//     int score = 0;
//
//     // Prefer lines closer to center
//     if (line.contains(1)) score += 5; // Center hex
//
//     // Prefer lines that share numbers with existing lines (more connection opportunities)
//     Set<int> existingNumbers = selectedNumberSets
//         .expand((selection) => selection.numbers)
//         .toSet();
//
//     for (int number in line) {
//       if (existingNumbers.contains(number)) {
//         score += 3;
//       }
//     }
//
//     // Add some randomness
//     score += Math.Random().nextInt(5);
//
//     return score;
//   }
//
//   List<List<int>> _getAllPossibleLines() {
//     List<List<int>> allLines = [];
//
//     // Generate all possible 4-number combinations and check if they form valid lines
//     for (int a = 1; a <= 34; a++) {
//       for (int b = a + 1; b <= 35; b++) {
//         for (int c = b + 1; c <= 36; c++) {
//           for (int d = c + 1; d <= 37; d++) {
//             List<int> potential = [a, b, c, d];
//             if (_isValidLine(potential)) {
//               allLines.add(potential);
//             }
//           }
//         }
//       }
//     }
//
//     return allLines;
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
//         if (newTriangle.player == 1 && player1Hearts > 0) {
//           player1Hearts--;
//         } else if (newTriangle.player == 2 && robotHearts > 0) {
//           robotHearts--;
//         }
//       }
//     }
//
//     if (player1Hearts == 0 || robotHearts == 0) {
//       _showGameEndDialog();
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
//     String winner;
//     if (player1Hearts == 0 && robotHearts == 0) {
//       winner = "It's a Tie!";
//     } else if (player1Hearts == 0) {
//       winner = "You Win!";
//     } else if (robotHearts == 0) {
//       winner = "Robot Wins!";
//     } else {
//       winner = player1Score > robotScore ? "You Win!" : robotScore > player1Score ? "Robot Wins!" : "It's a Tie!";
//     }
//
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         title: Text("Game Over!"),
//         content: Text("$winner\nYour Score: $player1Score lines, ${4-player1Hearts} triangles\nRobot Score: $robotScore lines, ${4-robotHearts} triangles"),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop();
//               _resetGame();
//             },
//             child: Text("New Game"),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop();
//               Navigator.of(context).pop();
//             },
//             child: Text("Back to Menu"),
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
//       robotScore = 0;
//       player1Hearts = 4;
//       robotHearts = 4;
//       isRobotThinking = false;
//       selectionStatus = "Your turn - Drag to select 4 numbers in a line";
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BackGroundWidget(
//       child: Scaffold(
//         backgroundColor: Colors.transparent,
//         appBar: AppBar(
//           backgroundColor: Colors.transparent,
//           centerTitle: true,
//           title: const Text(
//             "Play vs Robot",
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 25,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//         body: Column(
//           children: [
//             // Score Display
//             Container(
//               margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: Colors.blue.withValues(alpha: 0.7),
//                       borderRadius: BorderRadius.circular(8),
//                       border: currentPlayer == 1 && !isRobotThinking ? Border.all(color: Colors.white, width: 3) : null,
//                     ),
//                     child: Text(
//                       "You\nScore: $player1Score",
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                   ),
//                   Container(
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: Colors.red.withValues(alpha: 0.7),
//                       borderRadius: BorderRadius.circular(8),
//                       border: currentPlayer == 2 || isRobotThinking ? Border.all(color: Colors.white, width: 3) : null,
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Text(
//                           "Robot\nScore: $robotScore",
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 16,
//                             fontWeight: FontWeight.bold,
//                           ),
//                           textAlign: TextAlign.center,
//                         ),
//                         if (isRobotThinking) ...[
//                           SizedBox(width: 8),
//                           SizedBox(
//                             width: 16,
//                             height: 16,
//                             child: CircularProgressIndicator(
//                               strokeWidth: 2,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ]
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             // Hearts Display
//             Container(
//               height: 100,
//               margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: [
//                   Expanded(
//                     child: Container(
//                         margin: EdgeInsets.all(10),
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withValues(alpha: 0.7),
//                           borderRadius: BorderRadius.circular(8),
//                           border: currentPlayer == 1 && !isRobotThinking ? Border.all(color: Colors.blue, width: 3) : null,
//                         ),
//                         child: GridView.builder(
//                           itemCount: player1Hearts,
//                           shrinkWrap: true,
//                           physics: NeverScrollableScrollPhysics(),
//                           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4),
//                           itemBuilder: (context, index) {
//                             return Image.asset(
//                               "assets/blue_heart.png",
//                               height: 10,
//                               fit: BoxFit.contain,
//                             );
//                           },
//                         )),
//                   ),
//                   Expanded(
//                     child: Container(
//                         margin: EdgeInsets.all(10),
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withValues(alpha: 0.7),
//                           borderRadius: BorderRadius.circular(8),
//                           border: currentPlayer == 2 || isRobotThinking ? Border.all(color: Colors.red, width: 3) : null,
//                         ),
//                         child: GridView.builder(
//                           itemCount: robotHearts,
//                           shrinkWrap: true,
//                           physics: NeverScrollableScrollPhysics(),
//                           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4),
//                           itemBuilder: (context, index) {
//                             return Image.asset(
//                               "assets/red_heart.png",
//                               height: 10,
//                               fit: BoxFit.contain,
//                             );
//                           },
//                         )),
//                   ),
//                 ],
//               ),
//             ),
//
//             // Status Display
//             Container(
//               margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               padding: EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: Colors.black.withValues(alpha: 0.3),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Text(
//                 selectionStatus,
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ),
//
//             // Hexagonal Game Grid
//             Expanded(
//               child: Container(
//                 margin: const EdgeInsets.all(16),
//                 child: HexagonalGrid(
//                   onSelectionChanged: _onSelectionChanged,
//                   selectedNumberSets: selectedNumberSets,
//                   playerTriangles: playerTriangles,
//                   currentPlayer: currentPlayer,
//                   isInteractionEnabled: currentPlayer == 1 && !isRobotThinking,
//                 ),
//               ),
//             ),
//
//             // Game Controls
//             Padding(
//               padding: const EdgeInsets.all(16),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: [
//                   ElevatedButton(
//                     onPressed: _resetGame,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.orange.withValues(alpha: 0.7),
//                       foregroundColor: Colors.white,
//                     ),
//                     child: const Text("New Game"),
//                   ),
//                   ElevatedButton(
//                     onPressed: () => Navigator.of(context).pop(),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.grey.withValues(alpha: 0.7),
//                       foregroundColor: Colors.white,
//                     ),
//                     child: const Text("Back to Menu"),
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
// // Reuse the same classes from your existing code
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
// // Enhanced HexagonalGrid for robot game
// class HexagonalGrid extends StatefulWidget {
//   final Function(List<int>)? onSelectionChanged;
//   final List<PlayerSelection> selectedNumberSets;
//   final List<Triangle> playerTriangles;
//   final int currentPlayer;
//   final bool isInteractionEnabled;
//
//   const HexagonalGrid({
//     Key? key,
//     this.onSelectionChanged,
//     required this.selectedNumberSets,
//     required this.playerTriangles,
//     required this.currentPlayer,
//     this.isInteractionEnabled = true,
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
//     const double hexSize = 15.0;
//     const double hexSpacing = hexSize * 2.1;
//
//     // Calculate which hex the position might be in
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
//     // Convert hex coordinates to screen coordinates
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
//       HexPoint(1, -1, 0),
//       HexPoint(1, 0, -1),
//       HexPoint(0, 1, -1),
//       HexPoint(-1, 1, 0),
//       HexPoint(-1, 0, 1),
//       HexPoint(0, -1, 1)
//     ];
//     for (var point in ring1) {
//       map[number++] = point;
//     }
//
//     // Ring 2 (12 hexes)
//     List<HexPoint> ring2 = [
//       HexPoint(2, -2, 0),
//       HexPoint(2, -1, -1),
//       HexPoint(2, 0, -2),
//       HexPoint(1, 1, -2),
//       HexPoint(0, 2, -2),
//       HexPoint(-1, 2, -1),
//       HexPoint(-2, 2, 0),
//       HexPoint(-2, 1, 1),
//       HexPoint(-2, 0, 2),
//       HexPoint(-1, -1, 2),
//       HexPoint(0, -2, 2),
//       HexPoint(1, -2, 1)
//     ];
//     for (var point in ring2) {
//       map[number++] = point;
//     }
//
//     // Ring 3 (18 hexes)
//     List<HexPoint> ring3 = [
//       HexPoint(3, -3, 0),
//       HexPoint(3, -2, -1),
//       HexPoint(3, -1, -2),
//       HexPoint(3, 0, -3),
//       HexPoint(2, 1, -3),
//       HexPoint(1, 2, -3),
//       HexPoint(0, 3, -3),
//       HexPoint(-1, 3, -2),
//       HexPoint(-2, 3, -1),
//       HexPoint(-3, 3, 0),
//       HexPoint(-3, 2, 1),
//       HexPoint(-3, 1, 2),
//       HexPoint(-3, 0, 3),
//       HexPoint(-2, -1, 3),
//       HexPoint(-1, -2, 3),
//       HexPoint(0, -3, 3),
//       HexPoint(1, -3, 2),
//       HexPoint(2, -3, 1)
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
//         painter: HexagonalPainter(
//           selectedNumbers: selectedNumbers,
//           selectedNumberSets: widget.selectedNumberSets,
//           playerTriangles: widget.playerTriangles,
//           isDragging: isDragging,
//           currentDragPosition: currentDragPosition,
//           currentPlayer: widget.currentPlayer,
//         ),
//       ),
//     );
//   }
// }
// class HexagonalPainter extends CustomPainter {
//   final List<int> selectedNumbers;
//   final List<PlayerSelection> selectedNumberSets;
//   final List<Triangle> playerTriangles;
//   final bool isDragging;
//   final Offset? currentDragPosition;
//   final int currentPlayer;
//
//   HexagonalPainter({
//     required this.selectedNumbers,
//     required this.selectedNumberSets,
//     required this.playerTriangles,
//     required this.isDragging,
//     required this.currentDragPosition,
//     required this.currentPlayer,
//   });
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()..color = Colors.grey.shade700;
//     final player1Paint = Paint()..color = Colors.blue.withValues(alpha: 0.8);
//     final player2Paint = Paint()..color = Colors.red.withValues(alpha: 0.8);
//     final borderPaint = Paint()
//       ..color = Colors.white
//       ..strokeWidth = 2
//       ..style = PaintingStyle.stroke;
//     final dragPaint = Paint()..color = (currentPlayer == 1 ? Colors.blue : Colors.red).withValues(alpha: 0.6);
//
//     final textPainter = TextPainter(
//       textAlign: TextAlign.center,
//       textDirection: TextDirection.ltr,
//     );
//
//     const double hexSize = 15.0;
//     const double hexSpacing = hexSize * 2.1;
//     final center = Offset(size.width / 2, size.height / 2);
//
//     // Draw hexagonal border
//     _drawHexagonalBorder(canvas, center, size);
//
//     // Draw triangles first (behind hexes)
//     for (Triangle triangle in playerTriangles) {
//       _drawTriangleWithHeart(canvas, center, hexSpacing, triangle);
//     }
//
//     // Draw each hex
//     for (int number = 1; number <= 37; number++) {
//       PlayerSelection? selection = selectedNumberSets.firstWhere(
//             (set) => set.numbers.contains(number),
//         orElse: () => PlayerSelection(numbers: [], player: 0),
//       );
//
//       bool isSelected = selectedNumbers.contains(number) || selection.numbers.isNotEmpty;
//       bool isPlayer1Selected = selection.player == 1;
//       bool isPlayer2Selected = selection.player == 2;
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
//       // Draw hexagon
//       _drawHexagon(canvas, hexCenter, hexSize, cellPaint, borderPaint);
//
//       // Draw number
//       textPainter.text = TextSpan(
//         text: number.toString(),
//         style: TextStyle(
//           color: isSelected ? Colors.white : Colors.white,
//           fontSize: 10,
//           fontWeight: FontWeight.bold,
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
//     // Draw lines for selections
//     for (var selection in selectedNumberSets) {
//       _drawLineForSet(canvas, center, hexSpacing, selection);
//     }
//
//     // Draw drag indicator
//     if (isDragging && currentDragPosition != null) {
//       canvas.drawCircle(currentDragPosition!, 8, Paint()..color = currentPlayer == 1 ? Colors.blue : Colors.red);
//     }
//   }
//
//   void _drawTriangleWithHeart(Canvas canvas, Offset center, double spacing, Triangle triangle) {
//     // Get positions of triangle vertices
//     List<Offset> positions = triangle.vertices.map((number) => _getHexPosition(number, center, spacing)).toList();
//
//     // Calculate centroid of triangle
//     double centerX = (positions[0].dx + positions[1].dx + positions[2].dx) / 3;
//     double centerY = (positions[0].dy + positions[1].dy + positions[2].dy) / 3;
//     Offset triangleCenter = Offset(centerX, centerY);
//
//     // Draw triangle outline
//     final trianglePaint = Paint()
//       ..color = triangle.player == 1 ? Colors.blue.withValues(alpha: 0.3) : Colors.red.withValues(alpha: 0.3)
//       ..style = PaintingStyle.fill;
//
//     final triangleBorderPaint = Paint()
//       ..color = triangle.player == 1 ? Colors.blue : Colors.red
//       ..strokeWidth = 3
//       ..style = PaintingStyle.stroke;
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
//     // Draw heart icon at triangle center
//     _drawHeart(canvas, triangleCenter, triangle.player);
//   }
//
//   void _drawHeart(Canvas canvas, Offset center, int player) {
//     final heartPaint = Paint()
//       ..color = player == 1 ? Colors.blue : Colors.red
//       ..style = PaintingStyle.fill;
//
//     final heartBorderPaint = Paint()
//       ..color = Colors.white
//       ..strokeWidth = 2
//       ..style = PaintingStyle.stroke;
//
//     // Draw a simple heart shape
//     final path = Path();
//     const double size = 8.0;
//
//     // Heart shape using curves
//     path.moveTo(center.dx, center.dy + size * 0.3);
//     path.cubicTo(
//         center.dx - size * 0.5, center.dy - size * 0.2,
//         center.dx - size, center.dy - size * 0.2,
//         center.dx - size * 0.5, center.dy + size * 0.1
//     );
//     path.cubicTo(
//         center.dx - size * 0.2, center.dy + size * 0.4,
//         center.dx, center.dy + size * 0.8,
//         center.dx, center.dy + size * 0.8
//     );
//     path.cubicTo(
//         center.dx, center.dy + size * 0.8,
//         center.dx + size * 0.2, center.dy + size * 0.4,
//         center.dx + size * 0.5, center.dy + size * 0.1
//     );
//     path.cubicTo(
//         center.dx + size, center.dy - size * 0.2,
//         center.dx + size * 0.5, center.dy - size * 0.2,
//         center.dx, center.dy + size * 0.3
//     );
//
//     canvas.drawPath(path, heartPaint);
//     canvas.drawPath(path, heartBorderPaint);
//   }
//
//   void _drawHexagonalBorder(Canvas canvas, Offset center, Size size, {double angle = -0.55}) {
//     canvas.save(); // Save the current canvas state
//     canvas.translate(center.dx, center.dy); // Move canvas origin to center
//     canvas.rotate(angle); // Rotate canvas by angle (in radians)
//     canvas.translate(-center.dx, -center.dy); // Move origin back
//
//     final borderPaint = Paint()
//       ..color = Colors.white
//       ..strokeWidth = 4
//       ..style = PaintingStyle.stroke;
//
//     const double outerRadius = 34.0 * 1.8 * 3.5;
//     _drawHexagon(canvas, center, outerRadius, Paint(), borderPaint);
//
//     canvas.restore(); // Restore original canvas state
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
//     canvas.drawPath(path, fillPaint);
//     canvas.drawPath(path, strokePaint);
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
//       HexPoint(1, -1, 0),
//       HexPoint(1, 0, -1),
//       HexPoint(0, 1, -1),
//       HexPoint(-1, 1, 0),
//       HexPoint(-1, 0, 1),
//       HexPoint(0, -1, 1)
//     ];
//     for (var point in ring1) {
//       map[number++] = point;
//     }
//
//     // Ring 2 (12 hexes)
//     List<HexPoint> ring2 = [
//       HexPoint(2, -2, 0),
//       HexPoint(2, -1, -1),
//       HexPoint(2, 0, -2),
//       HexPoint(1, 1, -2),
//       HexPoint(0, 2, -2),
//       HexPoint(-1, 2, -1),
//       HexPoint(-2, 2, 0),
//       HexPoint(-2, 1, 1),
//       HexPoint(-2, 0, 2),
//       HexPoint(-1, -1, 2),
//       HexPoint(0, -2, 2),
//       HexPoint(1, -2, 1)
//     ];
//     for (var point in ring2) {
//       map[number++] = point;
//     }
//
//     // Ring 3 (18 hexes)
//     List<HexPoint> ring3 = [
//       HexPoint(3, -3, 0),
//       HexPoint(3, -2, -1),
//       HexPoint(3, -1, -2),
//       HexPoint(3, 0, -3),
//       HexPoint(2, 1, -3),
//       HexPoint(1, 2, -3),
//       HexPoint(0, 3, -3),
//       HexPoint(-1, 3, -2),
//       HexPoint(-2, 3, -1),
//       HexPoint(-3, 3, 0),
//       HexPoint(-3, 2, 1),
//       HexPoint(-3, 1, 2),
//       HexPoint(-3, 0, 3),
//       HexPoint(-2, -1, 3),
//       HexPoint(-1, -2, 3),
//       HexPoint(0, -3, 3),
//       HexPoint(1, -3, 2),
//       HexPoint(2, -3, 1)
//     ];
//     for (var point in ring3) {
//       map[number++] = point;
//     }
//
//     return map;
//   }
//
//   void _drawLineForSet(Canvas canvas, Offset center, double spacing, PlayerSelection selection) {
//     final linePaint = Paint()
//       ..color = selection.player == 1 ? Colors.blue : Colors.red
//       ..strokeWidth = 4
//       ..style = PaintingStyle.stroke;
//
//     if (selection.numbers.length >= 2) {
//       final positions = selection.numbers.map((number) => _getHexPosition(number, center, spacing)).toList();
//
//       final path = Path();
//       path.moveTo(positions.first.dx, positions.first.dy);
//       for (int i = 1; i < positions.length; i++) {
//         path.lineTo(positions[i].dx, positions[i].dy);
//       }
//       canvas.drawPath(path, linePaint);
//     }
//   }
//
//   bool _isUnderDrag(int number, Offset center, double spacing) {
//     if (currentDragPosition == null) return false;
//
//     Offset hexCenter = _getHexPosition(number, center, spacing);
//     double distance = (currentDragPosition! - hexCenter).distance;
//     return distance <= 25.0;
//   }
//
//   @override
//   bool shouldRepaint(covariant HexagonalPainter oldDelegate) {
//     return oldDelegate.selectedNumbers != selectedNumbers ||
//         oldDelegate.selectedNumberSets != selectedNumberSets ||
//         oldDelegate.playerTriangles != playerTriangles ||
//         oldDelegate.isDragging != isDragging ||
//         oldDelegate.currentDragPosition != currentDragPosition ||
//         oldDelegate.currentPlayer != currentPlayer;
//   }
// }
