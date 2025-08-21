import 'package:flutter/material.dart';
import '../../utils/widget/background_widget.dart';
import '../game_play_screen/four_player_game/four_player_game.dart';
import '../game_play_screen/three_player_game/three_player_game.dart';
import '../game_play_screen/play_with_robot/triangle_game_home.dart';
import '../game_play_screen/two_player_game/two_player_game_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const String routeName = "/HomeScreen";

  @override
  Widget build(BuildContext context) {
    return BackGroundWidget(
      child: Scaffold(
        backgroundColor: Colors.transparent,

        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 40),
              Text(
                "🎯 Game Mode Select",
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.cyanAccent.shade100,
                  letterSpacing: 1.5,
                  shadows: [
                    Shadow(blurRadius: 8, color: Colors.cyanAccent, offset: Offset(0, 0))
                  ],
                ),
              ),
              const SizedBox(height: 50),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    _buildModeCard(
                      context,
                      title: "Fight the Robot 🤖",
                      icon: Icons.smart_toy_outlined,
                      color: Colors.redAccent,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RoboGameHomeScreen()),
                      ),
                    ),
                    _buildModeCard(
                      context,
                      title: "2 Player Battle",
                      icon: Icons.abc,
                      color: Colors.green.shade400,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TwoPlayerGame()),
                      ),
                    ),
                    _buildModeCard(
                      context,
                      title: "3 Player Showdown",
                      icon: Icons.groups_3,
                      color: Colors.blueAccent,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ThreePlayerGame()),
                      ),
                    ),
                    _buildModeCard(
                      context,
                      title: "4 Player Arena",
                      icon: Icons.sports_esports_rounded,
                      color: Colors.deepPurpleAccent,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const FourPlayerGame()),
                      ),
                    ),
                    _buildModeCard(
                      context,
                      title: "Settings ⚙️",
                      icon: Icons.settings,
                      color: Colors.orangeAccent,
                      onTap: () {
                        // ScaffoldMessenger.of(context).showSnackBar(
                        //   const SnackBar(content: Text("Settings tapped!")),
                        // );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildModeCard(
      BuildContext context, {
        required String title,
        required IconData icon,
        required Color color,
        required VoidCallback onTap,
      }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withValues(alpha: 0.8), Colors.black],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.4),
              blurRadius: 15,
              spreadRadius: 2,
              offset: const Offset(0, 6),
            )
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 36, color: color),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.1,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white54),
          ],
        ),
      ),
    );
  }
}
