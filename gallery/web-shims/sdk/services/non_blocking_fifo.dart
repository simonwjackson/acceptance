// WEB SHIM (gallery/build-web.sh): replaces denial_flutter_sdk's
// src/services/non_blocking_fifo.dart in the gallery's web build only. The
// web has no FIFOs and no dart:ffi; a write fails as a missing FIFO would.
// Same public API as the original.
class NonBlockingFifoWriter {
  NonBlockingFifoWriter();

  void writeLine(String path, String command) =>
      throw UnsupportedError('No FIFO on the web: $path');
}
