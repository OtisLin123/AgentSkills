# flutter-architecture cases

End-to-end cases: the whole skill chain builds a feature on a frozen app shell, and grading checks the result against the rulebook, analyze, the agent's own tests, and grader-owned acceptance tests the agent never sees (`evals/acceptance/`).

## news

fixture: evals/fixtures/shell
allowed_skills: flutter-architecture, flutter-repository, flutter-usecase, flutter-bloc, flutter-module, flutter-page, flutter-code-review
related: flutter-repository, flutter-usecase, flutter-bloc, flutter-module, flutter-page, flutter-code-review

prompt:
在現有的 App 骨架上做「新聞」功能。照技能鏈完成（repository → usecase → bloc → module → page → code-review），最後 `flutter analyze` 和 `flutter test` 都要通過。

## 畫面需求

News 分頁（`/news`）：

- **窄版**：新聞列表。點一則新聞進入詳細頁（`/news/:id`），要有原生的轉場和 iOS 滑動返回，下方的 TabBar 保持顯示。返回後回到列表。
- **寬版**：左邊列表、右邊詳細內容，同時顯示。還沒選擇時，右邊顯示「請選擇一則新聞」。點列表項目只更新右邊，不換頁。
- 寬窄版切換時，目前選到的新聞要保留，而且不重新載入。在寬版選了一則新聞再切成窄版，要直接顯示那則新聞的詳細頁。
- 直接開啟 `/news/:id`（deep link）時顯示那則新聞，返回會回到列表。
- 列表載入失敗時顯示「載入失敗」和「重試」按鈕，按重試重新載入。

編輯頁：

- 詳細內容有「編輯」按鈕，開啟新聞編輯頁。編輯頁是獨立流程，蓋住 TabBar。
- 編輯頁有標題輸入框，以及「儲存」和「完成」兩個按鈕。
- 按「儲存」會更新新聞並**留在編輯頁**，顯示「已儲存」。
- 按「完成」、返回鍵或 iOS 滑動返回都會離開編輯頁。離開後，上一頁要顯示新的標題。如果沒有儲存過任何變更，就不要重新載入。
- 儲存還在進行中時不能離開編輯頁：「完成」、返回鍵和 iOS 滑動返回都要等儲存結束才有作用。儲存結束後離開，上一頁要顯示新的標題。

## 對外介面（必須照這個寫，驗收測試會用）

Repository（`lib/repository/i_news_repository.dart`）：

```dart
abstract class INewsRepository {
  Future<Either<ApiFailure<NewsApiError>, List<NewsDto>>> getNewsList();
  Future<Either<ApiFailure<NewsApiError>, NewsDto>> getNews(String id);
  Future<Either<ApiFailure<NewsApiError>, NewsDto>> updateNews(NewsDto news);
}
```

- `NewsDto`（`lib/repository/domain/model/news_dto.dart`）：`NewsDto({required String id, required String title, required String content})`，加上 `fromJson` / `toJson` / `copyWith`。
- `NewsApiError`（`lib/service/domain/enum/news_api_error.dart`）至少有 `unknown` 和 `notFound`。
- `AppDependencies` 的建構子變成 `AppDependencies({required INewsRepository newsRepository})`。
- Mock repository 提供三則新聞，id 為 `1`、`2`、`3`。

文字：所有畫面文字都走 i18n（`'key'.tr(context)`），`assets/i18n/en_US.json` 和 `assets/i18n/zh_TW.json` 都要有。下表的文字是 **zh_TW** 的翻譯，英文翻譯自己決定。驗收測試會在 zh_TW 和 en 兩種語系下跑。

畫面上的固定文字和 Key：

| 元件 | 識別方式（文字為 zh_TW） |
|---|---|
| 列表項目 | `Key('news-item-<id>')`，顯示標題 |
| 詳細內容標題 | `Key('news-detail-title')` |
| 詳細內容內文 | `Key('news-detail-content')` |
| 未選擇提示 | 文字「請選擇一則新聞」 |
| 載入失敗 | 文字「載入失敗」、按鈕文字「重試」 |
| 編輯按鈕 | 文字「編輯」 |
| 編輯頁標題輸入框 | `Key('news-edit-title')` |
| 編輯頁按鈕 | 文字「儲存」、「完成」 |
| 儲存成功提示 | 文字「已儲存」 |
