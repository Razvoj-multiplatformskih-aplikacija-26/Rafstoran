import 'package:domain/domain.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jaspr/client.dart';
import 'package:texts/texts.dart';

import 'main.client.options.dart';

Future<void> main() async {
  initializeDomainTimeZones();
  await initializeDateFormatting(serbianLatin);
  Jaspr.initializeApp(options: defaultClientOptions);
  runApp(const ClientApp());
}
