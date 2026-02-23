import 'package:flutter/material.dart';

enum ColorTag { red, yellow, green, blue, purple, none }

extension ColorTagX on ColorTag {
  String get value {
    switch (this) {
      case ColorTag.red:
        return 'Red';
      case ColorTag.yellow:
        return 'Yellow';
      case ColorTag.green:
        return 'Green';
      case ColorTag.blue:
        return 'Blue';
      case ColorTag.purple:
        return 'Purple';
      case ColorTag.none:
        return '';
    }
  }

  Color get color {
    switch (this) {
      case ColorTag.red:
        return Colors.red;
      case ColorTag.yellow:
        return Colors.yellow;
      case ColorTag.green:
        return Colors.green;
      case ColorTag.blue:
        return Colors.blue;
      case ColorTag.purple:
        return Colors.purple;
      case ColorTag.none:
        return Colors.grey;
    }
  }

  Color get shade {
    switch (this) {
      case ColorTag.red:
        return Colors.red.shade50;
      case ColorTag.yellow:
        return Colors.yellow.shade50;
      case ColorTag.green:
        return Colors.green.shade50;
      case ColorTag.blue:
        return Colors.blue.shade50;
      case ColorTag.purple:
        return Colors.purple.shade50;
      case ColorTag.none:
        return Colors.transparent;
    }
  }

  static ColorTag fromValue(String? value) {
    switch (value?.toLowerCase()) {
      case 'red':
        return ColorTag.red;
      case 'yellow':
        return ColorTag.yellow;
      case 'green':
        return ColorTag.green;
      case 'blue':
        return ColorTag.blue;
      case 'purple':
        return ColorTag.purple;
      default:
        return ColorTag.none;
    }
  }
}
