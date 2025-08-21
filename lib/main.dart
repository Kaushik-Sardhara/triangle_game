import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:triangle_game/routes/route.dart' as route;
import 'package:triangle_game/ui/home/home_screen.dart';

void main() {
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MyApp());
}

bool isIpad = false;
bool isSmallDevice = false;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).size.width > 600) {
      isIpad = true;
    } else if (MediaQuery.of(context).size.width < 420) {
      isSmallDevice = true;
    }

    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: false,
      child: GetMaterialApp(
        title: 'Flutter Demo',
        theme: ThemeData(scaffoldBackgroundColor: Colors.transparent,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
          appBarTheme: AppBarTheme(iconTheme: IconThemeData(color: Colors.white)),
        ),
        home: HomeScreen(),
        onGenerateRoute: route.Routes.onRouteGeneratore,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
