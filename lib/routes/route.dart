import 'package:flutter/material.dart';

import '../ui/game_play_screen/game_play_screen.dart';
import '../ui/home/home_screen.dart';

class Routes {
  static PageRoute onRouteGeneratore(swift) {
    switch (swift.name) {
      case HomeScreen.routeName:
        return MaterialPageRoute(
          settings: swift,
          builder: (BuildContext context) => HomeScreen(),
        );

      // case GamePlayScreen.routeName:
      //   return MaterialPageRoute(
      //     settings: swift,
      //     builder: (BuildContext context) => GamePlayScreen(),
      //   );

      // case HomeScreen.routeName:
      //   return MaterialPageRoute(
      //     settings: swift,
      //     builder: (BuildContext context) => HomeScreen(),
      //   );

      // case HomeScreen.routeName:
      //   return MaterialPageRoute(
      //     settings: swift,
      //     builder: (BuildContext context) => HomeScreen(),
      //   );

      // case HomeScreen.routeName:
      //   return MaterialPageRoute(
      //     settings: swift,
      //     builder: (BuildContext context) => HomeScreen(),
      //   );

      // case HomeScreen.routeName:
      //   return MaterialPageRoute(
      //     settings: swift,
      //     builder: (BuildContext context) => HomeScreen(),
      //   );

      // case HomeScreen.routeName:
      //   return MaterialPageRoute(
      //     settings: swift,
      //     builder: (BuildContext context) => HomeScreen(),
      //   );

      // case HomeScreen.routeName:
      //   return MaterialPageRoute(
      //     settings: swift,
      //     builder: (BuildContext context) => HomeScreen(),
      //   );

      // case HomeScreen.routeName:
      //   return MaterialPageRoute(
      //     settings: swift,
      //     builder: (BuildContext context) => HomeScreen(),
      //   );

      // case HomeScreen.routeName:
      //   return MaterialPageRoute(
      //     settings: swift,
      //     builder: (BuildContext context) => HomeScreen(),
      //   );

    //   case HomeScreen.routeName:
      // return MaterialPageRoute(
      //   settings: swift,
      //   builder: (BuildContext context) => HomeScreen(),
      // );

      default:
        return MaterialPageRoute(
          builder: (context) {
            return Material(
              child: Center(
                child: Text("404 Page not faunded!"),
              ),
            );
          },
        );
    }
  }
}
