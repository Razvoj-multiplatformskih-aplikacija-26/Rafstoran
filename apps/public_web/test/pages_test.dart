import 'dart:convert';

import 'package:design_tokens/design_tokens.dart';
import 'package:domain/domain.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jaspr/server.dart';
import 'package:public_web/data/sample_restaurant.dart';
import 'package:public_web/main.server.options.dart';
import 'package:public_web/pages/account_deletion_page.dart';
import 'package:public_web/pages/home_page.dart';
import 'package:public_web/pages/menu_page.dart';
import 'package:public_web/pages/privacy_page.dart';
import 'package:public_web/pages/slots_page.dart';
import 'package:public_web/styles/brand.dart';
import 'package:test/test.dart';
import 'package:texts/texts.dart';

Future<String> html(Component page) async =>
    utf8.decode((await renderComponent(Document(lang: 'sr-Latn', body: page))).body);

void main() {
  setUpAll(() async {
    initializeDomainTimeZones();
    await initializeDateFormatting(serbianLatin);
    Jaspr.initializeApp(options: defaultServerOptions);
  });

  test('the menu is in the HTML with categories and prices, before any script runs', () async {
    final page = await html(MenuPage(menu: sampleMenu));

    expect(page, contains('<h2>Predjela</h2>'));
    expect(page, contains('Karađorđeva šnicla'));
    expect(page, contains('1.290 din.'));
    expect(page, contains('<meta name="description"'));
  });

  test('opening hours list every day, including the hour the restaurant closes at midnight', () async {
    final page = await html(HomePage(openingHours: sampleOpeningHours()));

    expect(page, contains('Ponedeljak'));
    expect(page, contains('12:00–24:00'));
    expect(page, contains('"@type":"Restaurant"'));
  });

  test('the slot picker leaves the times to the browser, because they change after the build', () async {
    final page = await html(const SlotsPage());

    expect(page, contains('<!--@slot_picker'));
    expect(page, contains('Slobodni termini se učitavaju u pregledaču.'));
    expect(page, isNot(contains('slobodnih stolova')));
  });

  test('brand colors come from design_tokens for the light and the dark scheme', () {
    expect(colorVariables(ColorTokens.light)['--color-primary'], '#2e6bb8');
    expect(colorVariables(ColorTokens.dark)['--color-surface'], '#14233b');
  });

  test('account deletion and privacy are plain pages a store reviewer can open without the app', () async {
    final deletion = await html(const AccountDeletionPage());
    final privacy = await html(const PrivacyPage());

    expect(deletion, contains('<h1>Brisanje naloga</h1>'));
    expect(deletion, contains('Obriši nalog'));
    expect(deletion, contains('href="/privatnost"'));
    expect(privacy, contains('Koje podatke čuvamo'));
    expect(privacy, contains('href="/brisanje-naloga"'));
    expect([deletion, privacy], everyElement(contains('<meta name="description"')));
  });
}
