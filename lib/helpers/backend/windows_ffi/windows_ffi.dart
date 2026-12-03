/// Win32 calls used from shared code. `dart:ffi` doesn't exist on web, so the real implementation is only compiled
/// for native platforms and web gets no-op stubs.
export 'windows_ffi_io.dart' if (dart.library.html) 'windows_ffi_web.dart';
