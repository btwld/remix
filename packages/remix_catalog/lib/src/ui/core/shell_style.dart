import 'package:flutter/widgets.dart';

/// The catalog shell's own colors, from the FigCraft design
/// (`Catalog / Button / Playground`). Only the canvas gets the design
/// system's theme, so a broken theme can't break the shell.
abstract final class ShellColors {
  static const background = Color(0xFF0F1012);
  static const surface = Color(0xFF17181B);
  static const border = Color(0xFF25272B);
  static const cardBorder = Color(0xFF1E1E1E);
  static const hover = Color(0xFF1A1B1E);
  static const selected = Color(0xFF1F2024);
  static const pillSelected = Color(0xFF303237);
  static const input = Color(0xFF222327);
  static const track = Color(0xFF34373C);
  static const text = Color(0xFFECEDEF);
  static const secondary = Color(0xFFA3A8B0);
  static const muted = Color(0xFF8C929B);
  static const focus = Color(0xFF6E7380);
}

/// Text styles of the shell.
abstract final class ShellText {
  static const body = TextStyle(
    color: ShellColors.text,
    fontSize: 12,
    height: 16 / 12,
  );
  static const nav = TextStyle(
    color: ShellColors.text,
    fontSize: 14,
    height: 20 / 14,
  );
  static const fieldTitle = TextStyle(
    color: ShellColors.text,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: .w700,
  );
  static const tab = TextStyle(
    color: ShellColors.text,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: .w600,
  );
  static const sectionHeader = TextStyle(
    color: ShellColors.muted,
    fontSize: 12,
    height: 16 / 12,
  );
  static const groupLabel = TextStyle(
    color: ShellColors.muted,
    fontSize: 11,
    height: 16 / 11,
    letterSpacing: 0.11,
    fontWeight: .w700,
  );

  /// Section labels of the inspector, such as `LAYOUT`.
  static const specSection = TextStyle(
    color: ShellColors.muted,
    fontSize: 11,
    height: 16 / 11,
  );

  /// Property names and values of the inspector.
  static const spec = TextStyle(fontSize: 12, height: 18 / 12);
  static const title = TextStyle(
    color: ShellColors.text,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: .w600,
  );
}

/// A 1px ring drawn while a control has keyboard focus.
BoxBorder? focusRing(bool focused) =>
    focused ? Border.all(color: ShellColors.focus) : null;
