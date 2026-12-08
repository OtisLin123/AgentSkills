// Grader-owned acceptance tests for the `news` case. The agent under test
// never sees this file. They drive the app only through the contract in the
// case prompt: AppDependencies(newsRepository:), INewsRepository, NewsDto,
// and the Keys / visible texts listed there.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/app/app_dependencies.dart';
import 'package:news_app/app/controller/app_controller.dart';
import 'package:news_app/main.dart';
import 'package:news_app/repository/domain/model/news_dto.dart';
import 'package:news_app/repository/i_news_repository.dart';
import 'package:news_app/service/api_failure.dart';
import 'package:news_app/service/domain/enum/news_api_error.dart';

class FakeNewsRepository implements INewsRepository {
  final Map<String, NewsDto> store = {
    for (final i in ['1', '2', '3'])
      i: NewsDto(id: i, title: 'Title $i', content: 'Content $i'),
  };
  int listCalls = 0;
  int getCalls = 0;
  int updateCalls = 0;
  int failListTimes = 0;

  /// When set, updateNews waits for it: a save that is still in flight.
  Completer<void>? holdUpdate;

  ApiFailure<NewsApiError> _failure() =>
      ApiFailure.defaultFailure(unknownError: NewsApiError.unknown);

  @override
  Future<Either<ApiFailure<NewsApiError>, List<NewsDto>>> getNewsList() async {
    listCalls++;
    if (failListTimes > 0) {
      failListTimes--;
      return Either.left(_failure());
    }
    return Either.right(store.values.toList());
  }

  @override
  Future<Either<ApiFailure<NewsApiError>, NewsDto>> getNews(String id) async {
    getCalls++;
    final n = store[id];
    return n == null ? Either.left(_failure()) : Either.right(n);
  }

  @override
  Future<Either<ApiFailure<NewsApiError>, NewsDto>> updateNews(
      NewsDto news) async {
    updateCalls++;
    final hold = holdUpdate;
    if (hold != null) await hold.future;
    store[news.id] = news;
    return Either.right(news);
  }

  int get fetches => listCalls + getCalls;
}

const narrow = Size(400, 800);
const wide = Size(1280, 800);

Finder item(String id) => find.byKey(Key('news-item-$id'));
Finder detailShows(String text) => find.descendant(
    of: find.byKey(const Key('news-detail-title')),
    matching: find.text(text),
    matchRoot: true);
Finder itemShows(String id, String text) => find.descendant(
    of: item(id), matching: find.text(text), matchRoot: true);

const zhTW = Locale('zh', 'TW');

/// A Text showing a string-table key instead of its translation: the key
/// itself (`news_list_retry`) or the shell's `<key> not found`.
final rawKey = RegExp(r'^[a-z][a-z0-9]*(_[a-z0-9]+)+$|^\S+ not found$');
void expectNoRawKeys(WidgetTester t) {
  final shown = t
      .widgetList<Text>(find.byType(Text))
      .map((w) => w.data ?? w.textSpan?.toPlainText() ?? '')
      .where(rawKey.hasMatch)
      .toList();
  expect(shown, isEmpty, reason: 'untranslated keys on screen');
}

Future<FakeNewsRepository> boot(WidgetTester t,
    {required Size size,
    String location = '/news',
    Locale locale = zhTW,
    FakeNewsRepository? repo}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  t.platformDispatcher.localesTestValue = [locale];
  t.platformDispatcher.localeTestValue = locale;
  addTearDown(t.platformDispatcher.clearAllTestValues);
  final r = repo ?? FakeNewsRepository();
  await t.pumpWidget(AppWidget(
      deps: AppDependencies(newsRepository: r), initialLocation: location));
  // The shell starts in its first supported locale and ignores the device
  // locale, so switch through its own API, as the Setting page does.
  AppController.instance.setLocale(locale);
  await t.pumpAndSettle();
  return r;
}

Future<void> resize(WidgetTester t, Size size) async {
  t.view.physicalSize = size;
  await t.pumpAndSettle();
}

Future<void> systemBack(WidgetTester t) async {
  await t.binding.handlePopRoute();
  await t.pumpAndSettle();
}

/// The OS opening a link while the app is running.
Future<void> platformDeepLink(WidgetTester t, String location) async {
  final msg = const JSONMethodCodec().encodeMethodCall(MethodCall(
      'pushRouteInformation', <String, dynamic>{'location': location}));
  await t.binding.defaultBinaryMessenger
      .handlePlatformMessage('flutter/navigation', msg, (_) {});
  await t.pumpAndSettle();
}

/// The 「已儲存」 notice may be a dialog the user closes, or a snackbar.
/// Close it when it is a dialog, so the edit page is on top again.
Future<void> closeSavedNotice(WidgetTester t) async {
  final dialog = find.byType(Dialog);
  if (dialog.evaluate().isEmpty) return;
  final button = find.descendant(of: dialog, matching: find.bySubtype<ButtonStyleButton>());
  if (button.evaluate().isEmpty) return;
  await t.tap(button.last);
  await t.pumpAndSettle();
}

Future<void> tapAndSettle(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('A1 narrow: tap opens detail under the TabBar, back returns',
      (t) async {
    await boot(t, size: narrow);
    expect(itemShows('1', 'Title 1'), findsOneWidget);
    expect(item('3'), findsOneWidget);

    await tapAndSettle(t, item('2'));
    expect(detailShows('Title 2'), findsOneWidget);
    expect(find.text('Content 2'), findsOneWidget);
    expect(item('1'), findsNothing, reason: 'narrow shows detail alone');
    expect(find.text('設定'), findsOneWidget, reason: 'TabBar stays');

    await systemBack(t);
    expect(item('1'), findsOneWidget);
    expect(find.byKey(const Key('news-detail-title')), findsNothing);
  });

  testWidgets('A2 wide: list and placeholder side by side, select in place',
      (t) async {
    await boot(t, size: wide);
    expect(item('1'), findsOneWidget);
    expect(find.text('請選擇一則新聞'), findsOneWidget);

    await tapAndSettle(t, item('3'));
    expect(detailShows('Title 3'), findsOneWidget);
    expect(item('1'), findsOneWidget, reason: 'list stays beside detail');
    expect(find.text('請選擇一則新聞'), findsNothing);
    expectNoRawKeys(t);
  });

  testWidgets('A3 narrow detail -> wide keeps the item without refetch',
      (t) async {
    final r = await boot(t, size: narrow);
    await tapAndSettle(t, item('2'));
    expect(detailShows('Title 2'), findsOneWidget);
    final before = r.fetches;

    await resize(t, wide);
    expect(item('1'), findsOneWidget);
    expect(detailShows('Title 2'), findsOneWidget);
    expect(r.fetches, before, reason: 'resizing must not refetch');
  });

  testWidgets('A4 wide selection -> narrow shows that detail, back to list',
      (t) async {
    await boot(t, size: wide);
    await tapAndSettle(t, item('3'));

    await resize(t, narrow);
    expect(detailShows('Title 3'), findsOneWidget);
    expect(item('1'), findsNothing);

    await systemBack(t);
    expect(item('1'), findsOneWidget);
  });

  testWidgets('A5 cold deep link /news/2, back lands on the list', (t) async {
    await boot(t, size: narrow, location: '/news/2');
    expect(detailShows('Title 2'), findsOneWidget);

    await systemBack(t);
    expect(item('1'), findsOneWidget);
  });

  testWidgets('A6 list failure shows retry, retry reloads', (t) async {
    final r = FakeNewsRepository()..failListTimes = 1;
    await boot(t, size: narrow, repo: r);
    expect(find.text('載入失敗'), findsOneWidget);
    expect(item('1'), findsNothing);

    expectNoRawKeys(t);
    await tapAndSettle(t, find.text('重試'));
    expect(item('1'), findsOneWidget);
    expect(find.text('載入失敗'), findsNothing);
  });

  testWidgets('A7 edit covers the TabBar, save stays, done returns the title',
      (t) async {
    final r = await boot(t, size: narrow);
    await tapAndSettle(t, item('1'));
    await tapAndSettle(t, find.text('編輯'));

    final field = find.byKey(const Key('news-edit-title'));
    expect(field, findsOneWidget);
    expect(find.text('設定'), findsNothing, reason: 'covers the TabBar');
    expectNoRawKeys(t);

    await t.enterText(field, 'New 1');
    await tapAndSettle(t, find.text('儲存'));
    expect(find.text('已儲存'), findsOneWidget);
    expect(field, findsOneWidget, reason: 'save stays on the edit page');
    expect(r.updateCalls, 1);
    expect(r.store['1']!.title, 'New 1');

    await closeSavedNotice(t);
    expect(field, findsOneWidget, reason: 'save stays on the edit page');
    await tapAndSettle(t, find.text('完成'));
    expect(field, findsNothing);
    expect(detailShows('New 1'), findsOneWidget);

    await systemBack(t);
    expect(itemShows('1', 'New 1'), findsOneWidget);
  });

  testWidgets('A8 system back after save returns the result; no save, no reload',
      (t) async {
    final r = await boot(t, size: narrow);
    await tapAndSettle(t, item('2'));
    await tapAndSettle(t, find.text('編輯'));
    await t.enterText(find.byKey(const Key('news-edit-title')), 'Saved 2');
    await tapAndSettle(t, find.text('儲存'));
    await closeSavedNotice(t);

    await systemBack(t);
    expect(find.byKey(const Key('news-edit-title')), findsNothing);
    expect(detailShows('Saved 2'), findsOneWidget,
        reason: 'a plain back still reports the save');

    await tapAndSettle(t, find.text('編輯'));
    final before = r.fetches;
    await systemBack(t);
    expect(detailShows('Saved 2'), findsOneWidget);
    expect(r.fetches, before, reason: 'no change, no reload');
  });

  testWidgets('A9 deep link while alive selects it; narrow back clears it',
      (t) async {
    await boot(t, size: narrow);
    await platformDeepLink(t, '/news/3');
    expect(detailShows('Title 3'), findsOneWidget,
        reason: 'route id change reaches the live Page');

    await systemBack(t);
    expect(item('1'), findsOneWidget);
    await resize(t, wide);
    expect(find.text('請選擇一則新聞'), findsOneWidget,
        reason: 'back in narrow cleared the selection');
  });

  testWidgets('A10 wide: system back does not throw and keeps both panes',
      (t) async {
    await boot(t, size: wide, location: '/news/2');
    expect(detailShows('Title 2'), findsOneWidget);

    await systemBack(t);
    expect(t.takeException(), isNull);
    expect(item('1'), findsOneWidget, reason: 'wide still shows the list');
  });

  testWidgets('A11 en: the same screens are translated, not hardcoded',
      (t) async {
    final zhOnly = ['請選擇一則新聞', '載入失敗', '重試', '編輯', '新聞', '設定'];
    void expectNoZh() {
      for (final s in zhOnly) {
        expect(find.text(s), findsNothing, reason: '"$s" is hardcoded');
      }
    }

    await boot(t, size: wide, locale: const Locale('en'));
    expect(item('1'), findsOneWidget);
    expectNoZh();
    expectNoRawKeys(t);

    await tapAndSettle(t, item('2'));
    expect(detailShows('Title 2'), findsOneWidget);
    expectNoZh();
    expectNoRawKeys(t);
  });

  testWidgets('A12 en: the failure state is translated', (t) async {
    final r = FakeNewsRepository()..failListTimes = 1;
    await boot(t, size: narrow, locale: const Locale('en'), repo: r);
    expect(item('1'), findsNothing);
    expect(find.text('載入失敗'), findsNothing, reason: 'hardcoded');
    expect(find.text('重試'), findsNothing, reason: 'hardcoded');
    expectNoRawKeys(t);
  });

  testWidgets('A13 narrow back: the leaving detail keeps its item while animating',
      (t) async {
    await boot(t, size: narrow);
    await tapAndSettle(t, item('2'));

    await t.binding.handlePopRoute();
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(detailShows('Title 2'), findsOneWidget,
        reason: 'the detail is still sliding out');
    expect(find.text('請選擇一則新聞'), findsNothing,
        reason: 'no placeholder flash during the pop animation');

    await t.pumpAndSettle();
    expect(item('1'), findsOneWidget);
    await resize(t, wide);
    expect(find.text('請選擇一則新聞'), findsOneWidget,
        reason: 'the selection is cleared once the detail has left');
  });

  testWidgets('A14 Done while a save is in flight does not lose the save',
      (t) async {
    final r = await boot(t, size: narrow);
    await tapAndSettle(t, item('1'));
    await tapAndSettle(t, find.text('編輯'));
    final field = find.byKey(const Key('news-edit-title'));
    await t.enterText(field, 'Busy 1');

    final gate = Completer<void>();
    r.holdUpdate = gate;
    await t.tap(find.text('儲存'));
    await t.pump();
    await t.tap(find.text('完成'), warnIfMissed: false);
    await t.pump();

    gate.complete();
    await t.pumpAndSettle();
    await closeSavedNotice(t);
    if (field.evaluate().isNotEmpty) {
      // Done was blocked during the save: leave now that it finished.
      await tapAndSettle(t, find.text('完成'));
    }
    expect(field, findsNothing);
    expect(t.takeException(), isNull);
    expect(detailShows('Busy 1'), findsOneWidget,
        reason: 'the save completed, so the caller must reload');
  });

  testWidgets('A15 Back is blocked while a save is in flight, then returns it',
      (t) async {
    final r = await boot(t, size: narrow);
    await tapAndSettle(t, item('1'));
    await tapAndSettle(t, find.text('編輯'));
    final field = find.byKey(const Key('news-edit-title'));
    await t.enterText(field, 'Back 1');

    final gate = Completer<void>();
    r.holdUpdate = gate;
    await t.tap(find.text('儲存'));
    await t.pump();
    await t.pump();
    // System back (Android back). The Loading dialog blocks it (R-FLOW-1).
    await t.binding.handlePopRoute();
    // Frame by frame: pumpAndSettle would never settle with the spinner.
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(field, findsOneWidget,
        reason: 'leaving is blocked while the save runs (R-FLOW-1)');

    gate.complete();
    await t.pumpAndSettle();
    await closeSavedNotice(t);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(field, findsNothing, reason: 'back works once the save finished');
    expect(t.takeException(), isNull);
    expect(detailShows('Back 1'), findsOneWidget,
        reason: 'the save finished before leaving, so the caller must reload');
  });
}
