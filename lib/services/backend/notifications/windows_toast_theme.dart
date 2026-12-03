import 'package:bluebubbles/helpers/backend/windows_ffi/windows_ffi.dart';
import 'package:flutter/material.dart';

/// How a Windows notification looks under the user's Personalization settings, for the desktop settings' preview.
/// The accent mix and overlays were measured against a real notification on Windows 11 (dark mode, accent on Start
/// and taskbar); the neutral backgrounds are Windows' acrylic fallback colors.
class WindowsToastTheme {
  const WindowsToastTheme({
    required this.background,
    required this.button,
    required this.border,
    required this.text,
    required this.subtext,
  });

  final Color background;
  final Color button;
  final Color border;
  final Color text;
  final Color subtext;

  @override
  bool operator ==(Object other) =>
      other is WindowsToastTheme &&
      other.background == background &&
      other.button == button &&
      other.border == border &&
      other.text == text &&
      other.subtext == subtext;

  @override
  int get hashCode => Object.hash(background, button, border, text, subtext);

  static const String _personalize = r'Software\Microsoft\Windows\CurrentVersion\Themes\Personalize';

  static WindowsToastTheme read() {
    final light = _dword(_personalize, 'SystemUsesLightTheme') == 1;
    // Windows only offers the accent on Start and taskbar in dark mode
    final accent = !light && _dword(_personalize, 'ColorPrevalence') == 1 ? _accentShade() : null;
    final background = accent != null
        // The notification's acrylic darkens the accent a little
        ? Color.lerp(accent, const Color(0xFF202020), 0.15)!
        : light
        ? const Color(0xFFF9F9F9)
        : const Color(0xFF2C2C2C);
    final foreground = light ? Colors.black : Colors.white;
    return WindowsToastTheme(
      background: background,
      button: Color.alphaBlend(foreground.withValues(alpha: 0.065), background),
      border: Color.alphaBlend(foreground.withValues(alpha: 0.125), background),
      text: foreground,
      subtext: foreground.withValues(alpha: 0.78),
    );
  }

  static int? _dword(String key, String value) => readRegistryDword(key, value);

  /// The accent shade Start, the taskbar and notifications are drawn in: the sixth of the eight in AccentPalette
  static Color? _accentShade() {
    final data = readRegistryBinary(r'Software\Microsoft\Windows\CurrentVersion\Explorer\Accent', 'AccentPalette', 32);
    if (data == null || data.length < 24) return null;
    return Color.fromARGB(255, data[20], data[21], data[22]);
  }
}
