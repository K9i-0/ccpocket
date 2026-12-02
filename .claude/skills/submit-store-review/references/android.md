# Google Play Review (Fastlane + Developer API)

## 自動化の範囲

`submit-store-review.yml` の Android job は、既存の `GCLOUD_SERVICE_ACCOUNT_CREDENTIALS` と Fastlane `supply` を使う。内部テストにある対象 versionCode を本番トラックへ昇格し、Google Play Developer API の edit を審査へ送る。

`inspect-store-state.yml` の `android store_state` lane は、読み取り用editでproduction trackを取得し、commitせずabortする。`completed` または `inProgress` のうち最大versionCodeを現在の公開版として `android-store-state` に出力する。成果物にサービスアカウント情報は含めない。

新しいAABはアップロードしない。対象は `android/vX.Y.Z+N` で既に作成された versionCode `N` に限定する。

## workflow が行う安全確認

1. `android/vX.Y.Z+N` が存在し、タグ内の `pubspec.yaml` が `X.Y.Z+N` と一致することを確認する。
2. 全ロケールに `<N>.txt` の本番リリースノートがあり、500文字以内であることを確認する。
3. 内部テストのリリースから versionCode `N` だけを選択する。
4. 本番トラックへ `inProgress` または `completed` で昇格する。
5. `changesNotSentForReview=false` で審査へ送る。
6. commit時に `changesInReviewBehavior=ERROR_IF_IN_REVIEW` を指定する。
7. 内部リリースに複数versionCodeが含まれていたら停止し、指定外のビルドを同時昇格しない。
8. 同じ versionCode が既に本番にある場合は無変更で停止する。APIだけでは「審査へ送信済み」と「反映済みだが未送信」を区別できないため、成功扱いにせず前回workflowを確認する。

最後の指定が重要。Google API のデフォルトは、別の変更が審査中でもそれを取り消して新しいeditを送る挙動になり得る。Fastlane 2.235.0 はこのオプションを直接公開していないため、Fastfileの安全なcommitラッパーで明示する。固定済みAPIクライアントがこの引数をサポートしない場合も、危険なフォールバックをせず停止する。

## 配信方式

既定は全ユーザーへの100%公開。

```text
android_release_status=completed
```

段階配信を使うのはユーザーが明示した場合だけ。配信率の指定があれば優先し、未指定ならworkflowの既定値 `0.1`（10%）を使い、採用した率を報告して進める。

```text
android_release_status=inProgress
android_user_fraction=0.1
```

Google Play の Managed publishing はオフ（承認後に自動公開）を既定運用とする。設定は API workflow から変更しない。ユーザーから設定変更の依頼があればPlay Consoleで変更し、承認済みの待機分も即時公開されることを事前に伝える。有効なら審査承認後に手動公開が必要で、無効なら承認後に指定した段階配信または全体配信が始まる。

## 本番リリースノート

審査提出では `default.txt` を使わず、versionCode別ファイルを必須にする。

```text
fastlane/metadata/android/en-US/changelogs/<N>.txt
fastlane/metadata/android/ja-JP/changelogs/<N>.txt
fastlane/metadata/android/ko-KR/changelogs/<N>.txt
fastlane/metadata/android/zh-CN/changelogs/<N>.txt
```

カジュアルリリースを複数回挟んだ場合、最後の本番配信版から対象候補までのユーザー向け変更をまとめる。

## エラー時

- `ERROR_IF_IN_REVIEW` で失敗: 既存の審査を維持したまま停止している。現在の審査完了後に再実行するか、対象を確認する。
- versionCodeが内部トラックにない: release workflowの成功とGoogle Play側の処理状況を確認する。新しいAABをこのスキルで作らない。
- ポリシー申告や契約の未完了: APIで扱えない項目を報告し、提出を止める。
- commit成功: editは審査へ送られている。Managed publishingに応じて承認後の公開操作が別途必要か報告する。

## ストア画像・説明文も更新する場合

提出workflowへ `android_upload_metadata=true` を渡す。候補ビルドの本番昇格、
リリースノート、説明文、スクリーンショットを同じeditで審査へ送る。
別の `upload-metadata.yml` のAndroid jobを先行させない。先行する素材審査と
ビルド提出が競合することを避け、`ERROR_IF_IN_REVIEW` による既存審査の保護を維持する。
アイコン・feature graphicはこのオプションでは変更しない。

## 掲載情報（タイトル・説明文・画像）を同時に変えるとき

`upload-metadata.yml` の Android アップロードは、その場で掲載情報の変更を審査へ送る（`changes_not_sent_for_review` を付けても、2026-12-02 の Sozoro 改名時は審査中になった）。審査中の変更があると `submit-store-review.yml` の Android job は `ERROR_IF_IN_REVIEW` で止まる。掲載情報の審査が終わってから Android の審査提出を再実行する（失敗した job の `gh run rerun --failed` でよい）。既存の審査を取り消して一緒に送り直すことはしない。
