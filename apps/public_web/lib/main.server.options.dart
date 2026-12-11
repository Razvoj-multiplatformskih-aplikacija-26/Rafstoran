// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/server.dart';
import 'package:public_web/components/opening_hours_table.dart'
    as _opening_hours_table;
import 'package:public_web/components/site_header.dart' as _site_header;
import 'package:public_web/components/slot_picker.dart' as _slot_picker;
import 'package:public_web/pages/menu_page.dart' as _menu_page;
import 'package:public_web/app.dart' as _app;

/// Default [ServerOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'main.server.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultServerOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ServerOptions get defaultServerOptions => ServerOptions(
  clientId: 'main.client.dart.js',
  clients: {
    _slot_picker.SlotPicker: ClientTarget<_slot_picker.SlotPicker>(
      'slot_picker',
      params: __slot_pickerSlotPicker,
    ),
  },
  styles: () => [
    ..._app.App.styles,
    ..._opening_hours_table.OpeningHoursTable.styles,
    ..._site_header.SiteHeader.styles,
    ..._slot_picker.SlotPicker.styles,
    ..._menu_page.MenuPage.styles,
  ],
);

Map<String, Object?> __slot_pickerSlotPicker(_slot_picker.SlotPicker c) => {
  'serverAddress': c.serverAddress,
};
