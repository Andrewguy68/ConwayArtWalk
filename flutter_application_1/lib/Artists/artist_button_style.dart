import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/color_scheme.dart';

ButtonStyle artistButtonStyle(BuildContext context, Scheme colorScheme) {
  final theme = Theme.of(context).colorScheme;
  final isLightMode =
      MediaQuery.platformBrightnessOf(context) == Brightness.light;

  final backgroundColor = switch (colorScheme) {
    Scheme.primary => isLightMode ? theme.primary : theme.onPrimary,
    Scheme.secondary => isLightMode ? theme.secondary : theme.onSecondary,
    Scheme.tertiary => isLightMode ? theme.tertiary : theme.onTertiary,
  };
  final foregroundColor = switch (colorScheme) {
    Scheme.primary => isLightMode ? theme.onPrimary : theme.primary,
    Scheme.secondary => isLightMode ? theme.onSecondary : theme.secondary,
    Scheme.tertiary => isLightMode ? theme.onTertiary : theme.tertiary,
  };

  return ButtonStyle(
    backgroundColor: WidgetStatePropertyAll<Color>(backgroundColor),
    foregroundColor: WidgetStatePropertyAll<Color>(foregroundColor),
    iconColor: WidgetStatePropertyAll<Color>(
      isLightMode ? Colors.black : Colors.white,
    ),
  );
}
