/// Scripted transport states for [MockConnectivityDataSource], in emit order.
abstract final class MockConnectivityScenarios {
  static const alwaysOnline = [true];
  static const dropsAndRecovers = [false, true];
}
