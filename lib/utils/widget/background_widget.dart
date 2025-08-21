import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BackGroundWidget extends StatelessWidget {
  final Widget child;

  const BackGroundWidget({super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Get.height,
      width: Get.width,
      decoration: BoxDecoration(
        image: DecorationImage(
          fit: BoxFit.fill,
          image: AssetImage("assets/backgroundImages/bg.jpeg"),
        ),
      ),
      child: child,
    );
  }
}
