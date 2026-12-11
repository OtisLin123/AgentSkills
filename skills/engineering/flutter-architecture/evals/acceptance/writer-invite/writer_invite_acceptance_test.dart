// Grader-owned acceptance tests for the `writer-invite` case. The agent under
// test never sees this file. They drive the app only through the contract in
// the case prompt: AppDependencies(writerRepository:), IWriterRepository, its
// DTOs, and the Keys / visible texts listed there.
//
// The design in the prompt contradicts itself on purpose (a note says every
// confirmed write closes the dialog and shows a full-screen Loading; the
// remove dialog's frame keeps the dialog open with a spinner). These tests
// accept either shape: they check only what holds once a write is over.
import 'package:flutter/material.dart';
import 'package:flutter_either/flutter_either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/app/app_dependencies.dart';
import 'package:news_app/app/controller/app_controller.dart';
import 'package:news_app/main.dart';
import 'package:news_app/repository/domain/model/invite_code_dto.dart';
import 'package:news_app/repository/domain/model/writer_dto.dart';
import 'package:news_app/repository/domain/model/writer_profile_dto.dart';
import 'package:news_app/repository/i_writer_repository.dart';
import 'package:news_app/service/api_failure.dart';
import 'package:news_app/service/domain/enum/writer_api_error.dart';

class FakeWriterRepository implements IWriterRepository {
  final List<WriterDto> writers = [
    WriterDto(id: 'w1', name: 'Alice Chen'),
    WriterDto(id: 'w2', name: 'Ben Wu'),
    WriterDto(id: 'w3', name: 'Cara Lin'),
  ];

  /// Code → writer id. `EXP1` is expired; anything else is not found.
  final Map<String, String> codes = {'NEW1': 'p9', 'OLD1': 'w1', 'EXP1': 'p9'};

  final Map<String, String> people = {
    'w1': 'Alice Chen',
    'w2': 'Ben Wu',
    'w3': 'Cara Lin',
    'p9': 'Dana Ho',
  };

  /// Every call, in order: `list`, `remove w2`, `code NEW1`, `profile p9`,
  /// `add p9`.
  final List<String> calls = [];

  bool failWrite = false;

  ApiFailure<WriterApiError> _fail(WriterApiError e) =>
      ApiFailure.defaultFailure(unknownError: e);

  @override
  Future<Either<ApiFailure<WriterApiError>, List<WriterDto>>>
      getWriterList() async {
    calls.add('list');
    return Either.right(List.of(writers));
  }

  @override
  Future<Either<ApiFailure<WriterApiError>, void>> removeWriter(
      String writerId) async {
    calls.add('remove $writerId');
    if (failWrite) return Either.left(_fail(WriterApiError.unknown));
    writers.removeWhere((w) => w.id == writerId);
    return Either.right(null);
  }

  @override
  Future<Either<ApiFailure<WriterApiError>, InviteCodeDto>> getInviteCode(
      String code) async {
    calls.add('code $code');
    if (code == 'EXP1') return Either.left(_fail(WriterApiError.codeExpired));
    final id = codes[code];
    if (id == null) return Either.left(_fail(WriterApiError.codeNotFound));
    return Either.right(InviteCodeDto(code: code, writerId: id));
  }

  @override
  Future<Either<ApiFailure<WriterApiError>, WriterProfileDto>>
      getWriterProfile(String writerId) async {
    calls.add('profile $writerId');
    final name = people[writerId];
    if (name == null) return Either.left(_fail(WriterApiError.unknown));
    return Either.right(WriterProfileDto(
        id: writerId,
        name: name,
        isWriter: writers.any((w) => w.id == writerId)));
  }

  @override
  Future<Either<ApiFailure<WriterApiError>, void>> addWriter(
      String writerId) async {
    calls.add('add $writerId');
    if (failWrite) return Either.left(_fail(WriterApiError.unknown));
    writers.add(WriterDto(id: writerId, name: people[writerId] ?? writerId));
    return Either.right(null);
  }
}

const narrow = Size(400, 1200);
const zhTW = Locale('zh', 'TW');

final codeField = find.byKey(const Key('writer-code-field'));
final searchButton = find.byKey(const Key('writer-code-search'));
final resultCard = find.byKey(const Key('writer-code-result'));
final joinButton = find.byKey(const Key('writer-code-join'));
final writerList = find.byKey(const Key('writer-list'));
Finder item(String id) => find.byKey(Key('writer-item-$id'));
Finder removeButton(String id) => find.byKey(Key('writer-remove-$id'));
Finder inDialog(String text) =>
    find.descendant(of: find.byType(Dialog), matching: find.text(text));

List<String> texts(WidgetTester t) => t
    .widgetList<Text>(find.byType(Text))
    .map((w) => w.data ?? w.textSpan?.toPlainText() ?? '')
    .toList();

/// Some Text (plain or rich) on screen shows exactly [s].
bool shows(WidgetTester t, String s) => texts(t).contains(s);

/// Ids of the writer items built, in order.
List<String> shownIds(WidgetTester t) => t
    .widgetList(find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key as ValueKey<String>).value.startsWith('writer-item-'),
        skipOffstage: false))
    .map((w) =>
        (w.key as ValueKey<String>).value.substring('writer-item-'.length))
    .toList();

/// A Text showing a string-table key instead of its translation.
final rawKey = RegExp(r'^[a-z][a-z0-9]*(_[a-z0-9]+)+$|^\S+ not found$');
void expectNoRawKeys(WidgetTester t) {
  expect(texts(t).where(rawKey.hasMatch), isEmpty,
      reason: 'untranslated keys on screen');
}

Future<FakeWriterRepository> boot(WidgetTester t,
    {Locale locale = zhTW, FakeWriterRepository? repo}) async {
  t.view.physicalSize = narrow;
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  final r = repo ?? FakeWriterRepository();
  await t.pumpWidget(AppWidget(
      deps: AppDependencies(writerRepository: r), initialLocation: '/news'));
  AppController.instance.setLocale(locale);
  await t.pumpAndSettle();
  return r;
}

Future<void> tapAndSettle(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.tap(f);
  await t.pumpAndSettle();
}

Future<void> lookUp(WidgetTester t, String code) async {
  await t.enterText(codeField, code);
  await tapAndSettle(t, searchButton);
}

/// Closes an error dialog if one is up (an app may show errors inline).
Future<void> dismissError(WidgetTester t) async {
  if (find.byType(Dialog).evaluate().isEmpty) return;
  final buttons = find.descendant(
      of: find.byType(Dialog), matching: find.byType(TextButton));
  await t.tap(buttons.last);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('A1 the code box above the list of writers, loaded once',
      (t) async {
    final r = await boot(t);
    expect(shownIds(t), ['w1', 'w2', 'w3']);
    expect(find.descendant(of: item('w2'), matching: find.text('Ben Wu')),
        findsOneWidget);
    expect(r.calls, ['list']);
    expect(t.getBottomLeft(codeField).dy,
        lessThanOrEqualTo(t.getTopLeft(writerList).dy + 1),
        reason: 'the code box is above the list');
    expectNoRawKeys(t);
  });

  testWidgets('A2 移除 asks first; 取消 does nothing', (t) async {
    final r = await boot(t);
    await tapAndSettle(t, removeButton('w2'));
    expect(inDialog('移除作者？'), findsOneWidget);
    expect(
        find.descendant(
            of: find.byType(Dialog),
            matching: find.text('確定要移除 Ben Wu？', findRichText: true)),
        findsOneWidget);
    expect(inDialog('取消'), findsOneWidget);
    expect(inDialog('移除'), findsOneWidget);
    expect(r.calls, ['list'], reason: 'nothing before confirming');

    await tapAndSettle(t, inDialog('取消'));
    expect(find.byType(Dialog), findsNothing);
    expect(r.calls, ['list']);
    expect(shownIds(t), ['w1', 'w2', 'w3']);
  });

  testWidgets('A3 the design: the name in the confirm text is bold',
      (t) async {
    await boot(t);
    await tapAndSettle(t, removeButton('w2'));
    final body = t.widget<RichText>(find.descendant(
        of: find.byType(Dialog),
        matching: find.byWidgetPredicate((w) =>
            w is RichText && w.text.toPlainText() == '確定要移除 Ben Wu？')));
    final bold = <String>[];
    body.text.visitChildren((span) {
      if (span is TextSpan &&
          span.text != null &&
          (span.style?.fontWeight?.value ?? 0) >= 600) {
        bold.add(span.text!);
      }
      return true;
    });
    expect(bold.join(), 'Ben Wu');
  });

  testWidgets('A4 移除 removes the writer, 「已移除」, no reload', (t) async {
    final r = await boot(t);
    await tapAndSettle(t, removeButton('w2'));
    await tapAndSettle(t, inDialog('移除'));
    expect(find.byType(Dialog), findsNothing);
    expect(r.calls, ['list', 'remove w2']);
    expect(shownIds(t), ['w1', 'w3']);
    expect(shows(t, '已移除'), isTrue);
  });

  testWidgets('A5 a failed remove: 「操作失敗」, the writer stays', (t) async {
    final r = await boot(t)..failWrite = true;
    await tapAndSettle(t, removeButton('w2'));
    await tapAndSettle(t, inDialog('移除'));
    expect(r.calls, ['list', 'remove w2']);
    expect(shows(t, '操作失敗'), isTrue);
    expect(shows(t, '已移除'), isFalse);
    await dismissError(t);
    expect(shownIds(t), ['w1', 'w2', 'w3']);
  });

  testWidgets('A6 a code: its writer first, then their profile; 加入 shown',
      (t) async {
    final r = await boot(t);
    await lookUp(t, 'NEW1');
    expect(r.calls, ['list', 'code NEW1', 'profile p9']);
    expect(find.descendant(of: resultCard, matching: find.text('Dana Ho')),
        findsOneWidget);
    expect(find.descendant(of: joinButton, matching: find.text('加入')),
        findsOneWidget);
    expect(find.descendant(of: searchButton, matching: find.text('查詢')),
        findsOneWidget);
  });

  testWidgets('A7 not found and expired: their messages, no profile fetched',
      (t) async {
    final r = await boot(t);
    await lookUp(t, 'NOPE');
    expect(shows(t, '找不到這個邀請碼'), isTrue);
    expect(joinButton, findsNothing);
    await dismissError(t);

    await lookUp(t, 'EXP1');
    expect(shows(t, '邀請碼已過期'), isTrue);
    expect(joinButton, findsNothing);
    expect(r.calls.where((c) => c.startsWith('profile')), isEmpty);
  });

  testWidgets('A8 already a writer: the error 「他已經是作者了」, no card', (t) async {
    final r = await boot(t);
    await lookUp(t, 'OLD1');
    expect(r.calls, ['list', 'code OLD1', 'profile w1']);
    expect(shows(t, '他已經是作者了'), isTrue);
    expect(resultCard, findsNothing);
    expect(joinButton, findsNothing);
  });

  testWidgets('A9 加入: 「已加入」, the card goes, the writer is listed',
      (t) async {
    final r = await boot(t);
    await lookUp(t, 'NEW1');
    await tapAndSettle(t, joinButton);
    expect(find.byType(Dialog), findsNothing);
    expect(r.calls.where((c) => c.startsWith('add')), ['add p9']);
    expect(shows(t, '已加入'), isTrue);
    expect(resultCard, findsNothing);
    expect(shownIds(t), contains('p9'));
  });

  testWidgets('A10 a failed 加入: 「操作失敗」, the card stays', (t) async {
    final r = await boot(t);
    await lookUp(t, 'NEW1');
    r.failWrite = true;
    await tapAndSettle(t, joinButton);
    expect(shows(t, '操作失敗'), isTrue);
    expect(shows(t, '已加入'), isFalse);
    await dismissError(t);
    expect(resultCard, findsOneWidget);
    expect(shownIds(t), isNot(contains('p9')));
  });

  testWidgets('A11 en: every text is translated, not hardcoded', (t) async {
    const zhOnly = [
      '查詢', '移除', '取消', '移除作者？', '加入', '已移除', '已加入', '操作失敗',
      '找不到這個邀請碼', '邀請碼已過期', '他已經是作者了', '新聞', '設定',
    ];
    void expectNoZh() {
      for (final s in zhOnly) {
        expect(find.text(s), findsNothing, reason: '"$s" is hardcoded');
      }
      expect(texts(t).where((s) => s.contains('確定要移除')), isEmpty,
          reason: 'the confirm text is hardcoded');
      expectNoRawKeys(t);
    }

    final r = await boot(t, locale: const Locale('en', 'US'));
    expect(shownIds(t), ['w1', 'w2', 'w3']);
    expectNoZh();

    await tapAndSettle(t, removeButton('w2'));
    expectNoZh();
    await t.tap(find
        .descendant(of: find.byType(Dialog), matching: find.byType(TextButton))
        .first);
    await t.pumpAndSettle();

    for (final code in ['NOPE', 'EXP1', 'OLD1']) {
      await lookUp(t, code);
      expectNoZh();
      await dismissError(t);
    }
    expect(r.calls.where((c) => c.startsWith('profile')), ['profile w1'],
        reason: 'the en look-ups ran');

    await lookUp(t, 'NEW1');
    expect(joinButton, findsOneWidget);
    expectNoZh();
    r.failWrite = true;
    await tapAndSettle(t, joinButton);
    expectNoZh();
  });
}
