import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

Widget buildScreenDisplay(
  String? errorMessage,
  String tabName,
  double? latitude,
  double? longitude,
) {
  if (errorMessage != null) {
    return Text(
      errorMessage,
      style: bodyTextStyle.copyWith(fontSize: 24, color: Colors.red),
    );
  }

  if (latitude != null && longitude != null) {
    String  lat = latitude.toStringAsFixed(4);
    String  lon = longitude.toStringAsFixed(4);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(tabName, style: bodyTextStyle),
        const SizedBox(height: 20),
        Text("Latitude: $lat"),
        Text("Longitude: $lon"),
      ],
    );
  }

  return Text(tabName, style: bodyTextStyle);
}
