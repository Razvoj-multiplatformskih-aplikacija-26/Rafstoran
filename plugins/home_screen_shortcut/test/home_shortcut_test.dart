import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_screen_shortcut/home_screen_shortcut.dart';
import 'package:home_screen_shortcut/src/shortcut_api.g.dart';

const channel = 'dev.flutter.pigeon.home_screen_shortcut.ShortcutApi.requestPin';

List<ShortcutMessage> answerOnChannel(PinResult answer) {
  final requests = <ShortcutMessage>[];
  const codec = ShortcutApi.pigeonChannelCodec;
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(channel, (message) async {
    final arguments = codec.decodeMessage(message)! as List<Object?>;
    requests.add(arguments.single! as ShortcutMessage);
    return codec.encodeMessage([answer]);
  });
  addTearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(channel, null),
  );
  return requests;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final shortcut = HomeShortcut(
    id: 'reservation-r-1',
    shortLabel: 'Sto 20:00',
    longLabel: 'Rezervacija u petak u 20:00',
    link: Uri.parse('rafstoran://app/reservations/r-1'),
  );

  test('the request crosses the channel with every field and the launcher answer comes back', () async {
    final requests = answerOnChannel(PinResult.requested);

    expect(await ChannelShortcutPinner().pin(shortcut), PinOutcome.requested);
    final sent = requests.single;
    expect(
      (sent.id, sent.shortLabel, sent.longLabel, sent.link),
      ('reservation-r-1', 'Sto 20:00', 'Rezervacija u petak u 20:00', 'rafstoran://app/reservations/r-1'),
    );
  });

  test('a launcher without pinned shortcuts is reported as not supported', () async {
    answerOnChannel(PinResult.notSupported);

    expect(await ChannelShortcutPinner().pin(shortcut), PinOutcome.notSupported);
  });

  test('a quick action that iOS adds at once is reported as added', () async {
    answerOnChannel(PinResult.added);

    expect(await ChannelShortcutPinner().pin(shortcut), PinOutcome.added);
  });

  test('a platform without an implementation registers the Dart class that answers unknown', () async {
    UnknownShortcutPinner.registerWith();
    addTearDown(() => ShortcutPlatform.instance = ChannelShortcutPinner());

    expect(await ShortcutPlatform.instance.pin(shortcut), PinOutcome.unknown);
  });

  test('a channel without a receiver fails loudly instead of answering for the platform', () async {
    await expectLater(ChannelShortcutPinner().pin(shortcut), throwsA(isA<PlatformException>()));
  });
}
