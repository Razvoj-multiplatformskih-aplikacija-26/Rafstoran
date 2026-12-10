import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/shortcut_api.g.dart',
    kotlinOut: 'android/src/main/kotlin/rs/raf/rma/home_screen_shortcut/ShortcutApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'rs.raf.rma.home_screen_shortcut'),
    swiftOut: 'ios/home_screen_shortcut/Sources/home_screen_shortcut/ShortcutApi.g.swift',
  ),
)
class ShortcutMessage {
  ShortcutMessage({required this.id, required this.shortLabel, required this.longLabel, required this.link});

  String id;
  String shortLabel;
  String longLabel;
  String link;
}

enum PinResult { requested, notSupported, added }

@HostApi()
abstract class ShortcutApi {
  PinResult requestPin(ShortcutMessage shortcut);
}
