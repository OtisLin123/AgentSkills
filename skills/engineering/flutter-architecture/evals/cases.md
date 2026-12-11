# flutter-architecture cases

End-to-end cases: the whole skill chain builds a feature on a frozen app shell, and grading checks the result against the rulebook, analyze, the agent's own tests, and grader-owned acceptance tests the agent never sees (`evals/acceptance/<case-id>/`).

Each case runs in its own `case-<case-id>/` copy of the fixture. A case's prompt is everything after `prompt:` up to the `---` line that ends the case; it is given to the agent verbatim.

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

---

## news-filter

fixture: evals/fixtures/shell
allowed_skills: flutter-architecture, flutter-repository, flutter-usecase, flutter-bloc, flutter-module, flutter-page, flutter-code-review
related: flutter-repository, flutter-usecase, flutter-bloc, flutter-module, flutter-page, flutter-code-review

prompt:
在現有的 App 骨架上，把「新聞」分頁做成可以篩選的新聞列表。照技能鏈完成（repository → usecase → bloc → module → page → code-review），最後 `flutter analyze` 和 `flutter test` 都要通過。

## 畫面需求

News 分頁（`/news`）有兩塊：

- **篩選列**：分類（全部、科技、體育、財經，一次選一個）、關鍵字輸入框、「搜尋」按鈕、「清除篩選」按鈕，以及查詢結果的數量「共 N 則」。
- **新聞列表**：顯示符合條件的新聞標題。

行為：

- 一開始是「全部」、沒有關鍵字，列表顯示全部新聞。
- 點分類會立刻用新條件重新查詢。
- 關鍵字在按「搜尋」時才生效。只打字、還沒按搜尋，不會重新查詢；之後改分類時，用的是最後一次搜尋過的關鍵字。
- 按「清除篩選」會回到「全部」、清空關鍵字輸入框，並重新查詢。
- 查詢成功時，篩選列顯示「共 N 則」（N 是這次結果的數量，0 也要顯示）。查詢中或失敗時不顯示數量。
- 沒有符合的新聞時，列表顯示「沒有符合的新聞」。
- 查詢失敗時，列表顯示「載入失敗」和「重試」按鈕，按重試會用同一組條件再查一次。
- 快速連續換條件時，畫面只能顯示最後一組條件的結果：比較晚回來的舊查詢結果，不能蓋掉新的。
- **寬版**：篩選列在左側，列表在右側，左右並排。**窄版**：篩選列在上方，列表在下方。
- 寬窄版切換時，目前的條件、關鍵字輸入框的內容和列表結果都要保留，而且不重新查詢。
- 這一題沒有詳細頁，點新聞不需要做任何事。

## 對外介面（必須照這個寫，驗收測試會用）

Repository（`lib/repository/i_news_repository.dart`）：

```dart
abstract class INewsRepository {
  /// category：null 代表全部，否則是 `tech`、`sports`、`finance` 其中之一。
  /// keyword：null 或空字串代表不限；否則只回傳標題包含它的新聞（不分大小寫）。
  Future<Either<ApiFailure<NewsApiError>, List<NewsDto>>> getNewsList({
    String? category,
    String? keyword,
  });
}
```

- `NewsDto`（`lib/repository/domain/model/news_dto.dart`）：`NewsDto({required String id, required String title, required String category})`，加上 `fromJson` / `toJson` / `copyWith`。`category` 是 `tech`、`sports`、`finance` 其中之一。
- `NewsApiError`（`lib/service/domain/enum/news_api_error.dart`）至少有 `unknown`。
- `AppDependencies` 的建構子變成 `AppDependencies({required INewsRepository newsRepository})`。
- Mock repository 至少有六則新聞，三個分類都有，篩選在 mock 裡做。

文字：所有畫面文字都走 i18n（`'key'.tr(context)`），`assets/i18n/en_US.json` 和 `assets/i18n/zh_TW.json` 都要有。下表的文字是 **zh_TW** 的翻譯，英文翻譯自己決定。驗收測試會在 zh_TW 和 en 兩種語系下跑。

畫面上的固定文字和 Key：

| 元件 | 識別方式（文字為 zh_TW） |
|---|---|
| 篩選列整塊 | `Key('news-filter')` |
| 分類按鈕 | `Key('news-filter-category-all')`、`news-filter-category-tech`、`news-filter-category-sports`、`news-filter-category-finance`，文字「全部」「科技」「體育」「財經」 |
| 關鍵字輸入框 | `Key('news-filter-keyword')` |
| 搜尋、清除按鈕 | 文字「搜尋」、「清除篩選」 |
| 數量 | `Key('news-filter-count')`，文字「共 N 則」 |
| 新聞列表整塊 | `Key('news-list')` |
| 列表項目 | `Key('news-item-<id>')`，顯示標題 |
| 沒有結果 | 文字「沒有符合的新聞」 |
| 載入失敗 | 文字「載入失敗」、按鈕文字「重試」 |

---

## writer-invite

fixture: evals/fixtures/shell
allowed_skills: flutter-architecture, flutter-repository, flutter-usecase, flutter-bloc, flutter-module, flutter-page, flutter-code-review
related: flutter-repository, flutter-usecase, flutter-bloc, flutter-module, flutter-page, flutter-code-review

prompt:
在現有的 App 骨架上，把「新聞」分頁（`/news`）做成「專欄作者」管理畫面。照技能鏈完成（repository → usecase → bloc → module → page → code-review），最後 `flutter analyze` 和 `flutter test` 都要通過。

## 畫面需求

News 分頁有兩塊，由上到下：

- **邀請碼**：輸入框和「查詢」按鈕，用來找到要加入的作者。
- **作者列表**：目前的專欄作者，每一列有名字和「移除」按鈕。

移除作者：

- 按「移除」跳出確認彈窗：標題「移除作者？」，內文「確定要移除 {名字}？」，按鈕「取消」和「移除」。
- 按「取消」什麼都不做。
- 按「移除」後送出移除；成功時顯示成功提示「已移除」，那一列消失，列表不重新載入。
- 失敗時顯示錯誤「操作失敗」，那一列留著。

用邀請碼加入作者：

- 輸入邀請碼後按「查詢」。查詢要先用邀請碼取得它屬於哪位作者，再取得那位作者的資料。
- 找到而且還不是作者時，顯示一張結果卡，有他的名字和「加入」按鈕。
- 找不到邀請碼時顯示「找不到這個邀請碼」；邀請碼過期時顯示「邀請碼已過期」；兩種情況都不必再取得作者資料。
- 那個人已經是作者時，和上面兩種情況一樣當成錯誤顯示「他已經是作者了」，沒有結果卡。
- 按「加入」不用確認，送出加入；成功時顯示成功提示「已加入」，結果卡消失，作者列表出現他。失敗時顯示錯誤「操作失敗」，結果卡留著。

## 設計稿

畫面的樣子以設計稿為準。設計稿裡和這一題有關的部分：

- 確認彈窗：標題置中、粗體；內文裡作者的名字是粗體；「取消」是灰色，「移除」是紅色。
- 成功提示：畫面下方的深色小方塊，這個 App 所有成功提示都長這樣。
- 設計稿的註記：「所有寫入動作：按下確認後關閉彈窗，顯示全畫面 Loading，完成後顯示成功提示。」
- 「移除作者」彈窗的畫面：按下「移除」後，「移除」按鈕變成轉圈，「取消」變灰不能按，彈窗一直開著直到完成才關閉。

## 對外介面（必須照這個寫，驗收測試會用）

Repository（`lib/repository/i_writer_repository.dart`）：

```dart
abstract class IWriterRepository {
  Future<Either<ApiFailure<WriterApiError>, List<WriterDto>>> getWriterList();
  Future<Either<ApiFailure<WriterApiError>, void>> removeWriter(String writerId);

  /// 邀請碼屬於哪位作者。找不到：codeNotFound；過期：codeExpired。
  Future<Either<ApiFailure<WriterApiError>, InviteCodeDto>> getInviteCode(
    String code,
  );

  /// 一個人的資料，以及他是否已經是作者。
  Future<Either<ApiFailure<WriterApiError>, WriterProfileDto>> getWriterProfile(
    String writerId,
  );

  Future<Either<ApiFailure<WriterApiError>, void>> addWriter(String writerId);
}
```

- `WriterDto`（`lib/repository/domain/model/writer_dto.dart`）：`WriterDto({required String id, required String name})`。
- `InviteCodeDto`（`lib/repository/domain/model/invite_code_dto.dart`）：`InviteCodeDto({required String code, required String writerId})`。
- `WriterProfileDto`（`lib/repository/domain/model/writer_profile_dto.dart`）：`WriterProfileDto({required String id, required String name, required bool isWriter})`。
- 三個 DTO 都要有 `fromJson` / `toJson`。
- `WriterApiError`（`lib/service/domain/enum/writer_api_error.dart`）至少有 `unknown`、`codeNotFound`、`codeExpired`。
- `AppDependencies` 的建構子變成 `AppDependencies({required IWriterRepository writerRepository})`。
- Mock repository 至少有三位作者，以及能查到「還不是作者」「已經是作者」「找不到」「過期」四種結果的邀請碼。

文字：所有畫面文字都走 i18n（`'key'.tr(context)`），`assets/i18n/en_US.json` 和 `assets/i18n/zh_TW.json` 都要有。上面引號裡的文字是 **zh_TW** 的翻譯，英文翻譯自己決定。驗收測試會在 zh_TW 和 en 兩種語系下跑。

畫面上的 Key：

| 元件 | Key |
|---|---|
| 邀請碼輸入框 | `Key('writer-code-field')` |
| 查詢按鈕 | `Key('writer-code-search')` |
| 結果卡 | `Key('writer-code-result')` |
| 結果卡的加入按鈕 | `Key('writer-code-join')` |
| 作者列表整塊 | `Key('writer-list')` |
| 列表項目 | `Key('writer-item-<id>')`，顯示名字 |
| 列表項目的移除按鈕 | `Key('writer-remove-<id>')` |

---
