import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

/// Whether the clipboard's current owner is a window of another process. False when nobody owns it.
bool clipboardOwnedByOtherProcess() {
  final owner = GetClipboardOwner().value;
  if (owner.address == 0) return false;
  return using((arena) {
    final pid = arena<Uint32>();
    GetWindowThreadProcessId(owner, pid);
    return pid.value != GetCurrentProcessId();
  });
}

/// A `REG_DWORD` under `HKEY_CURRENT_USER\[key]`, or null if it can't be read.
int? readRegistryDword(String key, String value) => using((arena) {
  final data = arena<Uint32>();
  final size = arena<Uint32>()..value = sizeOf<Uint32>();
  final result = RegGetValue(
    HKEY_CURRENT_USER,
    arena.pcwstr(key),
    arena.pcwstr(value),
    RRF_RT_REG_DWORD,
    null,
    data.cast(),
    size,
  );
  return result == ERROR_SUCCESS ? data.value : null;
});

/// A `REG_BINARY` of at most [maxSize] bytes under `HKEY_CURRENT_USER\[key]`, or null if it can't be read.
Uint8List? readRegistryBinary(String key, String value, int maxSize) => using((arena) {
  final data = arena<Uint8>(maxSize);
  final size = arena<Uint32>()..value = maxSize;
  final result = RegGetValue(
    HKEY_CURRENT_USER,
    arena.pcwstr(key),
    arena.pcwstr(value),
    RRF_RT_REG_BINARY,
    null,
    data.cast(),
    size,
  );
  if (result != ERROR_SUCCESS) return null;
  return Uint8List.fromList(data.asTypedList(size.value));
});
