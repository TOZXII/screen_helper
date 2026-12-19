import 'package:flutter/widgets.dart';
import 'package:screen_helper/screen_helper_widget.dart';

extension ScreenExtension on BuildContext {
  /// Gets the inches to logical pixels ratio
  double get inchesToLogicalPixelsRatio {
    final screenInfo = ScreenInfo.of(this);
    final devicePixelRatio =
        MediaQuery.maybeDevicePixelRatioOf(this) ?? screenInfo.devicePixelRatio;
    return screenInfo.ppi / devicePixelRatio;
  }

  /// Converts millimeters to Flutter logical pixels.
  ///
  /// Accepts whole numbers and decimals, such as `25` or `25.4`.
  double mmToPx(num mm) {
    return (mm / 25.4) * inchesToLogicalPixelsRatio;
  }

  /// Converts Flutter logical pixels to millimeters.
  ///
  /// Accepts whole numbers and decimals, such as `100` or `100.5`.
  double pxToMm(num px) {
    return (px / inchesToLogicalPixelsRatio) * 25.4;
  }

  /// Converts centimeters to Flutter logical pixels.
  double cmToPx(num cm) {
    return mmToPx(cm * 10);
  }

  /// Converts Flutter logical pixels to centimeters.
  double pxToCm(num px) {
    return pxToMm(px) / 10;
  }

  /// Converts inches to Flutter logical pixels.
  double inchesToPx(num inches) {
    return inches.toDouble() * inchesToLogicalPixelsRatio;
  }

  /// Converts Flutter logical pixels to inches.
  double pxToInches(num px) {
    return px / inchesToLogicalPixelsRatio;
  }
}
