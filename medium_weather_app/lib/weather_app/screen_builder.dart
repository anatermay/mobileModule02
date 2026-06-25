import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'city.dart';

Widget buildScreenDisplay(
  String? errorMessage,
  String tabName,
  City? selectedCity
) {
  if (errorMessage != null) {
    return Text(
      errorMessage,
      style: bodyTextStyle.copyWith(fontSize: 24, color: Colors.red),
    );
  }

  if (selectedCity != null) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(tabName, style: bodyTextStyle),
        const SizedBox(height: 20),
        Text(selectedCity.name),
        Text(selectedCity.region ?? ""),
        Text(selectedCity.country),
        const SizedBox(height: 20),
        Text(
          "Latitude: ${selectedCity.latitude.toStringAsFixed(4)}",
        ),
        Text(
          "Longitude: ${selectedCity.longitude.toStringAsFixed(4)}",
        ),
      ],
    );
  }

  return Text(tabName, style: bodyTextStyle);
}
