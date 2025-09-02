import 'package:flutter/material.dart';

extension MediaQueryValues on BuildContext {
  double get ht => MediaQuery.of(this).size.height; // screenHeight
  double get wt  => MediaQuery.of(this).size.width; //  screenWidth
}
