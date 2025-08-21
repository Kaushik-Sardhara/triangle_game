import 'dart:async';
import 'dart:math' as Math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../updated_robot_game_screen.dart';

class PlayWithRobotGameController extends GetxController {
  final GameDifficulty difficulty;

  PlayWithRobotGameController({required this.difficulty});

  // Observable variables
  final selectedNumberSets = <PlayerSelection>[].obs;
  final playerTriangles = <Triangle>[].obs;
  final selectionStatus = "Your turn - Drag to select 4 numbers in a line".obs;
  final currentPlayer = 1.obs; // 1 for Human Player, 2 for Robot
  final playerScores = <int>[0, 0].obs;
  final playerHearts = <int>[4, 4].obs;
  final selectedNumbers = <int>[].obs;
  final dragPath = <int>[].obs;
  final isDragging = false.obs;
  final currentDragPosition = Rxn<Offset>();
  final isRobotThinking = false.obs;

  // Player configuration
  final List<Color> playerColors = [
    Colors.blue.shade400, // Human Player
    Colors.red.shade400,  // Robot Player
  ];

  final List<String> playerNames = [
    "You",
    "Robot",
  ];

  // Difficulty-based settings
  int get robotThinkingTime {
    switch (difficulty) {
      case GameDifficulty.easy:
        return 1000;
      case GameDifficulty.medium:
        return 1500;
      case GameDifficulty.hard:
        return 2000;
    }
  }

  String get difficultyName {
    switch (difficulty) {
      case GameDifficulty.easy:
        return "Easy";
      case GameDifficulty.medium:
        return "Medium";
      case GameDifficulty.hard:
        return "Hard";
    }
  }

  void onSelectionChanged(List<int> numbers) {
    if (currentPlayer.value != 1 || isRobotThinking.value) return;

    if (numbers.length == 4) {
      if (_isValidLine(numbers)) {
        if (!selectedNumberSets.any((selection) =>
        selection.numbers.length == 4 &&
            selection.numbers.toSet().containsAll(numbers))) {

          selectedNumberSets.add(PlayerSelection(
            numbers: List.from(numbers),
            player: currentPlayer.value,
          ));

          // Update score
          var currentScores = List<int>.from(playerScores);
          currentScores[currentPlayer.value - 1]++;
          playerScores.assignAll(currentScores);

          // Check for triangles after each move
          _checkForTriangles();

          // Check if game should continue
          if (playerHearts[0] > 0 && playerHearts[1] > 0) {
            // Switch to robot
            currentPlayer.value = 2;
            selectionStatus.value = "Robot is thinking...";
            _makeRobotMove();
          }
        } else {
          selectionStatus.value = "Line already selected! Try again";
        }
      } else {
        selectionStatus.value = "Invalid selection. Select 4 numbers in a straight line.";
      }
    } else if (numbers.isNotEmpty) {
      selectionStatus.value = "Selected ${numbers.length}/4 numbers: ${numbers.join(', ')}";
    } else {
      selectionStatus.value = "Your turn - Drag to select 4 numbers in a line";
    }
  }

  void _makeRobotMove() {
    isRobotThinking.value = true;

    Timer(Duration(milliseconds: robotThinkingTime), () {
      try {
        List<int>? robotLine = _calculateRobotMove();

        if (robotLine != null) {
          selectedNumberSets.add(PlayerSelection(
            numbers: robotLine,
            player: 2,
          ));

          var currentScores = List<int>.from(playerScores);
          currentScores[1]++;
          playerScores.assignAll(currentScores);

          _checkForTriangles();

          if (playerHearts[0] > 0 && playerHearts[1] > 0) {
            currentPlayer.value = 1;
            selectionStatus.value = "Your turn - Drag to select 4 numbers in a line";
          }
        } else {
          selectionStatus.value = "Robot couldn't find a valid move!";
          currentPlayer.value = 1;
          selectionStatus.value = "Your turn - Drag to select 4 numbers in a line";
        }
      } catch (e) {
        print("Error in robot move: $e");
        selectionStatus.value = "Robot error - your turn!";
        currentPlayer.value = 1;
      } finally {
        isRobotThinking.value = false;
      }
    });
  }

  List<int>? _calculateRobotMove() {
    List<List<int>> allPossibleLines = _getAllPossibleLines();
    List<List<int>> availableLines = allPossibleLines
        .where((line) => !selectedNumberSets.any((selection) =>
        selection.numbers.toSet().containsAll(line.toSet())))
        .toList();

    if (availableLines.isEmpty) return null;

    switch (difficulty) {
      case GameDifficulty.easy:
        return _calculateEasyMove(availableLines);
      case GameDifficulty.medium:
        return _calculateMediumMove(availableLines);
      case GameDifficulty.hard:
        return _calculateHardMove(availableLines);
    }
  }

  List<int> _calculateEasyMove(List<List<int>> availableLines) {
    double rand = Math.Random().nextDouble();

    if (rand < 0.9) {
      return availableLines[Math.Random().nextInt(availableLines.length)];
    }

    for (var line in availableLines) {
      var temp = List<PlayerSelection>.from(selectedNumberSets)
        ..add(PlayerSelection(numbers: line, player: 2));
      if (_wouldFormTriangle(temp, 2)) return line;
    }

    for (var line in availableLines) {
      var temp = List<PlayerSelection>.from(selectedNumberSets)
        ..add(PlayerSelection(numbers: line, player: 1));
      if (_wouldFormTriangle(temp, 1)) return line;
    }

    return availableLines[Math.Random().nextInt(availableLines.length)];
  }

  List<int> _calculateMediumMove(List<List<int>> availableLines) {
    for (var line in availableLines) {
      var temp = List<PlayerSelection>.from(selectedNumberSets)
        ..add(PlayerSelection(numbers: line, player: 2));
      if (_wouldFormTriangle(temp, 2)) return line;
    }

    for (var line in availableLines) {
      var temp = List<PlayerSelection>.from(selectedNumberSets)
        ..add(PlayerSelection(numbers: line, player: 1));
      if (_wouldFormTriangle(temp, 1)) return line;
    }

    List<int>? shared = _findLineWithSharedNumbers(availableLines, 2);
    if (shared != null) return shared;

    return _getStrategicLine(availableLines);
  }

  List<int> _calculateHardMove(List<List<int>> availableLines) {
    for (var line in availableLines) {
      var temp = List<PlayerSelection>.from(selectedNumberSets)
        ..add(PlayerSelection(numbers: line, player: 2));
      if (_wouldFormTriangle(temp, 2)) return line;
    }

    for (var line in availableLines) {
      var temp = List<PlayerSelection>.from(selectedNumberSets)
        ..add(PlayerSelection(numbers: line, player: 1));
      if (_wouldFormTriangle(temp, 1)) return line;
    }

    List<int>? multi = _findMultiThreatMove(availableLines);
    if (multi != null) return multi;

    List<int>? blockMulti = _findBlockMultiThreatMove(availableLines);
    if (blockMulti != null) return blockMulti;

    return _getBestStrategicLine(availableLines);
  }

  List<int>? _findLineWithSharedNumbers(List<List<int>> lines, int player) {
    List<int> existingNumbers = selectedNumberSets
        .where((s) => s.player == player)
        .expand((s) => s.numbers)
        .toList();

    if (existingNumbers.isEmpty) return null;

    Map<List<int>, int> lineScores = {};
    for (var line in lines) {
      int score = line.where((n) => existingNumbers.contains(n)).length;
      lineScores[line] = score;
    }

    if (lineScores.isEmpty) return null;

    var bestEntry = lineScores.entries.reduce((a, b) => a.value > b.value ? a : b);
    return bestEntry.value > 0 ? bestEntry.key : null;
  }

  List<int>? _findMultiThreatMove(List<List<int>> availableLines) {
    Map<List<int>, int> threatCounts = {};

    for (var line in availableLines) {
      int threats = 0;
      var tempSelections = List<PlayerSelection>.from(selectedNumberSets);
      tempSelections.add(PlayerSelection(numbers: line, player: 2));

      for (var followUp in availableLines) {
        if (followUp == line) continue;
        var tempSelections2 = List<PlayerSelection>.from(tempSelections);
        tempSelections2.add(PlayerSelection(numbers: followUp, player: 2));
        if (_wouldFormTriangle(tempSelections2, 2)) {
          threats++;
        }
      }

      if (threats > 0) {
        threatCounts[line] = threats;
      }
    }

    if (threatCounts.isNotEmpty) {
      var best = threatCounts.entries.reduce((a, b) => a.value > b.value ? a : b);
      if (best.value >= 2) return best.key;
    }

    return null;
  }

  List<int>? _findBlockMultiThreatMove(List<List<int>> availableLines) {
    for (var line in availableLines) {
      int threats = 0;
      var tempSelections = List<PlayerSelection>.from(selectedNumberSets);
      tempSelections.add(PlayerSelection(numbers: line, player: 1));

      for (var followUp in availableLines) {
        if (followUp == line) continue;
        var tempSelections2 = List<PlayerSelection>.from(tempSelections);
        tempSelections2.add(PlayerSelection(numbers: followUp, player: 1));
        if (_wouldFormTriangle(tempSelections2, 1)) {
          threats++;
        }
      }

      if (threats >= 2) {
        return line;
      }
    }

    return null;
  }

  List<int> _getStrategicLine(List<List<int>> availableLines) {
    if (availableLines.isEmpty) {
      throw Exception("No available lines");
    }

    List<int> bestLine = availableLines.first;
    double bestScore = -1;

    for (var line in availableLines) {
      double score = _calculateLineScore(line);
      if (score > bestScore) {
        bestScore = score;
        bestLine = line;
      }
    }

    return bestLine;
  }

  List<int> _getBestStrategicLine(List<List<int>> availableLines) {
    if (availableLines.isEmpty) {
      throw Exception("No available lines");
    }

    List<int> bestLine = availableLines.first;
    double bestScore = double.negativeInfinity;

    for (var line in availableLines) {
      double score = _calculateLineScore(line);

      var tempSelections = List<PlayerSelection>.from(selectedNumberSets)
        ..add(PlayerSelection(numbers: line, player: 2));

      double opponentBest = -double.infinity;
      for (var opp in availableLines) {
        if (opp == line) continue;
        var temp2 = List<PlayerSelection>.from(tempSelections)
          ..add(PlayerSelection(numbers: opp, player: 1));
        if (_wouldFormTriangle(temp2, 1)) {
          opponentBest = double.infinity;
          break;
        }
      }

      if (opponentBest == double.infinity) score -= 50;

      if (score > bestScore) {
        bestScore = score;
        bestLine = line;
      }
    }

    return bestLine;
  }

  double _calculateLineScore(List<int> line) {
    double score = 0;

    if (line.contains(1)) score += 10;

    var robotNumbers = selectedNumberSets
        .where((s) => s.player == 2)
        .expand((s) => s.numbers)
        .toSet();

    score += line.where((n) => robotNumbers.contains(n)).length * 5;

    var humanNumbers = selectedNumberSets
        .where((s) => s.player == 1)
        .expand((s) => s.numbers)
        .toSet();

    score += line.where((n) => humanNumbers.contains(n)).length * 3;

    var tempSelections = List<PlayerSelection>.from(selectedNumberSets);
    tempSelections.add(PlayerSelection(numbers: line, player: 2));

    if (_wouldFormTriangle(tempSelections, 2)) {
      score += 20;
    }

    score += Math.Random().nextDouble() * 2;

    return score;
  }

  bool _wouldFormTriangle(List<PlayerSelection> selections, int player) {
    List<PlayerSelection> playerLines = selections.where((s) => s.player == player).toList();

    if (playerLines.length < 3) return false;

    for (int i = 0; i < playerLines.length - 2; i++) {
      for (int j = i + 1; j < playerLines.length - 1; j++) {
        for (int k = j + 1; k < playerLines.length; k++) {
          List<int> line1 = playerLines[i].numbers;
          List<int> line2 = playerLines[j].numbers;
          List<int> line3 = playerLines[k].numbers;

          List<int>? triangleVertices = _getTriangleFromLines(line1, line2, line3);

          if (triangleVertices != null && _isValidTriangle(triangleVertices)) {
            return true;
          }
        }
      }
    }
    return false;
  }

  List<List<int>> _getAllPossibleLines() {
    List<List<int>> allLines = [];

    for (int a = 1; a <= 34; a++) {
      for (int b = a + 1; b <= 35; b++) {
        for (int c = b + 1; c <= 36; c++) {
          for (int d = c + 1; d <= 37; d++) {
            List<int> potential = [a, b, c, d];
            if (_isValidLine(potential)) {
              allLines.add(potential);
            }
          }
        }
      }
    }

    return allLines;
  }

  void _checkForTriangles() {
    List<PlayerSelection> allLines = selectedNumberSets.toList();
    List<Triangle> newTriangles = [];

    newTriangles.addAll(_findTrianglesFromAllLines(allLines));

    for (Triangle newTriangle in newTriangles) {
      if (!playerTriangles.any((existing) =>
          existing.vertices.toSet().containsAll(newTriangle.vertices.toSet()))) {
        playerTriangles.add(newTriangle);

        if (playerHearts[newTriangle.player - 1] > 0) {
          playerHearts[newTriangle.player - 1]--;
        }
      }
    }

    if (playerHearts.any((hearts) => hearts == 0)) {
      _showGameEndDialog();
    }
  }


  List<Triangle> _findTrianglesFromAllLines(List<PlayerSelection> allLines) {
    List<Triangle> triangles = [];

    for (int i = 0; i < allLines.length - 2; i++) {
      for (int j = i + 1; j < allLines.length - 1; j++) {
        for (int k = j + 1; k < allLines.length; k++) {
          List<int> line1 = allLines[i].numbers;
          List<int> line2 = allLines[j].numbers;
          List<int> line3 = allLines[k].numbers;

          List<int>? triangleVertices = _getTriangleFromLines(line1, line2, line3);

          if (triangleVertices != null && _isValidTriangle(triangleVertices)) {
            triangles.add(Triangle(vertices: triangleVertices, player: currentPlayer.value));
          }
        }
      }
    }
    return triangles;
  }

  List<int>? _getTriangleFromLines(List<int> line1, List<int> line2, List<int> line3) {
    Set<int> allNumbers = {...line1, ...line2, ...line3};
    List<int> vertices = [];

    for (int number in allNumbers) {
      int count = 0;
      if (line1.contains(number)) count++;
      if (line2.contains(number)) count++;
      if (line3.contains(number)) count++;

      if (count == 2) {
        vertices.add(number);
      }
    }

    if (vertices.length == 3) {
      return vertices;
    }

    return null;
  }

  bool _isValidTriangle(List<int> numbers) {
    if (numbers.length != 3) return false;

    List<HexPoint> points = numbers.map((n) => _numberToHexPoint(n)).toList();

    int dx1 = points[1].q - points[0].q;
    int dy1 = points[1].r - points[0].r;
    int dx2 = points[2].q - points[0].q;
    int dy2 = points[2].r - points[0].r;

    int crossProduct = dx1 * dy2 - dy1 * dx2;

    if (crossProduct == 0) return false;

    for (int i = 0; i < 3; i++) {
      for (int j = i + 1; j < 3; j++) {
        int dq = (points[i].q - points[j].q).abs();
        int dr = (points[i].r - points[j].r).abs();
        int ds = (points[i].s - points[j].s).abs();

        int distance = (dq + dr + ds) ~/ 2;

        if (distance != 1) {
          return false;
        }
      }
    }

    return true;
  }

  Map<int, HexPoint> createHexagonalMapping() {
    Map<int, HexPoint> map = {};
    int number = 1;

    // Center hex
    map[number++] = HexPoint(0, 0, 0);

    // Ring 1 (6 hexes)
    List<HexPoint> ring1 = [
      HexPoint(1, -1, 0),
      HexPoint(1, 0, -1),
      HexPoint(0, 1, -1),
      HexPoint(-1, 1, 0),
      HexPoint(-1, 0, 1),
      HexPoint(0, -1, 1)
    ];
    for (var point in ring1) {
      map[number++] = point;
    }

    // Ring 2 (12 hexes)
    List<HexPoint> ring2 = [
      HexPoint(2, -2, 0),
      HexPoint(2, -1, -1),
      HexPoint(2, 0, -2),
      HexPoint(1, 1, -2),
      HexPoint(0, 2, -2),
      HexPoint(-1, 2, -1),
      HexPoint(-2, 2, 0),
      HexPoint(-2, 1, 1),
      HexPoint(-2, 0, 2),
      HexPoint(-1, -1, 2),
      HexPoint(0, -2, 2),
      HexPoint(1, -2, 1)
    ];
    for (var point in ring2) {
      map[number++] = point;
    }

    // Ring 3 (18 hexes)
    List<HexPoint> ring3 = [
      HexPoint(3, -3, 0),
      HexPoint(3, -2, -1),
      HexPoint(3, -1, -2),
      HexPoint(3, 0, -3),
      HexPoint(2, 1, -3),
      HexPoint(1, 2, -3),
      HexPoint(0, 3, -3),
      HexPoint(-1, 3, -2),
      HexPoint(-2, 3, -1),
      HexPoint(-3, 3, 0),
      HexPoint(-3, 2, 1),
      HexPoint(-3, 1, 2),
      HexPoint(-3, 0, 3),
      HexPoint(-2, -1, 3),
      HexPoint(-1, -2, 3),
      HexPoint(0, -3, 3),
      HexPoint(1, -3, 2),
      HexPoint(2, -3, 1)
    ];

    for (var point in ring3) {
      map[number++] = point;
    }

    return map;
  }

  bool _isValidLine(List<int> numbers) {
    if (numbers.length != 4) return false;

    List<HexPoint> points = numbers.map((n) => _numberToHexPoint(n)).toList();

    // First, determine what type of line this might be (q, r, or s direction)
    return _isHexagonalLine(points);
  }

  bool _isHexagonalLine(List<HexPoint> points) {
    if (points.length != 4) return false;

    // Check if all points are in a straight line along one of the axes
    bool allSameQ = points.every((p) => p.q == points[0].q);
    bool allSameR = points.every((p) => p.r == points[0].r);
    bool allSameS = points.every((p) => p.s == points[0].s);

    if (allSameQ) {
      // Line along q-axis - sort by r coordinate
      points.sort((a, b) => a.r.compareTo(b.r));
      return _hasConsistentSpacing(points, (p) => p.r);
    } else if (allSameR) {
      // Line along r-axis - sort by q coordinate
      points.sort((a, b) => a.q.compareTo(b.q));
      return _hasConsistentSpacing(points, (p) => p.q);
    } else if (allSameS) {
      // Line along s-axis - sort by q coordinate
      points.sort((a, b) => a.q.compareTo(b.q));
      return _hasConsistentSpacing(points, (p) => p.q);
    }

    return false;
  }

  bool _hasConsistentSpacing(List<HexPoint> points, int Function(HexPoint) getCoord) {
    // Check that points are equally spaced (difference of 1 between consecutive points)
    for (int i = 1; i < points.length; i++) {
      int diff = getCoord(points[i]) - getCoord(points[i - 1]);
      if (diff != 1) {
        return false;
      }
    }
    return true;
  }
  HexPoint _numberToHexPoint(int number) {
    Map<int, HexPoint> hexMap = createHexagonalMapping();
    return hexMap[number] ?? HexPoint(0, 0, 0);
  }


  void _showGameEndDialog() {
    String winner = _getWinner();
    List<String> results = [];
    for (int i = 0; i < 2; i++) {
      int initialHearts = 4;
      results.add("${playerNames[i]}: ${playerScores[i]} lines, ${initialHearts - playerHearts[i]} triangles");
    }

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.green.shade400.withValues(alpha: 0.8),
                Colors.blueAccent.withValues(alpha: 0.8),
              ],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.emoji_events,
                size: 64,
                color: Colors.amber,
              ),
              const SizedBox(height: 16),
              const Text(
                "Game Over!",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                winner,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                "Difficulty: $difficultyName",
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: results.map((result) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      result,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  )).toList(),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Get.back();
                      resetGame();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      "New Game",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Get.back();
                      Get.back();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      "Back to Menu",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  String _getWinner() {
    List<int> playersWithZeroHearts = [];
    for (int i = 0; i < 2; i++) {
      if (playerHearts[i] == 0) {
        playersWithZeroHearts.add(i + 1);
      }
    }

    if (playersWithZeroHearts.length == 1) {
      return "${playerNames[playersWithZeroHearts[0] - 1]} Wins!";
    } else if (playersWithZeroHearts.length > 1) {
      String winners = playersWithZeroHearts.map((p) => playerNames[p - 1]).join(" and ");
      return "$winners Tie!";
    } else {
      int maxScore = playerScores.reduce(Math.max);
      List<int> topPlayers = [];
      for (int i = 0; i < 2; i++) {
        if (playerScores[i] == maxScore) {
          topPlayers.add(i + 1);
        }
      }

      if (topPlayers.length == 1) {
        return "${playerNames[topPlayers[0] - 1]} Wins!";
      } else {
        String winners = topPlayers.map((p) => playerNames[p - 1]).join(" and ");
        return "$winners Tie!";
      }
    }
  }

  void handlePanStart(DragStartDetails details) {
    if (currentPlayer.value != 1 || isRobotThinking.value) return;

    isDragging.value = true;
    dragPath.clear();
    selectedNumbers.clear();
    currentDragPosition.value = details.localPosition;
  }

  void handlePanUpdate(DragUpdateDetails details, Size size) {
    if (currentPlayer.value != 1 || isRobotThinking.value) return;

    currentDragPosition.value = details.localPosition;
    _updateSelectionFromPosition(details.localPosition, size);
  }

  void handlePanEnd(DragEndDetails details) {
    isDragging.value = false;
    currentDragPosition.value = null;

    // Only validate if we have exactly 4 numbers
    if (selectedNumbers.length == 4) {
      onSelectionChanged(selectedNumbers.toList());
    } else {
      // Clear incomplete selection
      selectedNumbers.clear();
      dragPath.clear();
      selectionStatus.value = "${playerNames[currentPlayer.value - 1]}'s turn - Select exactly 4 numbers";
    }
  }

  void _updateSelectionFromPosition(Offset position, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    int? number = _getNumberAtPosition(position, center, size);

    if (number != null && number >= 1 && number <= 37) {
      if (!dragPath.contains(number)) {
        // Check if adding this number would maintain a valid line
        if (_canAddToLine(number)) {
          dragPath.add(number);
          selectedNumbers.assignAll(dragPath);
        }
      }
    }
  }

  bool _canAddToLine(int newNumber) {
    if (dragPath.isEmpty) return true; // First number is always valid

    if (dragPath.length >= 4) return false; // Already have 4 numbers

    // Convert all numbers to hex points including the new one
    List<int> testNumbers = List.from(dragPath)..add(newNumber);
    List<HexPoint> points = testNumbers.map((n) => _numberToHexPoint(n)).toList();

    // Check if these points could potentially form a valid line
    return _couldFormValidLine(points);
  }

  bool _couldFormValidLine(List<HexPoint> points) {
    if (points.length < 2) return true;

    // Check if all points are aligned along one axis
    bool allSameQ = points.every((p) => p.q == points[0].q);
    bool allSameR = points.every((p) => p.r == points[0].r);
    bool allSameS = points.every((p) => p.s == points[0].s);

    if (!allSameQ && !allSameR && !allSameS) {
      return false; // Points are not aligned
    }

    // Sort points based on the varying coordinate
    if (allSameQ) {
      points.sort((a, b) => a.r.compareTo(b.r));
      return _isConsecutiveSoFar(points, (p) => p.r);
    } else if (allSameR) {
      points.sort((a, b) => a.q.compareTo(b.q));
      return _isConsecutiveSoFar(points, (p) => p.q);
    } else if (allSameS) {
      points.sort((a, b) => a.q.compareTo(b.q));
      return _isConsecutiveSoFar(points, (p) => p.q);
    }

    return false;
  }

  bool _isConsecutiveSoFar(List<HexPoint> points, int Function(HexPoint) getCoord) {
    // Check that points are consecutively spaced so far
    for (int i = 1; i < points.length; i++) {
      int diff = getCoord(points[i]) - getCoord(points[i - 1]);
      if (diff != 1) {
        return false;
      }
    }
    return true;
  }

  int? _getNumberAtPosition(Offset position, Offset center, Size size) {
    const double hexSize = 16.0;
    const double hexSpacing = hexSize * 2.1;

    for (int number = 1; number <= 37; number++) {
      Offset hexCenter = _getHexPosition(number, center, hexSpacing);
      double distance = (position - hexCenter).distance;

      if (distance <= hexSize) {
        return number;
      }
    }
    return null;
  }

  Offset _getHexPosition(int number, Offset center, double spacing) {
    Map<int, HexPoint> hexMap = createHexagonalMapping();
    HexPoint hex = hexMap[number] ?? HexPoint(0, 0, 0);

    double x = spacing * (3.0 / 2.0 * hex.q);
    double y = spacing * (Math.sqrt(3) / 2.0 * hex.q + Math.sqrt(3) * hex.r);

    return Offset(center.dx + x, center.dy + y);
  }

  void resetGame() {
    selectedNumberSets.clear();
    playerTriangles.clear();
    currentPlayer.value = 1;
    playerScores.assignAll([0, 0]);
    playerHearts.assignAll([4, 4]);
    selectionStatus.value = "Your turn - Drag to select 4 numbers in a line";
    selectedNumbers.clear();
    dragPath.clear();
    isDragging.value = false;
    currentDragPosition.value = null;
    isRobotThinking.value = false;
  }

  @override
  void onClose() {
    super.onClose();
  }
}

class PlayerSelection {
  final List<int> numbers;
  final int player;

  PlayerSelection({required this.numbers, required this.player});

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PlayerSelection &&
        other.player == player &&
        other.numbers.length == numbers.length &&
        other.numbers.toSet().containsAll(numbers.toSet());
  }

  @override
  int get hashCode => numbers.hashCode ^ player.hashCode;
}

class Triangle {
  final List<int> vertices;
  final int player;

  Triangle({required this.vertices, required this.player});

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Triangle &&
        other.player == player &&
        other.vertices.length == vertices.length &&
        other.vertices.toSet().containsAll(vertices.toSet());
  }

  @override
  int get hashCode => vertices.hashCode ^ player.hashCode;
}

class HexPoint {
  final int q, r, s;

  HexPoint(this.q, this.r, this.s);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HexPoint && other.q == q && other.r == r && other.s == s;
  }

  @override
  int get hashCode => q.hashCode ^ r.hashCode ^ s.hashCode;

  @override
  String toString() => 'HexPoint($q, $r, $s)';
}