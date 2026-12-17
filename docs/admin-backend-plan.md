# 正式版管理員權限與後端規劃

網站：https://una62216.github.io/tsgh-ai-platform/

## 架構

- 前端維持 GitHub Pages 靜態網站。
- 後端採用 Supabase（Postgres 資料庫 + Auth 管理員登入 + Row Level Security 權限控管）。
- 前端只放 Supabase Project URL 與 anon/publishable key；service_role key 絕不可放入前端或 GitHub。
- 管理員帳號不開放公開註冊，由 Supabase 後台建立後，再加入 `admins` 資料表授權。

## 權限原則

- 一般訪客：可讀取未隱藏的公告、場次、文章、討論公開摘要與留言；可送出講師報名、提需求與留言。
- 一般訪客不可讀取講師報名、LINE ID、提需求完整詳細內容，也不可修改或刪除任何資料。
- 管理員：登入後可讀取私密報名／需求資料，並可新增、編輯、隱藏、恢復、刪除公告、場次、文章、討論與留言。
- 所有資料表啟用 Row Level Security，權限由資料庫強制執行，不只靠前端隱藏按鈕。

## 資料表

- `admins`：管理員授權名單。
- `announcements`、`sessions`、`articles`：公開內容，管理員維護。
- `discussion_posts`、`discussion_replies`：公開摘要與留言，可隱藏／刪除。
- `lecturer_applications`：講師報名私密資料（含 LINE ID），僅管理員可讀。
- `requirement_details`：提需求完整詳細內容，僅管理員可讀；公開列表只讀 `discussion_posts` 摘要。

## 上線步驟

1. 建立 Supabase 專案（先確認免費方案閒置暫停限制，或採用付費方案）。
2. 在 Supabase SQL Editor 執行 `supabase/schema.sql`。
3. 關閉公開註冊；在 Auth 後台建立管理員帳號（建議 tsgh.dmc@gmail.com），並將其 user id 加入 `admins`。
4. 將 Project URL 與 anon/publishable key 填入前端設定。
5. 前端改為讀寫 Supabase；管理員登入後顯示管理功能。
6. 以訪客與管理員兩種身分測試：私密資料不可公開讀取、隱藏／刪除對所有訪客一致、表單送出後管理員可查收。
7. 正式宣傳前確認主任同意與院內資安／個資要求；訂定資料保存期限與刪除流程。
