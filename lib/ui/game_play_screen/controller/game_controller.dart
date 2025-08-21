import 'dart:math';

import 'package:get/get.dart';
import 'package:flutter/material.dart';

enum Player { you, bot }

class Cell {
  final int row;
  final int col;
  String? direction; // "up", "down", "left", etc.
  Player? owner;

  Cell(this.row, this.col, {this.direction, this.owner});
}

class GameController extends GetxController {
  static const int boardSize = 7;

  var board = <Cell>[].obs;
  var currentPlayer = Player.you.obs;
  var youScore = 0.obs;
  var botScore = 0.obs;
  var gameOver = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeBoard();
  }

  void _initializeBoard() {
    board.clear();
    for (int row = 0; row < boardSize; row++) {
      for (int col = 0; col < boardSize; col++) {
        board.add(Cell(row, col));
      }
    }
  }

  Cell getCell(int row, int col) {
    return board.firstWhere((c) => c.row == row && c.col == col);
  }

  void placeArrow(int row, int col, String direction) {
    if (gameOver.value) return;

    final cell = getCell(row, col);
    if (cell.direction != null) return; // Already placed

    cell.direction = direction;
    cell.owner = currentPlayer.value;
    board.refresh();

    _checkPathCompletion(); // optional: check if path is completed

    _switchTurn();
  }

  void _switchTurn() {
    if (currentPlayer.value == Player.you) {
      currentPlayer.value = Player.bot;
      Future.delayed(const Duration(milliseconds: 500), _botMove);
    } else {
      currentPlayer.value = Player.you;
    }
  }

  void _botMove() {
    final emptyCells = board.where((c) => c.direction == null).toList();
    if (emptyCells.isEmpty) {
      endGame();
      return;
    }

    final random = Random();
    final randomCell = emptyCells[random.nextInt(emptyCells.length)];
    placeArrow(randomCell.row, randomCell.col, "up"); // Bot always "up"
  }


  void _checkPathCompletion() {
    // Placeholder logic – implement real path rules later
    int youCount = board.where((c) => c.owner == Player.you).length;
    int botCount = board.where((c) => c.owner == Player.bot).length;

    youScore.value = youCount;
    botScore.value = botCount;

    if (youCount + botCount == board.length) {
      endGame();
    }
  }

  void endGame() {
    gameOver.value = true;
  }

  void resetGame() {
    _initializeBoard();
    youScore.value = 0;
    botScore.value = 0;
    currentPlayer.value = Player.you;
    gameOver.value = false;
  }
}
