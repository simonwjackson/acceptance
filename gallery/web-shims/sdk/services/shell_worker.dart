// WEB SHIM (gallery/build-web.sh): replaces denial_flutter_sdk's
// src/services/shell_worker.dart in the gallery's web build only. The web
// has no dart:ffi, so no NVML and no devfreq worker: both readings are
// absent, as on a machine without that GPU. Same public API as the
// original; a change there fails this build until the shim follows.
import 'background_worker.dart';
import 'linux_devfreq_gpu.dart';

final class ShellWorker {
  ShellWorker._();

  ShellWorker.forTesting({
    BackgroundWorker? nvidia,
    BackgroundWorker? devfreqGpu,
  }) : this._();

  static final ShellWorker instance = ShellWorker._();

  Future<List<NvidiaGpuSample>?> readNvidiaGpuSamples() async => null;

  Future<DevfreqGpuReading?> readDevfreqGpu() async => null;
}

final class const NvidiaGpuSample({
  required final int index,
  required final double usage,
  required final double? temperatureC,
});
