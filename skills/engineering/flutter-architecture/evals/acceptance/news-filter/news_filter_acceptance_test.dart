// Grader-owned acceptance tests for the `news-filter` case. The agent under
// test never sees this file. They drive the app only through the contract in
// the case prompt: AppDependencies(newsRepository:), INewsRepository,
// NewsDto, and the Keys / visible texts listed there.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/app/app_dependencies.dart';
import 'package:news_app/app/controller/app_controller.dart';
import 'package:news_app/main.dart';
import 'package:news_app/repository/domain/model/news_dto.dart';
import 'package:news_app/repository/i_news_repository.dart';
import 'package:news_app/service/api_failure.dart';
import 'package:news_app/service/domain/enum/news_api_error.dart';

/// One query the app sent: `category` null means all, `keyword` null means
/// none (an empty keyword is recorded as null).
class Query {
  const Query(this.category, this.keyword);
  final String? category;
  final String? keyword;

  @override
  bool operator ==(Object other) =>
      other is Query && other.category == category && other.keyword == keyword;

  @override
  int get hashCode => Object.hash(category, keyword);

  @override
  String toString() => 'Query($category, $keyword)';
}

class FakeNewsRepository implements INewsRepository {
  final List<NewsDto> store = [
    NewsDto(id: '1', title: 'Tech one', category: 'tech'),
    NewsDto(id: '2', title: 'Tech two', category: 'tech'),
    NewsDto(id: '3', title: 'Sports one', category: 'sports'),
    NewsDto(id: '4', title: 'Sports two', category: 'sports'),
    NewsDto(id: '5', title: 'Finance one', category: 'finance'),
    NewsDto(id: '6', title: 'Market news', category: 'finance'),
    NewsDto(id: '7', title: 'Tech market', category: 'tech'),
  ];

  final List<Query> calls = [];

  /// The next N queries fail.
  int failNext = 0;

  /// When set, the next query waits for it (and clears it): a slow response.
  Completer<void>? holdNext;

  @override
  Future<Either<ApiFailure<NewsApiError>, List<NewsDto>>> getNewsList({
    String? category,
    String? keyword,
  }) async {
    final k = (keyword == null || keyword.isEmpty) ? null : keyword;
    calls.add(Query(category, k));
    final hold = holdNext;
    holdNext = null;
    if (hold != null) await hold.future;
    if (failNext > 0) {
      failNext--;
      return Either.left(
        ApiFailure.defaultFailure(unknownError: NewsApiError.unknown),
      );
    }
    return Either.right(store
        .where((n) => category == null || n.category == category)
        .where((n) =>
            k == null || n.title.toLowerCase().contains(k.toLowerCase()))
        .toList());
  }
}

const narrow = Size(400, 1200);
const wide = Size(1280, 800);
const zhTW = Locale('zh', 'TW');

final filterBar = find.byKey(const Key('news-filter'));
final list = find.byKey(const Key('news-list'));
final keywordField = find.byKey(const Key('news-filter-keyword'));
Finder category(String code) => find.byKey(Key('news-filter-category-$code'));

/// Ids of the news items on screen, in order.
List<String> shownIds(WidgetTester t) => t
    .widgetList(find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key as ValueKey<String>).value.startsWith('news-item-'),
        skipOffstage: false))
    .map((w) => (w.key as ValueKey<String>).value.substring('news-item-'.length))
    .toList();

void expectShown(WidgetTester t, List<String> ids) {
  expect(shownIds(t).toSet(), ids.toSet());
}

final countText = RegExp(r'^共 \d+ 則$');
List<String> texts(WidgetTester t) => t
    .widgetList<Text>(find.byType(Text))
    .map((w) => w.data ?? w.textSpan?.toPlainText() ?? '')
    .toList();

void expectCount(WidgetTester t, int n) {
  expect(
      find.descendant(
          of: find.byKey(const Key('news-filter-count')),
          matching: find.text('共 $n 則'),
          matchRoot: true),
      findsOneWidget);
}

void expectNoCount(WidgetTester t) {
  expect(texts(t).where(countText.hasMatch), isEmpty,
      reason: 'no count while loading or failed');
}

String keywordText(WidgetTester t) => t
    .widget<EditableText>(find.descendant(
        of: keywordField, matching: find.byType(EditableText), matchRoot: true))
    .controller
    .text;

/// A Text showing a string-table key instead of its translation: the key
/// itself (`news_filter_search`) or the shell's `<key> not found`.
final rawKey = RegExp(r'^[a-z][a-z0-9]*(_[a-z0-9]+)+$|^\S+ not found$');
void expectNoRawKeys(WidgetTester t) {
  expect(texts(t).where(rawKey.hasMatch), isEmpty,
      reason: 'untranslated keys on screen');
}

Future<FakeNewsRepository> boot(WidgetTester t,
    {required Size size,
    Locale locale = zhTW,
    FakeNewsRepository? repo}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  final r = repo ?? FakeNewsRepository();
  await t.pumpWidget(AppWidget(
      deps: AppDependencies(newsRepository: r), initialLocation: '/news'));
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

Future<void> tapAndSettle(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.tap(f);
  await t.pumpAndSettle();
}

Future<void> search(WidgetTester t, String keyword) async {
  await t.enterText(keywordField, keyword);
  await tapAndSettle(t, find.text('搜尋'));
}

/// Frame by frame, for moments a spinner may be on screen.
Future<void> frames(WidgetTester t) async {
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('A1 narrow: everything at first, filter bar above the list',
      (t) async {
    final r = await boot(t, size: narrow);
    expectShown(t, ['1', '2', '3', '4', '5', '6', '7']);
    expectCount(t, 7);
    expect(r.calls, [const Query(null, null)]);
    expect(t.getBottomLeft(filterBar).dy,
        lessThanOrEqualTo(t.getTopLeft(list).dy + 1),
        reason: 'narrow: filter bar on top');
    expectNoRawKeys(t);
  });

  testWidgets('A2 wide: filter bar on the left, list on the right', (t) async {
    await boot(t, size: wide);
    expectShown(t, ['1', '2', '3', '4', '5', '6', '7']);
    expect(t.getTopRight(filterBar).dx,
        lessThanOrEqualTo(t.getTopLeft(list).dx + 1),
        reason: 'wide: filter bar left of the list');
    expect(t.getTopLeft(filterBar).dy, lessThan(t.getBottomLeft(list).dy),
        reason: 'side by side, not stacked');
  });

  testWidgets('A3 a category queries at once and updates the count',
      (t) async {
    final r = await boot(t, size: narrow);
    await tapAndSettle(t, category('sports'));
    expectShown(t, ['3', '4']);
    expectCount(t, 2);
    expect(r.calls.last, const Query('sports', null));

    await tapAndSettle(t, category('all'));
    expectShown(t, ['1', '2', '3', '4', '5', '6', '7']);
    expect(r.calls.last, const Query(null, null));
  });

  testWidgets('A4 the keyword applies on 搜尋, and later categories keep it',
      (t) async {
    final r = await boot(t, size: narrow);
    await t.enterText(keywordField, 'one');
    await t.pumpAndSettle();
    expect(r.calls.length, 1, reason: 'typing alone does not query');

    await tapAndSettle(t, find.text('搜尋'));
    expectShown(t, ['1', '3', '5']);
    expectCount(t, 3);
    expect(r.calls.last, const Query(null, 'one'));

    await tapAndSettle(t, category('tech'));
    expectShown(t, ['1']);
    expect(r.calls.last, const Query('tech', 'one'));

    await t.enterText(keywordField, 'two');
    await t.pumpAndSettle();
    await tapAndSettle(t, category('finance'));
    expect(r.calls.last, const Query('finance', 'one'),
        reason: 'the last searched keyword, not the unsearched text');
    expectShown(t, ['5']);
  });

  testWidgets('A5 清除篩選 resets the category and the keyword field',
      (t) async {
    final r = await boot(t, size: narrow);
    await tapAndSettle(t, category('finance'));
    await search(t, 'market');
    expectShown(t, ['6']);

    await tapAndSettle(t, find.text('清除篩選'));
    expect(r.calls.last, const Query(null, null));
    expectShown(t, ['1', '2', '3', '4', '5', '6', '7']);
    expectCount(t, 7);
    expect(keywordText(t), isEmpty);

    await tapAndSettle(t, category('sports'));
    expect(r.calls.last, const Query('sports', null),
        reason: 'the cleared keyword stays cleared');
  });

  testWidgets('A6 no match shows the empty text and 共 0 則', (t) async {
    await boot(t, size: narrow);
    await search(t, 'zzz');
    expectShown(t, []);
    expect(find.text('沒有符合的新聞'), findsOneWidget);
    expectCount(t, 0);
  });

  testWidgets('A7 a failure shows retry, which repeats the same query',
      (t) async {
    final r = await boot(t, size: narrow);
    await search(t, 'two');
    r.failNext = 1;
    await tapAndSettle(t, category('sports'));
    expect(find.text('載入失敗'), findsOneWidget);
    expectShown(t, []);
    expectNoCount(t);
    expectNoRawKeys(t);

    await tapAndSettle(t, find.text('重試'));
    expect(r.calls.last, const Query('sports', 'two'));
    expectShown(t, ['4']);
    expectCount(t, 1);
    expect(find.text('載入失敗'), findsNothing);
  });

  testWidgets('A8 resizing keeps conditions, typed text and results, no query',
      (t) async {
    final r = await boot(t, size: narrow);
    await tapAndSettle(t, category('finance'));
    await search(t, 'market');
    await t.enterText(keywordField, 'draft');
    await t.pumpAndSettle();
    final before = r.calls.length;

    await resize(t, wide);
    expectShown(t, ['6']);
    expectCount(t, 1);
    expect(keywordText(t), 'draft');
    expect(t.getTopRight(filterBar).dx,
        lessThanOrEqualTo(t.getTopLeft(list).dx + 1));

    await resize(t, narrow);
    expectShown(t, ['6']);
    expect(keywordText(t), 'draft');
    expect(r.calls.length, before, reason: 'resizing must not query');

    await tapAndSettle(t, category('tech'));
    expect(r.calls.last, const Query('tech', 'market'),
        reason: 'the searched keyword survived the resizes');
  });

  testWidgets('A9 a slow old response never replaces a newer one', (t) async {
    final r = await boot(t, size: narrow);
    final slow = Completer<void>();
    r.holdNext = slow;
    await t.tap(category('tech'));
    await frames(t);
    await t.tap(category('sports'));
    await frames(t);
    expectShown(t, ['3', '4']);

    slow.complete();
    await frames(t);
    await t.pumpAndSettle();
    expectShown(t, ['3', '4']);
    expectCount(t, 2);
    expect(r.calls.sublist(1), const [Query('tech', null), Query('sports', null)]);
  });

  testWidgets('A10 en: the filter screen is translated, not hardcoded',
      (t) async {
    final zhOnly = [
      '全部', '科技', '體育', '財經', '搜尋', '清除篩選', '沒有符合的新聞',
      '載入失敗', '重試', '新聞', '設定',
    ];
    void expectNoZh() {
      for (final s in zhOnly) {
        expect(find.text(s), findsNothing, reason: '"$s" is hardcoded');
      }
      expect(texts(t).where(countText.hasMatch), isEmpty,
          reason: 'the count is hardcoded');
    }

    final r = await boot(t, size: wide, locale: const Locale('en', 'US'));
    expectShown(t, ['1', '2', '3', '4', '5', '6', '7']);
    expectNoZh();
    expectNoRawKeys(t);

    // The empty state: nothing matches any more.
    r.store.clear();
    await tapAndSettle(t, category('sports'));
    expectShown(t, []);
    expectNoZh();
    expectNoRawKeys(t);

    r.failNext = 1;
    await tapAndSettle(t, category('finance'));
    expectNoZh();
    expectNoRawKeys(t);
  });
}
