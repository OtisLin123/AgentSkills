import 'package:flutter/widgets.dart';
import 'package:flutter_example/app/domain/core/result_holder.dart';
import 'package:flutter_example/feature/sample/domain/model/sample_edit_page_data.dart';
import 'package:flutter_example/feature/sample/domain/model/sample_edit_page_result_data.dart';
import 'package:flutter_example/feature/sample_counter/domain/model/sample_counter_page_data.dart';
import 'package:flutter_example/feature/sample_counter/domain/model/sample_counter_page_result_data.dart';
import 'package:flutter_example/feature/sample_invite/domain/model/sample_invite_code_page_data.dart';
import 'package:flutter_example/feature/sample_invite/domain/model/sample_invite_code_page_result_data.dart';
import 'package:flutter_example/router/app_go_router.dart';
import 'package:flutter_example/router/go_router_page.dart';

/// The only place Pages navigate through: one typed method per destination.
/// Route names and path parameters appear only here.
abstract final class AppNavigator {
  /// The Sample tab. Replaces the stack, e.g. leaving splash.
  static void openSample(BuildContext context) {
    AppGoRouter.instance.navigate(context: context, page: GoRouterPage.sample);
  }

  /// The Sample list: clears the selection in the URL.
  static void showSampleList(BuildContext context) {
    AppGoRouter.instance.navigate(context: context, page: GoRouterPage.sample);
  }

  /// The Sample Page with [sampleId] selected. It is the same Page as the
  /// list, so the id is a route parameter, not PageData.
  static void showSampleDetail(
    BuildContext context, {
    required String sampleId,
  }) {
    AppGoRouter.instance.navigate(
      context: context,
      page: GoRouterPage.sampleDetail,
      pathParameters: {'id': sampleId},
    );
  }

  /// Opens the editor over the TabBar. Every way of leaving returns a result:
  /// the popped value, else what the Page wrote into the holder, else
  /// `unchanged`.
  static Future<SampleEditPageResultData> openSampleEdit(
    BuildContext context, {
    required String sampleId,
  }) async {
    final holder = ResultHolder<SampleEditPageResultData>();
    final raw = await AppGoRouter.instance.push<SampleEditPageResultData>(
      context: context,
      page: GoRouterPage.sampleEdit,
      pathParameters: {'sampleId': sampleId},
      params: SampleEditPageData(sampleId: sampleId, holder: holder).toJson(),
    );
    return raw ?? holder.value ?? const SampleEditPageResultData.unchanged();
  }

  /// Leaves the editor with [result]. Opened by a cold deep link there is
  /// nothing to pop, so it goes to the Sample tab instead.
  static void closeSampleEdit(
    BuildContext context,
    SampleEditPageResultData result,
  ) {
    if (AppGoRouter.instance.canPop(context)) {
      AppGoRouter.instance.pop<SampleEditPageResultData>(
        context,
        pageResult: result,
      );
    } else {
      AppGoRouter.instance.navigate(
        context: context,
        page: GoRouterPage.sample,
      );
    }
  }

  /// Every way of leaving returns the count: the counter Page writes it into
  /// the holder when it is popped.
  static Future<SampleCounterPageResultData> openSampleCounter(
    BuildContext context,
  ) async {
    final holder = ResultHolder<SampleCounterPageResultData>();
    final raw = await AppGoRouter.instance.push<SampleCounterPageResultData>(
      context: context,
      page: GoRouterPage.sampleCounter,
      params: SampleCounterPageData(holder: holder).toJson(),
    );
    return raw ?? holder.value ?? const SampleCounterPageResultData(value: 0);
  }

  /// Opens the user's invite code and the reader over the TabBar, as a
  /// full-screen modal. Every way of leaving returns a result: the popped
  /// value, else what the Page wrote into the holder, else `closed`.
  static Future<SampleInviteCodePageResultData> openSampleInviteCode(
    BuildContext context,
  ) async {
    final holder = ResultHolder<SampleInviteCodePageResultData>();
    final raw = await AppGoRouter.instance.push<SampleInviteCodePageResultData>(
      context: context,
      page: GoRouterPage.sampleInviteCode,
      params: SampleInviteCodePageData(holder: holder).toJson(),
    );
    return raw ?? holder.value ?? const SampleInviteCodePageResultData.closed();
  }

  /// Leaves Sample Invite Code with [result]. Opened by a cold deep link
  /// there is nothing to pop, so it goes to the Invites tab instead.
  static void closeSampleInviteCode(
    BuildContext context,
    SampleInviteCodePageResultData result,
  ) {
    if (AppGoRouter.instance.canPop(context)) {
      AppGoRouter.instance.pop<SampleInviteCodePageResultData>(
        context,
        pageResult: result,
      );
    } else {
      AppGoRouter.instance.navigate(
        context: context,
        page: GoRouterPage.sampleInvite,
      );
    }
  }
}
