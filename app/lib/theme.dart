import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// LangChain / LangGraph look: dark navy surfaces, teal-to-violet accent.
const background = Color(0xFF07090D);
const surface = Color(0xFF10141D);
const line = Color(0xFF222938);
const teal = Color(0xFF2FE3C8);
const violet = Color(0xFF7C66FF);
const muted = Color(0xFF8B93A7);
const accent = LinearGradient(colors: [teal, violet]);

UnaThemeData radioTheme() => UnaThemeData(
      brightness: Brightness.dark,
      colorScheme: UnaColorScheme.fromSeed(teal, brightness: Brightness.dark)
          .copyWith(
        background: background,
        card: surface,
        popover: surface,
        border: line,
        primary: teal,
        primaryForeground: background,
        mutedForeground: muted,
      ),
      textTheme: UnaTextTheme(family: 'Manrope'),
    );
