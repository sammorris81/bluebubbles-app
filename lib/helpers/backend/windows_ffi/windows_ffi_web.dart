import 'dart:typed_data';

/// Web stub: there's no Win32 clipboard to ask.
bool clipboardOwnedByOtherProcess() => false;

/// Web stub: there's no Windows registry.
int? readRegistryDword(String key, String value) => null;

/// Web stub: there's no Windows registry.
Uint8List? readRegistryBinary(String key, String value, int maxSize) => null;
