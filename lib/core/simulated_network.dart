import 'package:flutter/foundation.dart';

/// Demo-only switch that stands in for the device's real connectivity, so
/// the offline-first behaviour can be shown on an emulator.
class SimulatedNetwork extends ValueNotifier<bool> {
  SimulatedNetwork() : super(true);

  bool get isOnline => value;

  void toggle() => value = !value;
}
