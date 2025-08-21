import 'dart:async';
import 'dart:math' as Math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FourPlayerGameController extends GetxController {
  // Observable variables
  final selectedNumberSets = <PlayerSelection>[].obs;
  final playerTriangles = <Triangle>[].obs;
  final selectionStatus = "Player 1's turn - Drag to select 4 numbers in a line".obs;
  final currentPlayer = 1.obs;
  final playerScores = [0, 0, 0, 0].obs;
  final playerHearts = [10, 10, 10, 10].obs;
  final selectedNumbers = <int>[].obs;
  final dragPath = <int>[].obs;
  final isDragging = false.obs;
  final currentDragPosition = Rxn<Offset>();
  final timeRemaining = 30.obs; // 30 seconds timer
  final isTimeWarning = false.obs; // For time warning state
  Timer? _timer;

  // Player configuration
  final List<Color> playerColors = [
    const Color(0xFF4A90E2), // Modern blue
    const Color(0xFFE94B5C), // Modern red
    const Color(0xFF50C878), // Modern green
    const Color(0xFFFF9500), // Modern orange
  ];

  final List<String> playerNames = [
    "Player 1",
    "Player 2",
    "Player 3",
    "Player 4",
  ];

  @override
  void onInit() {
    super.onInit();
    startTimer();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  void startTimer() {
    timeRemaining.value = 30;
    isTimeWarning.value = false;

    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (timeRemaining.value > 0) {
        timeRemaining.value--;

        // Show warning when time is 10 seconds or less
        if (timeRemaining.value <= 10) {
          isTimeWarning.value = true;
        }
      } else {
        // Time's up - skip this player's turn
        timer.cancel();
        skipTurn();
      }
    });
  }

  void skipTurn() {
    _timer?.cancel();

    // Show message that player's turn was skipped
    selectionStatus.value = "Time's up! ${playerNames[currentPlayer.value - 1]}'s turn skipped";

    // Switch to next player after a brief delay
    Future.delayed(Duration(milliseconds: 1500), () {
      currentPlayer.value = currentPlayer.value >= 4 ? 1 : currentPlayer.value + 1;
      selectionStatus.value = "${playerNames[currentPlayer.value - 1]}'s turn - Drag to select 4 numbers in a line";
      startTimer();
    });
  }

  void onSelectionChanged(List<int> numbers) {
    if (numbers.length == 4) {
      if (_isValidLine(numbers)) {
        // Check if this line hasn't been selected before
        if (!selectedNumberSets.any((selection) =>
        selection.numbers.length == 4 &&
            selection.numbers.toSet().containsAll(numbers))) {

          selectedNumberSets.add(PlayerSelection(
            numbers: List.from(numbers),
            player: currentPlayer.value,
          ));

          // Update score
          playerScores[currentPlayer.value - 1]++;

          // Check for triangles after each move
          _checkForTriangles();

          // Restart timer for next player
          _timer?.cancel();

          // Switch to next player
          currentPlayer.value = currentPlayer.value >= 4 ? 1 : currentPlayer.value + 1;
          selectionStatus.value = "Valid selection! ${playerNames[currentPlayer.value - 1]}'s turn";

          // Start timer for next player
          startTimer();
        } else {
          selectionStatus.value = "Line already selected! ${playerNames[currentPlayer.value - 1]}'s turn";
        }
      } else {
        selectionStatus.value = "Invalid selection. ${playerNames[currentPlayer.value - 1]} - Select 4 numbers in a straight line.";
      }
    } else if (numbers.isNotEmpty) {
      selectionStatus.value = "${playerNames[currentPlayer.value - 1]} - Selected ${numbers.length}/4 numbers: ${numbers.join(', ')}";
    } else {
      selectionStatus.value = "${playerNames[currentPlayer.value - 1]}'s turn - Drag to select 4 numbers in a line";
    }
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

  void _showGameEndDialog() {
    _timer?.cancel();

    String winner = _getWinner();
    List<String> results = [];
    for (int i = 0; i < 4; i++) {
      int initialHearts = 10;
      results.add("${playerNames[i]}: ${playerScores[i]} lines, ${initialHearts - playerHearts[i]} triangles");
    }

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient:  LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.green.shade400.withValues(alpha: 0.8),
                Colors.blueAccent.withValues(alpha: 0.8),],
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
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Get.back();
                  resetGame();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text(
                  "New Game",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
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


  void resetGame() {
    _timer?.cancel();
    selectedNumberSets.clear();
    playerTriangles.clear();
    currentPlayer.value = 1;
    playerScores.assignAll([0, 0, 0, 0]);
    playerHearts.assignAll([10, 10, 10, 10]);
    selectionStatus.value = "Player 1's turn - Drag to select 4 numbers in a line";
    selectedNumbers.clear();
    dragPath.clear();
    isDragging.value = false;
    currentDragPosition.value = null;
    timeRemaining.value = 30;
    isTimeWarning.value = false;

    startTimer();
  }

  void endGame() {
    _timer?.cancel();

    String results = "";
    for (int i = 0; i < 4; i++) {
      int initialHearts = 20;
      results += "${playerNames[i]}: ${playerScores[i]} lines, ${initialHearts - playerHearts[i]} triangles\n";
    }

    Get.snackbar(
      "Game Over!",
      "${_getWinner()}\n$results",
      backgroundColor: const Color(0xFF50C878),
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(Icons.emoji_events, color: Colors.amber),
    );
  }

  String _getWinner() {
    List<int> playersWithZeroHearts = [];
    for (int i = 0; i < 4; i++) {
      if (playerHearts[i] == 0) {
        playersWithZeroHearts.add(i + 1);
      }
    }

    if (playersWithZeroHearts.length == 1) {
      return "${playerNames[playersWithZeroHearts[0] - 1]} Wins!";
    } else if (playersWithZeroHearts.length > 1) {
      String winners = playersWithZeroHearts.map((p) => playerNames[p - 1]).join(" and ");
      return "$winners Win!";
    } else {
      // If no one has zero hearts, find player with highest score
      int maxScore = playerScores.reduce(Math.max);
      List<int> topPlayers = [];
      for (int i = 0; i < 4; i++) {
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
    isDragging.value = true;
    dragPath.clear();
    selectedNumbers.clear();
    currentDragPosition.value = details.localPosition;
  }

  void handlePanUpdate(DragUpdateDetails details, Size size) {
    currentDragPosition.value = details.localPosition;
    // Call updateSelectionFromPosition here instead of in paint method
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
}

// Data classes remain the same
class PlayerSelection {
  final List<int> numbers;
  final int player;

  PlayerSelection({required this.numbers, required this.player});
}

class Triangle {
  final List<int> vertices;
  final int player;

  Triangle({required this.vertices, required this.player});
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
}