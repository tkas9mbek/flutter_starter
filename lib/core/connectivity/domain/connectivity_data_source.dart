/// Contract over the platform network-transport monitor. Reports whether any
/// transport (Wi-Fi, mobile, ethernet, …) is up; it does not probe a server.
abstract class ConnectivityDataSource {
  /// Emits the current state first, then every change: `true` when online.
  Stream<bool> get onlineChanges;
}
