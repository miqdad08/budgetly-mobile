import 'package:budgetly/core/theme/theme.dart';
import 'package:flutter/material.dart';

class ProgressBar {
  OverlayEntry? _progressOverlayEntry;

  void show(BuildContext context) {
    _progressOverlayEntry = _createdProgressEntry(context);
    Overlay.of(context).insert(_progressOverlayEntry!);
  }

  void hide() {
    if (_progressOverlayEntry != null) {
      _progressOverlayEntry?.remove();
      _progressOverlayEntry = null;
    }
  }

  OverlayEntry _createdProgressEntry(BuildContext context) => OverlayEntry(
    builder: (BuildContext context) => Stack(
      children: <Widget>[
        Container(color: AppTheme.onSurface.withOpacity(0.3)),
        Center(
          // top: screenHeight(context) / 2,
          // left: screenWidth(context) / 2.5,
          child: Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: CircularProgressIndicator(color: AppTheme.primary),
          ),
        ),
      ],
    ),
  );

  double screenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;

  double screenWidth(BuildContext context) => MediaQuery.of(context).size.width;
}
