# Flutter skills 總覽

這份文件給人看：一頁看懂這組 Flutter skill 各自在做什麼、怎麼串起來、怎麼知道它們有沒有用。細節不在這裡，在範例 app 和規則手冊裡。

## 三層

| 層 | 是什麼 | 在哪裡 |
|---|---|---|
| **標準** | 「正確答案長什麼樣」 | `flutter-architecture`：範例 app + 規則手冊 + 檢查腳本 |
| **做事的 skill** | 照標準一步步寫出功能 | `flutter-bootstrap`，以及 repository → usecase → bloc → module → page → code-review 這條鏈 |
| **評估** | 檢查 skill 能不能讓 agent 寫出這個架構 | `flutter-architecture/evals/` |

```
/flutter-bootstrap（一個 app 只跑一次）
   ↓
/flutter-repository → /flutter-usecase → /flutter-bloc → /flutter-module → /flutter-page → /flutter-code-review
   （每做一個功能，走一次這條鏈）

全部都照 /flutter-architecture 的範例 app 和規則手冊寫
```

範例 app 和規則手冊只決定「怎麼開發」：架構、檔案放哪、誰負責什麼、流程怎麼串、怎麼測。畫面長什麼樣、寫什麼字，以專案的設計稿（例如 Figma）為準，連共用的確認框、錯誤框、按鈕也一樣。範例 app 的外觀只是暫時的樣子；設計稿上沒畫的地方才沿用，並且要列出來。

## 標準：flutter-architecture

它不寫程式，只提供答案的樣子。

| 東西 | 用途 |
|---|---|
| [reference/](reference/) | 範例 app：FlutterSample 升級到新架構，能編譯、測試全過。**所有細節以它為準**：檔名、寫法、流程順序、測試 |
| [ARCHITECTURE.md](ARCHITECTURE.md) | 規則手冊：只寫原則和理由，每條有編號（`R-FLOW-1`、`R-PAGE-2`…），並連到範例 app 的檔案。第 1 節「Where to look」是「要寫什麼 → 抄哪個檔」的對照表 |
| [scripts/check_rules.py](scripts/check_rules.py) | 檢查腳本：只查程式判斷得出來的 10 條規則（import 方向、`context.read`、寫死的文字、缺翻譯、`fold` / `!`、密鑰…）。其他規則靠人或 AI 對照範例判斷 |

範例 app 示範了：

- **sample**：列表、詳情、編輯存檔、寬窄版、網址跟著選取、重新整理、搜尋（輸入框被「清除」清空、最新的查詢優先）
- **sample_invite**：分頁首頁、只有一個模組；收到的邀請可以接受（不確認）或拒絕（先確認）；寫入失敗不影響列表；登入的 `userId` 由 Router 從 `AppController` 拿來傳進去
- **sample_counter**：只有同步事件，離開時回傳當下數值
- **setting**：沒有東西要組裝的靜態頁

**改架構的規則**：範例 app 和規則手冊一起改；範例 app 的測試要全過，檢查腳本跑在 `reference/` 上要通過。skill 只指向範例，所以範例一改，所有 skill 跟著變。

## 做事的 skill

每個 skill 的寫法都一樣：先說抄範例的哪個檔，再列步驟，每步有「Done when」和引用的規則編號。

| Skill | 什麼時候用 | 做出什麼 | 抄範例的哪裡 |
|---|---|---|---|
| [flutter-bootstrap](../flutter-bootstrap/SKILL.md) | 新 app，或專案缺 `lib/app`、`lib/service`、`lib/router`、`lib/page` | app 外殼：service、router（分頁、`AppNavigator`、`ResultHolder`）、i18n、共用彈窗、splash、測試工具。**結構照搬，只改套件名稱；色票和共用元件的樣式照設計稿改** | 整個 `reference/`，扣掉 sample |
| [flutter-repository](../flutter-repository/SKILL.md) | 加一支 API 或資料來源 | DTO、`I…Repository`、mock、remote、這支 API 的錯誤 enum 和 converter，登記到 `AppDependencies`，再寫測試用的 fake | `lib/repository/`、`sample_api_error*` |
| [flutter-usecase](../flutter-usecase/SKILL.md) | 加一個業務操作 | UseCase（DTO → entity，錯誤原樣往上傳）、entity、enum、Left/Right 測試 | `get_sample_usecase.dart` 和它的測試 |
| [flutter-bloc](../flutter-bloc/SKILL.md) | 模組或 Page 需要 state | 事件（非同步的帶 `onDone` Completer）、單一 state class、handler、測試 | list / detail / edit / counter / page 的 `bloc/`，挑最像的 |
| [flutter-module](../flutter-module/SKILL.md) | 加一塊能獨立操作的畫面（列表、詳情、表單） | View（只畫畫面、不導航）+ Controller（每個操作一個方法）+ View 測試。存檔走 Loading → await → 關閉 → 通知外面 | `sample_list/`、`sample_detail/`、`sample_edit/`、`sample_counter/` |
| [flutter-page](../flutter-page/SKILL.md) | 加一個有路由的畫面，或一個 bottom sheet | Page（只做需要 context 的事）、Page Controller（協調模組）、factory 函式、路由、`AppNavigator` 方法、PageData / PageResultData、Page 測試；bottom sheet 是自己的殼（`lib/sheet/`），不是 Page | `page/sample/`、`sample_edit_page.dart`、`sample_counter_page.dart`、`setting_page.dart`、`sheet/sample_edit/` |
| [flutter-code-review](../flutter-code-review/SKILL.md) | 合併前檢查 | 用規則編號列出問題：先跑腳本，再逐條對照範例判斷，最後跑 analyze 和 test | 規則手冊 + 範例 |

### 幾個貫穿全部的原則

- **畫面上一直在的是 state；只發生一次的（彈窗、導航）在 await 之後做。** 不用 `BlocListener`。
- **依賴一律從建構子傳。** 不用 `context.read`、不用自己的 InheritedWidget。
- **協調放在 Page Controller。** Page widget 只做版面、導航、Loading、彈窗。
- **子畫面回報有變更，Page 就從 server 重新載入受影響的模組。** 不在本地改那一列，不顯示 Loading 或錯誤彈窗；重新載入時舊資料留在畫面上。
- **錯誤 enum 只在 converter 的 `message()` 轉成文字 key。** View 只顯示 `errorKey.tr(context)`。
- **所有文字走 `'key'.tr(context)`**，`en_US.json` 和 `zh_TW.json` 都要有。

## 評估：evals/

| 東西 | 內容 |
|---|---|
| [evals/fixtures/shell/](evals/fixtures/shell/) | 用 bootstrap 方式做出的空骨架（新聞和設定兩個分頁） |
| [evals/cases.md](evals/cases.md) | 題目：`news`（列表、詳情、寬窄版、深連結、編輯頁、儲存中不能離開，跟範例很像）和 `news-filter`（篩選列 + 列表雙向協調、慢回應、同模組不同排法，範例沒示範） |
| [evals/acceptance/](evals/acceptance/) | 每題一個資料夾的驗收測試（news A1–A15、news-filter A1–A10），作答的 agent 看不到 |
| [evals/grading_rule.md](evals/grading_rule.md) | 評分表：news 34 項、news-filter 27 項（腳本、驗收、對照範例判斷） |
| [evals/history.md](evals/history.md) | **分數在這裡**：每一輪的總分、沒過的項目、agent 回報的問題，以及每次改評分的原因 |

每一輪：讓一個 agent 在空骨架上照 skill 鏈做新聞功能，再用評分表打分。每輪的完整產物（skill 快照、agent 寫的程式、逐項評分 `grading.md`）放在 `evals/test/iteration-N/`，只存在本機，不進 git。

### 目前的分數

| 輪次 | 日期 | 分數 |
|---|---|---|
| 1 | 2026-12-03 | 28/28 |
| 2 | 2026-12-03 | 29/29 |
| 3 | 2026-12-04 | 33/33 |
| 4 | 2026-12-04 | 34/34 |
| 5 | 2026-12-04 | 35/35 |
| 6 | 2026-12-07 | 36/36 |
| 7 | 2026-12-08 | 34/34（新評分表）|
| 8 | 2026-12-08 | news-filter 27/27（第二題第一次跑）|

第 1–6 輪用的是舊規則手冊和舊評分表，分數不能跟第 7 輪以後比。滿分不代表沒問題：每輪 agent 回報的問題和之後補的驗收測試（A10、A13、A14、A15 都是這樣來的）才是重點，記在 `history.md`。
