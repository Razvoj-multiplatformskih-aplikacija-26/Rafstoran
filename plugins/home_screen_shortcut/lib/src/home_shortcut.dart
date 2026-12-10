import 'shortcut_api.g.dart';

enum PinOutcome { requested, added, notSupported, unknown }

final class HomeShortcut {
  const HomeShortcut({required this.id, required this.shortLabel, required this.longLabel, required this.link});

  final String id;
  final String shortLabel;
  final String longLabel;
  final Uri link;
}

abstract interface class ShortcutPinner {
  Future<PinOutcome> pin(HomeShortcut shortcut);
}

abstract final class ShortcutPlatform {
  static ShortcutPinner instance = ChannelShortcutPinner();
}

final class ChannelShortcutPinner implements ShortcutPinner {
  ChannelShortcutPinner({ShortcutApi? api}) : _api = api ?? ShortcutApi();

  final ShortcutApi _api;

  @override
  Future<PinOutcome> pin(HomeShortcut shortcut) async {
    final message = ShortcutMessage(
      id: shortcut.id,
      shortLabel: shortcut.shortLabel,
      longLabel: shortcut.longLabel,
      link: shortcut.link.toString(),
    );
    return switch (await _api.requestPin(message)) {
      PinResult.requested => PinOutcome.requested,
      PinResult.notSupported => PinOutcome.notSupported,
      PinResult.added => PinOutcome.added,
    };
  }
}

final class UnknownShortcutPinner implements ShortcutPinner {
  static void registerWith() => ShortcutPlatform.instance = UnknownShortcutPinner();

  @override
  Future<PinOutcome> pin(HomeShortcut shortcut) async => PinOutcome.unknown;
}
