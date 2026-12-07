import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/app/locale/app_localizations.dart';

import '../../helpers/localized_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads English strings', () async {
    final l10n = await AppLocalizations.load(const Locale('en'));
    expect(l10n.tr('tab.news'), 'News');
    expect(l10n.tr('tab.settings'), 'Settings');
  });

  test('loads Traditional Chinese strings', () async {
    final l10n = await AppLocalizations.load(const Locale('zh', 'TW'));
    expect(l10n.tr('tab.settings'), '設定');
  });

  test('falls back to English for a missing file, and to the key', () async {
    final l10n = await AppLocalizations.load(const Locale('fr'));
    expect(l10n.tr('tab.news'), 'News');
    expect(l10n.tr('missing.key'), 'missing.key');
  });

  test('fills {name} placeholders', () {
    final l10n = AppLocalizations(const Locale('en'), const {
      'x.count': '{count} items',
    });
    expect(l10n.tr('x.count', {'count': '3'}), '3 items');
  });

  testWidgets('localizedApp renders translated text', (tester) async {
    await tester.pumpWidget(localizedApp(
      Builder(builder: (context) => Text(context.tr('tab.settings'))),
      locale: const Locale('zh', 'TW'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('設定'), findsOneWidget);
  });
}
