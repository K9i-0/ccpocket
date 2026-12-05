import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ja'),
    Locale('en'),
    Locale('ko'),
    Locale('zh'),
  ];

  /// No description provided for @notifyGoalProgress.
  ///
  /// In ja, this message translates to:
  /// **'中間応答・ゴール進行中'**
  String get notifyGoalProgress;

  /// No description provided for @notifyGoalComplete.
  ///
  /// In ja, this message translates to:
  /// **'ゴール達成'**
  String get notifyGoalComplete;

  /// No description provided for @notifyGoalBlocked.
  ///
  /// In ja, this message translates to:
  /// **'続行に対応が必要です'**
  String get notifyGoalBlocked;

  /// No description provided for @notifyGoalBudgetLimited.
  ///
  /// In ja, this message translates to:
  /// **'トークン予算に達したため停止しました'**
  String get notifyGoalBudgetLimited;

  /// No description provided for @notifyGoalUsageLimited.
  ///
  /// In ja, this message translates to:
  /// **'利用上限に達したため停止しました'**
  String get notifyGoalUsageLimited;

  /// No description provided for @appTitle.
  ///
  /// In ja, this message translates to:
  /// **'Sozoro'**
  String get appTitle;

  /// No description provided for @projects.
  ///
  /// In ja, this message translates to:
  /// **'マルチプロジェクト'**
  String get projects;

  /// No description provided for @manageProjects.
  ///
  /// In ja, this message translates to:
  /// **'管理'**
  String get manageProjects;

  /// No description provided for @createProject.
  ///
  /// In ja, this message translates to:
  /// **'マルチプロジェクトを作成'**
  String get createProject;

  /// No description provided for @editProject.
  ///
  /// In ja, this message translates to:
  /// **'マルチプロジェクトを編集'**
  String get editProject;

  /// No description provided for @projectName.
  ///
  /// In ja, this message translates to:
  /// **'マルチプロジェクト名'**
  String get projectName;

  /// No description provided for @sourceFolders.
  ///
  /// In ja, this message translates to:
  /// **'ソースフォルダ'**
  String get sourceFolders;

  /// No description provided for @primary.
  ///
  /// In ja, this message translates to:
  /// **'プライマリ'**
  String get primary;

  /// No description provided for @makePrimary.
  ///
  /// In ja, this message translates to:
  /// **'プライマリにする'**
  String get makePrimary;

  /// No description provided for @removeFolder.
  ///
  /// In ja, this message translates to:
  /// **'フォルダを削除'**
  String get removeFolder;

  /// No description provided for @addFolder.
  ///
  /// In ja, this message translates to:
  /// **'フォルダを追加'**
  String get addFolder;

  /// No description provided for @removeWorkspaceProject.
  ///
  /// In ja, this message translates to:
  /// **'マルチプロジェクトを削除'**
  String get removeWorkspaceProject;

  /// No description provided for @noProjectsYet.
  ///
  /// In ja, this message translates to:
  /// **'マルチプロジェクトはまだありません'**
  String get noProjectsYet;

  /// No description provided for @unavailable.
  ///
  /// In ja, this message translates to:
  /// **'利用できません'**
  String get unavailable;

  /// No description provided for @cancel.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In ja, this message translates to:
  /// **'保存'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In ja, this message translates to:
  /// **'削除'**
  String get delete;

  /// No description provided for @remove.
  ///
  /// In ja, this message translates to:
  /// **'削除'**
  String get remove;

  /// No description provided for @removeProjectTitle.
  ///
  /// In ja, this message translates to:
  /// **'プロジェクトを削除'**
  String get removeProjectTitle;

  /// No description provided for @removeProjectConfirm.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」を最近のプロジェクトから削除しますか？'**
  String removeProjectConfirm(Object name);

  /// No description provided for @rename.
  ///
  /// In ja, this message translates to:
  /// **'名前を変更'**
  String get rename;

  /// No description provided for @renameSession.
  ///
  /// In ja, this message translates to:
  /// **'セッション名を変更'**
  String get renameSession;

  /// No description provided for @unnamedSession.
  ///
  /// In ja, this message translates to:
  /// **'名前なし'**
  String get unnamedSession;

  /// No description provided for @pin.
  ///
  /// In ja, this message translates to:
  /// **'セッションをピン留め'**
  String get pin;

  /// No description provided for @unpin.
  ///
  /// In ja, this message translates to:
  /// **'セッションのピン留めを解除'**
  String get unpin;

  /// No description provided for @pinProject.
  ///
  /// In ja, this message translates to:
  /// **'プロジェクトをピン留め'**
  String get pinProject;

  /// No description provided for @unpinProject.
  ///
  /// In ja, this message translates to:
  /// **'プロジェクトのピン留めを解除'**
  String get unpinProject;

  /// No description provided for @sessionNameHint.
  ///
  /// In ja, this message translates to:
  /// **'セッション名'**
  String get sessionNameHint;

  /// No description provided for @clearName.
  ///
  /// In ja, this message translates to:
  /// **'名前をクリア'**
  String get clearName;

  /// No description provided for @connect.
  ///
  /// In ja, this message translates to:
  /// **'接続'**
  String get connect;

  /// No description provided for @protocolIncompatibleTitle.
  ///
  /// In ja, this message translates to:
  /// **'App と Bridge のバージョンに互換性がありません'**
  String get protocolIncompatibleTitle;

  /// No description provided for @protocolUpdateAppBody.
  ///
  /// In ja, this message translates to:
  /// **'Sozoro をインストール元から更新してから、もう一度接続してください。'**
  String get protocolUpdateAppBody;

  /// No description provided for @bridgeAuthRequiredTitle.
  ///
  /// In ja, this message translates to:
  /// **'接続に API キーが必要です'**
  String get bridgeAuthRequiredTitle;

  /// No description provided for @bridgeAuthRequiredBody.
  ///
  /// In ja, this message translates to:
  /// **'{host} に接続するには API キーが必要です。接続先の Mac / PC で次のコマンドを実行し、表示された QR コードを読み取るか、API キーを入力してください。'**
  String bridgeAuthRequiredBody(String host);

  /// No description provided for @machineApiKeyRequired.
  ///
  /// In ja, this message translates to:
  /// **'API キーが必要です。QR コードを読み直してください'**
  String get machineApiKeyRequired;

  /// No description provided for @bridgeAuthEnterApiKey.
  ///
  /// In ja, this message translates to:
  /// **'API キーを入力'**
  String get bridgeAuthEnterApiKey;

  /// No description provided for @protocolUpdateBridgeBody.
  ///
  /// In ja, this message translates to:
  /// **'Bridge を互換性のあるリリースへ更新してから、もう一度接続してください。'**
  String get protocolUpdateBridgeBody;

  /// No description provided for @protocolUpdateBothBody.
  ///
  /// In ja, this message translates to:
  /// **'プロトコル情報が不正または不足しています。Sozoro と Bridge の両方を更新してから再接続してください。'**
  String get protocolUpdateBothBody;

  /// No description provided for @protocolRangeDetails.
  ///
  /// In ja, this message translates to:
  /// **'App プロトコル {appMin}–{appMax}、Bridge プロトコル {bridgeMin}–{bridgeMax}'**
  String protocolRangeDetails(
    int appMin,
    int appMax,
    int bridgeMin,
    int bridgeMax,
  );

  /// No description provided for @toolSuggestionTitle.
  ///
  /// In ja, this message translates to:
  /// **'Codex に {toolName} を追加しますか？'**
  String toolSuggestionTitle(Object toolName);

  /// No description provided for @toolSuggestionInstall.
  ///
  /// In ja, this message translates to:
  /// **'{toolName} をインストール'**
  String toolSuggestionInstall(Object toolName);

  /// No description provided for @toolSuggestionInstalling.
  ///
  /// In ja, this message translates to:
  /// **'インストール中…'**
  String get toolSuggestionInstalling;

  /// No description provided for @toolSuggestionNotNow.
  ///
  /// In ja, this message translates to:
  /// **'今回はしない'**
  String get toolSuggestionNotNow;

  /// No description provided for @toolSuggestionAuthDescription.
  ///
  /// In ja, this message translates to:
  /// **'必要なアプリを接続し、完了したら確認してください。'**
  String get toolSuggestionAuthDescription;

  /// No description provided for @toolSuggestionConnect.
  ///
  /// In ja, this message translates to:
  /// **'{appName} を接続'**
  String toolSuggestionConnect(Object appName);

  /// No description provided for @toolSuggestionComplete.
  ///
  /// In ja, this message translates to:
  /// **'接続が完了しました'**
  String get toolSuggestionComplete;

  /// No description provided for @toolSuggestionFailed.
  ///
  /// In ja, this message translates to:
  /// **'インストールに失敗しました'**
  String get toolSuggestionFailed;

  /// No description provided for @toolSuggestionOpenFailed.
  ///
  /// In ja, this message translates to:
  /// **'接続ページを開けませんでした。'**
  String get toolSuggestionOpenFailed;

  /// No description provided for @copy.
  ///
  /// In ja, this message translates to:
  /// **'コピー'**
  String get copy;

  /// No description provided for @copyEntireMessage.
  ///
  /// In ja, this message translates to:
  /// **'メッセージ全体をコピー'**
  String get copyEntireMessage;

  /// No description provided for @markdownLinkOpenFailed.
  ///
  /// In ja, this message translates to:
  /// **'リンクを開けませんでした。'**
  String get markdownLinkOpenFailed;

  /// No description provided for @markdownLinkUnsupported.
  ///
  /// In ja, this message translates to:
  /// **'この種類のリンクには対応していません。'**
  String get markdownLinkUnsupported;

  /// No description provided for @markdownFileUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'このファイルはここではプレビューできません。'**
  String get markdownFileUnavailable;

  /// No description provided for @filePreviewShowSource.
  ///
  /// In ja, this message translates to:
  /// **'ソースを表示'**
  String get filePreviewShowSource;

  /// No description provided for @filePreviewShowPreview.
  ///
  /// In ja, this message translates to:
  /// **'プレビューを表示'**
  String get filePreviewShowPreview;

  /// No description provided for @filePreviewRenderedHtml.
  ///
  /// In ja, this message translates to:
  /// **'HTMLレンダリングプレビュー'**
  String get filePreviewRenderedHtml;

  /// No description provided for @filePreviewMediaUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'このメディアファイルはここでは再生できません。'**
  String get filePreviewMediaUnavailable;

  /// No description provided for @filePreviewMediaLoadFailed.
  ///
  /// In ja, this message translates to:
  /// **'メディアファイルを読み込めませんでした。'**
  String get filePreviewMediaLoadFailed;

  /// No description provided for @filePreviewPlay.
  ///
  /// In ja, this message translates to:
  /// **'再生'**
  String get filePreviewPlay;

  /// No description provided for @filePreviewPause.
  ///
  /// In ja, this message translates to:
  /// **'一時停止'**
  String get filePreviewPause;

  /// No description provided for @filePreviewRewind10.
  ///
  /// In ja, this message translates to:
  /// **'10秒戻る'**
  String get filePreviewRewind10;

  /// No description provided for @filePreviewForward10.
  ///
  /// In ja, this message translates to:
  /// **'10秒進む'**
  String get filePreviewForward10;

  /// No description provided for @filePreviewPlaybackSpeed.
  ///
  /// In ja, this message translates to:
  /// **'再生速度'**
  String get filePreviewPlaybackSpeed;

  /// No description provided for @filePreviewMute.
  ///
  /// In ja, this message translates to:
  /// **'ミュート'**
  String get filePreviewMute;

  /// No description provided for @filePreviewUnmute.
  ///
  /// In ja, this message translates to:
  /// **'ミュート解除'**
  String get filePreviewUnmute;

  /// No description provided for @filePreviewVolume.
  ///
  /// In ja, this message translates to:
  /// **'音量'**
  String get filePreviewVolume;

  /// No description provided for @filePreviewFullscreen.
  ///
  /// In ja, this message translates to:
  /// **'全画面表示'**
  String get filePreviewFullscreen;

  /// No description provided for @filePreviewExitFullscreen.
  ///
  /// In ja, this message translates to:
  /// **'全画面表示を終了'**
  String get filePreviewExitFullscreen;

  /// No description provided for @fileTransferShareOrSave.
  ///
  /// In ja, this message translates to:
  /// **'共有・保存'**
  String get fileTransferShareOrSave;

  /// No description provided for @fileUploadTitle.
  ///
  /// In ja, this message translates to:
  /// **'ファイルをアップロード'**
  String get fileUploadTitle;

  /// No description provided for @fileUploadAction.
  ///
  /// In ja, this message translates to:
  /// **'アップロード'**
  String get fileUploadAction;

  /// No description provided for @fileUploadDestination.
  ///
  /// In ja, this message translates to:
  /// **'保存先'**
  String get fileUploadDestination;

  /// No description provided for @fileUploadConflictLabel.
  ///
  /// In ja, this message translates to:
  /// **'同名ファイルがある場合'**
  String get fileUploadConflictLabel;

  /// No description provided for @fileUploadKeepBoth.
  ///
  /// In ja, this message translates to:
  /// **'両方残す'**
  String get fileUploadKeepBoth;

  /// No description provided for @fileUploadReplace.
  ///
  /// In ja, this message translates to:
  /// **'置き換える'**
  String get fileUploadReplace;

  /// No description provided for @fileUploadSkip.
  ///
  /// In ja, this message translates to:
  /// **'スキップ'**
  String get fileUploadSkip;

  /// No description provided for @fileUploadPreparing.
  ///
  /// In ja, this message translates to:
  /// **'準備中…'**
  String get fileUploadPreparing;

  /// No description provided for @fileUploadUploading.
  ///
  /// In ja, this message translates to:
  /// **'アップロード中…'**
  String get fileUploadUploading;

  /// No description provided for @fileUploadFinalizing.
  ///
  /// In ja, this message translates to:
  /// **'検証中…'**
  String get fileUploadFinalizing;

  /// No description provided for @fileUploadComplete.
  ///
  /// In ja, this message translates to:
  /// **'アップロード完了'**
  String get fileUploadComplete;

  /// No description provided for @fileUploadSkipped.
  ///
  /// In ja, this message translates to:
  /// **'スキップ済み'**
  String get fileUploadSkipped;

  /// No description provided for @fileUploadTooMany.
  ///
  /// In ja, this message translates to:
  /// **'一度にアップロードできるのは20ファイルまでです。'**
  String get fileUploadTooMany;

  /// No description provided for @fileUploadTotalTooLarge.
  ///
  /// In ja, this message translates to:
  /// **'選択したファイルの合計が1 GBの上限を超えています。'**
  String get fileUploadTotalTooLarge;

  /// No description provided for @fileUploadSelectionFailed.
  ///
  /// In ja, this message translates to:
  /// **'選択したファイルを開けませんでした。'**
  String get fileUploadSelectionFailed;

  /// No description provided for @fileUploadFileTooLarge.
  ///
  /// In ja, this message translates to:
  /// **'各ファイルは512 MB以下にしてください。'**
  String get fileUploadFileTooLarge;

  /// No description provided for @fileUploadErrorNotAllowed.
  ///
  /// In ja, this message translates to:
  /// **'現在のフォルダまたはファイル名にはアップロードできません。'**
  String get fileUploadErrorNotAllowed;

  /// No description provided for @fileUploadErrorTooLarge.
  ///
  /// In ja, this message translates to:
  /// **'このファイルはBridgeのアップロード上限を超えています。'**
  String get fileUploadErrorTooLarge;

  /// No description provided for @fileUploadErrorUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'ファイルをアップロードできません。Bridgeを更新または再起動してください。'**
  String get fileUploadErrorUnavailable;

  /// No description provided for @fileUploadErrorBridgeUpdate.
  ///
  /// In ja, this message translates to:
  /// **'ファイルをアップロードするにはBridgeを更新してください。'**
  String get fileUploadErrorBridgeUpdate;

  /// No description provided for @fileUploadErrorFailed.
  ///
  /// In ja, this message translates to:
  /// **'ファイルをアップロードできませんでした。'**
  String get fileUploadErrorFailed;

  /// No description provided for @fileTransferPreparing.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロードを準備中…'**
  String get fileTransferPreparing;

  /// No description provided for @fileTransferDownloading.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロード中…'**
  String get fileTransferDownloading;

  /// No description provided for @fileTransferOpeningShareSheet.
  ///
  /// In ja, this message translates to:
  /// **'共有シートを開いています…'**
  String get fileTransferOpeningShareSheet;

  /// No description provided for @fileTransferErrorNotAllowed.
  ///
  /// In ja, this message translates to:
  /// **'このファイルは許可されたフォルダ外にあるか、アクセスが許可されていません。'**
  String get fileTransferErrorNotAllowed;

  /// No description provided for @fileTransferErrorNotFound.
  ///
  /// In ja, this message translates to:
  /// **'ファイルが見つかりません。'**
  String get fileTransferErrorNotFound;

  /// No description provided for @fileTransferErrorNotFile.
  ///
  /// In ja, this message translates to:
  /// **'通常のファイルのみダウンロードできます。'**
  String get fileTransferErrorNotFile;

  /// No description provided for @fileTransferErrorTooLarge.
  ///
  /// In ja, this message translates to:
  /// **'Bridge のダウンロード上限を超えています。'**
  String get fileTransferErrorTooLarge;

  /// No description provided for @fileTransferErrorUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'ファイルをダウンロードできません。Bridgeを更新または再起動してください。'**
  String get fileTransferErrorUnavailable;

  /// No description provided for @fileTransferErrorBridgeUpdate.
  ///
  /// In ja, this message translates to:
  /// **'ファイルをダウンロードするにはBridgeを更新してください。'**
  String get fileTransferErrorBridgeUpdate;

  /// No description provided for @fileTransferErrorFailed.
  ///
  /// In ja, this message translates to:
  /// **'ファイルをダウンロードできませんでした。'**
  String get fileTransferErrorFailed;

  /// No description provided for @fileTransferErrorShareFailed.
  ///
  /// In ja, this message translates to:
  /// **'システムの共有シートを開けませんでした。'**
  String get fileTransferErrorShareFailed;

  /// No description provided for @copied.
  ///
  /// In ja, this message translates to:
  /// **'コピーしました'**
  String get copied;

  /// No description provided for @copiedToClipboard.
  ///
  /// In ja, this message translates to:
  /// **'クリップボードにコピーしました'**
  String get copiedToClipboard;

  /// No description provided for @lineCopied.
  ///
  /// In ja, this message translates to:
  /// **'行をコピーしました'**
  String get lineCopied;

  /// No description provided for @start.
  ///
  /// In ja, this message translates to:
  /// **'開始'**
  String get start;

  /// No description provided for @stop.
  ///
  /// In ja, this message translates to:
  /// **'停止'**
  String get stop;

  /// No description provided for @send.
  ///
  /// In ja, this message translates to:
  /// **'送信'**
  String get send;

  /// No description provided for @settings.
  ///
  /// In ja, this message translates to:
  /// **'設定'**
  String get settings;

  /// No description provided for @gallery.
  ///
  /// In ja, this message translates to:
  /// **'ギャラリー'**
  String get gallery;

  /// No description provided for @git.
  ///
  /// In ja, this message translates to:
  /// **'Git'**
  String get git;

  /// No description provided for @explorer.
  ///
  /// In ja, this message translates to:
  /// **'Explorer'**
  String get explorer;

  /// No description provided for @gitUnavailableTip.
  ///
  /// In ja, this message translates to:
  /// **'Git未検出 — Git機能は利用できません'**
  String get gitUnavailableTip;

  /// No description provided for @gitUnavailableTitle.
  ///
  /// In ja, this message translates to:
  /// **'Gitを利用できません'**
  String get gitUnavailableTitle;

  /// No description provided for @gitUnavailableHint.
  ///
  /// In ja, this message translates to:
  /// **'このプロジェクトではGit機能を利用できません'**
  String get gitUnavailableHint;

  /// No description provided for @autoModeFallbackDefaultTip.
  ///
  /// In ja, this message translates to:
  /// **'Auto mode はこの環境で使えないため Default に切り替えました'**
  String get autoModeFallbackDefaultTip;

  /// No description provided for @galleryWithCount.
  ///
  /// In ja, this message translates to:
  /// **'ギャラリー ({count})'**
  String galleryWithCount(int count);

  /// No description provided for @disconnect.
  ///
  /// In ja, this message translates to:
  /// **'切断'**
  String get disconnect;

  /// No description provided for @back.
  ///
  /// In ja, this message translates to:
  /// **'戻る'**
  String get back;

  /// No description provided for @next.
  ///
  /// In ja, this message translates to:
  /// **'次へ'**
  String get next;

  /// No description provided for @done.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get done;

  /// No description provided for @skip.
  ///
  /// In ja, this message translates to:
  /// **'スキップ'**
  String get skip;

  /// No description provided for @edit.
  ///
  /// In ja, this message translates to:
  /// **'編集'**
  String get edit;

  /// No description provided for @share.
  ///
  /// In ja, this message translates to:
  /// **'共有'**
  String get share;

  /// No description provided for @all.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get all;

  /// No description provided for @none.
  ///
  /// In ja, this message translates to:
  /// **'なし'**
  String get none;

  /// No description provided for @dismissKeyboard.
  ///
  /// In ja, this message translates to:
  /// **'キーボードを閉じる'**
  String get dismissKeyboard;

  /// No description provided for @serverUnreachable.
  ///
  /// In ja, this message translates to:
  /// **'サーバーに接続できません'**
  String get serverUnreachable;

  /// No description provided for @serverUnreachableBody.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC に到達できません:'**
  String get serverUnreachableBody;

  /// No description provided for @setupSteps.
  ///
  /// In ja, this message translates to:
  /// **'セットアップ手順:'**
  String get setupSteps;

  /// No description provided for @setupStep1Title.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC で Bridge を起動'**
  String get setupStep1Title;

  /// No description provided for @setupStep1Command.
  ///
  /// In ja, this message translates to:
  /// **'npx --yes sozoro-bridge@latest'**
  String get setupStep1Command;

  /// No description provided for @setupStep2Title.
  ///
  /// In ja, this message translates to:
  /// **'常時起動したい場合はサービス登録'**
  String get setupStep2Title;

  /// No description provided for @setupStep2Command.
  ///
  /// In ja, this message translates to:
  /// **'npx --yes sozoro-bridge@1 setup'**
  String get setupStep2Command;

  /// No description provided for @setupNetworkHint.
  ///
  /// In ja, this message translates to:
  /// **'両方のデバイスが同じネットワーク上にあることを確認してください（または Tailscale を使用）。'**
  String get setupNetworkHint;

  /// No description provided for @connectAnyway.
  ///
  /// In ja, this message translates to:
  /// **'接続を続行'**
  String get connectAnyway;

  /// No description provided for @stopSession.
  ///
  /// In ja, this message translates to:
  /// **'セッションを停止'**
  String get stopSession;

  /// No description provided for @stopSessionConfirm.
  ///
  /// In ja, this message translates to:
  /// **'このセッションを停止しますか？ Claude プロセスが終了します。'**
  String get stopSessionConfirm;

  /// No description provided for @startNewWithSameSettings.
  ///
  /// In ja, this message translates to:
  /// **'同じ設定で新規開始'**
  String get startNewWithSameSettings;

  /// No description provided for @copyResumeCommand.
  ///
  /// In ja, this message translates to:
  /// **'再開コマンドをコピー'**
  String get copyResumeCommand;

  /// No description provided for @copyResumeCommandSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'mac / Linuxに引き継ぎ'**
  String get copyResumeCommandSubtitle;

  /// No description provided for @resumeCommandCopied.
  ///
  /// In ja, this message translates to:
  /// **'再開コマンドをコピーしました'**
  String get resumeCommandCopied;

  /// No description provided for @editSettingsThenStart.
  ///
  /// In ja, this message translates to:
  /// **'設定を変更して開始'**
  String get editSettingsThenStart;

  /// No description provided for @serverRequiresApiKey.
  ///
  /// In ja, this message translates to:
  /// **'このサーバーには API キーが必要です'**
  String get serverRequiresApiKey;

  /// No description provided for @bridgeServerUpdated.
  ///
  /// In ja, this message translates to:
  /// **'Bridge Server を更新しました'**
  String get bridgeServerUpdated;

  /// No description provided for @bridgeUpdateStarted.
  ///
  /// In ja, this message translates to:
  /// **'Bridge を更新しています。接続を閉じて Mac / PC の一覧に戻ります。'**
  String get bridgeUpdateStarted;

  /// No description provided for @bridgeUpdateReconnectHint.
  ///
  /// In ja, this message translates to:
  /// **'Bridge を更新しました。Mac / PC の一覧から再接続してください。'**
  String get bridgeUpdateReconnectHint;

  /// No description provided for @failedToUpdateServer.
  ///
  /// In ja, this message translates to:
  /// **'サーバーの更新に失敗しました'**
  String get failedToUpdateServer;

  /// No description provided for @bridgeServerStarted.
  ///
  /// In ja, this message translates to:
  /// **'Bridge Server を起動しました'**
  String get bridgeServerStarted;

  /// No description provided for @failedToStartServer.
  ///
  /// In ja, this message translates to:
  /// **'サーバーの起動に失敗しました'**
  String get failedToStartServer;

  /// No description provided for @bridgeServerStopped.
  ///
  /// In ja, this message translates to:
  /// **'Bridge Server を停止しました'**
  String get bridgeServerStopped;

  /// No description provided for @failedToStopServer.
  ///
  /// In ja, this message translates to:
  /// **'サーバーの停止に失敗しました'**
  String get failedToStopServer;

  /// No description provided for @sshPassword.
  ///
  /// In ja, this message translates to:
  /// **'SSH パスワード'**
  String get sshPassword;

  /// No description provided for @sshPasswordPrompt.
  ///
  /// In ja, this message translates to:
  /// **'{machineName} の SSH パスワードを入力'**
  String sshPasswordPrompt(String machineName);

  /// No description provided for @password.
  ///
  /// In ja, this message translates to:
  /// **'パスワード'**
  String get password;

  /// No description provided for @machineDeviceKindLabel.
  ///
  /// In ja, this message translates to:
  /// **'アイコン'**
  String get machineDeviceKindLabel;

  /// No description provided for @machineDeviceKindLaptop.
  ///
  /// In ja, this message translates to:
  /// **'ノート'**
  String get machineDeviceKindLaptop;

  /// No description provided for @machineDeviceKindDesktop.
  ///
  /// In ja, this message translates to:
  /// **'デスクトップ'**
  String get machineDeviceKindDesktop;

  /// No description provided for @machineDeviceKindServer.
  ///
  /// In ja, this message translates to:
  /// **'サーバー'**
  String get machineDeviceKindServer;

  /// No description provided for @machineEditAddTitle.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC を追加'**
  String get machineEditAddTitle;

  /// No description provided for @machineEditEditTitle.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC を編集'**
  String get machineEditEditTitle;

  /// No description provided for @machineEditDismissKeyboardTooltip.
  ///
  /// In ja, this message translates to:
  /// **'キーボードを閉じる'**
  String get machineEditDismissKeyboardTooltip;

  /// No description provided for @machineEditBasicInfo.
  ///
  /// In ja, this message translates to:
  /// **'基本情報'**
  String get machineEditBasicInfo;

  /// No description provided for @machineEditName.
  ///
  /// In ja, this message translates to:
  /// **'名前'**
  String get machineEditName;

  /// No description provided for @machineEditNameHint.
  ///
  /// In ja, this message translates to:
  /// **'Home Mac'**
  String get machineEditNameHint;

  /// No description provided for @machineEditHostLabel.
  ///
  /// In ja, this message translates to:
  /// **'Host（IP またはホスト名）'**
  String get machineEditHostLabel;

  /// No description provided for @machineEditHostHint.
  ///
  /// In ja, this message translates to:
  /// **'100.64.1.2'**
  String get machineEditHostHint;

  /// No description provided for @machineEditPort.
  ///
  /// In ja, this message translates to:
  /// **'Port'**
  String get machineEditPort;

  /// No description provided for @machineEditBridgePortHint.
  ///
  /// In ja, this message translates to:
  /// **'8765'**
  String get machineEditBridgePortHint;

  /// No description provided for @machineEditApiKey.
  ///
  /// In ja, this message translates to:
  /// **'API Key'**
  String get machineEditApiKey;

  /// No description provided for @machineEditOptional.
  ///
  /// In ja, this message translates to:
  /// **'任意'**
  String get machineEditOptional;

  /// No description provided for @machineEditUseSecureConnection.
  ///
  /// In ja, this message translates to:
  /// **'セキュア接続を使う'**
  String get machineEditUseSecureConnection;

  /// No description provided for @machineEditUseSecureConnectionSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'WSS で接続し、ヘルスチェックに HTTPS を使います'**
  String get machineEditUseSecureConnectionSubtitle;

  /// No description provided for @machineEditConnectionMode.
  ///
  /// In ja, this message translates to:
  /// **'接続方式'**
  String get machineEditConnectionMode;

  /// No description provided for @machineEditConnectionModeAutomatic.
  ///
  /// In ja, this message translates to:
  /// **'自動（推奨）'**
  String get machineEditConnectionModeAutomatic;

  /// No description provided for @machineEditConnectionModeAutomaticSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'認証情報を送らずに確認し、HTTPSを優先して自動接続します'**
  String get machineEditConnectionModeAutomaticSubtitle;

  /// No description provided for @machineEditConnectionModeAutomaticSshSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'SSHトンネル内ではWSを使用し、通信はSSH接続で暗号化されます'**
  String get machineEditConnectionModeAutomaticSshSubtitle;

  /// No description provided for @machineEditConnectionModeSecureOnly.
  ///
  /// In ja, this message translates to:
  /// **'セキュアのみ（WSS）'**
  String get machineEditConnectionModeSecureOnly;

  /// No description provided for @machineEditConnectionModeSecureOnlySubtitle.
  ///
  /// In ja, this message translates to:
  /// **'TLS接続を必須にし、WSへ自動的に切り替えません'**
  String get machineEditConnectionModeSecureOnlySubtitle;

  /// No description provided for @machineEditConnectionModeStandardOnly.
  ///
  /// In ja, this message translates to:
  /// **'標準（WS）'**
  String get machineEditConnectionModeStandardOnly;

  /// No description provided for @machineEditConnectionModeStandardOnlySubtitle.
  ///
  /// In ja, this message translates to:
  /// **'ローカルネットワークまたはTailscaleなどのVPN内で使用してください'**
  String get machineEditConnectionModeStandardOnlySubtitle;

  /// No description provided for @machineErrorBridgeNotFound.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC が見つかりません。Bridge が起動しているか、同じネットワークまたは VPN に接続しているか確認してください'**
  String get machineErrorBridgeNotFound;

  /// No description provided for @machineErrorSecureConnectionUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'セキュア接続を確立できません。TLSの設定を確認するか、意図する場合のみ「標準（WS）」を選択してください'**
  String get machineErrorSecureConnectionUnavailable;

  /// No description provided for @machineAutomaticWsApiKeyWarningTitle.
  ///
  /// In ja, this message translates to:
  /// **'標準接続（WS）が見つかりました'**
  String get machineAutomaticWsApiKeyWarningTitle;

  /// No description provided for @machineAutomaticWsApiKeyWarningBody.
  ///
  /// In ja, this message translates to:
  /// **'この接続先は暗号化されていない WS で見つかりました。API キーは通信の暗号化なしで送信されます。信頼できるローカルネットワークまたは VPN 内の場合のみ続けてください。'**
  String get machineAutomaticWsApiKeyWarningBody;

  /// No description provided for @machineAutomaticWsApiKeyWarningConnect.
  ///
  /// In ja, this message translates to:
  /// **'WSで接続'**
  String get machineAutomaticWsApiKeyWarningConnect;

  /// No description provided for @machineEditSshConfiguration.
  ///
  /// In ja, this message translates to:
  /// **'SSH 設定'**
  String get machineEditSshConfiguration;

  /// No description provided for @machineEditEnableSshRemoteStartup.
  ///
  /// In ja, this message translates to:
  /// **'SSH リモート起動を有効にする'**
  String get machineEditEnableSshRemoteStartup;

  /// No description provided for @machineEditEnableSshRemoteStartupSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'オフライン時に Bridge Server をリモート起動します'**
  String get machineEditEnableSshRemoteStartupSubtitle;

  /// No description provided for @machineEditSshUsername.
  ///
  /// In ja, this message translates to:
  /// **'SSH Username'**
  String get machineEditSshUsername;

  /// No description provided for @machineEditSshUsernameHint.
  ///
  /// In ja, this message translates to:
  /// **'myuser'**
  String get machineEditSshUsernameHint;

  /// No description provided for @machineEditSshPort.
  ///
  /// In ja, this message translates to:
  /// **'SSH Port'**
  String get machineEditSshPort;

  /// No description provided for @machineEditSshPortHint.
  ///
  /// In ja, this message translates to:
  /// **'22'**
  String get machineEditSshPortHint;

  /// No description provided for @machineEditTargetAuthentication.
  ///
  /// In ja, this message translates to:
  /// **'接続先の認証'**
  String get machineEditTargetAuthentication;

  /// No description provided for @machineEditPrivateKey.
  ///
  /// In ja, this message translates to:
  /// **'Private Key'**
  String get machineEditPrivateKey;

  /// No description provided for @machineEditSshPrivateKeyPem.
  ///
  /// In ja, this message translates to:
  /// **'SSH Private Key (PEM)'**
  String get machineEditSshPrivateKeyPem;

  /// No description provided for @machineEditOpenSshPrivateKeyHint.
  ///
  /// In ja, this message translates to:
  /// **'-----BEGIN OPENSSH PRIVATE KEY-----'**
  String get machineEditOpenSshPrivateKeyHint;

  /// No description provided for @machineEditSavedPrivateKeyIndicator.
  ///
  /// In ja, this message translates to:
  /// **'Private Key は保存済みです。新しく入力すると置き換えます。'**
  String get machineEditSavedPrivateKeyIndicator;

  /// No description provided for @machineEditUseSshJumpHost.
  ///
  /// In ja, this message translates to:
  /// **'SSH Jump Host を使う'**
  String get machineEditUseSshJumpHost;

  /// No description provided for @machineEditUseSshJumpHostSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'踏み台または中継 SSH ホスト経由で接続します'**
  String get machineEditUseSshJumpHostSubtitle;

  /// No description provided for @machineEditSshJumpHost.
  ///
  /// In ja, this message translates to:
  /// **'SSH Jump Host'**
  String get machineEditSshJumpHost;

  /// No description provided for @machineEditJumpHost.
  ///
  /// In ja, this message translates to:
  /// **'Jump Host'**
  String get machineEditJumpHost;

  /// No description provided for @machineEditJumpHostHint.
  ///
  /// In ja, this message translates to:
  /// **'bastion.example.com'**
  String get machineEditJumpHostHint;

  /// No description provided for @machineEditJumpPort.
  ///
  /// In ja, this message translates to:
  /// **'Jump Port'**
  String get machineEditJumpPort;

  /// No description provided for @machineEditJumpUsername.
  ///
  /// In ja, this message translates to:
  /// **'Jump Username'**
  String get machineEditJumpUsername;

  /// No description provided for @machineEditJumpUsernameHint.
  ///
  /// In ja, this message translates to:
  /// **'未入力なら SSH Username を使います'**
  String get machineEditJumpUsernameHint;

  /// No description provided for @machineEditJumpHostAuthentication.
  ///
  /// In ja, this message translates to:
  /// **'Jump Host の認証'**
  String get machineEditJumpHostAuthentication;

  /// No description provided for @machineEditJumpHostAuthenticationSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'未入力なら接続先の SSH 認証情報を再利用します'**
  String get machineEditJumpHostAuthenticationSubtitle;

  /// No description provided for @machineEditJumpPassword.
  ///
  /// In ja, this message translates to:
  /// **'Jump Password'**
  String get machineEditJumpPassword;

  /// No description provided for @machineEditSavedJumpHostPasswordIndicator.
  ///
  /// In ja, this message translates to:
  /// **'Jump Host パスワードは保存済みです。新しく入力すると置き換えます。'**
  String get machineEditSavedJumpHostPasswordIndicator;

  /// No description provided for @machineEditJumpPrivateKeyPem.
  ///
  /// In ja, this message translates to:
  /// **'Jump Private Key (PEM)'**
  String get machineEditJumpPrivateKeyPem;

  /// No description provided for @machineEditSavedJumpHostPrivateKeyIndicator.
  ///
  /// In ja, this message translates to:
  /// **'Jump Host Private Key は保存済みです。新しく入力すると置き換えます。'**
  String get machineEditSavedJumpHostPrivateKeyIndicator;

  /// No description provided for @machineEditTesting.
  ///
  /// In ja, this message translates to:
  /// **'テスト中...'**
  String get machineEditTesting;

  /// No description provided for @machineEditTestConnection.
  ///
  /// In ja, this message translates to:
  /// **'接続をテスト'**
  String get machineEditTestConnection;

  /// No description provided for @machineEditConnectionSuccessful.
  ///
  /// In ja, this message translates to:
  /// **'接続に成功しました'**
  String get machineEditConnectionSuccessful;

  /// No description provided for @machineEditFillSshCredentials.
  ///
  /// In ja, this message translates to:
  /// **'SSH 認証情報を入力してください'**
  String get machineEditFillSshCredentials;

  /// No description provided for @machineEditAddAndConnect.
  ///
  /// In ja, this message translates to:
  /// **'追加して接続'**
  String get machineEditAddAndConnect;

  /// No description provided for @deleteMachine.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC を削除'**
  String get deleteMachine;

  /// No description provided for @deleteMachineConfirm.
  ///
  /// In ja, this message translates to:
  /// **'\"{displayName}\" を削除しますか？保存された認証情報もすべて削除されます。'**
  String deleteMachineConfirm(String displayName);

  /// No description provided for @connectToBridgeServer.
  ///
  /// In ja, this message translates to:
  /// **'Mac や PC に接続'**
  String get connectToBridgeServer;

  /// No description provided for @orConnectManually.
  ///
  /// In ja, this message translates to:
  /// **'または手動で接続'**
  String get orConnectManually;

  /// No description provided for @serverUrl.
  ///
  /// In ja, this message translates to:
  /// **'サーバー URL'**
  String get serverUrl;

  /// No description provided for @serverUrlHint.
  ///
  /// In ja, this message translates to:
  /// **'ws://<host-ip>:8765'**
  String get serverUrlHint;

  /// No description provided for @apiKeyOptional.
  ///
  /// In ja, this message translates to:
  /// **'API キー（任意）'**
  String get apiKeyOptional;

  /// No description provided for @apiKeyHint.
  ///
  /// In ja, this message translates to:
  /// **'認証なしの場合は空欄'**
  String get apiKeyHint;

  /// No description provided for @scanQrCode.
  ///
  /// In ja, this message translates to:
  /// **'QR コードをスキャン'**
  String get scanQrCode;

  /// No description provided for @setupGuide.
  ///
  /// In ja, this message translates to:
  /// **'セットアップガイド'**
  String get setupGuide;

  /// No description provided for @showSessions.
  ///
  /// In ja, this message translates to:
  /// **'左ペインを表示'**
  String get showSessions;

  /// No description provided for @hideSessions.
  ///
  /// In ja, this message translates to:
  /// **'左ペインを隠す'**
  String get hideSessions;

  /// No description provided for @workspaceLandingSelectSessionMessage.
  ///
  /// In ja, this message translates to:
  /// **'左ペインでセッションを選択してください。'**
  String get workspaceLandingSelectSessionMessage;

  /// No description provided for @workspaceLandingCreateSessionMessage.
  ///
  /// In ja, this message translates to:
  /// **'左ペインの New からセッションを作成してください。'**
  String get workspaceLandingCreateSessionMessage;

  /// No description provided for @workspaceLandingDisconnectedMessage.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC に接続されていません。左ペインから接続するか、セットアップガイドを開いて設定してください。'**
  String get workspaceLandingDisconnectedMessage;

  /// No description provided for @running.
  ///
  /// In ja, this message translates to:
  /// **'実行中'**
  String get running;

  /// No description provided for @recentSessions.
  ///
  /// In ja, this message translates to:
  /// **'最近のセッション'**
  String get recentSessions;

  /// No description provided for @search.
  ///
  /// In ja, this message translates to:
  /// **'検索'**
  String get search;

  /// No description provided for @searchSessions.
  ///
  /// In ja, this message translates to:
  /// **'セッションを検索...'**
  String get searchSessions;

  /// No description provided for @sessionDisplayModeFirst.
  ///
  /// In ja, this message translates to:
  /// **'先頭'**
  String get sessionDisplayModeFirst;

  /// No description provided for @sessionDisplayModeLast.
  ///
  /// In ja, this message translates to:
  /// **'末尾'**
  String get sessionDisplayModeLast;

  /// No description provided for @sessionDisplayModeSummary.
  ///
  /// In ja, this message translates to:
  /// **'要約'**
  String get sessionDisplayModeSummary;

  /// No description provided for @allAiTools.
  ///
  /// In ja, this message translates to:
  /// **'すべての AI ツール'**
  String get allAiTools;

  /// No description provided for @allProjects.
  ///
  /// In ja, this message translates to:
  /// **'すべてのプロジェクト'**
  String get allProjects;

  /// No description provided for @named.
  ///
  /// In ja, this message translates to:
  /// **'名前付き'**
  String get named;

  /// No description provided for @machines.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC'**
  String get machines;

  /// No description provided for @refreshStatus.
  ///
  /// In ja, this message translates to:
  /// **'状態を更新'**
  String get refreshStatus;

  /// No description provided for @add.
  ///
  /// In ja, this message translates to:
  /// **'追加'**
  String get add;

  /// No description provided for @noSavedMachinesDescription.
  ///
  /// In ja, this message translates to:
  /// **'保存済みの Mac / PC はありません。\n追加すると、すばやく接続したり Bridge をリモート起動したりできます。'**
  String get noSavedMachinesDescription;

  /// No description provided for @readyToStart.
  ///
  /// In ja, this message translates to:
  /// **'準備完了'**
  String get readyToStart;

  /// No description provided for @readyToStartDescription.
  ///
  /// In ja, this message translates to:
  /// **'+ ボタンを押してセッションを作成し、Claude でコーディングを始めましょう。'**
  String get readyToStartDescription;

  /// No description provided for @newSession.
  ///
  /// In ja, this message translates to:
  /// **'新規セッション'**
  String get newSession;

  /// No description provided for @neverConnected.
  ///
  /// In ja, this message translates to:
  /// **'未接続'**
  String get neverConnected;

  /// No description provided for @justNow.
  ///
  /// In ja, this message translates to:
  /// **'たった今'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In ja, this message translates to:
  /// **'{minutes}分前'**
  String minutesAgo(int minutes);

  /// No description provided for @hoursAgo.
  ///
  /// In ja, this message translates to:
  /// **'{hours}時間前'**
  String hoursAgo(int hours);

  /// No description provided for @daysAgo.
  ///
  /// In ja, this message translates to:
  /// **'{days}日前'**
  String daysAgo(int days);

  /// No description provided for @unfavorite.
  ///
  /// In ja, this message translates to:
  /// **'お気に入り解除'**
  String get unfavorite;

  /// No description provided for @favorite.
  ///
  /// In ja, this message translates to:
  /// **'お気に入り'**
  String get favorite;

  /// No description provided for @updateBridge.
  ///
  /// In ja, this message translates to:
  /// **'Bridge を更新'**
  String get updateBridge;

  /// No description provided for @bridgeIsUpToDate.
  ///
  /// In ja, this message translates to:
  /// **'Bridge は最新です'**
  String get bridgeIsUpToDate;

  /// No description provided for @bridgeUpdateAvailable.
  ///
  /// In ja, this message translates to:
  /// **'更新があります'**
  String get bridgeUpdateAvailable;

  /// No description provided for @bridgeUpdateRequiresSetup.
  ///
  /// In ja, this message translates to:
  /// **'SSH と Bridge の自動起動セットアップが必要です'**
  String get bridgeUpdateRequiresSetup;

  /// No description provided for @bridgeVersionUnknown.
  ///
  /// In ja, this message translates to:
  /// **'Bridge のバージョンを確認できません'**
  String get bridgeVersionUnknown;

  /// No description provided for @bridgeVersionCurrentExpected.
  ///
  /// In ja, this message translates to:
  /// **'現在 v{current}、推奨 v{expected}以上'**
  String bridgeVersionCurrentExpected(String current, String expected);

  /// No description provided for @bridgeVersionCurrentLatest.
  ///
  /// In ja, this message translates to:
  /// **'現在 v{current}、最新版 v{latest}'**
  String bridgeVersionCurrentLatest(String current, String latest);

  /// No description provided for @bridgeLatestVersionChecking.
  ///
  /// In ja, this message translates to:
  /// **'Bridge の最新版を確認中...'**
  String get bridgeLatestVersionChecking;

  /// No description provided for @bridgeLatestVersionUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'Bridge の最新版を確認できません'**
  String get bridgeLatestVersionUnavailable;

  /// No description provided for @bridgeLatestVersionRetry.
  ///
  /// In ja, this message translates to:
  /// **'最新版の確認を再試行'**
  String get bridgeLatestVersionRetry;

  /// No description provided for @bridgeUpdateSetupTitle.
  ///
  /// In ja, this message translates to:
  /// **'Bridge 更新の準備'**
  String get bridgeUpdateSetupTitle;

  /// No description provided for @bridgeUpdateSetupDescription.
  ///
  /// In ja, this message translates to:
  /// **'この Mac / PC で Bridge の更新機能を使うには、SSH 接続と Bridge の自動起動セットアップが必要です。'**
  String get bridgeUpdateSetupDescription;

  /// No description provided for @bridgeUpdateSetupEnableSsh.
  ///
  /// In ja, this message translates to:
  /// **'Bridge 接続設定で SSH を有効にします。'**
  String get bridgeUpdateSetupEnableSsh;

  /// No description provided for @bridgeUpdateSetupRunCommand.
  ///
  /// In ja, this message translates to:
  /// **'接続先の Mac / PC でセットアップコマンドを実行しておきます。'**
  String get bridgeUpdateSetupRunCommand;

  /// No description provided for @bridgeUpdateSetupCommand.
  ///
  /// In ja, this message translates to:
  /// **'npx sozoro-bridge@1 setup'**
  String get bridgeUpdateSetupCommand;

  /// No description provided for @bridgeUpdateFromDesktopApp.
  ///
  /// In ja, this message translates to:
  /// **'Mac の Sozoro から再起動すると更新されます'**
  String get bridgeUpdateFromDesktopApp;

  /// No description provided for @bridgeUpdateRestartHere.
  ///
  /// In ja, this message translates to:
  /// **'「このMacのBridge」から再起動すると更新されます'**
  String get bridgeUpdateRestartHere;

  /// No description provided for @bridgeUpdateVersionRestartHint.
  ///
  /// In ja, this message translates to:
  /// **'v{current} → v{target}（再起動で更新）'**
  String bridgeUpdateVersionRestartHint(String current, String target);

  /// No description provided for @bridgeUpdateVersionManualRestartHint.
  ///
  /// In ja, this message translates to:
  /// **'v{current} → v{target}（手動で再起動すると更新されます）'**
  String bridgeUpdateVersionManualRestartHint(String current, String target);

  /// No description provided for @bridgeUpdateShortRestartHint.
  ///
  /// In ja, this message translates to:
  /// **'v{version} あり・再起動で更新'**
  String bridgeUpdateShortRestartHint(String version);

  /// No description provided for @bridgeUpdateDesktopTitle.
  ///
  /// In ja, this message translates to:
  /// **'デスクトップ版から更新'**
  String get bridgeUpdateDesktopTitle;

  /// No description provided for @bridgeUpdateDesktopDescription.
  ///
  /// In ja, this message translates to:
  /// **'この Bridge は Mac の Sozoro が起動しています。そちらで再起動すると最新版になります。'**
  String get bridgeUpdateDesktopDescription;

  /// No description provided for @bridgeUpdateDesktopStepOpen.
  ///
  /// In ja, this message translates to:
  /// **'Bridge が動いている Mac で Sozoro を開きます。'**
  String get bridgeUpdateDesktopStepOpen;

  /// No description provided for @bridgeUpdateDesktopStepRestart.
  ///
  /// In ja, this message translates to:
  /// **'設定の「このMacのBridge」を開き、「再起動」を押します。'**
  String get bridgeUpdateDesktopStepRestart;

  /// No description provided for @bridgeUpdateDesktopNoSetup.
  ///
  /// In ja, this message translates to:
  /// **'この Bridge ではセットアップコマンドを実行しないでください。同じポートで Bridge がもう1つ起動します。'**
  String get bridgeUpdateDesktopNoSetup;

  /// No description provided for @bridgeUpdateSetupDesktopNote.
  ///
  /// In ja, this message translates to:
  /// **'Mac の Sozoro（デスクトップ版）で Bridge を起動している場合、この準備は不要です。セットアップコマンドは実行せず、Mac のアプリの「このMacのBridge」から再起動すると更新されます。'**
  String get bridgeUpdateSetupDesktopNote;

  /// No description provided for @stopServer.
  ///
  /// In ja, this message translates to:
  /// **'サーバーを停止'**
  String get stopServer;

  /// No description provided for @update.
  ///
  /// In ja, this message translates to:
  /// **'更新'**
  String get update;

  /// No description provided for @download.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロード'**
  String get download;

  /// No description provided for @appUpdateAvailable.
  ///
  /// In ja, this message translates to:
  /// **'v{version} が利用可能です'**
  String appUpdateAvailable(String version);

  /// No description provided for @macosNativeAppBannerTitle.
  ///
  /// In ja, this message translates to:
  /// **'macOS ネイティブ版をおすすめします'**
  String get macosNativeAppBannerTitle;

  /// No description provided for @macosNativeAppBannerSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'Mac では、macOS に最適化された Sozoro ネイティブ版を sozoro.k9i.app/mac からダウンロードできます。'**
  String get macosNativeAppBannerSubtitle;

  /// No description provided for @openGitHubReleases.
  ///
  /// In ja, this message translates to:
  /// **'GitHub Releases を開く'**
  String get openGitHubReleases;

  /// No description provided for @macosNativeAppSettingsTitle.
  ///
  /// In ja, this message translates to:
  /// **'macOS ネイティブ版'**
  String get macosNativeAppSettingsTitle;

  /// No description provided for @macosNativeAppSettingsSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'macOS に最適化されているため、Mac ではネイティブ版がおすすめです。'**
  String get macosNativeAppSettingsSubtitle;

  /// No description provided for @supportBannerTitle.
  ///
  /// In ja, this message translates to:
  /// **'Sozoroが役に立っていたら'**
  String get supportBannerTitle;

  /// No description provided for @supportBannerSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'サポートで継続開発を後押しできます'**
  String get supportBannerSubtitle;

  /// No description provided for @supportBannerAction.
  ///
  /// In ja, this message translates to:
  /// **'サポートを見る'**
  String get supportBannerAction;

  /// No description provided for @offline.
  ///
  /// In ja, this message translates to:
  /// **'オフライン'**
  String get offline;

  /// No description provided for @unreachable.
  ///
  /// In ja, this message translates to:
  /// **'接続不可'**
  String get unreachable;

  /// No description provided for @checking.
  ///
  /// In ja, this message translates to:
  /// **'確認中...'**
  String get checking;

  /// No description provided for @recentProjects.
  ///
  /// In ja, this message translates to:
  /// **'最近のプロジェクト'**
  String get recentProjects;

  /// No description provided for @orEnterPath.
  ///
  /// In ja, this message translates to:
  /// **'またはパスを入力'**
  String get orEnterPath;

  /// No description provided for @projectPath.
  ///
  /// In ja, this message translates to:
  /// **'プロジェクトパス'**
  String get projectPath;

  /// No description provided for @projectPathHint.
  ///
  /// In ja, this message translates to:
  /// **'/path/to/your/project'**
  String get projectPathHint;

  /// No description provided for @permission.
  ///
  /// In ja, this message translates to:
  /// **'パーミッション'**
  String get permission;

  /// No description provided for @approval.
  ///
  /// In ja, this message translates to:
  /// **'承認'**
  String get approval;

  /// No description provided for @restart.
  ///
  /// In ja, this message translates to:
  /// **'再起動'**
  String get restart;

  /// No description provided for @worktree.
  ///
  /// In ja, this message translates to:
  /// **'Worktree'**
  String get worktree;

  /// No description provided for @advanced.
  ///
  /// In ja, this message translates to:
  /// **'詳細設定'**
  String get advanced;

  /// No description provided for @modelOptional.
  ///
  /// In ja, this message translates to:
  /// **'モデル（任意）'**
  String get modelOptional;

  /// No description provided for @effort.
  ///
  /// In ja, this message translates to:
  /// **'Effort'**
  String get effort;

  /// No description provided for @defaultLabel.
  ///
  /// In ja, this message translates to:
  /// **'デフォルト'**
  String get defaultLabel;

  /// No description provided for @codexProfilePrecedenceNote.
  ///
  /// In ja, this message translates to:
  /// **'Profile で同じ設定を指定している場合は、以下の項目より Profile の設定が優先されます。'**
  String get codexProfilePrecedenceNote;

  /// No description provided for @maxTurns.
  ///
  /// In ja, this message translates to:
  /// **'Max Turns'**
  String get maxTurns;

  /// No description provided for @maxTurnsHint.
  ///
  /// In ja, this message translates to:
  /// **'例: 8'**
  String get maxTurnsHint;

  /// No description provided for @maxTurnsError.
  ///
  /// In ja, this message translates to:
  /// **'1以上の整数を入力してください'**
  String get maxTurnsError;

  /// No description provided for @maxBudgetUsd.
  ///
  /// In ja, this message translates to:
  /// **'最大予算 (USD)'**
  String get maxBudgetUsd;

  /// No description provided for @maxBudgetHint.
  ///
  /// In ja, this message translates to:
  /// **'例: 1.00'**
  String get maxBudgetHint;

  /// No description provided for @maxBudgetError.
  ///
  /// In ja, this message translates to:
  /// **'0以上の数値を入力してください'**
  String get maxBudgetError;

  /// No description provided for @fallbackModel.
  ///
  /// In ja, this message translates to:
  /// **'フォールバックモデル'**
  String get fallbackModel;

  /// No description provided for @forkSessionOnResume.
  ///
  /// In ja, this message translates to:
  /// **'再開時にセッションを分岐'**
  String get forkSessionOnResume;

  /// No description provided for @persistSessionHistory.
  ///
  /// In ja, this message translates to:
  /// **'セッション履歴を保持'**
  String get persistSessionHistory;

  /// No description provided for @model.
  ///
  /// In ja, this message translates to:
  /// **'モデル'**
  String get model;

  /// No description provided for @sandbox.
  ///
  /// In ja, this message translates to:
  /// **'Sandbox'**
  String get sandbox;

  /// No description provided for @reasoning.
  ///
  /// In ja, this message translates to:
  /// **'Reasoning'**
  String get reasoning;

  /// No description provided for @webSearch.
  ///
  /// In ja, this message translates to:
  /// **'Web Search'**
  String get webSearch;

  /// No description provided for @networkAccess.
  ///
  /// In ja, this message translates to:
  /// **'ネットワークアクセス'**
  String get networkAccess;

  /// No description provided for @additionalWritableRootsTitle.
  ///
  /// In ja, this message translates to:
  /// **'追加で利用できるフォルダ'**
  String get additionalWritableRootsTitle;

  /// No description provided for @additionalWritableRootsDescription.
  ///
  /// In ja, this message translates to:
  /// **'このセッションでは、Codex の config.toml の writable_roots に加えて有効になります。'**
  String get additionalWritableRootsDescription;

  /// No description provided for @additionalWritableRootsTooltip.
  ///
  /// In ja, this message translates to:
  /// **'選択中のプロジェクトに加えて、別プロジェクトのファイルも読み書きしたいときに使います。'**
  String get additionalWritableRootsTooltip;

  /// No description provided for @additionalWritableRootsSuggestions.
  ///
  /// In ja, this message translates to:
  /// **'最近のプロジェクト'**
  String get additionalWritableRootsSuggestions;

  /// No description provided for @addDirectory.
  ///
  /// In ja, this message translates to:
  /// **'フォルダを追加'**
  String get addDirectory;

  /// No description provided for @directoryPath.
  ///
  /// In ja, this message translates to:
  /// **'フォルダのパス'**
  String get directoryPath;

  /// No description provided for @directoryPathOutsideAllowedRoots.
  ///
  /// In ja, this message translates to:
  /// **'許可されたフォルダの外側のパスです'**
  String get directoryPathOutsideAllowedRoots;

  /// No description provided for @browseDirectory.
  ///
  /// In ja, this message translates to:
  /// **'フォルダを参照'**
  String get browseDirectory;

  /// No description provided for @selectDirectory.
  ///
  /// In ja, this message translates to:
  /// **'選択'**
  String get selectDirectory;

  /// No description provided for @noSubdirectories.
  ///
  /// In ja, this message translates to:
  /// **'サブフォルダはありません'**
  String get noSubdirectories;

  /// No description provided for @directoryBrowserRoots.
  ///
  /// In ja, this message translates to:
  /// **'許可されたフォルダ'**
  String get directoryBrowserRoots;

  /// No description provided for @directoryBrowserFilterHint.
  ///
  /// In ja, this message translates to:
  /// **'フォルダ名で絞り込み'**
  String get directoryBrowserFilterHint;

  /// No description provided for @directoryBrowserNoMatches.
  ///
  /// In ja, this message translates to:
  /// **'一致するフォルダはありません'**
  String get directoryBrowserNoMatches;

  /// No description provided for @directoryBrowserBridgeUpdateRequired.
  ///
  /// In ja, this message translates to:
  /// **'この機能には新しい Bridge Server が必要です。Bridge を更新して、もう一度お試しください。'**
  String get directoryBrowserBridgeUpdateRequired;

  /// No description provided for @worktreeNew.
  ///
  /// In ja, this message translates to:
  /// **'新規'**
  String get worktreeNew;

  /// No description provided for @worktreeExisting.
  ///
  /// In ja, this message translates to:
  /// **'既存 ({count})'**
  String worktreeExisting(int count);

  /// No description provided for @branchOptional.
  ///
  /// In ja, this message translates to:
  /// **'ブランチ（任意）'**
  String get branchOptional;

  /// No description provided for @branchHint.
  ///
  /// In ja, this message translates to:
  /// **'feature/...'**
  String get branchHint;

  /// No description provided for @noExistingWorktrees.
  ///
  /// In ja, this message translates to:
  /// **'既存の worktree はありません'**
  String get noExistingWorktrees;

  /// No description provided for @planApprovalSummary.
  ///
  /// In ja, this message translates to:
  /// **'上のプランを確認して、承認するか計画を続けてください'**
  String get planApprovalSummary;

  /// No description provided for @planApprovalSummaryCard.
  ///
  /// In ja, this message translates to:
  /// **'プランを確認して、承認するか計画を続けてください'**
  String get planApprovalSummaryCard;

  /// No description provided for @toolApprovalSummary.
  ///
  /// In ja, this message translates to:
  /// **'ツール実行には承認が必要です'**
  String get toolApprovalSummary;

  /// No description provided for @planApproval.
  ///
  /// In ja, this message translates to:
  /// **'プラン承認'**
  String get planApproval;

  /// No description provided for @approvalRequired.
  ///
  /// In ja, this message translates to:
  /// **'承認が必要'**
  String get approvalRequired;

  /// No description provided for @approvalStatusPending.
  ///
  /// In ja, this message translates to:
  /// **'承認待ち'**
  String get approvalStatusPending;

  /// No description provided for @approvalStatusApproved.
  ///
  /// In ja, this message translates to:
  /// **'承認済み'**
  String get approvalStatusApproved;

  /// No description provided for @approvalStatusApprovedForSession.
  ///
  /// In ja, this message translates to:
  /// **'セッション中承認済み'**
  String get approvalStatusApprovedForSession;

  /// No description provided for @approvalStatusRejected.
  ///
  /// In ja, this message translates to:
  /// **'拒否済み'**
  String get approvalStatusRejected;

  /// No description provided for @approvalStatusResolved.
  ///
  /// In ja, this message translates to:
  /// **'解決済み'**
  String get approvalStatusResolved;

  /// No description provided for @viewEditPlan.
  ///
  /// In ja, this message translates to:
  /// **'プランを表示'**
  String get viewEditPlan;

  /// No description provided for @keepPlanning.
  ///
  /// In ja, this message translates to:
  /// **'計画を続ける'**
  String get keepPlanning;

  /// No description provided for @keepPlanningHint.
  ///
  /// In ja, this message translates to:
  /// **'変更点を入力...'**
  String get keepPlanningHint;

  /// No description provided for @sendFeedbackKeepPlanning.
  ///
  /// In ja, this message translates to:
  /// **'フィードバックを送信して計画を続ける'**
  String get sendFeedbackKeepPlanning;

  /// No description provided for @acceptAndClear.
  ///
  /// In ja, this message translates to:
  /// **'承認 & クリア'**
  String get acceptAndClear;

  /// No description provided for @acceptPlan.
  ///
  /// In ja, this message translates to:
  /// **'プラン承認'**
  String get acceptPlan;

  /// No description provided for @continuePlanning.
  ///
  /// In ja, this message translates to:
  /// **'計画を続ける'**
  String get continuePlanning;

  /// No description provided for @reject.
  ///
  /// In ja, this message translates to:
  /// **'拒否'**
  String get reject;

  /// No description provided for @approve.
  ///
  /// In ja, this message translates to:
  /// **'承認'**
  String get approve;

  /// No description provided for @always.
  ///
  /// In ja, this message translates to:
  /// **'常に許可'**
  String get always;

  /// No description provided for @approveOnce.
  ///
  /// In ja, this message translates to:
  /// **'今回だけ許可'**
  String get approveOnce;

  /// No description provided for @approveForSession.
  ///
  /// In ja, this message translates to:
  /// **'このセッション中は許可'**
  String get approveForSession;

  /// No description provided for @approveAlways.
  ///
  /// In ja, this message translates to:
  /// **'常に許可'**
  String get approveAlways;

  /// No description provided for @approveAlwaysSub.
  ///
  /// In ja, this message translates to:
  /// **''**
  String get approveAlwaysSub;

  /// No description provided for @approveSessionMain.
  ///
  /// In ja, this message translates to:
  /// **'セッション中許可'**
  String get approveSessionMain;

  /// No description provided for @approveSessionSub.
  ///
  /// In ja, this message translates to:
  /// **''**
  String get approveSessionSub;

  /// No description provided for @permissionDefaultDescription.
  ///
  /// In ja, this message translates to:
  /// **'標準の承認フローです'**
  String get permissionDefaultDescription;

  /// No description provided for @permissionAutoDescription.
  ///
  /// In ja, this message translates to:
  /// **'Claude が安全チェック付きで承認を自動処理します'**
  String get permissionAutoDescription;

  /// No description provided for @permissionAutoDescriptionAntigravity.
  ///
  /// In ja, this message translates to:
  /// **'Antigravity が承認の要否を自動で判断します'**
  String get permissionAutoDescriptionAntigravity;

  /// No description provided for @antigravityModelAfterStartNote.
  ///
  /// In ja, this message translates to:
  /// **'モデルはセッション開始後に切り替えられます。'**
  String get antigravityModelAfterStartNote;

  /// No description provided for @antigravityUsagePlanNote.
  ///
  /// In ja, this message translates to:
  /// **'プランの残量は Antigravity 側で確認してください。コンテキスト使用量は各セッションに表示されます。'**
  String get antigravityUsagePlanNote;

  /// No description provided for @antigravityUsageRefreshHint.
  ///
  /// In ja, this message translates to:
  /// **'更新ボタンを押すと、プランの残量（5時間・週）を取得します。'**
  String get antigravityUsageRefreshHint;

  /// No description provided for @antigravityUsageApiKeyNote.
  ///
  /// In ja, this message translates to:
  /// **'APIキーでの利用にはプランの枠がありません。コンテキスト使用量は各セッションに表示されます。'**
  String get antigravityUsageApiKeyNote;

  /// No description provided for @showAntigravityTabSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'接続先の Mac / PC に Antigravity CLI（agy）があるときだけ表示されます'**
  String get showAntigravityTabSubtitle;

  /// No description provided for @permissionAcceptEditsDescription.
  ///
  /// In ja, this message translates to:
  /// **'ファイル編集を自動で承認します'**
  String get permissionAcceptEditsDescription;

  /// No description provided for @permissionPlanDescription.
  ///
  /// In ja, this message translates to:
  /// **'変更を実行する前に分析と計画を行います'**
  String get permissionPlanDescription;

  /// No description provided for @permissionBypassDescription.
  ///
  /// In ja, this message translates to:
  /// **'ほとんどの承認確認なしで実行します'**
  String get permissionBypassDescription;

  /// No description provided for @executionDefaultDescription.
  ///
  /// In ja, this message translates to:
  /// **'標準の承認フローです'**
  String get executionDefaultDescription;

  /// No description provided for @executionAcceptEditsDescription.
  ///
  /// In ja, this message translates to:
  /// **'ファイル編集を自動で承認します'**
  String get executionAcceptEditsDescription;

  /// No description provided for @executionFullAccessDescription.
  ///
  /// In ja, this message translates to:
  /// **'ほとんどの承認確認なしで実行します'**
  String get executionFullAccessDescription;

  /// No description provided for @codexPlanModeDescription.
  ///
  /// In ja, this message translates to:
  /// **'先にプランを作成し、承認後に実行を開始します'**
  String get codexPlanModeDescription;

  /// No description provided for @sandboxRestrictedDescription.
  ///
  /// In ja, this message translates to:
  /// **'制限された環境でコマンドを実行します'**
  String get sandboxRestrictedDescription;

  /// No description provided for @sandboxNativeDescription.
  ///
  /// In ja, this message translates to:
  /// **'ネイティブ環境でコマンドを実行します'**
  String get sandboxNativeDescription;

  /// No description provided for @sandboxNativeCautionDescription.
  ///
  /// In ja, this message translates to:
  /// **'ネイティブ環境でコマンドを実行します（注意）'**
  String get sandboxNativeCautionDescription;

  /// No description provided for @sheetSubtitleApproval.
  ///
  /// In ja, this message translates to:
  /// **'どの操作に承認が必要かを制御します'**
  String get sheetSubtitleApproval;

  /// No description provided for @sheetSubtitleSandboxCodex.
  ///
  /// In ja, this message translates to:
  /// **'Codex は安全のためデフォルトで Sandbox が有効です。無効にするとシステムへのフルアクセスが可能になります。'**
  String get sheetSubtitleSandboxCodex;

  /// No description provided for @sheetSubtitleSandboxClaude.
  ///
  /// In ja, this message translates to:
  /// **'Claude はデフォルトでネイティブ実行です。Sandbox を有効にするとアクセスが制限されます。'**
  String get sheetSubtitleSandboxClaude;

  /// No description provided for @sheetSubtitleModel.
  ///
  /// In ja, this message translates to:
  /// **'モデルによって速度・能力・コストが異なります。'**
  String get sheetSubtitleModel;

  /// No description provided for @sheetSubtitleEffort.
  ///
  /// In ja, this message translates to:
  /// **'高い Effort はより丁寧な分析を行いますが、時間とコストが増えます。'**
  String get sheetSubtitleEffort;

  /// No description provided for @claudeEffortLowDesc.
  ///
  /// In ja, this message translates to:
  /// **'高速な応答、分析は少なめ'**
  String get claudeEffortLowDesc;

  /// No description provided for @claudeEffortMediumDesc.
  ///
  /// In ja, this message translates to:
  /// **'速度と品質のバランス'**
  String get claudeEffortMediumDesc;

  /// No description provided for @claudeEffortHighDesc.
  ///
  /// In ja, this message translates to:
  /// **'より丁寧な分析'**
  String get claudeEffortHighDesc;

  /// No description provided for @claudeEffortXHighDesc.
  ///
  /// In ja, this message translates to:
  /// **'複雑な作業向けの拡張推論'**
  String get claudeEffortXHighDesc;

  /// No description provided for @claudeEffortMaxDesc.
  ///
  /// In ja, this message translates to:
  /// **'最も丁寧、最も遅い'**
  String get claudeEffortMaxDesc;

  /// No description provided for @claudeUltracodeDesc.
  ///
  /// In ja, this message translates to:
  /// **'すべてのタスクをマルチエージェントのワークフローで進める。トークン消費が大幅に増える'**
  String get claudeUltracodeDesc;

  /// No description provided for @claudeUltracodeOn.
  ///
  /// In ja, this message translates to:
  /// **'オン'**
  String get claudeUltracodeOn;

  /// No description provided for @claudeUltracodeOff.
  ///
  /// In ja, this message translates to:
  /// **'オフ'**
  String get claudeUltracodeOff;

  /// No description provided for @reasoningEffortNoneDesc.
  ///
  /// In ja, this message translates to:
  /// **'推論なし'**
  String get reasoningEffortNoneDesc;

  /// No description provided for @reasoningEffortMinimalDesc.
  ///
  /// In ja, this message translates to:
  /// **'最速、分析は最小限'**
  String get reasoningEffortMinimalDesc;

  /// No description provided for @reasoningEffortLowDesc.
  ///
  /// In ja, this message translates to:
  /// **'高速な応答、分析は少なめ'**
  String get reasoningEffortLowDesc;

  /// No description provided for @reasoningEffortMediumDesc.
  ///
  /// In ja, this message translates to:
  /// **'速度と品質のバランス'**
  String get reasoningEffortMediumDesc;

  /// No description provided for @reasoningEffortHighDesc.
  ///
  /// In ja, this message translates to:
  /// **'より丁寧な分析'**
  String get reasoningEffortHighDesc;

  /// No description provided for @reasoningEffortXhighDesc.
  ///
  /// In ja, this message translates to:
  /// **'最も丁寧、最も遅い'**
  String get reasoningEffortXhighDesc;

  /// No description provided for @reasoningEffortMaxDesc.
  ///
  /// In ja, this message translates to:
  /// **'最も難しい問題向けの最大推論'**
  String get reasoningEffortMaxDesc;

  /// No description provided for @reasoningEffortUltraDesc.
  ///
  /// In ja, this message translates to:
  /// **'最大推論と自動タスク委譲'**
  String get reasoningEffortUltraDesc;

  /// No description provided for @reasoningEffortModelSpecificDesc.
  ///
  /// In ja, this message translates to:
  /// **'モデル固有の推論レベル'**
  String get reasoningEffortModelSpecificDesc;

  /// No description provided for @changePermissionModeTitle.
  ///
  /// In ja, this message translates to:
  /// **'Permission Mode を変更'**
  String get changePermissionModeTitle;

  /// No description provided for @changePermissionModeBody.
  ///
  /// In ja, this message translates to:
  /// **'{mode} に切り替えるとセッションが再起動します。会話は保持されます。'**
  String changePermissionModeBody(String mode);

  /// No description provided for @changeExecutionModeTitle.
  ///
  /// In ja, this message translates to:
  /// **'Execution Mode を変更'**
  String get changeExecutionModeTitle;

  /// No description provided for @changeExecutionModeBody.
  ///
  /// In ja, this message translates to:
  /// **'{mode} に切り替えるとセッションが再起動します。会話は保持されます。'**
  String changeExecutionModeBody(String mode);

  /// No description provided for @changeApprovalPolicyTitle.
  ///
  /// In ja, this message translates to:
  /// **'Approval Policy を変更'**
  String get changeApprovalPolicyTitle;

  /// No description provided for @changeApprovalPolicyBody.
  ///
  /// In ja, this message translates to:
  /// **'{mode} に切り替えるとセッションが再起動します。会話は保持されます。'**
  String changeApprovalPolicyBody(String mode);

  /// No description provided for @codexApprovalUntrustedDescription.
  ///
  /// In ja, this message translates to:
  /// **'trusted コマンドだけ自動実行し、それ以外は確認します'**
  String get codexApprovalUntrustedDescription;

  /// No description provided for @codexApprovalOnRequestDescription.
  ///
  /// In ja, this message translates to:
  /// **'必要だと判断した操作だけ確認します'**
  String get codexApprovalOnRequestDescription;

  /// No description provided for @codexApprovalOnFailureDescription.
  ///
  /// In ja, this message translates to:
  /// **'通常は確認せず実行し、失敗時だけ追加権限を確認します（非推奨）'**
  String get codexApprovalOnFailureDescription;

  /// No description provided for @codexApprovalNeverDescription.
  ///
  /// In ja, this message translates to:
  /// **'確認せず実行し、失敗時も承認を求めません'**
  String get codexApprovalNeverDescription;

  /// No description provided for @codexAutoReview.
  ///
  /// In ja, this message translates to:
  /// **'自動レビュー'**
  String get codexAutoReview;

  /// No description provided for @codexAutoReviewDescription.
  ///
  /// In ja, this message translates to:
  /// **'承認リクエストを Codex が自動レビューします'**
  String get codexAutoReviewDescription;

  /// No description provided for @codexAutoReviewDisabledByPolicy.
  ///
  /// In ja, this message translates to:
  /// **'組織の Browser Use ポリシーにより無効です'**
  String get codexAutoReviewDisabledByPolicy;

  /// No description provided for @codexAutoReviewUnavailableDescription.
  ///
  /// In ja, this message translates to:
  /// **'Never Ask では承認リクエストが発生しないため利用できません'**
  String get codexAutoReviewUnavailableDescription;

  /// No description provided for @guardianApprovalTitle.
  ///
  /// In ja, this message translates to:
  /// **'自動レビューで承認'**
  String get guardianApprovalTitle;

  /// No description provided for @guardianApprovalMediumRisk.
  ///
  /// In ja, this message translates to:
  /// **'中リスク'**
  String get guardianApprovalMediumRisk;

  /// No description provided for @guardianApprovalHighRisk.
  ///
  /// In ja, this message translates to:
  /// **'高リスク'**
  String get guardianApprovalHighRisk;

  /// No description provided for @guardianApprovalDetails.
  ///
  /// In ja, this message translates to:
  /// **'詳細'**
  String get guardianApprovalDetails;

  /// No description provided for @guardianApprovalHideDetails.
  ///
  /// In ja, this message translates to:
  /// **'詳細を閉じる'**
  String get guardianApprovalHideDetails;

  /// No description provided for @guardianApprovalAuthorization.
  ///
  /// In ja, this message translates to:
  /// **'承認レベル: {authorization}'**
  String guardianApprovalAuthorization(String authorization);

  /// No description provided for @enablePlanModeTitle.
  ///
  /// In ja, this message translates to:
  /// **'Plan Mode を有効化'**
  String get enablePlanModeTitle;

  /// No description provided for @disablePlanModeTitle.
  ///
  /// In ja, this message translates to:
  /// **'Plan Mode を無効化'**
  String get disablePlanModeTitle;

  /// No description provided for @enablePlanModeBody.
  ///
  /// In ja, this message translates to:
  /// **'Plan Mode を有効化するとセッションが再起動します。会話は保持されます。'**
  String get enablePlanModeBody;

  /// No description provided for @disablePlanModeBody.
  ///
  /// In ja, this message translates to:
  /// **'Plan Mode を無効化するとセッションが再起動します。会話は保持されます。'**
  String get disablePlanModeBody;

  /// No description provided for @changeSandboxModeTitle.
  ///
  /// In ja, this message translates to:
  /// **'Sandbox Mode を変更'**
  String get changeSandboxModeTitle;

  /// No description provided for @changeSandboxModeBody.
  ///
  /// In ja, this message translates to:
  /// **'{mode} に切り替えるとセッションが再起動します。会話は保持されます。'**
  String changeSandboxModeBody(String mode);

  /// No description provided for @messagePlaceholder.
  ///
  /// In ja, this message translates to:
  /// **'Claude にメッセージ...'**
  String get messagePlaceholder;

  /// No description provided for @codexMessagePlaceholder.
  ///
  /// In ja, this message translates to:
  /// **'Codex にメッセージ...'**
  String get codexMessagePlaceholder;

  /// No description provided for @antigravityMessagePlaceholder.
  ///
  /// In ja, this message translates to:
  /// **'Antigravity にメッセージ...'**
  String get antigravityMessagePlaceholder;

  /// No description provided for @queuedInputForReconnect.
  ///
  /// In ja, this message translates to:
  /// **'再接続待ちキュー'**
  String get queuedInputForReconnect;

  /// No description provided for @queuedInputPendingDelivery.
  ///
  /// In ja, this message translates to:
  /// **'送信確認中'**
  String get queuedInputPendingDelivery;

  /// No description provided for @queuedInputWaitingForUsageLimit.
  ///
  /// In ja, this message translates to:
  /// **'利用上限の解除待ち · 解除時刻を確認中'**
  String get queuedInputWaitingForUsageLimit;

  /// No description provided for @queuedInputForUsageLimit.
  ///
  /// In ja, this message translates to:
  /// **'利用上限の解除待ち · {time} に送信予定'**
  String queuedInputForUsageLimit(String time);

  /// No description provided for @queuedInputForNextTurn.
  ///
  /// In ja, this message translates to:
  /// **'次のターンに送信予定'**
  String get queuedInputForNextTurn;

  /// No description provided for @sessionCardQueuedInput.
  ///
  /// In ja, this message translates to:
  /// **'キュー中'**
  String get sessionCardQueuedInput;

  /// No description provided for @queuedInputImageCount.
  ///
  /// In ja, this message translates to:
  /// **'{count, plural, other{画像{count}枚}}'**
  String queuedInputImageCount(int count);

  /// No description provided for @tooltipSteerQueuedMessage.
  ///
  /// In ja, this message translates to:
  /// **'キュー中のメッセージを指示として送信'**
  String get tooltipSteerQueuedMessage;

  /// No description provided for @tooltipMoveQueuedMessageToInput.
  ///
  /// In ja, this message translates to:
  /// **'キュー中のメッセージを入力欄へ移動'**
  String get tooltipMoveQueuedMessageToInput;

  /// No description provided for @tooltipCancelQueuedMessage.
  ///
  /// In ja, this message translates to:
  /// **'キュー中のメッセージをキャンセル'**
  String get tooltipCancelQueuedMessage;

  /// No description provided for @reconnecting.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC との接続が一時的に切れました。自動で再接続しています...'**
  String get reconnecting;

  /// No description provided for @reconnectingQueuedMessages.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC との接続が一時的に切れました。自動で再接続しています。待機中のメッセージは保持されています。'**
  String get reconnectingQueuedMessages;

  /// No description provided for @disconnectedMessagesQueued.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC に接続できません。操作はこの端末に保存され、再接続後に送信されます。'**
  String get disconnectedMessagesQueued;

  /// No description provided for @sessionQueuedForReconnect.
  ///
  /// In ja, this message translates to:
  /// **'セッションを再接続待ちキューに追加しました'**
  String get sessionQueuedForReconnect;

  /// No description provided for @resumeAlreadyQueued.
  ///
  /// In ja, this message translates to:
  /// **'再開はすでにキューに入っています'**
  String get resumeAlreadyQueued;

  /// No description provided for @resumeQueuedForReconnect.
  ///
  /// In ja, this message translates to:
  /// **'再開を再接続待ちキューに追加しました'**
  String get resumeQueuedForReconnect;

  /// No description provided for @pendingActionWillCreateOnReconnect.
  ///
  /// In ja, this message translates to:
  /// **'再接続後に作成します'**
  String get pendingActionWillCreateOnReconnect;

  /// No description provided for @pendingActionWillResumeOnReconnect.
  ///
  /// In ja, this message translates to:
  /// **'再接続後に再開します'**
  String get pendingActionWillResumeOnReconnect;

  /// No description provided for @pendingActionStatus.
  ///
  /// In ja, this message translates to:
  /// **'待機中'**
  String get pendingActionStatus;

  /// No description provided for @pendingActionProcessingStatus.
  ///
  /// In ja, this message translates to:
  /// **'復元中'**
  String get pendingActionProcessingStatus;

  /// No description provided for @pendingActionProcessingStartStatus.
  ///
  /// In ja, this message translates to:
  /// **'準備中'**
  String get pendingActionProcessingStartStatus;

  /// No description provided for @pendingActionProcessingStartDescription.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC でセッションを準備しています'**
  String get pendingActionProcessingStartDescription;

  /// No description provided for @pendingActionProcessingResumeDescription.
  ///
  /// In ja, this message translates to:
  /// **'画像が多いセッションは時間がかかることがあります'**
  String get pendingActionProcessingResumeDescription;

  /// No description provided for @pendingActionProcessingStartTitle.
  ///
  /// In ja, this message translates to:
  /// **'新規セッションを作成中'**
  String get pendingActionProcessingStartTitle;

  /// No description provided for @pendingActionProcessingResumeTitle.
  ///
  /// In ja, this message translates to:
  /// **'セッション履歴を読み込んでいます'**
  String get pendingActionProcessingResumeTitle;

  /// No description provided for @tooltipCancelPendingAction.
  ///
  /// In ja, this message translates to:
  /// **'待機中の操作をキャンセル'**
  String get tooltipCancelPendingAction;

  /// No description provided for @queuedLocally.
  ///
  /// In ja, this message translates to:
  /// **'ローカルでキュー中'**
  String get queuedLocally;

  /// No description provided for @processingOnBridge.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC で処理中'**
  String get processingOnBridge;

  /// No description provided for @offlinePendingNewSessionTitle.
  ///
  /// In ja, this message translates to:
  /// **'新規セッション待機中'**
  String get offlinePendingNewSessionTitle;

  /// No description provided for @offlinePendingResumeTitle.
  ///
  /// In ja, this message translates to:
  /// **'再開待機中'**
  String get offlinePendingResumeTitle;

  /// No description provided for @diffLines.
  ///
  /// In ja, this message translates to:
  /// **'{count} 行の diff'**
  String diffLines(int count);

  /// No description provided for @changedLines.
  ///
  /// In ja, this message translates to:
  /// **'変更{count}行'**
  String changedLines(int count);

  /// No description provided for @hunkCount.
  ///
  /// In ja, this message translates to:
  /// **'{count}ハンク'**
  String hunkCount(int count);

  /// No description provided for @fileCount.
  ///
  /// In ja, this message translates to:
  /// **'{count}ファイル'**
  String fileCount(int count);

  /// No description provided for @tapInterruptHoldStop.
  ///
  /// In ja, this message translates to:
  /// **'タップ: 中断, 長押し: 停止'**
  String get tapInterruptHoldStop;

  /// No description provided for @rewind.
  ///
  /// In ja, this message translates to:
  /// **'巻き戻す'**
  String get rewind;

  /// No description provided for @rewindToHere.
  ///
  /// In ja, this message translates to:
  /// **'ここまで巻き戻す'**
  String get rewindToHere;

  /// No description provided for @editMessage.
  ///
  /// In ja, this message translates to:
  /// **'メッセージを編集'**
  String get editMessage;

  /// No description provided for @restoreFilesToHere.
  ///
  /// In ja, this message translates to:
  /// **'この時点のファイルに戻す'**
  String get restoreFilesToHere;

  /// No description provided for @copyMessage.
  ///
  /// In ja, this message translates to:
  /// **'メッセージをコピー'**
  String get copyMessage;

  /// No description provided for @rewindModeConversationAndCode.
  ///
  /// In ja, this message translates to:
  /// **'会話とコードを復元'**
  String get rewindModeConversationAndCode;

  /// No description provided for @rewindModeConversationOnly.
  ///
  /// In ja, this message translates to:
  /// **'会話のみ復元'**
  String get rewindModeConversationOnly;

  /// No description provided for @rewindModeCodeOnly.
  ///
  /// In ja, this message translates to:
  /// **'コードのみ復元'**
  String get rewindModeCodeOnly;

  /// No description provided for @rewindConfirmTitle.
  ///
  /// In ja, this message translates to:
  /// **'巻き戻しの確認'**
  String get rewindConfirmTitle;

  /// No description provided for @rewindConfirmBody.
  ///
  /// In ja, this message translates to:
  /// **'モード: {mode}\n\nこの操作は元に戻せません。実行しますか？'**
  String rewindConfirmBody(Object mode);

  /// No description provided for @rewindCannotRewindFiles.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを巻き戻せません'**
  String get rewindCannotRewindFiles;

  /// No description provided for @codexRewindConfirmTitle.
  ///
  /// In ja, this message translates to:
  /// **'会話を巻き戻しますか？'**
  String get codexRewindConfirmTitle;

  /// No description provided for @codexRewindConfirmBody.
  ///
  /// In ja, this message translates to:
  /// **'このメッセージの直前までチャットを戻し、メッセージを入力欄に戻します。ファイル変更はそのまま残ります。'**
  String get codexRewindConfirmBody;

  /// No description provided for @fork.
  ///
  /// In ja, this message translates to:
  /// **'分岐'**
  String get fork;

  /// No description provided for @forkConversation.
  ///
  /// In ja, this message translates to:
  /// **'会話を分岐'**
  String get forkConversation;

  /// No description provided for @forkConversationTitle.
  ///
  /// In ja, this message translates to:
  /// **'会話を分岐しますか？'**
  String get forkConversationTitle;

  /// No description provided for @forkConversationBody.
  ///
  /// In ja, this message translates to:
  /// **'この応答時点から新しいセッションを作成します。現在のセッションは変更されません。'**
  String get forkConversationBody;

  /// No description provided for @forkTargetNotFound.
  ///
  /// In ja, this message translates to:
  /// **'分岐元のユーザー発言が見つかりません'**
  String get forkTargetNotFound;

  /// No description provided for @tapToRetry.
  ///
  /// In ja, this message translates to:
  /// **'タップしてリトライ'**
  String get tapToRetry;

  /// No description provided for @diffSummaryAddedRemoved.
  ///
  /// In ja, this message translates to:
  /// **'+{added}/-{removed} 行'**
  String diffSummaryAddedRemoved(int added, int removed);

  /// No description provided for @lineCountSummary.
  ///
  /// In ja, this message translates to:
  /// **'{count} 行'**
  String lineCountSummary(int count);

  /// No description provided for @toolResult.
  ///
  /// In ja, this message translates to:
  /// **'ツール結果'**
  String get toolResult;

  /// No description provided for @answered.
  ///
  /// In ja, this message translates to:
  /// **'回答済み'**
  String get answered;

  /// No description provided for @agentIsAsking.
  ///
  /// In ja, this message translates to:
  /// **'{agent} が質問しています'**
  String agentIsAsking(Object agent);

  /// No description provided for @submitAllAnswers.
  ///
  /// In ja, this message translates to:
  /// **'すべての回答を送信'**
  String get submitAllAnswers;

  /// No description provided for @submitWithCount.
  ///
  /// In ja, this message translates to:
  /// **'送信 ({count} 件選択)'**
  String submitWithCount(int count);

  /// No description provided for @selectOptionsToSubmit.
  ///
  /// In ja, this message translates to:
  /// **'オプションを選択してください'**
  String get selectOptionsToSubmit;

  /// No description provided for @typeYourAnswer.
  ///
  /// In ja, this message translates to:
  /// **'回答を入力...'**
  String get typeYourAnswer;

  /// No description provided for @orTypeCustomAnswer.
  ///
  /// In ja, this message translates to:
  /// **'またはカスタム回答を入力...'**
  String get orTypeCustomAnswer;

  /// No description provided for @otherAnswer.
  ///
  /// In ja, this message translates to:
  /// **'その他の回答...'**
  String get otherAnswer;

  /// No description provided for @questionLabel.
  ///
  /// In ja, this message translates to:
  /// **'質問'**
  String get questionLabel;

  /// No description provided for @answerHidden.
  ///
  /// In ja, this message translates to:
  /// **'プライバシー保護のため非表示'**
  String get answerHidden;

  /// No description provided for @selectAllThatApply.
  ///
  /// In ja, this message translates to:
  /// **'該当するものをすべて選択'**
  String get selectAllThatApply;

  /// No description provided for @noScreenshotsYet.
  ///
  /// In ja, this message translates to:
  /// **'スクリーンショットはまだありません'**
  String get noScreenshotsYet;

  /// No description provided for @screenshotButtonHint.
  ///
  /// In ja, this message translates to:
  /// **'チャットツールバーのスクリーンショットボタンで画面をキャプチャできます。'**
  String get screenshotButtonHint;

  /// No description provided for @screenshotsWillAppearHere.
  ///
  /// In ja, this message translates to:
  /// **'Claude セッションのスクリーンショットがここに表示されます。'**
  String get screenshotsWillAppearHere;

  /// No description provided for @allWithCount.
  ///
  /// In ja, this message translates to:
  /// **'すべて ({count})'**
  String allWithCount(int count);

  /// No description provided for @noImages.
  ///
  /// In ja, this message translates to:
  /// **'画像がありません'**
  String get noImages;

  /// No description provided for @failedToDeleteImage.
  ///
  /// In ja, this message translates to:
  /// **'画像の削除に失敗しました'**
  String get failedToDeleteImage;

  /// No description provided for @failedToDownloadImage.
  ///
  /// In ja, this message translates to:
  /// **'画像のダウンロードに失敗しました'**
  String get failedToDownloadImage;

  /// No description provided for @failedToShareImage.
  ///
  /// In ja, this message translates to:
  /// **'画像の共有に失敗しました'**
  String get failedToShareImage;

  /// No description provided for @deleteScreenshot.
  ///
  /// In ja, this message translates to:
  /// **'スクリーンショットを削除しますか？'**
  String get deleteScreenshot;

  /// No description provided for @cannotBeUndone.
  ///
  /// In ja, this message translates to:
  /// **'この操作は取り消せません。'**
  String get cannotBeUndone;

  /// No description provided for @changes.
  ///
  /// In ja, this message translates to:
  /// **'変更'**
  String get changes;

  /// No description provided for @refresh.
  ///
  /// In ja, this message translates to:
  /// **'更新'**
  String get refresh;

  /// No description provided for @diffCompareSideBySide.
  ///
  /// In ja, this message translates to:
  /// **'並べて比較'**
  String get diffCompareSideBySide;

  /// No description provided for @diffCompareSlider.
  ///
  /// In ja, this message translates to:
  /// **'スライダー'**
  String get diffCompareSlider;

  /// No description provided for @diffCompareOverlay.
  ///
  /// In ja, this message translates to:
  /// **'オーバーレイ'**
  String get diffCompareOverlay;

  /// No description provided for @diffCompareToggle.
  ///
  /// In ja, this message translates to:
  /// **'トグル'**
  String get diffCompareToggle;

  /// No description provided for @diffBefore.
  ///
  /// In ja, this message translates to:
  /// **'変更前'**
  String get diffBefore;

  /// No description provided for @diffAfter.
  ///
  /// In ja, this message translates to:
  /// **'変更後'**
  String get diffAfter;

  /// No description provided for @diffNewFile.
  ///
  /// In ja, this message translates to:
  /// **'新規ファイル'**
  String get diffNewFile;

  /// No description provided for @diffDeleted.
  ///
  /// In ja, this message translates to:
  /// **'削除済み'**
  String get diffDeleted;

  /// No description provided for @diffNoImage.
  ///
  /// In ja, this message translates to:
  /// **'画像なし'**
  String get diffNoImage;

  /// No description provided for @noChanges.
  ///
  /// In ja, this message translates to:
  /// **'変更なし'**
  String get noChanges;

  /// No description provided for @showAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて表示'**
  String get showAll;

  /// No description provided for @setupGuideTitle.
  ///
  /// In ja, this message translates to:
  /// **'セットアップガイド'**
  String get setupGuideTitle;

  /// No description provided for @guideAboutTitle.
  ///
  /// In ja, this message translates to:
  /// **'PC のエージェントを、\nポケットから。'**
  String get guideAboutTitle;

  /// No description provided for @guideAboutDescription.
  ///
  /// In ja, this message translates to:
  /// **'自分の Mac / PC で動く Codex・Claude・Antigravity に、スマホからチャットや承認ができるクライアントです。'**
  String get guideAboutDescription;

  /// No description provided for @guideAboutSdkNoteTitle.
  ///
  /// In ja, this message translates to:
  /// **'Claude Agent SDK について'**
  String get guideAboutSdkNoteTitle;

  /// No description provided for @guideAboutSdkNoteBody.
  ///
  /// In ja, this message translates to:
  /// **'Claude Code のライブラリ版です。履歴や .claude、CLAUDE.md などの設定ファイルを共有でき、承認フローもおおよそ同じ感覚で使えます。'**
  String get guideAboutSdkNoteBody;

  /// No description provided for @guideAboutDiagramTitle.
  ///
  /// In ja, this message translates to:
  /// **'しくみ'**
  String get guideAboutDiagramTitle;

  /// No description provided for @guideAboutDiagramPhone.
  ///
  /// In ja, this message translates to:
  /// **'この端末'**
  String get guideAboutDiagramPhone;

  /// No description provided for @guideAboutDiagramBridge.
  ///
  /// In ja, this message translates to:
  /// **'Bridge Server'**
  String get guideAboutDiagramBridge;

  /// No description provided for @guideAboutDiagramClaude.
  ///
  /// In ja, this message translates to:
  /// **'Codex · Claude\nAntigravity'**
  String get guideAboutDiagramClaude;

  /// No description provided for @guideAboutDiagramCaption.
  ///
  /// In ja, this message translates to:
  /// **'コードや設定はあなたの Mac / PC の中にとどまります。Bridge がアプリと各エージェントをつなぎます。'**
  String get guideAboutDiagramCaption;

  /// No description provided for @guideBridgeTitle.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC で\nBridge を起動する'**
  String get guideBridgeTitle;

  /// No description provided for @guideBridgeDescription.
  ///
  /// In ja, this message translates to:
  /// **'Mac や PC のターミナルで Bridge を起動して、このアプリやスマホから接続します。'**
  String get guideBridgeDescription;

  /// No description provided for @guideBridgePrerequisites.
  ///
  /// In ja, this message translates to:
  /// **'必要なもの'**
  String get guideBridgePrerequisites;

  /// No description provided for @guideBridgePrereq1.
  ///
  /// In ja, this message translates to:
  /// **'Node.js 22.19 以上がインストールされた Mac / PC'**
  String get guideBridgePrereq1;

  /// No description provided for @guideBridgePrereq2.
  ///
  /// In ja, this message translates to:
  /// **'Claudeには ANTHROPIC_API_KEY または BRIDGE_ALLOW_CLAUDE_OAUTH=1 を設定'**
  String get guideBridgePrereq2;

  /// No description provided for @guideBridgePrereq3.
  ///
  /// In ja, this message translates to:
  /// **'Codex / Antigravity を使う場合は各 CLI でログイン済み'**
  String get guideBridgePrereq3;

  /// No description provided for @guideBridgeStep1.
  ///
  /// In ja, this message translates to:
  /// **'npx で実行（おすすめ）'**
  String get guideBridgeStep1;

  /// No description provided for @guideBridgeStep1Command.
  ///
  /// In ja, this message translates to:
  /// **'npx --yes sozoro-bridge@latest'**
  String get guideBridgeStep1Command;

  /// No description provided for @guideBridgeStep2.
  ///
  /// In ja, this message translates to:
  /// **'またはグローバルインストール'**
  String get guideBridgeStep2;

  /// No description provided for @guideBridgeStep2Command.
  ///
  /// In ja, this message translates to:
  /// **'npm install -g sozoro-bridge\nsozoro-bridge'**
  String get guideBridgeStep2Command;

  /// No description provided for @guideBridgeQrNote.
  ///
  /// In ja, this message translates to:
  /// **'起動するとターミナルに QR コードと接続 URL が表示されます'**
  String get guideBridgeQrNote;

  /// No description provided for @guideConnectionTitle.
  ///
  /// In ja, this message translates to:
  /// **'接続する'**
  String get guideConnectionTitle;

  /// No description provided for @guideConnectionDescription.
  ///
  /// In ja, this message translates to:
  /// **'Bridge を起動したら、QR コードを読み取るだけですぐに使い始められます。'**
  String get guideConnectionDescription;

  /// No description provided for @guideConnectionQr.
  ///
  /// In ja, this message translates to:
  /// **'QR コードスキャン'**
  String get guideConnectionQr;

  /// No description provided for @guideConnectionQrDescription.
  ///
  /// In ja, this message translates to:
  /// **'macOS アプリまたはターミナルの QR コードを読み取ると、URL と API キーが自動で設定されます。'**
  String get guideConnectionQrDescription;

  /// No description provided for @guideConnectionManual.
  ///
  /// In ja, this message translates to:
  /// **'手動入力 / SSH'**
  String get guideConnectionManual;

  /// No description provided for @guideConnectionManualDescription.
  ///
  /// In ja, this message translates to:
  /// **'ws://<IP アドレス>:8765 と API キーを手動登録できます。SSH 経由での Bridge 起動にも対応しています。'**
  String get guideConnectionManualDescription;

  /// No description provided for @guideConnectionRecommended.
  ///
  /// In ja, this message translates to:
  /// **'おすすめ'**
  String get guideConnectionRecommended;

  /// No description provided for @guideTailscaleTitle.
  ///
  /// In ja, this message translates to:
  /// **'外出先からの接続'**
  String get guideTailscaleTitle;

  /// No description provided for @guideTailscaleDescription.
  ///
  /// In ja, this message translates to:
  /// **'自宅の外からも使いたい場合は、Tailscale（VPN）を使えば安全にリモート接続できます。'**
  String get guideTailscaleDescription;

  /// No description provided for @guideTailscaleStep1.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC とスマホの両方に Tailscale をインストール'**
  String get guideTailscaleStep1;

  /// No description provided for @guideTailscaleStep2.
  ///
  /// In ja, this message translates to:
  /// **'同じアカウントでログイン'**
  String get guideTailscaleStep2;

  /// No description provided for @guideTailscaleStep3.
  ///
  /// In ja, this message translates to:
  /// **'Tailscale の IP（ws://100.x.x.x:8765）または Tailscale 用 QR コードで接続'**
  String get guideTailscaleStep3;

  /// No description provided for @guideTailscaleWebsite.
  ///
  /// In ja, this message translates to:
  /// **'Tailscale 公式サイト'**
  String get guideTailscaleWebsite;

  /// No description provided for @guideTailscaleWebsiteHint.
  ///
  /// In ja, this message translates to:
  /// **'詳しいセットアップ方法は公式サイトをご覧ください。'**
  String get guideTailscaleWebsiteHint;

  /// No description provided for @guideLaunchdTitle.
  ///
  /// In ja, this message translates to:
  /// **'常時起動の設定'**
  String get guideLaunchdTitle;

  /// No description provided for @guideLaunchdDescription.
  ///
  /// In ja, this message translates to:
  /// **'毎回手動で Bridge を起動するのが面倒な場合、Mac / PC の起動時に自動で立ち上がるよう設定できます。'**
  String get guideLaunchdDescription;

  /// No description provided for @guideLaunchdCommand.
  ///
  /// In ja, this message translates to:
  /// **'セットアップコマンド'**
  String get guideLaunchdCommand;

  /// No description provided for @guideLaunchdCommandValue.
  ///
  /// In ja, this message translates to:
  /// **'npx --yes sozoro-bridge@1 setup'**
  String get guideLaunchdCommandValue;

  /// No description provided for @guideLaunchdRecommendation.
  ///
  /// In ja, this message translates to:
  /// **'まずは手動起動で動作確認してから、安定したらサービス登録がおすすめです。'**
  String get guideLaunchdRecommendation;

  /// No description provided for @guideAutostartMacDescription.
  ///
  /// In ja, this message translates to:
  /// **'launchd に登録。シェル環境（nvm、Homebrew 等）が自動で引き継がれます。'**
  String get guideAutostartMacDescription;

  /// No description provided for @guideAutostartLinuxDescription.
  ///
  /// In ja, this message translates to:
  /// **'systemd ユーザーサービスを作成。Raspberry Pi 等の Linux ホストに対応。'**
  String get guideAutostartLinuxDescription;

  /// No description provided for @guideReadyTitle.
  ///
  /// In ja, this message translates to:
  /// **'準備完了！'**
  String get guideReadyTitle;

  /// No description provided for @guideReadyDescription.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC で Bridge を起動したら、QR コードをスキャンして始めましょう。まだ準備前ならデモモードも試せます。'**
  String get guideReadyDescription;

  /// No description provided for @guideReadyStart.
  ///
  /// In ja, this message translates to:
  /// **'さっそく始める'**
  String get guideReadyStart;

  /// No description provided for @guideReadyHint.
  ///
  /// In ja, this message translates to:
  /// **'このガイドは設定画面からいつでも見返せます'**
  String get guideReadyHint;

  /// No description provided for @creatingSession.
  ///
  /// In ja, this message translates to:
  /// **'セッション作成中...'**
  String get creatingSession;

  /// No description provided for @resolvingLinkedSession.
  ///
  /// In ja, this message translates to:
  /// **'リンク先のセッションを検索しています...'**
  String get resolvingLinkedSession;

  /// No description provided for @resumingLinkedSession.
  ///
  /// In ja, this message translates to:
  /// **'セッションを再開しています...'**
  String get resumingLinkedSession;

  /// No description provided for @sessionUnavailableTitle.
  ///
  /// In ja, this message translates to:
  /// **'セッションを利用できません'**
  String get sessionUnavailableTitle;

  /// No description provided for @sessionUnavailableDescription.
  ///
  /// In ja, this message translates to:
  /// **'このセッションは接続中の Mac / PC では利用できません。最近のセッションから開いてください。'**
  String get sessionUnavailableDescription;

  /// No description provided for @openRecentSessions.
  ///
  /// In ja, this message translates to:
  /// **'最近のセッションを開く'**
  String get openRecentSessions;

  /// No description provided for @copyForAgent.
  ///
  /// In ja, this message translates to:
  /// **'エージェント用にコピー'**
  String get copyForAgent;

  /// No description provided for @messageHistory.
  ///
  /// In ja, this message translates to:
  /// **'メッセージ履歴'**
  String get messageHistory;

  /// No description provided for @viewChanges.
  ///
  /// In ja, this message translates to:
  /// **'変更を確認'**
  String get viewChanges;

  /// No description provided for @screenshot.
  ///
  /// In ja, this message translates to:
  /// **'スクリーンショット'**
  String get screenshot;

  /// No description provided for @debug.
  ///
  /// In ja, this message translates to:
  /// **'デバッグ'**
  String get debug;

  /// No description provided for @logs.
  ///
  /// In ja, this message translates to:
  /// **'ログ'**
  String get logs;

  /// No description provided for @viewApplicationLogs.
  ///
  /// In ja, this message translates to:
  /// **'アプリケーションログを表示'**
  String get viewApplicationLogs;

  /// No description provided for @mockPreview.
  ///
  /// In ja, this message translates to:
  /// **'モックプレビュー'**
  String get mockPreview;

  /// No description provided for @viewMockChatScenarios.
  ///
  /// In ja, this message translates to:
  /// **'モックチャットシナリオを表示'**
  String get viewMockChatScenarios;

  /// No description provided for @promptHistory.
  ///
  /// In ja, this message translates to:
  /// **'プロンプト履歴'**
  String get promptHistory;

  /// No description provided for @frequent.
  ///
  /// In ja, this message translates to:
  /// **'頻度順'**
  String get frequent;

  /// No description provided for @recent.
  ///
  /// In ja, this message translates to:
  /// **'新しい順'**
  String get recent;

  /// No description provided for @searchHint.
  ///
  /// In ja, this message translates to:
  /// **'検索...'**
  String get searchHint;

  /// No description provided for @noMatchingPrompts.
  ///
  /// In ja, this message translates to:
  /// **'一致するプロンプトがありません'**
  String get noMatchingPrompts;

  /// No description provided for @noPromptHistoryYet.
  ///
  /// In ja, this message translates to:
  /// **'プロンプト履歴はまだありません'**
  String get noPromptHistoryYet;

  /// No description provided for @promptHistoryFilters.
  ///
  /// In ja, this message translates to:
  /// **'フィルター'**
  String get promptHistoryFilters;

  /// No description provided for @promptHistoryFilterThisDevice.
  ///
  /// In ja, this message translates to:
  /// **'この端末で使った履歴'**
  String get promptHistoryFilterThisDevice;

  /// No description provided for @promptHistoryFilterThisProject.
  ///
  /// In ja, this message translates to:
  /// **'開いているプロジェクト'**
  String get promptHistoryFilterThisProject;

  /// No description provided for @promptHistoryFilterThisBridge.
  ///
  /// In ja, this message translates to:
  /// **'接続中の Mac / PC'**
  String get promptHistoryFilterThisBridge;

  /// No description provided for @promptHistoryFilterFavorites.
  ///
  /// In ja, this message translates to:
  /// **'お気に入り'**
  String get promptHistoryFilterFavorites;

  /// No description provided for @promptHistoryFilterCommands.
  ///
  /// In ja, this message translates to:
  /// **'コマンドとスキル'**
  String get promptHistoryFilterCommands;

  /// No description provided for @promptHistoryOpenProjectEmptyHint.
  ///
  /// In ja, this message translates to:
  /// **'開いているプロジェクトのフィルターは、新しいアプリで記録した履歴にのみ有効です。'**
  String get promptHistoryOpenProjectEmptyHint;

  /// No description provided for @promptHistorySectionTitle.
  ///
  /// In ja, this message translates to:
  /// **'プロンプト履歴'**
  String get promptHistorySectionTitle;

  /// No description provided for @promptHistorySyncTitle.
  ///
  /// In ja, this message translates to:
  /// **'プロンプト履歴を同期'**
  String get promptHistorySyncTitle;

  /// No description provided for @promptHistoryNotSyncedYet.
  ///
  /// In ja, this message translates to:
  /// **'まだ同期していません'**
  String get promptHistoryNotSyncedYet;

  /// No description provided for @promptHistoryLatestSync.
  ///
  /// In ja, this message translates to:
  /// **'最終同期: {time}'**
  String promptHistoryLatestSync(String time);

  /// No description provided for @promptHistorySyncedBridges.
  ///
  /// In ja, this message translates to:
  /// **'{count}台の Mac / PC を同期済み'**
  String promptHistorySyncedBridges(int count);

  /// No description provided for @promptHistorySyncSummaryWithFailures.
  ///
  /// In ja, this message translates to:
  /// **'{synced}件同期、{failed}件失敗'**
  String promptHistorySyncSummaryWithFailures(int synced, int failed);

  /// No description provided for @promptHistoryBridgeId.
  ///
  /// In ja, this message translates to:
  /// **'Bridge ID: {id}'**
  String promptHistoryBridgeId(String id);

  /// No description provided for @promptHistoryOtherBridgeRegistrations.
  ///
  /// In ja, this message translates to:
  /// **'他の登録: {registrations}'**
  String promptHistoryOtherBridgeRegistrations(String registrations);

  /// No description provided for @promptHistoryNoSyncTime.
  ///
  /// In ja, this message translates to:
  /// **'同期時刻なし'**
  String get promptHistoryNoSyncTime;

  /// No description provided for @approvalQueue.
  ///
  /// In ja, this message translates to:
  /// **'承認キュー'**
  String get approvalQueue;

  /// No description provided for @resetQueue.
  ///
  /// In ja, this message translates to:
  /// **'キューをリセット'**
  String get resetQueue;

  /// No description provided for @swipeSkip.
  ///
  /// In ja, this message translates to:
  /// **'スキップ'**
  String get swipeSkip;

  /// No description provided for @swipeSend.
  ///
  /// In ja, this message translates to:
  /// **'送信'**
  String get swipeSend;

  /// No description provided for @swipeDismiss.
  ///
  /// In ja, this message translates to:
  /// **'却下'**
  String get swipeDismiss;

  /// No description provided for @swipeApprove.
  ///
  /// In ja, this message translates to:
  /// **'承認'**
  String get swipeApprove;

  /// No description provided for @swipeReject.
  ///
  /// In ja, this message translates to:
  /// **'拒否'**
  String get swipeReject;

  /// No description provided for @allClear.
  ///
  /// In ja, this message translates to:
  /// **'すべて完了!'**
  String get allClear;

  /// No description provided for @itemsProcessed.
  ///
  /// In ja, this message translates to:
  /// **'{count} 件処理しました'**
  String itemsProcessed(int count);

  /// No description provided for @bestStreak.
  ///
  /// In ja, this message translates to:
  /// **'最高連続: {count}'**
  String bestStreak(int count);

  /// No description provided for @tryAgain.
  ///
  /// In ja, this message translates to:
  /// **'もう一度'**
  String get tryAgain;

  /// No description provided for @waitingForTasks.
  ///
  /// In ja, this message translates to:
  /// **'タスク待ち'**
  String get waitingForTasks;

  /// No description provided for @agentReadyForPrompt.
  ///
  /// In ja, this message translates to:
  /// **'エージェントは次のプロンプトを待っています。'**
  String get agentReadyForPrompt;

  /// No description provided for @backToSessions.
  ///
  /// In ja, this message translates to:
  /// **'セッション一覧に戻る'**
  String get backToSessions;

  /// No description provided for @working.
  ///
  /// In ja, this message translates to:
  /// **'処理中...'**
  String get working;

  /// No description provided for @waitingForApprovalRequests.
  ///
  /// In ja, this message translates to:
  /// **'エージェントからの承認リクエストを待っています。'**
  String get waitingForApprovalRequests;

  /// No description provided for @noActiveSessions.
  ///
  /// In ja, this message translates to:
  /// **'実行中のセッションはありません'**
  String get noActiveSessions;

  /// No description provided for @startSessionToBegin.
  ///
  /// In ja, this message translates to:
  /// **'セッションを開始して承認リクエストの受信を始めましょう。'**
  String get startSessionToBegin;

  /// No description provided for @settingsTitle.
  ///
  /// In ja, this message translates to:
  /// **'設定'**
  String get settingsTitle;

  /// No description provided for @settingsCategoryConnection.
  ///
  /// In ja, this message translates to:
  /// **'接続'**
  String get settingsCategoryConnection;

  /// No description provided for @settingsCategoryAppearance.
  ///
  /// In ja, this message translates to:
  /// **'外観'**
  String get settingsCategoryAppearance;

  /// No description provided for @settingsCategoryInput.
  ///
  /// In ja, this message translates to:
  /// **'チャット'**
  String get settingsCategoryInput;

  /// No description provided for @settingsCategoryAgents.
  ///
  /// In ja, this message translates to:
  /// **'エージェント'**
  String get settingsCategoryAgents;

  /// No description provided for @settingsCategoryGit.
  ///
  /// In ja, this message translates to:
  /// **'Gitと差分'**
  String get settingsCategoryGit;

  /// No description provided for @settingsCategoryNotifications.
  ///
  /// In ja, this message translates to:
  /// **'通知'**
  String get settingsCategoryNotifications;

  /// No description provided for @settingsCategoryUsage.
  ///
  /// In ja, this message translates to:
  /// **'利用状況'**
  String get settingsCategoryUsage;

  /// No description provided for @settingsCategoryUsageSummary.
  ///
  /// In ja, this message translates to:
  /// **'Claude・Codexのプラン利用量'**
  String get settingsCategoryUsageSummary;

  /// No description provided for @settingsCategorySupport.
  ///
  /// In ja, this message translates to:
  /// **'応援・シェア'**
  String get settingsCategorySupport;

  /// No description provided for @settingsCategorySupportSummary.
  ///
  /// In ja, this message translates to:
  /// **'サポーター・レビュー・シェア'**
  String get settingsCategorySupportSummary;

  /// No description provided for @settingsCategoryAbout.
  ///
  /// In ja, this message translates to:
  /// **'このアプリについて'**
  String get settingsCategoryAbout;

  /// No description provided for @settingsCategoryAboutSummary.
  ///
  /// In ja, this message translates to:
  /// **'バージョン・変更履歴・ライセンス'**
  String get settingsCategoryAboutSummary;

  /// No description provided for @settingsGroupDisplay.
  ///
  /// In ja, this message translates to:
  /// **'表示'**
  String get settingsGroupDisplay;

  /// No description provided for @settingsGroupCode.
  ///
  /// In ja, this message translates to:
  /// **'コード表示'**
  String get settingsGroupCode;

  /// No description provided for @settingsGroupSending.
  ///
  /// In ja, this message translates to:
  /// **'メッセージ送信'**
  String get settingsGroupSending;

  /// No description provided for @settingsGroupAttachments.
  ///
  /// In ja, this message translates to:
  /// **'添付'**
  String get settingsGroupAttachments;

  /// No description provided for @settingsGroupPerformance.
  ///
  /// In ja, this message translates to:
  /// **'パフォーマンス'**
  String get settingsGroupPerformance;

  /// No description provided for @settingsGroupSessions.
  ///
  /// In ja, this message translates to:
  /// **'セッション'**
  String get settingsGroupSessions;

  /// No description provided for @settingsGroupFilesAndApps.
  ///
  /// In ja, this message translates to:
  /// **'ファイルとアプリ連携'**
  String get settingsGroupFilesAndApps;

  /// No description provided for @settingsGroupDiffView.
  ///
  /// In ja, this message translates to:
  /// **'差分ビュー'**
  String get settingsGroupDiffView;

  /// No description provided for @settingsEnabledAgents.
  ///
  /// In ja, this message translates to:
  /// **'使うエージェント'**
  String get settingsEnabledAgents;

  /// No description provided for @settingsBridgeMachine.
  ///
  /// In ja, this message translates to:
  /// **'接続先の Mac / PC'**
  String get settingsBridgeMachine;

  /// No description provided for @settingsNotConnected.
  ///
  /// In ja, this message translates to:
  /// **'未接続'**
  String get settingsNotConnected;

  /// No description provided for @settingsStatusOnline.
  ///
  /// In ja, this message translates to:
  /// **'オンライン'**
  String get settingsStatusOnline;

  /// No description provided for @settingsStatusOffline.
  ///
  /// In ja, this message translates to:
  /// **'オフライン'**
  String get settingsStatusOffline;

  /// No description provided for @settingsStatusChecking.
  ///
  /// In ja, this message translates to:
  /// **'確認中'**
  String get settingsStatusChecking;

  /// No description provided for @settingsStatusDisconnectedTitle.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC に未接続'**
  String get settingsStatusDisconnectedTitle;

  /// No description provided for @settingsStatusDisconnectedBody.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC に接続すると、状態や利用状況がここに表示されます。'**
  String get settingsStatusDisconnectedBody;

  /// No description provided for @settingsSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'設定を検索'**
  String get settingsSearchHint;

  /// No description provided for @settingsSearchNoResults.
  ///
  /// In ja, this message translates to:
  /// **'一致する設定がありません'**
  String get settingsSearchNoResults;

  /// No description provided for @settingsOn.
  ///
  /// In ja, this message translates to:
  /// **'オン'**
  String get settingsOn;

  /// No description provided for @settingsOff.
  ///
  /// In ja, this message translates to:
  /// **'オフ'**
  String get settingsOff;

  /// No description provided for @sectionGeneral.
  ///
  /// In ja, this message translates to:
  /// **'一般'**
  String get sectionGeneral;

  /// No description provided for @sectionConnectionAccounts.
  ///
  /// In ja, this message translates to:
  /// **'接続とアカウント'**
  String get sectionConnectionAccounts;

  /// No description provided for @sectionNotifications.
  ///
  /// In ja, this message translates to:
  /// **'通知'**
  String get sectionNotifications;

  /// No description provided for @sectionSupport.
  ///
  /// In ja, this message translates to:
  /// **'応援'**
  String get sectionSupport;

  /// No description provided for @sectionEditor.
  ///
  /// In ja, this message translates to:
  /// **'エディタ'**
  String get sectionEditor;

  /// No description provided for @textDensity.
  ///
  /// In ja, this message translates to:
  /// **'表示密度'**
  String get textDensity;

  /// No description provided for @textDensityDescription.
  ///
  /// In ja, this message translates to:
  /// **'OSの文字サイズ設定に、このアプリ倍率をさらに掛けます。100%はOS設定のままです。'**
  String get textDensityDescription;

  /// No description provided for @multiPaneBreakpoint.
  ///
  /// In ja, this message translates to:
  /// **'分割表示の幅'**
  String get multiPaneBreakpoint;

  /// No description provided for @multiPaneBreakpointDescription.
  ///
  /// In ja, this message translates to:
  /// **'ウィンドウの幅がこの値以上のとき、セッション一覧と会話を並べて表示します。{threePaneWidth}pt未満でツールを開くと、一覧の位置に表示されます。'**
  String multiPaneBreakpointDescription(int threePaneWidth);

  /// No description provided for @multiPaneBreakpointCurrentSplit.
  ///
  /// In ja, this message translates to:
  /// **'現在の幅 {width}pt · 分割表示'**
  String multiPaneBreakpointCurrentSplit(int width);

  /// No description provided for @multiPaneBreakpointCurrentSingle.
  ///
  /// In ja, this message translates to:
  /// **'現在の幅 {width}pt · 1画面表示'**
  String multiPaneBreakpointCurrentSingle(int width);

  /// No description provided for @multiPaneBreakpointMatchCurrent.
  ///
  /// In ja, this message translates to:
  /// **'現在の幅で分割（{width}pt）'**
  String multiPaneBreakpointMatchCurrent(int width);

  /// No description provided for @multiPaneBreakpointReset.
  ///
  /// In ja, this message translates to:
  /// **'デフォルト（{width}pt）に戻す'**
  String multiPaneBreakpointReset(int width);

  /// No description provided for @codeFontSize.
  ///
  /// In ja, this message translates to:
  /// **'コード文字サイズ'**
  String get codeFontSize;

  /// No description provided for @codeFontFamily.
  ///
  /// In ja, this message translates to:
  /// **'コードフォント'**
  String get codeFontFamily;

  /// No description provided for @codeFontPreview.
  ///
  /// In ja, this message translates to:
  /// **'プレビュー'**
  String get codeFontPreview;

  /// No description provided for @indentSize.
  ///
  /// In ja, this message translates to:
  /// **'インデント幅'**
  String get indentSize;

  /// No description provided for @indentSizeSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'箇条書きのインデントに使用するスペース数'**
  String get indentSizeSubtitle;

  /// No description provided for @gitDiffInteractionMode.
  ///
  /// In ja, this message translates to:
  /// **'Git diff 操作'**
  String get gitDiffInteractionMode;

  /// No description provided for @gitDiffQuickActions.
  ///
  /// In ja, this message translates to:
  /// **'クイック操作'**
  String get gitDiffQuickActions;

  /// No description provided for @gitDiffQuickActionsDescription.
  ///
  /// In ja, this message translates to:
  /// **'1本指の横スワイプで hunk の Stage / Unstage / Revert を実行します。長い行は折り返します。'**
  String get gitDiffQuickActionsDescription;

  /// No description provided for @gitDiffScrollFirst.
  ///
  /// In ja, this message translates to:
  /// **'横スクロール優先'**
  String get gitDiffScrollFirst;

  /// No description provided for @gitDiffScrollFirstDescription.
  ///
  /// In ja, this message translates to:
  /// **'長い行を折り返さず、hunk 単位で横スクロールできます。Git 操作はロングタップのメニューまたは下部ボタンから実行します。'**
  String get gitDiffScrollFirstDescription;

  /// No description provided for @imagePasteShortcut.
  ///
  /// In ja, this message translates to:
  /// **'画像ペーストのショートカット'**
  String get imagePasteShortcut;

  /// No description provided for @imagePasteShortcutCtrlV.
  ///
  /// In ja, this message translates to:
  /// **'Ctrl+V'**
  String get imagePasteShortcutCtrlV;

  /// No description provided for @imagePasteShortcutCtrlVDescription.
  ///
  /// In ja, this message translates to:
  /// **'macOS で推奨。Cmd+V を通常のペーストや音声入力ツール用に残します。'**
  String get imagePasteShortcutCtrlVDescription;

  /// No description provided for @imagePasteShortcutCommandV.
  ///
  /// In ja, this message translates to:
  /// **'Cmd+V'**
  String get imagePasteShortcutCommandV;

  /// No description provided for @imagePasteShortcutCommandVDescription.
  ///
  /// In ja, this message translates to:
  /// **'音声入力アプリ、クリップボード管理アプリ、テキスト展開ツールと競合する可能性があります。'**
  String get imagePasteShortcutCommandVDescription;

  /// No description provided for @gitDiffFocusAutoLandscape.
  ///
  /// In ja, this message translates to:
  /// **'diff集中モードで横画面にする'**
  String get gitDiffFocusAutoLandscape;

  /// No description provided for @gitDiffFocusAutoLandscapeDescription.
  ///
  /// In ja, this message translates to:
  /// **'モバイルレイアウトでは、diff集中モードに入ると横画面に固定します。解除すると通常の回転に戻ります。'**
  String get gitDiffFocusAutoLandscapeDescription;

  /// No description provided for @remoteGitStatusBadge.
  ///
  /// In ja, this message translates to:
  /// **'未同期のGitコミットを薄いバッジで表示'**
  String get remoteGitStatusBadge;

  /// No description provided for @remoteGitStatusBadgeDescription.
  ///
  /// In ja, this message translates to:
  /// **'fetch後に現在ブランチがpushまたはpull可能な場合、セッション画面のGitボタンに薄いバッジを表示します。'**
  String get remoteGitStatusBadgeDescription;

  /// No description provided for @sectionAbout.
  ///
  /// In ja, this message translates to:
  /// **'概要'**
  String get sectionAbout;

  /// No description provided for @theme.
  ///
  /// In ja, this message translates to:
  /// **'テーマ'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In ja, this message translates to:
  /// **'システム'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ja, this message translates to:
  /// **'ライト'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ja, this message translates to:
  /// **'ダーク'**
  String get themeDark;

  /// No description provided for @logoStyleTitle.
  ///
  /// In ja, this message translates to:
  /// **'ロゴ'**
  String get logoStyleTitle;

  /// No description provided for @logoStyleDescription.
  ///
  /// In ja, this message translates to:
  /// **'一覧画面の左上に出るロゴの描き方です。'**
  String get logoStyleDescription;

  /// No description provided for @logoStyleStandard.
  ///
  /// In ja, this message translates to:
  /// **'標準'**
  String get logoStyleStandard;

  /// No description provided for @logoStyleThemeColor.
  ///
  /// In ja, this message translates to:
  /// **'テーマ色'**
  String get logoStyleThemeColor;

  /// No description provided for @logoStyleMono.
  ///
  /// In ja, this message translates to:
  /// **'単色'**
  String get logoStyleMono;

  /// No description provided for @appIconTitle.
  ///
  /// In ja, this message translates to:
  /// **'アプリアイコン'**
  String get appIconTitle;

  /// No description provided for @appIconMonthlySupporterPerk.
  ///
  /// In ja, this message translates to:
  /// **'月額サポーター特典です。'**
  String get appIconMonthlySupporterPerk;

  /// No description provided for @appIconSettingsSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'{device}のホーム画面に表示されるアイコンを変更できます。'**
  String appIconSettingsSubtitle(String device);

  /// No description provided for @appIconSupporterDialogTitle.
  ///
  /// In ja, this message translates to:
  /// **'月額サポーター特典'**
  String get appIconSupporterDialogTitle;

  /// No description provided for @appIconSupporterSectionLabel.
  ///
  /// In ja, this message translates to:
  /// **'月額サポーター特典'**
  String get appIconSupporterSectionLabel;

  /// No description provided for @appIconPickerTitle.
  ///
  /// In ja, this message translates to:
  /// **'アプリアイコンを選ぶ'**
  String get appIconPickerTitle;

  /// No description provided for @appIconPickerSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'ホーム画面に表示するアイコンを選べます。'**
  String get appIconPickerSubtitle;

  /// No description provided for @appIconOptionDefaultTitle.
  ///
  /// In ja, this message translates to:
  /// **'ダーク・グロー'**
  String get appIconOptionDefaultTitle;

  /// No description provided for @appIconOptionLightThemeTitle.
  ///
  /// In ja, this message translates to:
  /// **'ライト・テーマ色'**
  String get appIconOptionLightThemeTitle;

  /// No description provided for @appIconOptionDarkThemeTitle.
  ///
  /// In ja, this message translates to:
  /// **'ダーク・テーマ色'**
  String get appIconOptionDarkThemeTitle;

  /// No description provided for @appIconOptionLightMonoTitle.
  ///
  /// In ja, this message translates to:
  /// **'ライト・単色'**
  String get appIconOptionLightMonoTitle;

  /// No description provided for @appIconOptionDarkMonoTitle.
  ///
  /// In ja, this message translates to:
  /// **'ダーク・単色'**
  String get appIconOptionDarkMonoTitle;

  /// No description provided for @language.
  ///
  /// In ja, this message translates to:
  /// **'言語'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In ja, this message translates to:
  /// **'端末の設定に従う'**
  String get languageSystem;

  /// No description provided for @voiceInput.
  ///
  /// In ja, this message translates to:
  /// **'音声入力'**
  String get voiceInput;

  /// No description provided for @pushNotifications.
  ///
  /// In ja, this message translates to:
  /// **'プッシュ通知'**
  String get pushNotifications;

  /// No description provided for @pushNotificationsSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC で動くセッションの通知を受け取ります'**
  String get pushNotificationsSubtitle;

  /// No description provided for @pushNotificationsUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'Firebase 設定後に利用できます'**
  String get pushNotificationsUnavailable;

  /// No description provided for @version.
  ///
  /// In ja, this message translates to:
  /// **'バージョン'**
  String get version;

  /// No description provided for @loading.
  ///
  /// In ja, this message translates to:
  /// **'読み込み中...'**
  String get loading;

  /// No description provided for @loadingSessions.
  ///
  /// In ja, this message translates to:
  /// **'セッション一覧を読み込み中...'**
  String get loadingSessions;

  /// No description provided for @setupGuideSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'初めての方はこちら'**
  String get setupGuideSubtitle;

  /// No description provided for @openSourceLicenses.
  ///
  /// In ja, this message translates to:
  /// **'オープンソースライセンス'**
  String get openSourceLicenses;

  /// No description provided for @githubRepository.
  ///
  /// In ja, this message translates to:
  /// **'GitHub リポジトリ'**
  String get githubRepository;

  /// No description provided for @changelog.
  ///
  /// In ja, this message translates to:
  /// **'変更履歴'**
  String get changelog;

  /// No description provided for @changelogTitle.
  ///
  /// In ja, this message translates to:
  /// **'変更履歴'**
  String get changelogTitle;

  /// No description provided for @showAllMain.
  ///
  /// In ja, this message translates to:
  /// **'すべて表示 (main)'**
  String get showAllMain;

  /// No description provided for @changelogFetchError.
  ///
  /// In ja, this message translates to:
  /// **'変更履歴の取得に失敗しました'**
  String get changelogFetchError;

  /// No description provided for @fcmBridgeNotInitialized.
  ///
  /// In ja, this message translates to:
  /// **'Bridge が未初期化です'**
  String get fcmBridgeNotInitialized;

  /// No description provided for @fcmTokenFailed.
  ///
  /// In ja, this message translates to:
  /// **'FCM token を取得できませんでした'**
  String get fcmTokenFailed;

  /// No description provided for @fcmRegistrationFailed.
  ///
  /// In ja, this message translates to:
  /// **'通知の登録に失敗しました'**
  String get fcmRegistrationFailed;

  /// No description provided for @fcmEnabled.
  ///
  /// In ja, this message translates to:
  /// **'通知を有効化しました'**
  String get fcmEnabled;

  /// No description provided for @fcmEnabledPending.
  ///
  /// In ja, this message translates to:
  /// **'再接続後に通知登録します'**
  String get fcmEnabledPending;

  /// No description provided for @fcmDisabled.
  ///
  /// In ja, this message translates to:
  /// **'通知を無効化しました'**
  String get fcmDisabled;

  /// No description provided for @fcmDisabledPending.
  ///
  /// In ja, this message translates to:
  /// **'再接続後に通知解除します'**
  String get fcmDisabledPending;

  /// No description provided for @pushPrivacyMode.
  ///
  /// In ja, this message translates to:
  /// **'プライバシーモード'**
  String get pushPrivacyMode;

  /// No description provided for @pushPrivacyModeSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'通知にプロジェクト名や内容を含めない'**
  String get pushPrivacyModeSubtitle;

  /// No description provided for @updateNotificationLanguage.
  ///
  /// In ja, this message translates to:
  /// **'通知言語を更新'**
  String get updateNotificationLanguage;

  /// No description provided for @notificationLanguageUpdated.
  ///
  /// In ja, this message translates to:
  /// **'通知言語を更新しました'**
  String get notificationLanguageUpdated;

  /// No description provided for @defaultNotRecommended.
  ///
  /// In ja, this message translates to:
  /// **'Default（非推奨）'**
  String get defaultNotRecommended;

  /// No description provided for @imageAttached.
  ///
  /// In ja, this message translates to:
  /// **'画像添付'**
  String get imageAttached;

  /// No description provided for @usageConnectToView.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC に接続すると利用量を表示できます'**
  String get usageConnectToView;

  /// No description provided for @usageFetchFailed.
  ///
  /// In ja, this message translates to:
  /// **'取得に失敗しました'**
  String get usageFetchFailed;

  /// No description provided for @usageFiveHour.
  ///
  /// In ja, this message translates to:
  /// **'5時間'**
  String get usageFiveHour;

  /// No description provided for @usageSevenDay.
  ///
  /// In ja, this message translates to:
  /// **'7日間'**
  String get usageSevenDay;

  /// No description provided for @settingsUsageSectionTitle.
  ///
  /// In ja, this message translates to:
  /// **'利用量'**
  String get settingsUsageSectionTitle;

  /// No description provided for @settingsUsageNoData.
  ///
  /// In ja, this message translates to:
  /// **'利用量データが見つかりませんでした。'**
  String get settingsUsageNoData;

  /// No description provided for @settingsUsageAllHidden.
  ///
  /// In ja, this message translates to:
  /// **'すべての利用量項目が非表示になっています。'**
  String get settingsUsageAllHidden;

  /// No description provided for @usageVisibilityTitle.
  ///
  /// In ja, this message translates to:
  /// **'表示する利用量'**
  String get usageVisibilityTitle;

  /// No description provided for @usageVisibilityDescription.
  ///
  /// In ja, this message translates to:
  /// **'セッション一覧と設定画面に表示するツール・枠を選びます。'**
  String get usageVisibilityDescription;

  /// No description provided for @usageVisibilityButtonTooltip.
  ///
  /// In ja, this message translates to:
  /// **'表示項目の設定'**
  String get usageVisibilityButtonTooltip;

  /// No description provided for @usageSummaryItemsTitle.
  ///
  /// In ja, this message translates to:
  /// **'セッション一覧の表示項目'**
  String get usageSummaryItemsTitle;

  /// No description provided for @usageSummaryItemsDescription.
  ///
  /// In ja, this message translates to:
  /// **'セッション一覧のヘッダーに表示する枠を選びます。ツールの並び順は新規セッションシートに合わせます。'**
  String get usageSummaryItemsDescription;

  /// No description provided for @usageSummaryPreviewLabel.
  ///
  /// In ja, this message translates to:
  /// **'プレビュー'**
  String get usageSummaryPreviewLabel;

  /// No description provided for @usageSummaryItemsReset.
  ///
  /// In ja, this message translates to:
  /// **'既定に戻す'**
  String get usageSummaryItemsReset;

  /// No description provided for @usageSummarySmartTitle.
  ///
  /// In ja, this message translates to:
  /// **'スマート表示'**
  String get usageSummarySmartTitle;

  /// No description provided for @usageSummarySmartDescription.
  ///
  /// In ja, this message translates to:
  /// **'週の枠を使い切ったツールは 1w だけを表示します。'**
  String get usageSummarySmartDescription;

  /// No description provided for @usageDisplayModeRemaining.
  ///
  /// In ja, this message translates to:
  /// **'残量'**
  String get usageDisplayModeRemaining;

  /// No description provided for @usageDisplayModeUsed.
  ///
  /// In ja, this message translates to:
  /// **'使用量'**
  String get usageDisplayModeUsed;

  /// No description provided for @usageOpenSettingsHint.
  ///
  /// In ja, this message translates to:
  /// **'利用量の詳細を開く'**
  String get usageOpenSettingsHint;

  /// No description provided for @usagePaceOnTrack.
  ///
  /// In ja, this message translates to:
  /// **'順調'**
  String get usagePaceOnTrack;

  /// No description provided for @usagePaceSlightlyAhead.
  ///
  /// In ja, this message translates to:
  /// **'やや速い'**
  String get usagePaceSlightlyAhead;

  /// No description provided for @usagePaceAhead.
  ///
  /// In ja, this message translates to:
  /// **'速い'**
  String get usagePaceAhead;

  /// No description provided for @usagePaceFarAhead.
  ///
  /// In ja, this message translates to:
  /// **'かなり速い'**
  String get usagePaceFarAhead;

  /// No description provided for @usagePaceSlightlyBehind.
  ///
  /// In ja, this message translates to:
  /// **'やや余裕'**
  String get usagePaceSlightlyBehind;

  /// No description provided for @usagePaceBehind.
  ///
  /// In ja, this message translates to:
  /// **'余裕あり'**
  String get usagePaceBehind;

  /// No description provided for @usagePaceFarBehind.
  ///
  /// In ja, this message translates to:
  /// **'かなり余裕'**
  String get usagePaceFarBehind;

  /// No description provided for @usagePaceExpected.
  ///
  /// In ja, this message translates to:
  /// **'目安 {percent}% 使用'**
  String usagePaceExpected(int percent);

  /// No description provided for @usagePaceWillLast.
  ///
  /// In ja, this message translates to:
  /// **'このペースならリセットまで持つ見込み'**
  String get usagePaceWillLast;

  /// No description provided for @usagePaceRunsOutIn.
  ///
  /// In ja, this message translates to:
  /// **'このペースだと約 {duration} で上限の見込み'**
  String usagePaceRunsOutIn(String duration);

  /// No description provided for @usagePaceAtLimit.
  ///
  /// In ja, this message translates to:
  /// **'上限に到達しています'**
  String get usagePaceAtLimit;

  /// No description provided for @usageCompactResetIn.
  ///
  /// In ja, this message translates to:
  /// **'{duration}後にリセット'**
  String usageCompactResetIn(String duration);

  /// No description provided for @usageCompactRunsOutIn.
  ///
  /// In ja, this message translates to:
  /// **'{duration}で上限'**
  String usageCompactRunsOutIn(String duration);

  /// No description provided for @settingsNewSessionTabs.
  ///
  /// In ja, this message translates to:
  /// **'新規セッションタブ'**
  String get settingsNewSessionTabs;

  /// No description provided for @settingsNewSessionTabsDescription.
  ///
  /// In ja, this message translates to:
  /// **'新規セッションで表示する AI ツールの並び順を変更できます。'**
  String get settingsNewSessionTabsDescription;

  /// No description provided for @showHiddenDirectories.
  ///
  /// In ja, this message translates to:
  /// **'隠しフォルダを表示'**
  String get showHiddenDirectories;

  /// No description provided for @showHiddenDirectoriesSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'新規セッションのフォルダ選択に「.」で始まるフォルダを表示します。'**
  String get showHiddenDirectoriesSubtitle;

  /// No description provided for @bridgeStatusLocal.
  ///
  /// In ja, this message translates to:
  /// **'この端末に接続中'**
  String get bridgeStatusLocal;

  /// No description provided for @bridgeStatusLan.
  ///
  /// In ja, this message translates to:
  /// **'LAN で接続中'**
  String get bridgeStatusLan;

  /// No description provided for @bridgeStatusTailscale.
  ///
  /// In ja, this message translates to:
  /// **'Tailscale で接続中'**
  String get bridgeStatusTailscale;

  /// No description provided for @bridgeStatusSsh.
  ///
  /// In ja, this message translates to:
  /// **'SSH で接続中'**
  String get bridgeStatusSsh;

  /// No description provided for @bridgeStatusConnected.
  ///
  /// In ja, this message translates to:
  /// **'接続中'**
  String get bridgeStatusConnected;

  /// No description provided for @bridgeStatusReconnecting.
  ///
  /// In ja, this message translates to:
  /// **'再接続中…'**
  String get bridgeStatusReconnecting;

  /// No description provided for @showBridgeNameInSessionList.
  ///
  /// In ja, this message translates to:
  /// **'接続先の名前を表示'**
  String get showBridgeNameInSessionList;

  /// No description provided for @showBridgeNameInSessionListSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'接続中の Mac / PC の名前をセッション一覧のヘッダーに表示します。'**
  String get showBridgeNameInSessionListSubtitle;

  /// No description provided for @prioritizePinnedRunningSessions.
  ///
  /// In ja, this message translates to:
  /// **'ピン留めした実行中セッションを上に表示'**
  String get prioritizePinnedRunningSessions;

  /// No description provided for @prioritizePinnedRunningSessionsSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'ピン留めしたセッションと、ピン留めしたプロジェクトのセッションを実行中セッションの先頭に並べます。オフにすると、ピン留めしても並び順は変わりません。'**
  String get prioritizePinnedRunningSessionsSubtitle;

  /// No description provided for @autoRenameCodexSessions.
  ///
  /// In ja, this message translates to:
  /// **'自動Rename (Codex)'**
  String get autoRenameCodexSessions;

  /// No description provided for @autoRenameCodexSessionsSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'最初のエージェント応答後に Codex セッションへ自動で名前を付ける'**
  String get autoRenameCodexSessionsSubtitle;

  /// No description provided for @showExtendedCodexEfforts.
  ///
  /// In ja, this message translates to:
  /// **'Effortスライダーに Max / Ultra を表示'**
  String get showExtendedCodexEfforts;

  /// No description provided for @showExtendedCodexEffortsSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'選択した Codex モデルが対応している場合、スライダーに Max と Ultra を追加します'**
  String get showExtendedCodexEffortsSubtitle;

  /// No description provided for @autoRenameClaudeSessions.
  ///
  /// In ja, this message translates to:
  /// **'自動Rename (Claude)'**
  String get autoRenameClaudeSessions;

  /// No description provided for @autoRenameClaudeSessionsSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'最初のエージェント応答後に Claude セッションへ自動で名前を付ける。API Key 利用時は追加の従量課金が発生します。'**
  String get autoRenameClaudeSessionsSubtitle;

  /// No description provided for @newSessionTabCodex.
  ///
  /// In ja, this message translates to:
  /// **'Codex'**
  String get newSessionTabCodex;

  /// No description provided for @newSessionTabClaudeCode.
  ///
  /// In ja, this message translates to:
  /// **'Claude'**
  String get newSessionTabClaudeCode;

  /// No description provided for @usageResetAt.
  ///
  /// In ja, this message translates to:
  /// **'リセット: {time}'**
  String usageResetAt(String time);

  /// No description provided for @usageAlreadyReset.
  ///
  /// In ja, this message translates to:
  /// **'リセット済み'**
  String get usageAlreadyReset;

  /// No description provided for @attachedImages.
  ///
  /// In ja, this message translates to:
  /// **'添付画像 ({count})'**
  String attachedImages(int count);

  /// No description provided for @attachedImagesNoCount.
  ///
  /// In ja, this message translates to:
  /// **'添付画像'**
  String get attachedImagesNoCount;

  /// No description provided for @failedToFetchImages.
  ///
  /// In ja, this message translates to:
  /// **'画像を取得できませんでした'**
  String get failedToFetchImages;

  /// No description provided for @responseTimedOut.
  ///
  /// In ja, this message translates to:
  /// **'応答がタイムアウトしました'**
  String get responseTimedOut;

  /// No description provided for @failedToFetchImagesWithError.
  ///
  /// In ja, this message translates to:
  /// **'画像の取得に失敗しました: {error}'**
  String failedToFetchImagesWithError(String error);

  /// No description provided for @retry.
  ///
  /// In ja, this message translates to:
  /// **'リトライ'**
  String get retry;

  /// No description provided for @codexWriterConflictGuidance.
  ///
  /// In ja, this message translates to:
  /// **'Codex Desktop または Codex App を閉じてから、もう一度お試しください。'**
  String get codexWriterConflictGuidance;

  /// No description provided for @resumePathNotAllowed.
  ///
  /// In ja, this message translates to:
  /// **'「{path}」はBridgeの許可フォルダ外です。BRIDGE_ALLOWED_DIRS（カンマ区切り）に追加してBridgeを再起動してください。'**
  String resumePathNotAllowed(String path);

  /// No description provided for @clipboardNotAvailable.
  ///
  /// In ja, this message translates to:
  /// **'クリップボードにアクセスできません'**
  String get clipboardNotAvailable;

  /// No description provided for @failedToLoadImage.
  ///
  /// In ja, this message translates to:
  /// **'画像の読み込みに失敗しました'**
  String get failedToLoadImage;

  /// No description provided for @generatedImagePromptLabel.
  ///
  /// In ja, this message translates to:
  /// **'プロンプト'**
  String get generatedImagePromptLabel;

  /// No description provided for @generatedImageDetailsLabel.
  ///
  /// In ja, this message translates to:
  /// **'詳細'**
  String get generatedImageDetailsLabel;

  /// No description provided for @generatedImageHideDetailsLabel.
  ///
  /// In ja, this message translates to:
  /// **'詳細を閉じる'**
  String get generatedImageHideDetailsLabel;

  /// No description provided for @generatedImageStatusLabel.
  ///
  /// In ja, this message translates to:
  /// **'ステータス'**
  String get generatedImageStatusLabel;

  /// No description provided for @generatedImageSavedPathLabel.
  ///
  /// In ja, this message translates to:
  /// **'保存先'**
  String get generatedImageSavedPathLabel;

  /// No description provided for @previousImage.
  ///
  /// In ja, this message translates to:
  /// **'前の画像'**
  String get previousImage;

  /// No description provided for @nextImage.
  ///
  /// In ja, this message translates to:
  /// **'次の画像'**
  String get nextImage;

  /// No description provided for @generatedImagePositionLabel.
  ///
  /// In ja, this message translates to:
  /// **'生成画像 {current} / {total}'**
  String generatedImagePositionLabel(int current, int total);

  /// No description provided for @noImageInClipboard.
  ///
  /// In ja, this message translates to:
  /// **'クリップボードに画像がありません'**
  String get noImageInClipboard;

  /// No description provided for @failedToReadClipboard.
  ///
  /// In ja, this message translates to:
  /// **'クリップボードの読み取りに失敗しました'**
  String get failedToReadClipboard;

  /// No description provided for @imageLimitReached.
  ///
  /// In ja, this message translates to:
  /// **'画像は最大{max}枚までです'**
  String imageLimitReached(int max);

  /// No description provided for @imageLimitTruncated.
  ///
  /// In ja, this message translates to:
  /// **'最初の{max}枚のみ添付しました（{dropped}枚を除外）'**
  String imageLimitTruncated(int max, int dropped);

  /// No description provided for @selectFromGallery.
  ///
  /// In ja, this message translates to:
  /// **'ギャラリーから選択'**
  String get selectFromGallery;

  /// No description provided for @pasteFromClipboard.
  ///
  /// In ja, this message translates to:
  /// **'クリップボードから貼付'**
  String get pasteFromClipboard;

  /// No description provided for @pasteImage.
  ///
  /// In ja, this message translates to:
  /// **'画像をペースト'**
  String get pasteImage;

  /// No description provided for @voiceInputLanguage.
  ///
  /// In ja, this message translates to:
  /// **'音声入力の言語'**
  String get voiceInputLanguage;

  /// No description provided for @hideVoiceInput.
  ///
  /// In ja, this message translates to:
  /// **'音声入力ボタンを非表示'**
  String get hideVoiceInput;

  /// No description provided for @hideVoiceInputSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'サードパーティの音声入力キーボードを利用する場合に便利'**
  String get hideVoiceInputSubtitle;

  /// No description provided for @openGalleryDirectly.
  ///
  /// In ja, this message translates to:
  /// **'画像ボタンでギャラリーを直接開く'**
  String get openGalleryDirectly;

  /// No description provided for @openGalleryDirectlySubtitle.
  ///
  /// In ja, this message translates to:
  /// **'すぐに画像選択を開始します。長押しで添付メニューを開けます'**
  String get openGalleryDirectlySubtitle;

  /// No description provided for @archive.
  ///
  /// In ja, this message translates to:
  /// **'アーカイブ'**
  String get archive;

  /// No description provided for @archiveConfirm.
  ///
  /// In ja, this message translates to:
  /// **'このセッションをアーカイブしますか？'**
  String get archiveConfirm;

  /// No description provided for @archiveConfirmMessage.
  ///
  /// In ja, this message translates to:
  /// **'セッションは一覧から非表示になります。Claude Codeからは引き続きアクセスできます。'**
  String get archiveConfirmMessage;

  /// No description provided for @sessionArchived.
  ///
  /// In ja, this message translates to:
  /// **'セッションをアーカイブしました'**
  String get sessionArchived;

  /// No description provided for @archiveFailed.
  ///
  /// In ja, this message translates to:
  /// **'セッションのアーカイブに失敗しました'**
  String get archiveFailed;

  /// No description provided for @archiveFailedWithError.
  ///
  /// In ja, this message translates to:
  /// **'セッションのアーカイブに失敗しました: {error}'**
  String archiveFailedWithError(String error);

  /// No description provided for @noRecentSessions.
  ///
  /// In ja, this message translates to:
  /// **'最近のセッションはありません'**
  String get noRecentSessions;

  /// No description provided for @noSessionsMatchFilters.
  ///
  /// In ja, this message translates to:
  /// **'現在のフィルター条件に一致するセッションがありません'**
  String get noSessionsMatchFilters;

  /// No description provided for @adjustFiltersAndSearch.
  ///
  /// In ja, this message translates to:
  /// **'フィルター条件や検索語を変更してください'**
  String get adjustFiltersAndSearch;

  /// No description provided for @tooltipDisplayMode.
  ///
  /// In ja, this message translates to:
  /// **'カードに表示するメッセージを切替'**
  String get tooltipDisplayMode;

  /// No description provided for @tooltipProviderFilter.
  ///
  /// In ja, this message translates to:
  /// **'AIツールで絞り込み'**
  String get tooltipProviderFilter;

  /// No description provided for @tooltipProjectFilter.
  ///
  /// In ja, this message translates to:
  /// **'プロジェクトで絞り込み'**
  String get tooltipProjectFilter;

  /// No description provided for @tooltipNamedOnly.
  ///
  /// In ja, this message translates to:
  /// **'名前を付けたセッションのみ'**
  String get tooltipNamedOnly;

  /// No description provided for @tooltipIndent.
  ///
  /// In ja, this message translates to:
  /// **'インデントを増やす'**
  String get tooltipIndent;

  /// No description provided for @tooltipDedent.
  ///
  /// In ja, this message translates to:
  /// **'インデントを減らす'**
  String get tooltipDedent;

  /// No description provided for @tooltipSlashCommand.
  ///
  /// In ja, this message translates to:
  /// **'コマンド・スキルを入力'**
  String get tooltipSlashCommand;

  /// No description provided for @tooltipMention.
  ///
  /// In ja, this message translates to:
  /// **'ファイル・プラグインをメンション'**
  String get tooltipMention;

  /// No description provided for @tooltipDollarMention.
  ///
  /// In ja, this message translates to:
  /// **'スキル・アプリを入力'**
  String get tooltipDollarMention;

  /// No description provided for @tooltipSkill.
  ///
  /// In ja, this message translates to:
  /// **'スキルを入力'**
  String get tooltipSkill;

  /// No description provided for @tooltipPermissionMode.
  ///
  /// In ja, this message translates to:
  /// **'パーミッションモード'**
  String get tooltipPermissionMode;

  /// No description provided for @tooltipAttachImage.
  ///
  /// In ja, this message translates to:
  /// **'画像を添付'**
  String get tooltipAttachImage;

  /// No description provided for @promptHistorySearchHint.
  ///
  /// In ja, this message translates to:
  /// **'履歴を検索'**
  String get promptHistorySearchHint;

  /// No description provided for @promptHistoryNoSearchResults.
  ///
  /// In ja, this message translates to:
  /// **'一致するプロンプトがありません'**
  String get promptHistoryNoSearchResults;

  /// No description provided for @promptHistoryKeyboardHint.
  ///
  /// In ja, this message translates to:
  /// **'↑↓ で選択 · Enter で挿入 · Esc で閉じる'**
  String get promptHistoryKeyboardHint;

  /// No description provided for @optionPaletteKeyboardHint.
  ///
  /// In ja, this message translates to:
  /// **'数字キーで即決 · ↑↓ で選択 · Enter で決定 · Esc で閉じる'**
  String get optionPaletteKeyboardHint;

  /// No description provided for @shortcutRecallPrompt.
  ///
  /// In ja, this message translates to:
  /// **'以前のプロンプトを呼び出す（入力欄が空のとき）'**
  String get shortcutRecallPrompt;

  /// No description provided for @tooltipPromptHistory.
  ///
  /// In ja, this message translates to:
  /// **'プロンプト履歴を開く'**
  String get tooltipPromptHistory;

  /// No description provided for @tooltipVoiceInput.
  ///
  /// In ja, this message translates to:
  /// **'音声入力を開始'**
  String get tooltipVoiceInput;

  /// No description provided for @tooltipStopRecording.
  ///
  /// In ja, this message translates to:
  /// **'録音を停止'**
  String get tooltipStopRecording;

  /// No description provided for @voiceInputUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'音声入力を利用できません。設定でマイクと音声認識へのアクセスを許可してください。'**
  String get voiceInputUnavailable;

  /// No description provided for @tooltipSendMessage.
  ///
  /// In ja, this message translates to:
  /// **'メッセージを送信'**
  String get tooltipSendMessage;

  /// No description provided for @tooltipRemoveImage.
  ///
  /// In ja, this message translates to:
  /// **'画像を削除'**
  String get tooltipRemoveImage;

  /// No description provided for @tooltipClearDiff.
  ///
  /// In ja, this message translates to:
  /// **'Diff選択を解除'**
  String get tooltipClearDiff;

  /// No description provided for @showMore.
  ///
  /// In ja, this message translates to:
  /// **'もっと見る'**
  String get showMore;

  /// No description provided for @showLess.
  ///
  /// In ja, this message translates to:
  /// **'閉じる'**
  String get showLess;

  /// No description provided for @authErrorTitle.
  ///
  /// In ja, this message translates to:
  /// **'Claudeの再ログインが必要です'**
  String get authErrorTitle;

  /// No description provided for @authErrorBody.
  ///
  /// In ja, this message translates to:
  /// **'接続先の Mac / PC で Claude に再ログインしてください。'**
  String get authErrorBody;

  /// No description provided for @authErrorPrimaryCommandLabel.
  ///
  /// In ja, this message translates to:
  /// **'手順1'**
  String get authErrorPrimaryCommandLabel;

  /// No description provided for @authErrorSecondaryCommandLabel.
  ///
  /// In ja, this message translates to:
  /// **'手順2'**
  String get authErrorSecondaryCommandLabel;

  /// No description provided for @authErrorAlternativeLabel.
  ///
  /// In ja, this message translates to:
  /// **'シェルから実行する場合'**
  String get authErrorAlternativeLabel;

  /// No description provided for @claudeOAuthOptInTitle.
  ///
  /// In ja, this message translates to:
  /// **'サブスクリプション認証には明示的な有効化が必要です'**
  String get claudeOAuthOptInTitle;

  /// No description provided for @claudeOAuthOptInBody.
  ///
  /// In ja, this message translates to:
  /// **'Anthropicはホストされた未改変のClaude Codeへのユーザー自身のログインを認める一方、Agent SDKガイドでは第三者製品にAPIキーを案内しています。そのためSozoroではサブスクリプション認証をデフォルトで無効にしています。'**
  String get claudeOAuthOptInBody;

  /// No description provided for @claudeOAuthOptInHint.
  ///
  /// In ja, this message translates to:
  /// **'詳細を確認し、接続先の Mac / PC で設定して再起動してください。不確実性を避ける場合はAPIキーを利用できます:'**
  String get claudeOAuthOptInHint;

  /// No description provided for @authHelpTitle.
  ///
  /// In ja, this message translates to:
  /// **'認証トラブルシューティング'**
  String get authHelpTitle;

  /// No description provided for @authHelpFetchError.
  ///
  /// In ja, this message translates to:
  /// **'トラブルシューティングガイドを読み込めませんでした'**
  String get authHelpFetchError;

  /// No description provided for @authHelpButton.
  ///
  /// In ja, this message translates to:
  /// **'手順を見る'**
  String get authHelpButton;

  /// No description provided for @authHelpLanguageJa.
  ///
  /// In ja, this message translates to:
  /// **'日本語'**
  String get authHelpLanguageJa;

  /// No description provided for @authHelpLanguageEn.
  ///
  /// In ja, this message translates to:
  /// **'English'**
  String get authHelpLanguageEn;

  /// No description provided for @authHelpLanguageZhHans.
  ///
  /// In ja, this message translates to:
  /// **'简体中文'**
  String get authHelpLanguageZhHans;

  /// No description provided for @authHelpLanguageKo.
  ///
  /// In ja, this message translates to:
  /// **'한국어'**
  String get authHelpLanguageKo;

  /// No description provided for @terminalApp.
  ///
  /// In ja, this message translates to:
  /// **'ターミナルアプリ'**
  String get terminalApp;

  /// No description provided for @terminalAppSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'外部ターミナルアプリでプロジェクトを開く'**
  String get terminalAppSubtitle;

  /// No description provided for @terminalAppNone.
  ///
  /// In ja, this message translates to:
  /// **'未設定'**
  String get terminalAppNone;

  /// No description provided for @terminalAppCustom.
  ///
  /// In ja, this message translates to:
  /// **'カスタム'**
  String get terminalAppCustom;

  /// No description provided for @terminalAppName.
  ///
  /// In ja, this message translates to:
  /// **'アプリ名'**
  String get terminalAppName;

  /// No description provided for @terminalUrlTemplate.
  ///
  /// In ja, this message translates to:
  /// **'URL テンプレート'**
  String get terminalUrlTemplate;

  /// No description provided for @terminalUrlTemplateHint.
  ///
  /// In ja, this message translates to:
  /// **'変数: host, user, port, project_path'**
  String get terminalUrlTemplateHint;

  /// No description provided for @terminalSshUser.
  ///
  /// In ja, this message translates to:
  /// **'SSH ユーザー'**
  String get terminalSshUser;

  /// No description provided for @terminalSshUserHint.
  ///
  /// In ja, this message translates to:
  /// **'未入力時は接続先の SSH ユーザーを使用'**
  String get terminalSshUserHint;

  /// No description provided for @openInTerminal.
  ///
  /// In ja, this message translates to:
  /// **'ターミナルで開く'**
  String get openInTerminal;

  /// No description provided for @terminalAppNotInstalled.
  ///
  /// In ja, this message translates to:
  /// **'ターミナルアプリを開けませんでした'**
  String get terminalAppNotInstalled;

  /// No description provided for @terminalAppExperimental.
  ///
  /// In ja, this message translates to:
  /// **'プレビュー'**
  String get terminalAppExperimental;

  /// No description provided for @terminalAppExperimentalNote.
  ///
  /// In ja, this message translates to:
  /// **'この機能はプレビュー版です。プリセットはアプリや環境によって動作しない場合があります。新しいプリセットの追加は GitHub で歓迎しています！'**
  String get terminalAppExperimentalNote;

  /// No description provided for @sectionSpread.
  ///
  /// In ja, this message translates to:
  /// **'Sozoro を広める'**
  String get sectionSpread;

  /// No description provided for @spreadAppealMessage.
  ///
  /// In ja, this message translates to:
  /// **'Sozoro はまだ利用者が少なく、このままだと開発を続けるのが難しい状況です。気に入っていたら、ストア評価（星だけでOK）や知り合いへの紹介で応援してください。'**
  String get spreadAppealMessage;

  /// No description provided for @shareApp.
  ///
  /// In ja, this message translates to:
  /// **'SNSでシェア'**
  String get shareApp;

  /// No description provided for @shareAppSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'同僚や友人に紹介する'**
  String get shareAppSubtitle;

  /// No description provided for @shareText.
  ///
  /// In ja, this message translates to:
  /// **'Sozoro: Claude & Codex\nスマホからコーディングエージェントを操作できるアプリ 📱\n#Sozoro\n{url}'**
  String shareText(String url);

  /// No description provided for @starOnGithub.
  ///
  /// In ja, this message translates to:
  /// **'GitHub にスターする'**
  String get starOnGithub;

  /// No description provided for @rateOnStore.
  ///
  /// In ja, this message translates to:
  /// **'App Store で評価する'**
  String get rateOnStore;

  /// No description provided for @rateOnStoreAndroid.
  ///
  /// In ja, this message translates to:
  /// **'Google Play で評価する'**
  String get rateOnStoreAndroid;

  /// No description provided for @supporterTitle.
  ///
  /// In ja, this message translates to:
  /// **'Supporter'**
  String get supporterTitle;

  /// No description provided for @supporterMonthlyTitle.
  ///
  /// In ja, this message translates to:
  /// **'月額サポーター'**
  String get supporterMonthlyTitle;

  /// No description provided for @supporterMonthlyPlusTitle.
  ///
  /// In ja, this message translates to:
  /// **'月額サポーター Plus'**
  String get supporterMonthlyPlusTitle;

  /// No description provided for @supporterSnackTitle.
  ///
  /// In ja, this message translates to:
  /// **'おやつで応援'**
  String get supporterSnackTitle;

  /// No description provided for @supporterCoffeeTitle.
  ///
  /// In ja, this message translates to:
  /// **'ドリンクで応援'**
  String get supporterCoffeeTitle;

  /// No description provided for @supporterLunchTitle.
  ///
  /// In ja, this message translates to:
  /// **'ランチで応援'**
  String get supporterLunchTitle;

  /// No description provided for @supporterStatusActive.
  ///
  /// In ja, this message translates to:
  /// **'Sozoro を応援してくれてありがとうございます。'**
  String get supporterStatusActive;

  /// No description provided for @supporterStatusInactive.
  ///
  /// In ja, this message translates to:
  /// **'アプリは無料のまま。継続開発を応援できます。'**
  String get supporterStatusInactive;

  /// No description provided for @supporterStatusLoading.
  ///
  /// In ja, this message translates to:
  /// **'応援状態を確認しています...'**
  String get supporterStatusLoading;

  /// No description provided for @supportEntryInactiveTitle.
  ///
  /// In ja, this message translates to:
  /// **'応援する'**
  String get supportEntryInactiveTitle;

  /// No description provided for @supportEntryInactiveSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'Sozoro が気に入ったら、継続開発を応援してもらえるとうれしいです。'**
  String get supportEntryInactiveSubtitle;

  /// No description provided for @supportEntryOneTimeTitle.
  ///
  /// In ja, this message translates to:
  /// **'応援ありがとう'**
  String get supportEntryOneTimeTitle;

  /// No description provided for @supportEntryOneTimeSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'これまでの応援、ありがとうございます。'**
  String get supportEntryOneTimeSubtitle;

  /// No description provided for @supportEntryActiveTitle.
  ///
  /// In ja, this message translates to:
  /// **'応援中'**
  String get supportEntryActiveTitle;

  /// No description provided for @supportEntryActiveSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'いつもありがとうございます。{date}から応援中です。'**
  String supportEntryActiveSubtitle(String date);

  /// No description provided for @supporterMonthlyDescription.
  ///
  /// In ja, this message translates to:
  /// **'継続的な開発を後押し'**
  String get supporterMonthlyDescription;

  /// No description provided for @supporterMonthlyPerkLabel.
  ///
  /// In ja, this message translates to:
  /// **'アプリアイコン変更特典付き'**
  String get supporterMonthlyPerkLabel;

  /// No description provided for @supporterSnackDescription.
  ///
  /// In ja, this message translates to:
  /// **'おやつを1つおごる'**
  String get supporterSnackDescription;

  /// No description provided for @supporterCoffeeDescription.
  ///
  /// In ja, this message translates to:
  /// **'ドリンクを1杯おごる'**
  String get supporterCoffeeDescription;

  /// No description provided for @supporterLunchDescription.
  ///
  /// In ja, this message translates to:
  /// **'ランチを1食おごる'**
  String get supporterLunchDescription;

  /// No description provided for @supporterBuyButton.
  ///
  /// In ja, this message translates to:
  /// **'応援する'**
  String get supporterBuyButton;

  /// No description provided for @supporterActiveButton.
  ///
  /// In ja, this message translates to:
  /// **'応援中'**
  String get supporterActiveButton;

  /// No description provided for @supporterSubscribedButton.
  ///
  /// In ja, this message translates to:
  /// **'購読中'**
  String get supporterSubscribedButton;

  /// No description provided for @supporterRestoreButton.
  ///
  /// In ja, this message translates to:
  /// **'購入を復元'**
  String get supporterRestoreButton;

  /// No description provided for @supporterRetryButton.
  ///
  /// In ja, this message translates to:
  /// **'再試行'**
  String get supporterRetryButton;

  /// No description provided for @supporterProductsUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'現在利用できる応援プランがありません。'**
  String get supporterProductsUnavailable;

  /// No description provided for @supporterRestoreNoticeTitle.
  ///
  /// In ja, this message translates to:
  /// **'購入の復元について'**
  String get supporterRestoreNoticeTitle;

  /// No description provided for @supporterRestoreNoticeBody.
  ///
  /// In ja, this message translates to:
  /// **'購入の復元は同じ Apple ID または Google アカウントで利用できます。iOS と Android の間で応援状態は共有されません。'**
  String get supporterRestoreNoticeBody;

  /// No description provided for @supporterSummaryTitle.
  ///
  /// In ja, this message translates to:
  /// **'応援サマリー'**
  String get supporterSummaryTitle;

  /// No description provided for @supporterSummarySinceChip.
  ///
  /// In ja, this message translates to:
  /// **'{date}から応援中'**
  String supporterSummarySinceChip(String date);

  /// No description provided for @supporterSummaryStreakChip.
  ///
  /// In ja, this message translates to:
  /// **'継続 {duration}'**
  String supporterSummaryStreakChip(String duration);

  /// No description provided for @supporterSummaryOneTimeCount.
  ///
  /// In ja, this message translates to:
  /// **'単発 ×{count}'**
  String supporterSummaryOneTimeCount(int count);

  /// No description provided for @supporterSummarySnackCount.
  ///
  /// In ja, this message translates to:
  /// **'おやつ ×{count}'**
  String supporterSummarySnackCount(int count);

  /// No description provided for @supporterSummaryCoffeeCount.
  ///
  /// In ja, this message translates to:
  /// **'ドリンク ×{count}'**
  String supporterSummaryCoffeeCount(int count);

  /// No description provided for @supporterSummaryLunchCount.
  ///
  /// In ja, this message translates to:
  /// **'ランチ ×{count}'**
  String supporterSummaryLunchCount(int count);

  /// No description provided for @supporterSummaryLessThanMonth.
  ///
  /// In ja, this message translates to:
  /// **'1か月未満'**
  String get supporterSummaryLessThanMonth;

  /// No description provided for @supporterSummaryDurationMonths.
  ///
  /// In ja, this message translates to:
  /// **'{count}か月'**
  String supporterSummaryDurationMonths(int count);

  /// No description provided for @supporterSummarySinceLabel.
  ///
  /// In ja, this message translates to:
  /// **'応援開始'**
  String get supporterSummarySinceLabel;

  /// No description provided for @supporterSummaryStreakLabel.
  ///
  /// In ja, this message translates to:
  /// **'継続'**
  String get supporterSummaryStreakLabel;

  /// No description provided for @supporterSummaryOngoingLabel.
  ///
  /// In ja, this message translates to:
  /// **'継続中'**
  String get supporterSummaryOngoingLabel;

  /// No description provided for @supporterSummarySupportPeriodLabel.
  ///
  /// In ja, this message translates to:
  /// **'応援期間'**
  String get supporterSummarySupportPeriodLabel;

  /// No description provided for @supporterImpactTitle.
  ///
  /// In ja, this message translates to:
  /// **'応援でできること'**
  String get supporterImpactTitle;

  /// No description provided for @supporterImpactBody.
  ///
  /// In ja, this message translates to:
  /// **'Sozoro が気に入ったら、継続開発を応援してもらえるとうれしいです。アプリはこれからも無料の OSS として続けていきます。'**
  String get supporterImpactBody;

  /// No description provided for @supporterImpactAiTitle.
  ///
  /// In ja, this message translates to:
  /// **'開発と運用のコスト'**
  String get supporterImpactAiTitle;

  /// No description provided for @supporterImpactAiBody.
  ///
  /// In ja, this message translates to:
  /// **'AI 利用料、実機確認、テスト、配布まわりなどの継続コストを支えます。'**
  String get supporterImpactAiBody;

  /// No description provided for @supporterImpactDevicesTitle.
  ///
  /// In ja, this message translates to:
  /// **'端末とテスト'**
  String get supporterImpactDevicesTitle;

  /// No description provided for @supporterImpactDevicesBody.
  ///
  /// In ja, this message translates to:
  /// **'実機確認や OS アップデート追従など、安定運用に必要なコストを支えます。'**
  String get supporterImpactDevicesBody;

  /// No description provided for @supporterImpactMotivationTitle.
  ///
  /// In ja, this message translates to:
  /// **'継続するモチベーション'**
  String get supporterImpactMotivationTitle;

  /// No description provided for @supporterImpactMotivationBody.
  ///
  /// In ja, this message translates to:
  /// **'使ってくれている実感が、新機能や改善を続けるいちばんの後押しになります。'**
  String get supporterImpactMotivationBody;

  /// No description provided for @supporterPackagesTitle.
  ///
  /// In ja, this message translates to:
  /// **'応援の方法'**
  String get supporterPackagesTitle;

  /// No description provided for @supporterSubscriptionGroupTitle.
  ///
  /// In ja, this message translates to:
  /// **'毎月応援'**
  String get supporterSubscriptionGroupTitle;

  /// No description provided for @supporterSubscriptionGroupBody.
  ///
  /// In ja, this message translates to:
  /// **'継続的に応援してもらえるとうれしいです。'**
  String get supporterSubscriptionGroupBody;

  /// No description provided for @supporterOneTimeGroupTitle.
  ///
  /// In ja, this message translates to:
  /// **'単発で応援'**
  String get supporterOneTimeGroupTitle;

  /// No description provided for @supporterOneTimeGroupBody.
  ///
  /// In ja, this message translates to:
  /// **'ランチやドリンクをおごる気持ちになったら、応援してもらえるとうれしいです。'**
  String get supporterOneTimeGroupBody;

  /// No description provided for @supporterPurchaseInfoTitle.
  ///
  /// In ja, this message translates to:
  /// **'購入について'**
  String get supporterPurchaseInfoTitle;

  /// No description provided for @supporterPurchaseInfoBody.
  ///
  /// In ja, this message translates to:
  /// **'購入の復元は同じ Apple ID または Google アカウントで利用できます。iOS と Android の間で応援状態は共有されません。'**
  String get supporterPurchaseInfoBody;

  /// No description provided for @supporterPurchaseInfoLink.
  ///
  /// In ja, this message translates to:
  /// **'詳しくはこちら'**
  String get supporterPurchaseInfoLink;

  /// No description provided for @supporterPrivacyPolicyLink.
  ///
  /// In ja, this message translates to:
  /// **'プライバシーポリシー'**
  String get supporterPrivacyPolicyLink;

  /// No description provided for @supporterTermsOfUseLink.
  ///
  /// In ja, this message translates to:
  /// **'利用規約（Apple標準EULA）'**
  String get supporterTermsOfUseLink;

  /// No description provided for @supporterLearnMoreTitle.
  ///
  /// In ja, this message translates to:
  /// **'購入と応援について'**
  String get supporterLearnMoreTitle;

  /// No description provided for @supporterLearnMoreBody.
  ///
  /// In ja, this message translates to:
  /// **'無料で提供し続ける考え方や、購入の復元の仕組みを確認できます。'**
  String get supporterLearnMoreBody;

  /// No description provided for @supporterOpenLinkFailed.
  ///
  /// In ja, this message translates to:
  /// **'案内ページを開けませんでした。'**
  String get supporterOpenLinkFailed;

  /// No description provided for @supporterPurchaseSuccess.
  ///
  /// In ja, this message translates to:
  /// **'Sozoro を応援してくれてありがとうございます。'**
  String get supporterPurchaseSuccess;

  /// No description provided for @supporterPurchaseCancelled.
  ///
  /// In ja, this message translates to:
  /// **'購入をキャンセルしました。'**
  String get supporterPurchaseCancelled;

  /// No description provided for @supporterPurchaseFailed.
  ///
  /// In ja, this message translates to:
  /// **'購入に失敗しました: {message}'**
  String supporterPurchaseFailed(String message);

  /// No description provided for @supporterRestoreSuccess.
  ///
  /// In ja, this message translates to:
  /// **'購入情報を復元しました。'**
  String get supporterRestoreSuccess;

  /// No description provided for @supporterRestoreFailed.
  ///
  /// In ja, this message translates to:
  /// **'復元に失敗しました: {message}'**
  String supporterRestoreFailed(String message);

  /// No description provided for @gitDiscardAllChangesTitle.
  ///
  /// In ja, this message translates to:
  /// **'すべての変更を破棄しますか'**
  String get gitDiscardAllChangesTitle;

  /// No description provided for @gitDiscardVisibleUnstagedChangesMessage.
  ///
  /// In ja, this message translates to:
  /// **'表示中の未ステージ変更をすべて破棄します。'**
  String get gitDiscardVisibleUnstagedChangesMessage;

  /// No description provided for @gitDiscardChangeTitle.
  ///
  /// In ja, this message translates to:
  /// **'この変更を破棄しますか'**
  String get gitDiscardChangeTitle;

  /// No description provided for @gitDiscardFileUnstagedChangesMessage.
  ///
  /// In ja, this message translates to:
  /// **'このファイルの未ステージ変更をすべて破棄します。'**
  String get gitDiscardFileUnstagedChangesMessage;

  /// No description provided for @gitDiscardHunkUnstagedChangesMessage.
  ///
  /// In ja, this message translates to:
  /// **'このハンクの未ステージ変更を破棄します。'**
  String get gitDiscardHunkUnstagedChangesMessage;

  /// No description provided for @googleSearchSelectionAction.
  ///
  /// In ja, this message translates to:
  /// **'Google で検索'**
  String get googleSearchSelectionAction;

  /// No description provided for @copyAsMarkdownSelectionAction.
  ///
  /// In ja, this message translates to:
  /// **'Markdown でコピー'**
  String get copyAsMarkdownSelectionAction;

  /// No description provided for @approvalQuestionNotificationTitle.
  ///
  /// In ja, this message translates to:
  /// **'質問があります - Sozoro'**
  String get approvalQuestionNotificationTitle;

  /// No description provided for @approvalRequiredNotificationTitle.
  ///
  /// In ja, this message translates to:
  /// **'承認待ち - Sozoro'**
  String get approvalRequiredNotificationTitle;

  /// No description provided for @exitPlanModeNotificationBody.
  ///
  /// In ja, this message translates to:
  /// **'作成したプランの確認が必要です'**
  String get exitPlanModeNotificationBody;

  /// No description provided for @renderErrorFallback.
  ///
  /// In ja, this message translates to:
  /// **'このコンテンツを表示できませんでした'**
  String get renderErrorFallback;

  /// No description provided for @localUrlTitle.
  ///
  /// In ja, this message translates to:
  /// **'ローカルURLの開き方'**
  String get localUrlTitle;

  /// No description provided for @localUrlOriginal.
  ///
  /// In ja, this message translates to:
  /// **'そのまま開く'**
  String get localUrlOriginal;

  /// No description provided for @localUrlReplace.
  ///
  /// In ja, this message translates to:
  /// **'ホストを置換して開く'**
  String get localUrlReplace;

  /// No description provided for @localUrlAsk.
  ///
  /// In ja, this message translates to:
  /// **'開く前に選ぶ'**
  String get localUrlAsk;

  /// No description provided for @localUrlHost.
  ///
  /// In ja, this message translates to:
  /// **'置換先ホスト'**
  String get localUrlHost;

  /// No description provided for @localUrlDescription.
  ///
  /// In ja, this message translates to:
  /// **'エージェントメッセージ内の localhost・127.0.0.1・[::1] のHTTP/HTTPSリンクに適用します。設定はBridge接続先ごとに保存され、本文は変更しません。'**
  String get localUrlDescription;

  /// No description provided for @localUrlHostHelp.
  ///
  /// In ja, this message translates to:
  /// **'初期値はBridge接続先のIPアドレス／ホスト名です。Wi-FiやTailscaleなど、この端末からWebサーバーに到達できるホストを指定してください。URLのポートとパスは維持します。Webサーバー側も、そのネットワークから接続できるアドレスで待ち受ける必要があります。'**
  String get localUrlHostHelp;

  /// No description provided for @localUrlInvalidHost.
  ///
  /// In ja, this message translates to:
  /// **'IPアドレスまたはホスト名のみを入力してください（スキーム・ポート・パスは不要）。IPv6は [ ] で囲みます。'**
  String get localUrlInvalidHost;

  /// No description provided for @annotateImage.
  ///
  /// In ja, this message translates to:
  /// **'描き込む'**
  String get annotateImage;

  /// No description provided for @drawSketch.
  ///
  /// In ja, this message translates to:
  /// **'スケッチを描く'**
  String get drawSketch;

  /// No description provided for @sketchTitle.
  ///
  /// In ja, this message translates to:
  /// **'スケッチ'**
  String get sketchTitle;

  /// No description provided for @sketchApply.
  ///
  /// In ja, this message translates to:
  /// **'反映'**
  String get sketchApply;

  /// No description provided for @sketchAttach.
  ///
  /// In ja, this message translates to:
  /// **'添付'**
  String get sketchAttach;

  /// No description provided for @sketchPen.
  ///
  /// In ja, this message translates to:
  /// **'ペン'**
  String get sketchPen;

  /// No description provided for @sketchEraser.
  ///
  /// In ja, this message translates to:
  /// **'消しゴム'**
  String get sketchEraser;

  /// No description provided for @sketchText.
  ///
  /// In ja, this message translates to:
  /// **'文字'**
  String get sketchText;

  /// No description provided for @sketchArrow.
  ///
  /// In ja, this message translates to:
  /// **'矢印'**
  String get sketchArrow;

  /// No description provided for @sketchRectangle.
  ///
  /// In ja, this message translates to:
  /// **'四角'**
  String get sketchRectangle;

  /// No description provided for @sketchEllipse.
  ///
  /// In ja, this message translates to:
  /// **'丸'**
  String get sketchEllipse;

  /// No description provided for @sketchUndo.
  ///
  /// In ja, this message translates to:
  /// **'元に戻す'**
  String get sketchUndo;

  /// No description provided for @sketchRedo.
  ///
  /// In ja, this message translates to:
  /// **'やり直す'**
  String get sketchRedo;

  /// No description provided for @sketchStrokeWidth.
  ///
  /// In ja, this message translates to:
  /// **'線の太さ'**
  String get sketchStrokeWidth;

  /// No description provided for @sketchColor.
  ///
  /// In ja, this message translates to:
  /// **'色'**
  String get sketchColor;

  /// No description provided for @sketchDiscardTitle.
  ///
  /// In ja, this message translates to:
  /// **'変更を破棄しますか？'**
  String get sketchDiscardTitle;

  /// No description provided for @sketchDiscardMessage.
  ///
  /// In ja, this message translates to:
  /// **'スケッチの変更は保存されません。'**
  String get sketchDiscardMessage;

  /// No description provided for @sketchDiscard.
  ///
  /// In ja, this message translates to:
  /// **'破棄'**
  String get sketchDiscard;

  /// No description provided for @sketchKeepEditing.
  ///
  /// In ja, this message translates to:
  /// **'編集を続ける'**
  String get sketchKeepEditing;

  /// No description provided for @sketchExportFailed.
  ///
  /// In ja, this message translates to:
  /// **'スケッチを画像にできませんでした。もう一度お試しください。'**
  String get sketchExportFailed;

  /// No description provided for @sketchLoadFailed.
  ///
  /// In ja, this message translates to:
  /// **'スケッチを開けませんでした。添付画像はそのまま残っています。'**
  String get sketchLoadFailed;

  /// No description provided for @sketchTextHint.
  ///
  /// In ja, this message translates to:
  /// **'文字を入力'**
  String get sketchTextHint;

  /// No description provided for @sketchAddText.
  ///
  /// In ja, this message translates to:
  /// **'文字を追加'**
  String get sketchAddText;

  /// No description provided for @sketchCancel.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル'**
  String get sketchCancel;

  /// No description provided for @tooltipEditSketch.
  ///
  /// In ja, this message translates to:
  /// **'スケッチを編集'**
  String get tooltipEditSketch;

  /// No description provided for @tooltipAttachmentOptions.
  ///
  /// In ja, this message translates to:
  /// **'長押しで添付メニューを開く'**
  String get tooltipAttachmentOptions;

  /// No description provided for @sketchSelect.
  ///
  /// In ja, this message translates to:
  /// **'選択'**
  String get sketchSelect;

  /// No description provided for @sketchDelete.
  ///
  /// In ja, this message translates to:
  /// **'削除'**
  String get sketchDelete;

  /// No description provided for @filePreviewModelLoadFailed.
  ///
  /// In ja, this message translates to:
  /// **'3Dモデルを読み込めませんでした。画像や形状を含むGLBファイルを確認してください。'**
  String get filePreviewModelLoadFailed;

  /// No description provided for @filePreviewModelTooLarge.
  ///
  /// In ja, this message translates to:
  /// **'3Dプレビューは50 MB以下のGLBファイルに対応しています。'**
  String get filePreviewModelTooLarge;

  /// No description provided for @filePreviewModelGestures.
  ///
  /// In ja, this message translates to:
  /// **'ドラッグで回転・ピンチで拡大縮小'**
  String get filePreviewModelGestures;

  /// No description provided for @filePreviewModelReset.
  ///
  /// In ja, this message translates to:
  /// **'視点をリセット'**
  String get filePreviewModelReset;

  /// No description provided for @filePreviewModelWarning.
  ///
  /// In ja, this message translates to:
  /// **'一部の素材や機能を再現できない可能性があります。'**
  String get filePreviewModelWarning;

  /// No description provided for @saveToPhotos.
  ///
  /// In ja, this message translates to:
  /// **'写真に保存'**
  String get saveToPhotos;

  /// No description provided for @savedToPhotos.
  ///
  /// In ja, this message translates to:
  /// **'写真に保存しました'**
  String get savedToPhotos;

  /// No description provided for @saveToPhotosFailed.
  ///
  /// In ja, this message translates to:
  /// **'写真に保存できませんでした。非対応の形式の可能性があります。'**
  String get saveToPhotosFailed;

  /// No description provided for @photosPermissionDenied.
  ///
  /// In ja, this message translates to:
  /// **'画像・動画を保存するには、設定で写真の追加を許可してください。'**
  String get photosPermissionDenied;

  /// No description provided for @saveToFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイルに保存'**
  String get saveToFile;

  /// No description provided for @savedToFile.
  ///
  /// In ja, this message translates to:
  /// **'保存しました'**
  String get savedToFile;

  /// No description provided for @saveToFileFailed.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを保存できませんでした。'**
  String get saveToFileFailed;

  /// No description provided for @browserTitle.
  ///
  /// In ja, this message translates to:
  /// **'ファイル'**
  String get browserTitle;

  /// No description provided for @browserSearch.
  ///
  /// In ja, this message translates to:
  /// **'ファイル名・パスで検索'**
  String get browserSearch;

  /// No description provided for @browserBack.
  ///
  /// In ja, this message translates to:
  /// **'戻る'**
  String get browserBack;

  /// No description provided for @browserParent.
  ///
  /// In ja, this message translates to:
  /// **'親フォルダ'**
  String get browserParent;

  /// No description provided for @browserClose.
  ///
  /// In ja, this message translates to:
  /// **'閉じる'**
  String get browserClose;

  /// No description provided for @browserAddToChat.
  ///
  /// In ja, this message translates to:
  /// **'チャットに追加'**
  String get browserAddToChat;

  /// No description provided for @browserRecent.
  ///
  /// In ja, this message translates to:
  /// **'最近開いたファイル'**
  String get browserRecent;

  /// No description provided for @browserEmpty.
  ///
  /// In ja, this message translates to:
  /// **'このフォルダは空です'**
  String get browserEmpty;

  /// No description provided for @browserNoResults.
  ///
  /// In ja, this message translates to:
  /// **'一致するファイル・フォルダはありません'**
  String get browserNoResults;

  /// No description provided for @browserRetry.
  ///
  /// In ja, this message translates to:
  /// **'再試行'**
  String get browserRetry;

  /// No description provided for @browserTimeout.
  ///
  /// In ja, this message translates to:
  /// **'応答がありません。接続を確認して再試行してください。'**
  String get browserTimeout;

  /// No description provided for @browserIndexLimited.
  ///
  /// In ja, this message translates to:
  /// **'検索対象は取得済みの一覧です。すべての項目はフォルダを開いて確認できます。'**
  String get browserIndexLimited;

  /// No description provided for @browserLegacy.
  ///
  /// In ja, this message translates to:
  /// **'フォルダ内容の取得にはBridgeを更新してください。取得済みの一覧を表示しています。'**
  String get browserLegacy;

  /// No description provided for @browserToggleList.
  ///
  /// In ja, this message translates to:
  /// **'ファイル一覧の表示切替'**
  String get browserToggleList;

  /// No description provided for @browserRefresh.
  ///
  /// In ja, this message translates to:
  /// **'更新'**
  String get browserRefresh;

  /// No description provided for @browserNotAllowed.
  ///
  /// In ja, this message translates to:
  /// **'このフォルダは閲覧可能な範囲外です。'**
  String get browserNotAllowed;

  /// No description provided for @browserNotFound.
  ///
  /// In ja, this message translates to:
  /// **'このパスは存在しません。'**
  String get browserNotFound;

  /// No description provided for @browserUnreadable.
  ///
  /// In ja, this message translates to:
  /// **'このフォルダを読み取れません。'**
  String get browserUnreadable;

  /// No description provided for @browserCopyPath.
  ///
  /// In ja, this message translates to:
  /// **'パスをコピー'**
  String get browserCopyPath;

  /// No description provided for @browserNoRecent.
  ///
  /// In ja, this message translates to:
  /// **'開いたファイルがここに表示されます。'**
  String get browserNoRecent;

  /// No description provided for @finderReveal.
  ///
  /// In ja, this message translates to:
  /// **'Finderで表示'**
  String get finderReveal;

  /// No description provided for @finderRevealLocalOnly.
  ///
  /// In ja, this message translates to:
  /// **'このMacのBridgeであることを確認できませんでした。接続先を確認して、もう一度お試しください。'**
  String get finderRevealLocalOnly;

  /// No description provided for @finderRevealUpdateBridge.
  ///
  /// In ja, this message translates to:
  /// **'Finderで表示するにはBridgeを更新してください。'**
  String get finderRevealUpdateBridge;

  /// No description provided for @finderRevealFailed.
  ///
  /// In ja, this message translates to:
  /// **'Finderで表示できませんでした。ファイルとBridgeの接続を確認してください。'**
  String get finderRevealFailed;

  /// No description provided for @finderRevealNotAllowed.
  ///
  /// In ja, this message translates to:
  /// **'この場所はBridgeが許可したフォルダの外にあります。Bridge設定の「閲覧のみ許可するフォルダ」に追加すると表示できます。'**
  String get finderRevealNotAllowed;

  /// No description provided for @performanceModeBridgeUpdate.
  ///
  /// In ja, this message translates to:
  /// **'通信量を減らすにはBridgeの更新が必要です。現在は画面上の非表示のみ対応しています。'**
  String get performanceModeBridgeUpdate;

  /// No description provided for @liteMode.
  ///
  /// In ja, this message translates to:
  /// **'パフォーマンスモード'**
  String get liteMode;

  /// No description provided for @liteModeDescription.
  ///
  /// In ja, this message translates to:
  /// **'Bridgeから送るツール履歴や途中の画像を削減します。生成画像・添付画像・Explorerの画像は表示します。'**
  String get liteModeDescription;

  /// No description provided for @chatDisplayMode.
  ///
  /// In ja, this message translates to:
  /// **'表示モード'**
  String get chatDisplayMode;

  /// No description provided for @standardMode.
  ///
  /// In ja, this message translates to:
  /// **'標準'**
  String get standardMode;

  /// No description provided for @followDefaultMode.
  ///
  /// In ja, this message translates to:
  /// **'設定に従う'**
  String get followDefaultMode;

  /// No description provided for @liteModeRunning.
  ///
  /// In ja, this message translates to:
  /// **'実行中'**
  String get liteModeRunning;

  /// No description provided for @liteModeWaiting.
  ///
  /// In ja, this message translates to:
  /// **'承認・回答待ち'**
  String get liteModeWaiting;

  /// No description provided for @liteModeIdle.
  ///
  /// In ja, this message translates to:
  /// **'待機中'**
  String get liteModeIdle;

  /// No description provided for @liteModeCompacting.
  ///
  /// In ja, this message translates to:
  /// **'会話を整理中'**
  String get liteModeCompacting;

  /// No description provided for @liteModeStarting.
  ///
  /// In ja, this message translates to:
  /// **'開始中'**
  String get liteModeStarting;

  /// No description provided for @liteModeLastActivity.
  ///
  /// In ja, this message translates to:
  /// **'受信{elapsed}前'**
  String liteModeLastActivity(String elapsed);

  /// No description provided for @liteModeObserved.
  ///
  /// In ja, this message translates to:
  /// **'監視{elapsed}'**
  String liteModeObserved(String elapsed);

  /// No description provided for @demoTry.
  ///
  /// In ja, this message translates to:
  /// **'接続せずに試す'**
  String get demoTry;

  /// No description provided for @demoTitle.
  ///
  /// In ja, this message translates to:
  /// **'Sozoroを体験'**
  String get demoTitle;

  /// No description provided for @demoExit.
  ///
  /// In ja, this message translates to:
  /// **'体験を終了'**
  String get demoExit;

  /// No description provided for @demoRestart.
  ///
  /// In ja, this message translates to:
  /// **'もう一度試す'**
  String get demoRestart;

  /// No description provided for @demoDisclaimer.
  ///
  /// In ja, this message translates to:
  /// **'オフライン体験 · 応答はサンプルです。AIの利用やファイルの変更は行いません。'**
  String get demoDisclaimer;

  /// No description provided for @demoWelcome.
  ///
  /// In ja, this message translates to:
  /// **'依頼を送り、変更を承認・拒否し、差分を確認する流れを試せます。PCやアカウントは不要です。'**
  String get demoWelcome;

  /// No description provided for @demoSuggestion.
  ///
  /// In ja, this message translates to:
  /// **'挨拶のメッセージを親しみやすくして'**
  String get demoSuggestion;

  /// No description provided for @demoInputHint.
  ///
  /// In ja, this message translates to:
  /// **'メッセージを試す'**
  String get demoInputHint;

  /// No description provided for @demoInputHelp.
  ///
  /// In ja, this message translates to:
  /// **'どんなメッセージでも同じサンプルが始まります。AIには送信されません。'**
  String get demoInputHelp;

  /// No description provided for @demoSend.
  ///
  /// In ja, this message translates to:
  /// **'サンプルの依頼を送る'**
  String get demoSend;

  /// No description provided for @demoProposal.
  ///
  /// In ja, this message translates to:
  /// **'このサンプルでは、lib/welcome.dart の挨拶を「Hello」から「Hello, Pocket!」へ変更します。編集を許可するか選んでください。'**
  String get demoProposal;

  /// No description provided for @demoApprovalTitle.
  ///
  /// In ja, this message translates to:
  /// **'サンプルの編集を許可しますか？'**
  String get demoApprovalTitle;

  /// No description provided for @demoApprovalDetail.
  ///
  /// In ja, this message translates to:
  /// **'編集 · lib/welcome.dart\n変更するのはサンプルデータだけです。'**
  String get demoApprovalDetail;

  /// No description provided for @demoReject.
  ///
  /// In ja, this message translates to:
  /// **'拒否'**
  String get demoReject;

  /// No description provided for @demoApprove.
  ///
  /// In ja, this message translates to:
  /// **'今回だけ許可'**
  String get demoApprove;

  /// No description provided for @demoCompleted.
  ///
  /// In ja, this message translates to:
  /// **'サンプルの編集が完了しました。下の差分で追加・削除された行を確認できます。実際のファイルは変更していません。'**
  String get demoCompleted;

  /// No description provided for @demoRejected.
  ///
  /// In ja, this message translates to:
  /// **'編集を拒否しました。変更はありません。ツールの操作は自分で判断できます。'**
  String get demoRejected;

  /// No description provided for @demoDiffSummary.
  ///
  /// In ja, this message translates to:
  /// **'サンプル差分 · 1行追加、1行削除'**
  String get demoDiffSummary;

  /// No description provided for @demoFinish.
  ///
  /// In ja, this message translates to:
  /// **'自分の Mac / PC に接続すると、実際のプロジェクトとAIエージェントで作業できます。'**
  String get demoFinish;

  /// No description provided for @demoConnect.
  ///
  /// In ja, this message translates to:
  /// **'自分の Mac / PC を設定する'**
  String get demoConnect;

  /// No description provided for @liteModeDurationSeconds.
  ///
  /// In ja, this message translates to:
  /// **'{seconds}秒'**
  String liteModeDurationSeconds(int seconds);

  /// No description provided for @liteModeDurationMinutes.
  ///
  /// In ja, this message translates to:
  /// **'{minutes}分{seconds}秒'**
  String liteModeDurationMinutes(int minutes, int seconds);

  /// No description provided for @liteModeDurationHours.
  ///
  /// In ja, this message translates to:
  /// **'{hours}時間{minutes}分'**
  String liteModeDurationHours(int hours, int minutes);

  /// No description provided for @liteModeDurationDays.
  ///
  /// In ja, this message translates to:
  /// **'{days}日{hours}時間'**
  String liteModeDurationDays(int days, int hours);

  /// No description provided for @mediaFeedbackComments.
  ///
  /// In ja, this message translates to:
  /// **'素材への指示'**
  String get mediaFeedbackComments;

  /// No description provided for @mediaFeedbackAtTime.
  ///
  /// In ja, this message translates to:
  /// **'この時刻にコメント'**
  String get mediaFeedbackAtTime;

  /// No description provided for @mediaFeedbackWhole.
  ///
  /// In ja, this message translates to:
  /// **'全体'**
  String get mediaFeedbackWhole;

  /// No description provided for @mediaFeedbackVideoHint.
  ///
  /// In ja, this message translates to:
  /// **'動画への指示…'**
  String get mediaFeedbackVideoHint;

  /// No description provided for @mediaFeedbackImageHint.
  ///
  /// In ja, this message translates to:
  /// **'この画像への指示…'**
  String get mediaFeedbackImageHint;

  /// No description provided for @mediaFeedbackDone.
  ///
  /// In ja, this message translates to:
  /// **'完了'**
  String get mediaFeedbackDone;

  /// No description provided for @mediaFeedbackSendHint.
  ///
  /// In ja, this message translates to:
  /// **'自動保存 · チャット送信時に末尾へ追加'**
  String get mediaFeedbackSendHint;

  /// No description provided for @mediaFeedbackSendError.
  ///
  /// In ja, this message translates to:
  /// **'素材を添付できませんでした。接続と画像の枚数を確認してください（最大5枚）。指示は下書きに残っています。'**
  String get mediaFeedbackSendError;

  /// No description provided for @mediaFeedbackSourceChanged.
  ///
  /// In ja, this message translates to:
  /// **'この素材はコメント作成後に更新されています。内容と時刻を確認してください。'**
  String get mediaFeedbackSourceChanged;

  /// No description provided for @mediaFeedbackConfirmSource.
  ///
  /// In ja, this message translates to:
  /// **'更新後の素材に適用'**
  String get mediaFeedbackConfirmSource;

  /// No description provided for @diffCommentHint.
  ///
  /// In ja, this message translates to:
  /// **'{line} へのコメント…'**
  String diffCommentHint(String line);

  /// No description provided for @diffCommentOutdated.
  ///
  /// In ja, this message translates to:
  /// **'変更されたためコメント元の行が見つかりません'**
  String get diffCommentOutdated;

  /// No description provided for @newProject.
  ///
  /// In ja, this message translates to:
  /// **'新しいプロジェクトを作る'**
  String get newProject;

  /// No description provided for @existingProject.
  ///
  /// In ja, this message translates to:
  /// **'既存のプロジェクトで始める'**
  String get existingProject;

  /// No description provided for @multiProjectStart.
  ///
  /// In ja, this message translates to:
  /// **'マルチプロジェクトで始める'**
  String get multiProjectStart;

  /// No description provided for @multiProjectHint.
  ///
  /// In ja, this message translates to:
  /// **'アプリとAPIなど、複数のプロジェクトをまとめてAIに扱わせます。フォルダやGitリポジトリは別々のまま、同じセッションで作業できます。'**
  String get multiProjectHint;

  /// No description provided for @newProjectName.
  ///
  /// In ja, this message translates to:
  /// **'フォルダ名'**
  String get newProjectName;

  /// No description provided for @newProjectParent.
  ///
  /// In ja, this message translates to:
  /// **'保存先フォルダ'**
  String get newProjectParent;

  /// No description provided for @newProjectDescription.
  ///
  /// In ja, this message translates to:
  /// **'作りたいもの（任意）'**
  String get newProjectDescription;

  /// No description provided for @newProjectGit.
  ///
  /// In ja, this message translates to:
  /// **'Gitで変更を管理する'**
  String get newProjectGit;

  /// No description provided for @newProjectSettingsSource.
  ///
  /// In ja, this message translates to:
  /// **'AI設定の引き継ぎ元'**
  String get newProjectSettingsSource;

  /// No description provided for @newProjectNoSource.
  ///
  /// In ja, this message translates to:
  /// **'引き継がない'**
  String get newProjectNoSource;

  /// No description provided for @newProjectSettingsHint.
  ///
  /// In ja, this message translates to:
  /// **'CLAUDE.md・AGENTS.md・共有AI設定・スキルなどを下書きとしてコピーします。認証情報・ローカル専用設定・履歴は対象外です。最初のメッセージで新プロジェクト向けの調整を依頼します。'**
  String get newProjectSettingsHint;

  /// No description provided for @newProjectCreate.
  ///
  /// In ja, this message translates to:
  /// **'プロジェクトを作成'**
  String get newProjectCreate;

  /// No description provided for @projectSetupWorking.
  ///
  /// In ja, this message translates to:
  /// **'準備しています…'**
  String get projectSetupWorking;

  /// No description provided for @projectSetupCreated.
  ///
  /// In ja, this message translates to:
  /// **'作成済み'**
  String get projectSetupCreated;

  /// No description provided for @projectSetupUpdateHint.
  ///
  /// In ja, this message translates to:
  /// **'応答を確認できませんでした。Bridgeの接続とバージョンを確認してください。古いBridgeの場合は更新が必要です。作成済みのフォルダは既存プロジェクトから開けます。'**
  String get projectSetupUpdateHint;

  /// No description provided for @projectSetupAdaptPrompt.
  ///
  /// In ja, this message translates to:
  /// **'まず .ccpocket-bootstrap 内のAI設定の下書きを確認し、この新プロジェクト向けに調整してください。元プロジェクト固有のパス・構成・リリース手順を取り除き、使える開発規約とスキルを適切な場所へ配置してください。参照元は変更しないでください。hooks・外部コマンド・MCPなどの実行設定は、内容と参照先を説明し確認を得てから有効にしてください。調整内容を説明した後、依頼したプロジェクトの作成を進めてください。'**
  String get projectSetupAdaptPrompt;

  /// No description provided for @trustProject.
  ///
  /// In ja, this message translates to:
  /// **'このプロジェクトをCodexで信頼する'**
  String get trustProject;

  /// No description provided for @trustProjectHint.
  ///
  /// In ja, this message translates to:
  /// **'このフォルダのCodex設定・hooks・rulesの読み込みを許可します。コマンドの実行権限とは別の設定です。'**
  String get trustProjectHint;

  /// No description provided for @initializeGit.
  ///
  /// In ja, this message translates to:
  /// **'Gitを初期化する'**
  String get initializeGit;

  /// No description provided for @projectSetupDone.
  ///
  /// In ja, this message translates to:
  /// **'設定を保存しました'**
  String get projectSetupDone;

  /// No description provided for @gitNoCommits.
  ///
  /// In ja, this message translates to:
  /// **'まだコミットがありません'**
  String get gitNoCommits;

  /// No description provided for @gitHistoryTitle.
  ///
  /// In ja, this message translates to:
  /// **'履歴'**
  String get gitHistoryTitle;

  /// No description provided for @gitHistoryTooltip.
  ///
  /// In ja, this message translates to:
  /// **'コミット履歴'**
  String get gitHistoryTooltip;

  /// No description provided for @gitHistoryErrorTitle.
  ///
  /// In ja, this message translates to:
  /// **'履歴を読み込めませんでした'**
  String get gitHistoryErrorTitle;

  /// No description provided for @gitHistoryErrorUnsupportedBody.
  ///
  /// In ja, this message translates to:
  /// **'このBridgeはコミット履歴の表示に対応していません。Bridgeを最新版に更新してから、再度お試しください。'**
  String get gitHistoryErrorUnsupportedBody;

  /// No description provided for @gitHistoryErrorTooLargeBody.
  ///
  /// In ja, this message translates to:
  /// **'このコミットは差分が大きすぎて表示できません。'**
  String get gitHistoryErrorTooLargeBody;

  /// No description provided for @gitHistoryCopyHash.
  ///
  /// In ja, this message translates to:
  /// **'ハッシュをコピー'**
  String get gitHistoryCopyHash;

  /// No description provided for @sessionProject.
  ///
  /// In ja, this message translates to:
  /// **'プロジェクト'**
  String get sessionProject;

  /// No description provided for @createProjectShort.
  ///
  /// In ja, this message translates to:
  /// **'作成'**
  String get createProjectShort;

  /// No description provided for @multiProjectShort.
  ///
  /// In ja, this message translates to:
  /// **'マルチ'**
  String get multiProjectShort;

  /// No description provided for @changeProjectLocation.
  ///
  /// In ja, this message translates to:
  /// **'変更'**
  String get changeProjectLocation;

  /// No description provided for @chooseExistingFolder.
  ///
  /// In ja, this message translates to:
  /// **'既存フォルダを選択'**
  String get chooseExistingFolder;

  /// No description provided for @defaultInputDelivery.
  ///
  /// In ja, this message translates to:
  /// **'実行中に送るメッセージ'**
  String get defaultInputDelivery;

  /// No description provided for @defaultInputDeliverySubtitle.
  ///
  /// In ja, this message translates to:
  /// **'送信ボタンの既定動作です。長押しでもう一方を選べます。'**
  String get defaultInputDeliverySubtitle;

  /// No description provided for @skillTriggerStyle.
  ///
  /// In ja, this message translates to:
  /// **'スキル呼び出し記号'**
  String get skillTriggerStyle;

  /// No description provided for @skillTriggerStyleSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'/ と \$ のどちらでもスキル候補を出せます。送信時は Claude なら /、Codex なら \$ に自動で変換します。'**
  String get skillTriggerStyleSubtitle;

  /// No description provided for @skillTriggerStyleBoth.
  ///
  /// In ja, this message translates to:
  /// **'両方'**
  String get skillTriggerStyleBoth;

  /// No description provided for @skillTriggerStyleSlash.
  ///
  /// In ja, this message translates to:
  /// **'常に /'**
  String get skillTriggerStyleSlash;

  /// No description provided for @skillTriggerStyleDollar.
  ///
  /// In ja, this message translates to:
  /// **'常に \$'**
  String get skillTriggerStyleDollar;

  /// No description provided for @inputDeliverySteer.
  ///
  /// In ja, this message translates to:
  /// **'差し込む'**
  String get inputDeliverySteer;

  /// No description provided for @inputDeliveryQueue.
  ///
  /// In ja, this message translates to:
  /// **'キュー'**
  String get inputDeliveryQueue;

  /// No description provided for @inputDeliverySteerDescription.
  ///
  /// In ja, this message translates to:
  /// **'実行中のターンを止めずに指示を追加します'**
  String get inputDeliverySteerDescription;

  /// No description provided for @inputDeliveryQueueDescription.
  ///
  /// In ja, this message translates to:
  /// **'現在のターンが終わってから送信します'**
  String get inputDeliveryQueueDescription;

  /// No description provided for @sendAsSteer.
  ///
  /// In ja, this message translates to:
  /// **'今のターンに差し込む'**
  String get sendAsSteer;

  /// No description provided for @sendAsQueue.
  ///
  /// In ja, this message translates to:
  /// **'次のターンにキュー'**
  String get sendAsQueue;

  /// No description provided for @backgroundTasksRunning.
  ///
  /// In ja, this message translates to:
  /// **'バックグラウンドで実行中'**
  String get backgroundTasksRunning;

  /// No description provided for @backgroundTasksMore.
  ///
  /// In ja, this message translates to:
  /// **'他{count}件'**
  String backgroundTasksMore(int count);

  /// No description provided for @sessionCardBackgroundTasks.
  ///
  /// In ja, this message translates to:
  /// **'バックグラウンド {count}'**
  String sessionCardBackgroundTasks(int count);

  /// No description provided for @liteModeBackground.
  ///
  /// In ja, this message translates to:
  /// **'バックグラウンド実行中'**
  String get liteModeBackground;

  /// No description provided for @sessionCardBackgroundAgents.
  ///
  /// In ja, this message translates to:
  /// **'サブエージェント {count}'**
  String sessionCardBackgroundAgents(int count);

  /// No description provided for @backgroundTasksStop.
  ///
  /// In ja, this message translates to:
  /// **'バックグラウンドタスクを停止'**
  String get backgroundTasksStop;

  /// No description provided for @recentFilterPinnedOnly.
  ///
  /// In ja, this message translates to:
  /// **'ピン留め'**
  String get recentFilterPinnedOnly;

  /// No description provided for @recentFilterProjectsSummary.
  ///
  /// In ja, this message translates to:
  /// **'{name} +{count}'**
  String recentFilterProjectsSummary(String name, int count);

  /// No description provided for @recentFilterPeriod.
  ///
  /// In ja, this message translates to:
  /// **'期間'**
  String get recentFilterPeriod;

  /// No description provided for @recentDateToday.
  ///
  /// In ja, this message translates to:
  /// **'今日'**
  String get recentDateToday;

  /// No description provided for @recentDateYesterday.
  ///
  /// In ja, this message translates to:
  /// **'昨日'**
  String get recentDateYesterday;

  /// No description provided for @recentDateDayBeforeYesterday.
  ///
  /// In ja, this message translates to:
  /// **'一昨日'**
  String get recentDateDayBeforeYesterday;

  /// No description provided for @recentDateLast7Days.
  ///
  /// In ja, this message translates to:
  /// **'過去7日'**
  String get recentDateLast7Days;

  /// No description provided for @recentDateLast30Days.
  ///
  /// In ja, this message translates to:
  /// **'過去30日'**
  String get recentDateLast30Days;

  /// No description provided for @recentDateCustom.
  ///
  /// In ja, this message translates to:
  /// **'期間を指定…'**
  String get recentDateCustom;

  /// No description provided for @recentDateAnyTime.
  ///
  /// In ja, this message translates to:
  /// **'すべての期間'**
  String get recentDateAnyTime;

  /// No description provided for @recentFilterClear.
  ///
  /// In ja, this message translates to:
  /// **'クリア'**
  String get recentFilterClear;

  /// No description provided for @recentAdvancedSearch.
  ///
  /// In ja, this message translates to:
  /// **'高度な検索'**
  String get recentAdvancedSearch;

  /// No description provided for @recentAdvancedConditions.
  ///
  /// In ja, this message translates to:
  /// **'詳細条件 {count}'**
  String recentAdvancedConditions(int count);

  /// No description provided for @recentDisplaySettings.
  ///
  /// In ja, this message translates to:
  /// **'表示設定'**
  String get recentDisplaySettings;

  /// No description provided for @recentLayout.
  ///
  /// In ja, this message translates to:
  /// **'レイアウト'**
  String get recentLayout;

  /// No description provided for @recentLayoutList.
  ///
  /// In ja, this message translates to:
  /// **'リスト'**
  String get recentLayoutList;

  /// No description provided for @recentLayoutGrouped.
  ///
  /// In ja, this message translates to:
  /// **'プロジェクトごと'**
  String get recentLayoutGrouped;

  /// No description provided for @recentCardText.
  ///
  /// In ja, this message translates to:
  /// **'カードに表示する発言'**
  String get recentCardText;

  /// No description provided for @recentPinnedSection.
  ///
  /// In ja, this message translates to:
  /// **'ピン留め'**
  String get recentPinnedSection;

  /// No description provided for @recentFavoriteProjects.
  ///
  /// In ja, this message translates to:
  /// **'お気に入り'**
  String get recentFavoriteProjects;

  /// No description provided for @recentOtherProjects.
  ///
  /// In ja, this message translates to:
  /// **'その他のプロジェクト'**
  String get recentOtherProjects;

  /// No description provided for @recentSelectFavorites.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りをすべて選択'**
  String get recentSelectFavorites;

  /// No description provided for @recentNoFavoriteProjects.
  ///
  /// In ja, this message translates to:
  /// **'☆ をタップするとお気に入りに追加できます'**
  String get recentNoFavoriteProjects;

  /// No description provided for @recentProjectPickerTitle.
  ///
  /// In ja, this message translates to:
  /// **'プロジェクトで絞り込み'**
  String get recentProjectPickerTitle;

  /// No description provided for @recentApply.
  ///
  /// In ja, this message translates to:
  /// **'適用'**
  String get recentApply;

  /// No description provided for @recentReset.
  ///
  /// In ja, this message translates to:
  /// **'リセット'**
  String get recentReset;

  /// No description provided for @recentKeywords.
  ///
  /// In ja, this message translates to:
  /// **'キーワード'**
  String get recentKeywords;

  /// No description provided for @recentKeywordsHint.
  ///
  /// In ja, this message translates to:
  /// **'名前・発言・要約・プロジェクト・ブランチ'**
  String get recentKeywordsHint;

  /// No description provided for @recentSearchContent.
  ///
  /// In ja, this message translates to:
  /// **'会話の本文も検索'**
  String get recentSearchContent;

  /// No description provided for @recentSearchContentHint.
  ///
  /// In ja, this message translates to:
  /// **'時間がかかります。ユーザーとAIのメッセージが対象です'**
  String get recentSearchContentHint;

  /// No description provided for @recentDateField.
  ///
  /// In ja, this message translates to:
  /// **'基準にする日時'**
  String get recentDateField;

  /// No description provided for @recentDateFieldModified.
  ///
  /// In ja, this message translates to:
  /// **'最終更新'**
  String get recentDateFieldModified;

  /// No description provided for @recentDateFieldCreated.
  ///
  /// In ja, this message translates to:
  /// **'作成'**
  String get recentDateFieldCreated;

  /// No description provided for @recentNamedOnly.
  ///
  /// In ja, this message translates to:
  /// **'名前付きのみ'**
  String get recentNamedOnly;

  /// No description provided for @recentPinnedOnly.
  ///
  /// In ja, this message translates to:
  /// **'ピン留めのみ'**
  String get recentPinnedOnly;

  /// No description provided for @recentAiTool.
  ///
  /// In ja, this message translates to:
  /// **'AI ツール'**
  String get recentAiTool;

  /// No description provided for @recentRequiresBridgeUpdate.
  ///
  /// In ja, this message translates to:
  /// **'Bridge を更新すると使えます'**
  String get recentRequiresBridgeUpdate;

  /// No description provided for @recentMatchedIn.
  ///
  /// In ja, this message translates to:
  /// **'一致: {field}'**
  String recentMatchedIn(String field);

  /// No description provided for @recentMatchName.
  ///
  /// In ja, this message translates to:
  /// **'名前'**
  String get recentMatchName;

  /// No description provided for @recentMatchFirstPrompt.
  ///
  /// In ja, this message translates to:
  /// **'最初の発言'**
  String get recentMatchFirstPrompt;

  /// No description provided for @recentMatchLastPrompt.
  ///
  /// In ja, this message translates to:
  /// **'最後の発言'**
  String get recentMatchLastPrompt;

  /// No description provided for @recentMatchSummary.
  ///
  /// In ja, this message translates to:
  /// **'要約'**
  String get recentMatchSummary;

  /// No description provided for @recentMatchProject.
  ///
  /// In ja, this message translates to:
  /// **'プロジェクト'**
  String get recentMatchProject;

  /// No description provided for @recentMatchBranch.
  ///
  /// In ja, this message translates to:
  /// **'ブランチ'**
  String get recentMatchBranch;

  /// No description provided for @recentMatchContent.
  ///
  /// In ja, this message translates to:
  /// **'本文'**
  String get recentMatchContent;

  /// No description provided for @recentFavoriteTooltip.
  ///
  /// In ja, this message translates to:
  /// **'お気に入り'**
  String get recentFavoriteTooltip;

  /// No description provided for @contextCompactionTitle.
  ///
  /// In ja, this message translates to:
  /// **'コンテキストを圧縮しました'**
  String get contextCompactionTitle;

  /// No description provided for @contextCompactionManual.
  ///
  /// In ja, this message translates to:
  /// **'手動'**
  String get contextCompactionManual;

  /// No description provided for @contextCompactionAuto.
  ///
  /// In ja, this message translates to:
  /// **'自動'**
  String get contextCompactionAuto;

  /// No description provided for @contextCompactionTokens.
  ///
  /// In ja, this message translates to:
  /// **'{before} → {after} tokens'**
  String contextCompactionTokens(String before, String after);

  /// No description provided for @contextCompactionShowSummary.
  ///
  /// In ja, this message translates to:
  /// **'要約を表示'**
  String get contextCompactionShowSummary;

  /// No description provided for @contextCompactionHideSummary.
  ///
  /// In ja, this message translates to:
  /// **'要約を隠す'**
  String get contextCompactionHideSummary;

  /// No description provided for @contextCompactionOpenTranscript.
  ///
  /// In ja, this message translates to:
  /// **'以前のやり取りを見る'**
  String get contextCompactionOpenTranscript;

  /// No description provided for @contextCompactionInProgress.
  ///
  /// In ja, this message translates to:
  /// **'コンテキストを圧縮中…'**
  String get contextCompactionInProgress;

  /// No description provided for @olderHistoryTitle.
  ///
  /// In ja, this message translates to:
  /// **'古いメッセージは省略されています'**
  String get olderHistoryTitle;

  /// No description provided for @transcriptTitle.
  ///
  /// In ja, this message translates to:
  /// **'以前のやり取り'**
  String get transcriptTitle;

  /// No description provided for @transcriptLoadOlder.
  ///
  /// In ja, this message translates to:
  /// **'さらに古いメッセージを読み込む'**
  String get transcriptLoadOlder;

  /// No description provided for @transcriptEmpty.
  ///
  /// In ja, this message translates to:
  /// **'表示できるメッセージがありません'**
  String get transcriptEmpty;

  /// No description provided for @transcriptLoadFailed.
  ///
  /// In ja, this message translates to:
  /// **'メッセージを読み込めませんでした'**
  String get transcriptLoadFailed;

  /// No description provided for @transcriptBridgeUpdate.
  ///
  /// In ja, this message translates to:
  /// **'以前のやり取りを表示するにはBridgeの更新が必要です。'**
  String get transcriptBridgeUpdate;

  /// No description provided for @githubIssuesAndPrs.
  ///
  /// In ja, this message translates to:
  /// **'Issue / PR'**
  String get githubIssuesAndPrs;

  /// No description provided for @githubTabIssues.
  ///
  /// In ja, this message translates to:
  /// **'Issue'**
  String get githubTabIssues;

  /// No description provided for @githubTabPrs.
  ///
  /// In ja, this message translates to:
  /// **'PR'**
  String get githubTabPrs;

  /// No description provided for @githubDraft.
  ///
  /// In ja, this message translates to:
  /// **'Draft'**
  String get githubDraft;

  /// No description provided for @githubFilterHideDrafts.
  ///
  /// In ja, this message translates to:
  /// **'Draftを隠す'**
  String get githubFilterHideDrafts;

  /// No description provided for @githubFilterDependabotOnly.
  ///
  /// In ja, this message translates to:
  /// **'dependabotのみ'**
  String get githubFilterDependabotOnly;

  /// No description provided for @githubFilterLabel.
  ///
  /// In ja, this message translates to:
  /// **'ラベル'**
  String get githubFilterLabel;

  /// No description provided for @githubFilterAllLabels.
  ///
  /// In ja, this message translates to:
  /// **'すべてのラベル'**
  String get githubFilterAllLabels;

  /// No description provided for @githubEmptyPrs.
  ///
  /// In ja, this message translates to:
  /// **'オープンなPRはありません'**
  String get githubEmptyPrs;

  /// No description provided for @githubEmptyIssues.
  ///
  /// In ja, this message translates to:
  /// **'オープンなIssueはありません'**
  String get githubEmptyIssues;

  /// No description provided for @githubEmptyFiltered.
  ///
  /// In ja, this message translates to:
  /// **'条件に合う項目がありません'**
  String get githubEmptyFiltered;

  /// No description provided for @githubOpenOnGitHub.
  ///
  /// In ja, this message translates to:
  /// **'GitHubで開く'**
  String get githubOpenOnGitHub;

  /// No description provided for @githubRecentComments.
  ///
  /// In ja, this message translates to:
  /// **'最近のコメント'**
  String get githubRecentComments;

  /// No description provided for @githubNoComments.
  ///
  /// In ja, this message translates to:
  /// **'コメントはまだありません'**
  String get githubNoComments;

  /// No description provided for @githubNoDescription.
  ///
  /// In ja, this message translates to:
  /// **'説明はありません'**
  String get githubNoDescription;

  /// No description provided for @githubSelectAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて選択'**
  String get githubSelectAll;

  /// No description provided for @githubStartFromIssueOrPr.
  ///
  /// In ja, this message translates to:
  /// **'Issue / PR から始める'**
  String get githubStartFromIssueOrPr;

  /// No description provided for @githubSelect.
  ///
  /// In ja, this message translates to:
  /// **'選択'**
  String get githubSelect;

  /// No description provided for @githubDeselect.
  ///
  /// In ja, this message translates to:
  /// **'選択を解除'**
  String get githubDeselect;

  /// No description provided for @githubClearSelection.
  ///
  /// In ja, this message translates to:
  /// **'選択をすべて解除'**
  String get githubClearSelection;

  /// No description provided for @githubSelectAllSkipsDrafts.
  ///
  /// In ja, this message translates to:
  /// **'Draftは除外されます。含めるには個別にタップしてください。'**
  String get githubSelectAllSkipsDrafts;

  /// No description provided for @githubSelectedCount.
  ///
  /// In ja, this message translates to:
  /// **'{count}件を選択中'**
  String githubSelectedCount(int count);

  /// No description provided for @githubErrorGhMissingTitle.
  ///
  /// In ja, this message translates to:
  /// **'GitHub CLIが見つかりません'**
  String get githubErrorGhMissingTitle;

  /// No description provided for @githubErrorGhMissingBody.
  ///
  /// In ja, this message translates to:
  /// **'接続先の Mac / PC に GitHub CLI（gh）をインストールしてから、再度お試しください。'**
  String get githubErrorGhMissingBody;

  /// No description provided for @githubErrorUnauthenticatedTitle.
  ///
  /// In ja, this message translates to:
  /// **'GitHub CLIがログインしていません'**
  String get githubErrorUnauthenticatedTitle;

  /// No description provided for @githubErrorUnauthenticatedBody.
  ///
  /// In ja, this message translates to:
  /// **'接続先の Mac / PC で次のコマンドを実行してから、再度お試しください。'**
  String get githubErrorUnauthenticatedBody;

  /// No description provided for @githubErrorNotGithubTitle.
  ///
  /// In ja, this message translates to:
  /// **'GitHubリポジトリではありません'**
  String get githubErrorNotGithubTitle;

  /// No description provided for @githubErrorNotGithubBody.
  ///
  /// In ja, this message translates to:
  /// **'このプロジェクトのoriginリモートはGitHubを指していません。'**
  String get githubErrorNotGithubBody;

  /// No description provided for @githubErrorFailedTitle.
  ///
  /// In ja, this message translates to:
  /// **'GitHubから読み込めませんでした'**
  String get githubErrorFailedTitle;

  /// No description provided for @githubErrorTimeoutBody.
  ///
  /// In ja, this message translates to:
  /// **'接続先から応答がありません。接続を確認して再度お試しください。'**
  String get githubErrorTimeoutBody;

  /// No description provided for @githubErrorUnsupportedTitle.
  ///
  /// In ja, this message translates to:
  /// **'Bridgeの更新が必要です'**
  String get githubErrorUnsupportedTitle;

  /// No description provided for @githubErrorUnsupportedBody.
  ///
  /// In ja, this message translates to:
  /// **'このBridgeはIssue / PRの表示に対応していません。Bridgeを最新版に更新してから、再度お試しください。'**
  String get githubErrorUnsupportedBody;

  /// No description provided for @githubChecksSuccess.
  ///
  /// In ja, this message translates to:
  /// **'CI成功'**
  String get githubChecksSuccess;

  /// No description provided for @githubChecksFailure.
  ///
  /// In ja, this message translates to:
  /// **'CI失敗'**
  String get githubChecksFailure;

  /// No description provided for @githubChecksPending.
  ///
  /// In ja, this message translates to:
  /// **'CI実行中'**
  String get githubChecksPending;

  /// No description provided for @settingsEnabledModels.
  ///
  /// In ja, this message translates to:
  /// **'利用するモデル'**
  String get settingsEnabledModels;

  /// No description provided for @settingsEnabledModelsDescription.
  ///
  /// In ja, this message translates to:
  /// **'モデル選択に表示するモデルを絞り込みます。すべて選択すると制限なしで表示されます。'**
  String get settingsEnabledModelsDescription;

  /// No description provided for @settingsEnabledModelsAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて表示'**
  String get settingsEnabledModelsAll;

  /// No description provided for @settingsEnabledModelsSelectAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて選択'**
  String get settingsEnabledModelsSelectAll;

  /// No description provided for @settingsEnabledModelsClearAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて解除'**
  String get settingsEnabledModelsClearAll;

  /// No description provided for @settingsEnabledModelsAtLeastOne.
  ///
  /// In ja, this message translates to:
  /// **'1つ以上のモデルを選択してください'**
  String get settingsEnabledModelsAtLeastOne;

  /// No description provided for @settingsEnabledModelsLoading.
  ///
  /// In ja, this message translates to:
  /// **'モデル一覧を読み込み中…'**
  String get settingsEnabledModelsLoading;

  /// No description provided for @settingsEnabledModelsUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC に接続すると利用可能なモデル一覧を取得できます'**
  String get settingsEnabledModelsUnavailable;

  /// No description provided for @settingsModelPickerStyle.
  ///
  /// In ja, this message translates to:
  /// **'モデルの選択方法'**
  String get settingsModelPickerStyle;

  /// No description provided for @settingsModelPickerStyleSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'モデル名をタップしたときの表示方法。メニューにするとシートを重ねずその場で選べます。'**
  String get settingsModelPickerStyleSubtitle;

  /// No description provided for @modelPickerStyleBottomSheet.
  ///
  /// In ja, this message translates to:
  /// **'シート'**
  String get modelPickerStyleBottomSheet;

  /// No description provided for @modelPickerStylePopupMenu.
  ///
  /// In ja, this message translates to:
  /// **'メニュー'**
  String get modelPickerStylePopupMenu;

  /// No description provided for @handoffTo.
  ///
  /// In ja, this message translates to:
  /// **'{agent}に引き継ぐ'**
  String handoffTo(String agent);

  /// No description provided for @handoffConfirmBody.
  ///
  /// In ja, this message translates to:
  /// **'{source}が引き継ぎメモを書いたあと、このセッションを停止し、{agent}が同じディレクトリで続きを行います。実行中のターンは中断されます。'**
  String handoffConfirmBody(String source, String agent);

  /// No description provided for @handoffInstructionLabel.
  ///
  /// In ja, this message translates to:
  /// **'{agent}への指示（任意）'**
  String handoffInstructionLabel(String agent);

  /// No description provided for @handoffInstructionHint.
  ///
  /// In ja, this message translates to:
  /// **'空欄なら作業の続きを任せます'**
  String get handoffInstructionHint;

  /// No description provided for @handoffConfirmAction.
  ///
  /// In ja, this message translates to:
  /// **'引き継ぐ'**
  String get handoffConfirmAction;

  /// No description provided for @handoffStarted.
  ///
  /// In ja, this message translates to:
  /// **'{agent}への引き継ぎを開始しました'**
  String handoffStarted(String agent);

  /// No description provided for @handoffCardFrom.
  ///
  /// In ja, this message translates to:
  /// **'{source}から引き継ぎ'**
  String handoffCardFrom(String source);

  /// No description provided for @handoffCardNoteRequest.
  ///
  /// In ja, this message translates to:
  /// **'{agent}への引き継ぎメモを依頼'**
  String handoffCardNoteRequest(String agent);

  /// No description provided for @sessionMessageFrom.
  ///
  /// In ja, this message translates to:
  /// **'{name}からのメッセージ'**
  String sessionMessageFrom(String name);

  /// No description provided for @sessionMessageNoticeFrom.
  ///
  /// In ja, this message translates to:
  /// **'{name}からの連絡'**
  String sessionMessageNoticeFrom(String name);

  /// No description provided for @sessionMessageReplyFrom.
  ///
  /// In ja, this message translates to:
  /// **'{name}からの返信'**
  String sessionMessageReplyFrom(String name);

  /// No description provided for @sessionMessageFailureFrom.
  ///
  /// In ja, this message translates to:
  /// **'{name}から返信なし'**
  String sessionMessageFailureFrom(String name);

  /// No description provided for @sessionMessageOpenSender.
  ///
  /// In ja, this message translates to:
  /// **'送信元のセッションを開く'**
  String get sessionMessageOpenSender;

  /// No description provided for @sessionMessageSenderGone.
  ///
  /// In ja, this message translates to:
  /// **'送信元のセッションは終了しています'**
  String get sessionMessageSenderGone;

  /// No description provided for @sessionSendTo.
  ///
  /// In ja, this message translates to:
  /// **'{name}へ送信'**
  String sessionSendTo(String name);

  /// No description provided for @sessionSendNoReply.
  ///
  /// In ja, this message translates to:
  /// **'返信不要'**
  String get sessionSendNoReply;

  /// No description provided for @sessionListChecked.
  ///
  /// In ja, this message translates to:
  /// **'他のセッションを確認'**
  String get sessionListChecked;

  /// No description provided for @sessionReplyPostponed.
  ///
  /// In ja, this message translates to:
  /// **'返信を保留'**
  String get sessionReplyPostponed;

  /// No description provided for @sessionReadChecked.
  ///
  /// In ja, this message translates to:
  /// **'{name}の発言を確認'**
  String sessionReadChecked(String name);

  /// No description provided for @sessionInboxWaiting.
  ///
  /// In ja, this message translates to:
  /// **'他のセッションから{count}件が待機中'**
  String sessionInboxWaiting(int count);

  /// No description provided for @sessionInboxHeldByLimit.
  ///
  /// In ja, this message translates to:
  /// **'自動で始められる回数の上限に達しました。このセッションに入力すると届きます'**
  String get sessionInboxHeldByLimit;

  /// No description provided for @sessionInboxWaitingForIdle.
  ///
  /// In ja, this message translates to:
  /// **'このセッションが空いたら届きます'**
  String get sessionInboxWaitingForIdle;

  /// No description provided for @sessionInboxOpen.
  ///
  /// In ja, this message translates to:
  /// **'待機中のメッセージを見る'**
  String get sessionInboxOpen;

  /// No description provided for @sessionInboxSheetTitle.
  ///
  /// In ja, this message translates to:
  /// **'待機中のメッセージ'**
  String get sessionInboxSheetTitle;

  /// No description provided for @sessionInboxDiscard.
  ///
  /// In ja, this message translates to:
  /// **'破棄'**
  String get sessionInboxDiscard;

  /// No description provided for @sessionInboxDiscardAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて破棄'**
  String get sessionInboxDiscardAll;

  /// No description provided for @sessionInboxBadge.
  ///
  /// In ja, this message translates to:
  /// **'受信 {count}'**
  String sessionInboxBadge(int count);

  /// No description provided for @localBridgeTitle.
  ///
  /// In ja, this message translates to:
  /// **'このMacのBridge'**
  String get localBridgeTitle;

  /// No description provided for @localBridgeSettingsSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'状態・ペアリング・設定'**
  String get localBridgeSettingsSubtitle;

  /// No description provided for @localBridgeStatusRunning.
  ///
  /// In ja, this message translates to:
  /// **'稼働中'**
  String get localBridgeStatusRunning;

  /// No description provided for @localBridgeStatusDetail.
  ///
  /// In ja, this message translates to:
  /// **'v{version}・ポート {port}'**
  String localBridgeStatusDetail(String version, int port);

  /// No description provided for @localBridgeStatusCounts.
  ///
  /// In ja, this message translates to:
  /// **'セッション {sessions}・接続中の端末 {clients}'**
  String localBridgeStatusCounts(int sessions, int clients);

  /// No description provided for @localBridgeNotRunningTitle.
  ///
  /// In ja, this message translates to:
  /// **'Bridgeが起動していません'**
  String get localBridgeNotRunningTitle;

  /// No description provided for @localBridgeNotRunningBody.
  ///
  /// In ja, this message translates to:
  /// **'ポート {port} で応答がありません。ターミナルで次のコマンドを実行して起動してください。'**
  String localBridgeNotRunningBody(int port);

  /// No description provided for @localBridgeSecretUnavailableTitle.
  ///
  /// In ja, this message translates to:
  /// **'このBridgeは管理できません'**
  String get localBridgeSecretUnavailableTitle;

  /// No description provided for @localBridgeSecretUnavailableBody.
  ///
  /// In ja, this message translates to:
  /// **'Bridgeは動いていますが、ペアリング情報を読み取れません。別のユーザーが起動しているか、Bridgeが古い可能性があります。'**
  String get localBridgeSecretUnavailableBody;

  /// No description provided for @localBridgeUpdateRequiredTitle.
  ///
  /// In ja, this message translates to:
  /// **'Bridgeの更新が必要です'**
  String get localBridgeUpdateRequiredTitle;

  /// No description provided for @localBridgeUpdateRequiredBody.
  ///
  /// In ja, this message translates to:
  /// **'このBridgeはアプリからの管理に対応していません。最新版に更新して再起動してください。'**
  String get localBridgeUpdateRequiredBody;

  /// No description provided for @localBridgeErrorTitle.
  ///
  /// In ja, this message translates to:
  /// **'Bridgeの情報を取得できませんでした'**
  String get localBridgeErrorTitle;

  /// No description provided for @localBridgeRestartRequired.
  ///
  /// In ja, this message translates to:
  /// **'一部の変更は再起動後に反映されます'**
  String get localBridgeRestartRequired;

  /// No description provided for @localBridgeRestartNow.
  ///
  /// In ja, this message translates to:
  /// **'再起動して反映'**
  String get localBridgeRestartNow;

  /// No description provided for @localBridgeRestarting.
  ///
  /// In ja, this message translates to:
  /// **'再起動中…'**
  String get localBridgeRestarting;

  /// No description provided for @localBridgeRestartToUpdate.
  ///
  /// In ja, this message translates to:
  /// **'再起動して更新'**
  String get localBridgeRestartToUpdate;

  /// No description provided for @localBridgeRestartingToUpdate.
  ///
  /// In ja, this message translates to:
  /// **'再起動して更新中…'**
  String get localBridgeRestartingToUpdate;

  /// No description provided for @localBridgeRestartConfirmTitle.
  ///
  /// In ja, this message translates to:
  /// **'Bridgeを再起動しますか？'**
  String get localBridgeRestartConfirmTitle;

  /// No description provided for @localBridgeRestartToUpdateConfirmTitle.
  ///
  /// In ja, this message translates to:
  /// **'Bridgeを再起動して更新しますか？'**
  String get localBridgeRestartToUpdateConfirmTitle;

  /// No description provided for @localBridgeRestartToUpdateConfirmVersion.
  ///
  /// In ja, this message translates to:
  /// **'v{current} → v{target} に更新されます。'**
  String localBridgeRestartToUpdateConfirmVersion(
    String current,
    String target,
  );

  /// No description provided for @localBridgeUpdateRestartBanner.
  ///
  /// In ja, this message translates to:
  /// **'v{version} があります。再起動すると最新版に更新されます'**
  String localBridgeUpdateRestartBanner(String version);

  /// No description provided for @localBridgeUpdateManualRestartBanner.
  ///
  /// In ja, this message translates to:
  /// **'v{version} があります。手動で再起動すると最新版に更新されます'**
  String localBridgeUpdateManualRestartBanner(String version);

  /// No description provided for @localBridgeRestartConfirmBody.
  ///
  /// In ja, this message translates to:
  /// **'接続中の端末は自動で再接続します。'**
  String get localBridgeRestartConfirmBody;

  /// No description provided for @localBridgeRestartConfirmSessions.
  ///
  /// In ja, this message translates to:
  /// **'実行中のセッション {count} 件が中断されます。'**
  String localBridgeRestartConfirmSessions(int count);

  /// No description provided for @localBridgeNotSupervised.
  ///
  /// In ja, this message translates to:
  /// **'このBridgeは手動で起動されているため、アプリから再起動できません。起動したターミナルで再起動してください。'**
  String get localBridgeNotSupervised;

  /// No description provided for @localBridgeRestartFailed.
  ///
  /// In ja, this message translates to:
  /// **'Bridgeが再起動しませんでした'**
  String get localBridgeRestartFailed;

  /// No description provided for @localBridgeActionFailed.
  ///
  /// In ja, this message translates to:
  /// **'操作に失敗しました'**
  String get localBridgeActionFailed;

  /// No description provided for @localBridgeInvalidSettings.
  ///
  /// In ja, this message translates to:
  /// **'保存できない設定があります'**
  String get localBridgeInvalidSettings;

  /// No description provided for @localBridgeChangePort.
  ///
  /// In ja, this message translates to:
  /// **'別のポートのBridgeを管理'**
  String get localBridgeChangePort;

  /// No description provided for @localBridgePairingTitle.
  ///
  /// In ja, this message translates to:
  /// **'スマホをつなぐ'**
  String get localBridgePairingTitle;

  /// No description provided for @localBridgePairingBody.
  ///
  /// In ja, this message translates to:
  /// **'スマホのSozoroでQRコードを読み取ると接続できます。'**
  String get localBridgePairingBody;

  /// No description provided for @localBridgePairingSensitive.
  ///
  /// In ja, this message translates to:
  /// **'QRコードにはAPIキーが含まれます。画面共有に注意してください。'**
  String get localBridgePairingSensitive;

  /// No description provided for @localBridgePairingNoAddress.
  ///
  /// In ja, this message translates to:
  /// **'他の端末から届くアドレスが見つかりません。Wi-FiかTailscaleに接続してください。'**
  String get localBridgePairingNoAddress;

  /// No description provided for @localBridgeCopyLink.
  ///
  /// In ja, this message translates to:
  /// **'接続リンクをコピー'**
  String get localBridgeCopyLink;

  /// No description provided for @localBridgeShowQr.
  ///
  /// In ja, this message translates to:
  /// **'QRコードを表示'**
  String get localBridgeShowQr;

  /// No description provided for @localBridgeHideQr.
  ///
  /// In ja, this message translates to:
  /// **'QRコードを隠す'**
  String get localBridgeHideQr;

  /// No description provided for @localBridgeRotateKey.
  ///
  /// In ja, this message translates to:
  /// **'APIキーを再生成'**
  String get localBridgeRotateKey;

  /// No description provided for @localBridgeRotateKeyConfirmBody.
  ///
  /// In ja, this message translates to:
  /// **'再起動後、ペアリング済みの端末はQRコードを読み直す必要があります。'**
  String get localBridgeRotateKeyConfirmBody;

  /// No description provided for @localBridgeRotateKeyDone.
  ///
  /// In ja, this message translates to:
  /// **'APIキーを再生成しました。再起動後に有効になります。'**
  String get localBridgeRotateKeyDone;

  /// No description provided for @localBridgeAuthDisabled.
  ///
  /// In ja, this message translates to:
  /// **'認証が無効です。このポートに届く人は誰でもエージェントを操作できます。'**
  String get localBridgeAuthDisabled;

  /// No description provided for @localBridgeToolsTitle.
  ///
  /// In ja, this message translates to:
  /// **'必要なツール'**
  String get localBridgeToolsTitle;

  /// No description provided for @localBridgeToolsReady.
  ///
  /// In ja, this message translates to:
  /// **'準備ができています'**
  String get localBridgeToolsReady;

  /// No description provided for @localBridgeToolsNotReady.
  ///
  /// In ja, this message translates to:
  /// **'Node.js・Gitと、エージェントが1つ以上必要です'**
  String get localBridgeToolsNotReady;

  /// No description provided for @localBridgeToolsUnsupported.
  ///
  /// In ja, this message translates to:
  /// **'ツールの確認にはBridgeの更新が必要です'**
  String get localBridgeToolsUnsupported;

  /// No description provided for @localBridgeToolReady.
  ///
  /// In ja, this message translates to:
  /// **'利用可能'**
  String get localBridgeToolReady;

  /// No description provided for @localBridgeToolNotInstalled.
  ///
  /// In ja, this message translates to:
  /// **'未インストール'**
  String get localBridgeToolNotInstalled;

  /// No description provided for @localBridgeToolNeedsSetup.
  ///
  /// In ja, this message translates to:
  /// **'セットアップが必要'**
  String get localBridgeToolNeedsSetup;

  /// No description provided for @localBridgeToolInstall.
  ///
  /// In ja, this message translates to:
  /// **'インストール'**
  String get localBridgeToolInstall;

  /// No description provided for @localBridgeToolSetup.
  ///
  /// In ja, this message translates to:
  /// **'セットアップ'**
  String get localBridgeToolSetup;

  /// No description provided for @localBridgeToolDocs.
  ///
  /// In ja, this message translates to:
  /// **'公式ガイドを開く'**
  String get localBridgeToolDocs;

  /// No description provided for @localBridgeToolRecheck.
  ///
  /// In ja, this message translates to:
  /// **'再チェック'**
  String get localBridgeToolRecheck;

  /// No description provided for @localBridgeToolRunInTerminal.
  ///
  /// In ja, this message translates to:
  /// **'ターミナルで実行してから再チェックしてください。'**
  String get localBridgeToolRunInTerminal;

  /// No description provided for @localBridgeToolRequired.
  ///
  /// In ja, this message translates to:
  /// **'必須'**
  String get localBridgeToolRequired;

  /// No description provided for @localBridgeToolAgent.
  ///
  /// In ja, this message translates to:
  /// **'エージェント'**
  String get localBridgeToolAgent;

  /// No description provided for @localBridgeToolOptional.
  ///
  /// In ja, this message translates to:
  /// **'任意'**
  String get localBridgeToolOptional;

  /// No description provided for @localBridgeToolDescNode.
  ///
  /// In ja, this message translates to:
  /// **'Bridgeの実行に必要です'**
  String get localBridgeToolDescNode;

  /// No description provided for @localBridgeToolDescGit.
  ///
  /// In ja, this message translates to:
  /// **'差分の表示やブランチ操作に使います'**
  String get localBridgeToolDescGit;

  /// No description provided for @localBridgeToolDescClaude.
  ///
  /// In ja, this message translates to:
  /// **'Claude Codeのセッションに使います'**
  String get localBridgeToolDescClaude;

  /// No description provided for @localBridgeToolDescCodex.
  ///
  /// In ja, this message translates to:
  /// **'Codexのセッションに使います'**
  String get localBridgeToolDescCodex;

  /// No description provided for @localBridgeToolDescAntigravity.
  ///
  /// In ja, this message translates to:
  /// **'Antigravityのセッションに使います'**
  String get localBridgeToolDescAntigravity;

  /// No description provided for @localBridgeToolDescGh.
  ///
  /// In ja, this message translates to:
  /// **'GitHubのIssue・PRの表示に使います'**
  String get localBridgeToolDescGh;

  /// No description provided for @localBridgeToolDescTailscale.
  ///
  /// In ja, this message translates to:
  /// **'外出先から安全に接続できます'**
  String get localBridgeToolDescTailscale;

  /// No description provided for @localBridgeGroupNetwork.
  ///
  /// In ja, this message translates to:
  /// **'ネットワーク'**
  String get localBridgeGroupNetwork;

  /// No description provided for @localBridgeGroupAccess.
  ///
  /// In ja, this message translates to:
  /// **'アクセス範囲'**
  String get localBridgeGroupAccess;

  /// No description provided for @localBridgeGroupAgents.
  ///
  /// In ja, this message translates to:
  /// **'エージェント'**
  String get localBridgeGroupAgents;

  /// No description provided for @localBridgeGroupSecurity.
  ///
  /// In ja, this message translates to:
  /// **'セキュリティ'**
  String get localBridgeGroupSecurity;

  /// No description provided for @localBridgeSettingPort.
  ///
  /// In ja, this message translates to:
  /// **'ポート'**
  String get localBridgeSettingPort;

  /// No description provided for @localBridgeSettingHost.
  ///
  /// In ja, this message translates to:
  /// **'待ち受けアドレス'**
  String get localBridgeSettingHost;

  /// No description provided for @localBridgeSettingPublicWsUrl.
  ///
  /// In ja, this message translates to:
  /// **'公開URL'**
  String get localBridgeSettingPublicWsUrl;

  /// No description provided for @localBridgeSettingPublicWsUrlDesc.
  ///
  /// In ja, this message translates to:
  /// **'QRコードに使う ws:// または wss:// のURL'**
  String get localBridgeSettingPublicWsUrlDesc;

  /// No description provided for @localBridgeSettingAllowedDirs.
  ///
  /// In ja, this message translates to:
  /// **'プロジェクトを開けるフォルダ'**
  String get localBridgeSettingAllowedDirs;

  /// No description provided for @localBridgeSettingReadOnlyDirs.
  ///
  /// In ja, this message translates to:
  /// **'閲覧のみ許可するフォルダ'**
  String get localBridgeSettingReadOnlyDirs;

  /// No description provided for @localBridgeSettingFileDownloadAllowAllPaths.
  ///
  /// In ja, this message translates to:
  /// **'すべてのファイルの共有を許可'**
  String get localBridgeSettingFileDownloadAllowAllPaths;

  /// No description provided for @localBridgeSettingFileDownloadAllowAllPathsDesc.
  ///
  /// In ja, this message translates to:
  /// **'プロジェクト外のファイルもダウンロードできるようになります'**
  String get localBridgeSettingFileDownloadAllowAllPathsDesc;

  /// No description provided for @localBridgeSettingInsecureNoAuth.
  ///
  /// In ja, this message translates to:
  /// **'認証を無効にする'**
  String get localBridgeSettingInsecureNoAuth;

  /// No description provided for @localBridgeSettingInsecureNoAuthDesc.
  ///
  /// In ja, this message translates to:
  /// **'非推奨。ポートに届く人は誰でも操作できます'**
  String get localBridgeSettingInsecureNoAuthDesc;

  /// No description provided for @localBridgeSettingAllowClaudeOAuth.
  ///
  /// In ja, this message translates to:
  /// **'Claudeのサブスクリプションログインを使う'**
  String get localBridgeSettingAllowClaudeOAuth;

  /// No description provided for @localBridgeSettingCodexAppServerMode.
  ///
  /// In ja, this message translates to:
  /// **'Codex app-serverの共有'**
  String get localBridgeSettingCodexAppServerMode;

  /// No description provided for @localBridgeSettingCodexSharedAppServerUrl.
  ///
  /// In ja, this message translates to:
  /// **'共有app-serverのURL'**
  String get localBridgeSettingCodexSharedAppServerUrl;

  /// No description provided for @localBridgeSettingCodexAssistModel.
  ///
  /// In ja, this message translates to:
  /// **'Codexアシストのモデル'**
  String get localBridgeSettingCodexAssistModel;

  /// No description provided for @localBridgeSettingCodexAssistReasoningEffort.
  ///
  /// In ja, this message translates to:
  /// **'Codexアシストの推論強度'**
  String get localBridgeSettingCodexAssistReasoningEffort;

  /// No description provided for @localBridgeSettingNotifyGoalTurnCompleted.
  ///
  /// In ja, this message translates to:
  /// **'Goalの途中のターンも通知'**
  String get localBridgeSettingNotifyGoalTurnCompleted;

  /// No description provided for @localBridgeSettingSessionMessaging.
  ///
  /// In ja, this message translates to:
  /// **'セッション間メッセージ（実験的）'**
  String get localBridgeSettingSessionMessaging;

  /// No description provided for @localBridgeSettingSessionMessagingDesc.
  ///
  /// In ja, this message translates to:
  /// **'同じプロジェクトのセッションのエージェント同士が、メッセージを送り合えるようにします。別のセッションからの依頼で、操作していないセッションのターンが始まることがあります。有効にした後に始めたセッションから使えます。無効にするには再起動が必要です'**
  String get localBridgeSettingSessionMessagingDesc;

  /// No description provided for @localBridgeSettingAntigravityApiKey.
  ///
  /// In ja, this message translates to:
  /// **'AntigravityのAPIキー'**
  String get localBridgeSettingAntigravityApiKey;

  /// No description provided for @localBridgeCodexModePrivate.
  ///
  /// In ja, this message translates to:
  /// **'共有しない'**
  String get localBridgeCodexModePrivate;

  /// No description provided for @localBridgeCodexModeManaged.
  ///
  /// In ja, this message translates to:
  /// **'Bridgeが起動する'**
  String get localBridgeCodexModeManaged;

  /// No description provided for @localBridgeCodexModeExternal.
  ///
  /// In ja, this message translates to:
  /// **'外部のapp-serverを使う'**
  String get localBridgeCodexModeExternal;

  /// No description provided for @localBridgeSettingLockedByEnv.
  ///
  /// In ja, this message translates to:
  /// **'環境変数 {env} で指定されています'**
  String localBridgeSettingLockedByEnv(String env);

  /// No description provided for @localBridgeSettingNotSet.
  ///
  /// In ja, this message translates to:
  /// **'未設定'**
  String get localBridgeSettingNotSet;

  /// No description provided for @localBridgeSettingNeedsRestart.
  ///
  /// In ja, this message translates to:
  /// **'保存後、再起動すると反映されます'**
  String get localBridgeSettingNeedsRestart;

  /// No description provided for @localBridgeSettingsApplied.
  ///
  /// In ja, this message translates to:
  /// **'保存して反映しました'**
  String get localBridgeSettingsApplied;

  /// No description provided for @localBridgeSettingConfigured.
  ///
  /// In ja, this message translates to:
  /// **'設定済み'**
  String get localBridgeSettingConfigured;

  /// No description provided for @localBridgeSettingResetToDefault.
  ///
  /// In ja, this message translates to:
  /// **'既定に戻す'**
  String get localBridgeSettingResetToDefault;

  /// No description provided for @localBridgeAllowedDirsAll.
  ///
  /// In ja, this message translates to:
  /// **'すべてのフォルダ（制限なし）'**
  String get localBridgeAllowedDirsAll;

  /// No description provided for @localBridgeAddFolder.
  ///
  /// In ja, this message translates to:
  /// **'フォルダを追加'**
  String get localBridgeAddFolder;

  /// No description provided for @localBridgePermissionsTitle.
  ///
  /// In ja, this message translates to:
  /// **'macOSの権限'**
  String get localBridgePermissionsTitle;

  /// No description provided for @localBridgePermissionsFooter.
  ///
  /// In ja, this message translates to:
  /// **'フルディスクアクセスと画面収録の一覧では「Sozoro」として表示されます。変更はBridgeを再起動すると反映されます。'**
  String get localBridgePermissionsFooter;

  /// No description provided for @localBridgePermissionsDialogTitle.
  ///
  /// In ja, this message translates to:
  /// **'macOSの権限を確認'**
  String get localBridgePermissionsDialogTitle;

  /// No description provided for @localBridgePermissionsDialogBody.
  ///
  /// In ja, this message translates to:
  /// **'Bridgeを起動しました。バックグラウンドでの継続実行や、プロジェクトフォルダ・エージェントのセッションへのスムーズなアクセスのため、以下の権限をシステム設定で許可してください。あとからいつでも変更できます。'**
  String get localBridgePermissionsDialogBody;

  /// No description provided for @localBridgePermissionLoginItem.
  ///
  /// In ja, this message translates to:
  /// **'バックグラウンドでの実行'**
  String get localBridgePermissionLoginItem;

  /// No description provided for @localBridgePermissionLoginItemDesc.
  ///
  /// In ja, this message translates to:
  /// **'ログイン時にBridgeを起動し、アプリを閉じても動かし続けます'**
  String get localBridgePermissionLoginItemDesc;

  /// No description provided for @localBridgePermissionFullDisk.
  ///
  /// In ja, this message translates to:
  /// **'フルディスクアクセス'**
  String get localBridgePermissionFullDisk;

  /// No description provided for @localBridgePermissionFullDiskDesc.
  ///
  /// In ja, this message translates to:
  /// **'書類・デスクトップ・ダウンロードや外付けディスクにあるプロジェクトを、Macでの確認ダイアログなしで扱えます'**
  String get localBridgePermissionFullDiskDesc;

  /// No description provided for @localBridgePermissionScreenCapture.
  ///
  /// In ja, this message translates to:
  /// **'画面収録'**
  String get localBridgePermissionScreenCapture;

  /// No description provided for @localBridgePermissionScreenCaptureDesc.
  ///
  /// In ja, this message translates to:
  /// **'スマホからこのMacのスクリーンショットを撮る機能に使います'**
  String get localBridgePermissionScreenCaptureDesc;

  /// No description provided for @localBridgePermissionLocalNetwork.
  ///
  /// In ja, this message translates to:
  /// **'ローカルネットワーク'**
  String get localBridgePermissionLocalNetwork;

  /// No description provided for @localBridgePermissionLocalNetworkDesc.
  ///
  /// In ja, this message translates to:
  /// **'エージェントが同じネットワークの機器（開発サーバーや実機など）に接続するときに使います'**
  String get localBridgePermissionLocalNetworkDesc;

  /// No description provided for @localBridgePermissionRequired.
  ///
  /// In ja, this message translates to:
  /// **'必須'**
  String get localBridgePermissionRequired;

  /// No description provided for @localBridgePermissionRecommended.
  ///
  /// In ja, this message translates to:
  /// **'推奨'**
  String get localBridgePermissionRecommended;

  /// No description provided for @localBridgePermissionOptional.
  ///
  /// In ja, this message translates to:
  /// **'任意'**
  String get localBridgePermissionOptional;

  /// No description provided for @localBridgePermissionGranted.
  ///
  /// In ja, this message translates to:
  /// **'許可済み'**
  String get localBridgePermissionGranted;

  /// No description provided for @localBridgePermissionMissing.
  ///
  /// In ja, this message translates to:
  /// **'許可されていません'**
  String get localBridgePermissionMissing;

  /// No description provided for @localBridgePermissionUnknown.
  ///
  /// In ja, this message translates to:
  /// **'状態はシステム設定で確認してください'**
  String get localBridgePermissionUnknown;

  /// No description provided for @localBridgePermissionOpenSettings.
  ///
  /// In ja, this message translates to:
  /// **'設定を開く'**
  String get localBridgePermissionOpenSettings;

  /// No description provided for @localBridgePermissionsDialogLater.
  ///
  /// In ja, this message translates to:
  /// **'あとで設定'**
  String get localBridgePermissionsDialogLater;

  /// No description provided for @localBridgePermissionsDialogFooter.
  ///
  /// In ja, this message translates to:
  /// **'フルディスクアクセスの一覧では「Sozoro」として表示されます。変更はBridgeを再起動すると反映されます。'**
  String get localBridgePermissionsDialogFooter;

  /// No description provided for @localBridgeOptionalPermissionsToggle.
  ///
  /// In ja, this message translates to:
  /// **'オプションの権限'**
  String get localBridgeOptionalPermissionsToggle;

  /// No description provided for @localBridgeOptionalPermissionsSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'画面収録・ローカルネットワーク'**
  String get localBridgeOptionalPermissionsSubtitle;

  /// No description provided for @localBridgeFirstRunReadyTitle.
  ///
  /// In ja, this message translates to:
  /// **'このMacのBridgeの準備ができました'**
  String get localBridgeFirstRunReadyTitle;

  /// No description provided for @localBridgeFirstRunReadyBody.
  ///
  /// In ja, this message translates to:
  /// **'このままこのMacで使い始めるか、下のQRコードをスマホのSozoroで読み取って接続できます。'**
  String get localBridgeFirstRunReadyBody;

  /// No description provided for @localBridgeFirstRunConnectHere.
  ///
  /// In ja, this message translates to:
  /// **'このMacで使い始める'**
  String get localBridgeFirstRunConnectHere;

  /// No description provided for @localBridgeDownloadNodeInstaller.
  ///
  /// In ja, this message translates to:
  /// **'Node.js インストーラー (.pkg) をダウンロード'**
  String get localBridgeDownloadNodeInstaller;

  /// No description provided for @localBridgeDownloadNodeInstallerHint.
  ///
  /// In ja, this message translates to:
  /// **'Homebrew やターミナルを使わずに、公式の macOS インストーラーからインストールできます。'**
  String get localBridgeDownloadNodeInstallerHint;

  /// No description provided for @guideLocalBridgeStepPermissions.
  ///
  /// In ja, this message translates to:
  /// **'macOSの権限を許可する'**
  String get guideLocalBridgeStepPermissions;

  /// No description provided for @guideLocalBridgeStepPermissionsDetail.
  ///
  /// In ja, this message translates to:
  /// **'起動後に出る案内から、フルディスクアクセスなどをシステム設定で有効にします。Bridgeの管理画面でいつでも確認できます。'**
  String get guideLocalBridgeStepPermissionsDetail;

  /// No description provided for @localBridgeSettingPortDesc.
  ///
  /// In ja, this message translates to:
  /// **'スマホなどが接続するポート番号（既定: 8765）'**
  String get localBridgeSettingPortDesc;

  /// No description provided for @localBridgeSettingHostDesc.
  ///
  /// In ja, this message translates to:
  /// **'接続を受け付けるアドレス。0.0.0.0 はすべてのネットワーク、127.0.0.1 はこのMacだけ（既定: 0.0.0.0）'**
  String get localBridgeSettingHostDesc;

  /// No description provided for @localBridgeSettingAllowedDirsDesc.
  ///
  /// In ja, this message translates to:
  /// **'この中にあるフォルダだけをプロジェクトとして開けます（既定: ホームフォルダ）'**
  String get localBridgeSettingAllowedDirsDesc;

  /// No description provided for @localBridgeSettingReadOnlyDirsDesc.
  ///
  /// In ja, this message translates to:
  /// **'プロジェクトの外でも、ファイルのプレビュー・ダウンロード・Finder表示だけを許可します'**
  String get localBridgeSettingReadOnlyDirsDesc;

  /// No description provided for @localBridgeSettingAllowClaudeOAuthDesc.
  ///
  /// In ja, this message translates to:
  /// **'APIキーではなくClaudeのサブスクリプションでClaude Codeを動かします。利用規約上のリスクを確認のうえ有効にしてください'**
  String get localBridgeSettingAllowClaudeOAuthDesc;

  /// No description provided for @localBridgeSettingAntigravityApiKeyDesc.
  ///
  /// In ja, this message translates to:
  /// **'Antigravityで使うGemini APIキー。未設定ならagyのGoogleログインを使います'**
  String get localBridgeSettingAntigravityApiKeyDesc;

  /// No description provided for @localBridgeSettingCodexAppServerModeDesc.
  ///
  /// In ja, this message translates to:
  /// **'Codexのapp-serverをターミナルのCodexと共有するか（実験的）'**
  String get localBridgeSettingCodexAppServerModeDesc;

  /// No description provided for @localBridgeSettingCodexSharedAppServerUrlDesc.
  ///
  /// In ja, this message translates to:
  /// **'共有するapp-serverの ws:// URL。外部のapp-serverを使うときは必須です'**
  String get localBridgeSettingCodexSharedAppServerUrlDesc;

  /// No description provided for @localBridgeSettingCodexAssistModelDesc.
  ///
  /// In ja, this message translates to:
  /// **'セッション名の自動生成やコミットメッセージ作成に使うモデル'**
  String get localBridgeSettingCodexAssistModelDesc;

  /// No description provided for @localBridgeSettingCodexAssistReasoningEffortDesc.
  ///
  /// In ja, this message translates to:
  /// **'上記の補助機能の推論強度（既定: none）'**
  String get localBridgeSettingCodexAssistReasoningEffortDesc;

  /// No description provided for @localBridgeSettingNotifyGoalTurnCompletedDesc.
  ///
  /// In ja, this message translates to:
  /// **'CodexのGoalが進行中でも、ターンが終わるたびに通知します'**
  String get localBridgeSettingNotifyGoalTurnCompletedDesc;

  /// No description provided for @localBridgeChooseFolder.
  ///
  /// In ja, this message translates to:
  /// **'フォルダを選ぶ…'**
  String get localBridgeChooseFolder;

  /// No description provided for @localBridgeFolderPathLabel.
  ///
  /// In ja, this message translates to:
  /// **'パスを入力して追加'**
  String get localBridgeFolderPathLabel;

  /// No description provided for @localBridgeFoldersEmpty.
  ///
  /// In ja, this message translates to:
  /// **'フォルダはまだ登録されていません'**
  String get localBridgeFoldersEmpty;

  /// No description provided for @localBridgeFolderSuggestionsTitle.
  ///
  /// In ja, this message translates to:
  /// **'よく使われるフォルダ'**
  String get localBridgeFolderSuggestionsTitle;

  /// No description provided for @localBridgeFolderSuggestionAdded.
  ///
  /// In ja, this message translates to:
  /// **'追加済み'**
  String get localBridgeFolderSuggestionAdded;

  /// No description provided for @localBridgeFolderSuggestionTmpTitle.
  ///
  /// In ja, this message translates to:
  /// **'一時フォルダ'**
  String get localBridgeFolderSuggestionTmpTitle;

  /// No description provided for @localBridgeFolderSuggestionTmpDesc.
  ///
  /// In ja, this message translates to:
  /// **'エージェントがスクリーンショットや生成したファイルの置き場によく使います'**
  String get localBridgeFolderSuggestionTmpDesc;

  /// No description provided for @localBridgeFolderSuggestionAntigravityTitle.
  ///
  /// In ja, this message translates to:
  /// **'Antigravityの成果物'**
  String get localBridgeFolderSuggestionAntigravityTitle;

  /// No description provided for @localBridgeFolderSuggestionAntigravityDesc.
  ///
  /// In ja, this message translates to:
  /// **'Antigravityが計画書や生成した画像を保存します'**
  String get localBridgeFolderSuggestionAntigravityDesc;

  /// No description provided for @localBridgeUnsavedChanges.
  ///
  /// In ja, this message translates to:
  /// **'未保存の変更があります'**
  String get localBridgeUnsavedChanges;

  /// No description provided for @localBridgeDiscard.
  ///
  /// In ja, this message translates to:
  /// **'破棄'**
  String get localBridgeDiscard;

  /// No description provided for @localBridgeSaved.
  ///
  /// In ja, this message translates to:
  /// **'保存しました'**
  String get localBridgeSaved;

  /// No description provided for @localBridgeLogsTitle.
  ///
  /// In ja, this message translates to:
  /// **'ログ'**
  String get localBridgeLogsTitle;

  /// No description provided for @localBridgeLogsSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'Bridgeの最近の出力'**
  String get localBridgeLogsSubtitle;

  /// No description provided for @localBridgeLogsEmpty.
  ///
  /// In ja, this message translates to:
  /// **'ログはありません'**
  String get localBridgeLogsEmpty;

  /// No description provided for @localBridgeConnectHere.
  ///
  /// In ja, this message translates to:
  /// **'このアプリから接続'**
  String get localBridgeConnectHere;

  /// No description provided for @localBridgeStart.
  ///
  /// In ja, this message translates to:
  /// **'Bridgeを起動'**
  String get localBridgeStart;

  /// No description provided for @localBridgeStop.
  ///
  /// In ja, this message translates to:
  /// **'停止'**
  String get localBridgeStop;

  /// No description provided for @localBridgeStarting.
  ///
  /// In ja, this message translates to:
  /// **'起動中…（初回は1分ほどかかることがあります）'**
  String get localBridgeStarting;

  /// No description provided for @localBridgeStopping.
  ///
  /// In ja, this message translates to:
  /// **'停止中…'**
  String get localBridgeStopping;

  /// No description provided for @localBridgeStartBody.
  ///
  /// In ja, this message translates to:
  /// **'ボタンを押すと、このMacでBridgeが起動します。'**
  String get localBridgeStartBody;

  /// No description provided for @localBridgeManagedNote.
  ///
  /// In ja, this message translates to:
  /// **'アプリを閉じてもBridgeは動き続け、ログイン時に自動で起動します。'**
  String get localBridgeManagedNote;

  /// No description provided for @localBridgeManualStartHint.
  ///
  /// In ja, this message translates to:
  /// **'ターミナルから起動することもできます。'**
  String get localBridgeManualStartHint;

  /// No description provided for @localBridgeStopConfirmTitle.
  ///
  /// In ja, this message translates to:
  /// **'Bridgeを停止しますか？'**
  String get localBridgeStopConfirmTitle;

  /// No description provided for @localBridgeStopConfirmBody.
  ///
  /// In ja, this message translates to:
  /// **'接続中の端末は切断され、ログイン時の自動起動も解除されます。'**
  String get localBridgeStopConfirmBody;

  /// No description provided for @localBridgeRequiresApproval.
  ///
  /// In ja, this message translates to:
  /// **'システム設定の「一般 > ログイン項目と機能拡張」で「CC Pocket Bridge」を許可してください。'**
  String get localBridgeRequiresApproval;

  /// No description provided for @localBridgeNodeMissing.
  ///
  /// In ja, this message translates to:
  /// **'Node.js が見つかりません。インストールすると自動で起動します。'**
  String get localBridgeNodeMissing;

  /// No description provided for @localBridgeNodeTooOld.
  ///
  /// In ja, this message translates to:
  /// **'Node.js {version} は古すぎます。22.19 以上に更新すると自動で起動します。'**
  String localBridgeNodeTooOld(String version);

  /// No description provided for @localBridgePortInUse.
  ///
  /// In ja, this message translates to:
  /// **'ポート {port} は別のプログラムが使用中です。'**
  String localBridgePortInUse(int port);

  /// No description provided for @localBridgeStartFailed.
  ///
  /// In ja, this message translates to:
  /// **'Bridgeの起動を確認できませんでした'**
  String get localBridgeStartFailed;

  /// No description provided for @localBridgeInstallFailed.
  ///
  /// In ja, this message translates to:
  /// **'npm で Bridge をダウンロードできませんでした。自動で再試行します。ネットワーク接続を確認してください。詳細は ~/.ccpocket/logs/bridge.log にあります。'**
  String get localBridgeInstallFailed;

  /// No description provided for @localBridgeSafeMode.
  ///
  /// In ja, this message translates to:
  /// **'保存された設定では起動できなかったため、既定の設定で動いています。設定を見直して再起動してください。'**
  String get localBridgeSafeMode;

  /// No description provided for @guideLocalBridgeTitle.
  ///
  /// In ja, this message translates to:
  /// **'このMacで\nBridgeを動かす'**
  String get guideLocalBridgeTitle;

  /// No description provided for @guideLocalBridgeDescription.
  ///
  /// In ja, this message translates to:
  /// **'Bridgeは、スマホとこのMacのエージェントをつなぐ小さなサーバーです。macOS版ではアプリから起動・管理できます。'**
  String get guideLocalBridgeDescription;

  /// No description provided for @guideLocalBridgeStep1.
  ///
  /// In ja, this message translates to:
  /// **'「Bridgeを起動」を押す'**
  String get guideLocalBridgeStep1;

  /// No description provided for @guideLocalBridgeStep1Detail.
  ///
  /// In ja, this message translates to:
  /// **'アプリを閉じても動き続け、ログイン時に自動で起動します。'**
  String get guideLocalBridgeStep1Detail;

  /// No description provided for @guideLocalBridgeStep2.
  ///
  /// In ja, this message translates to:
  /// **'必要なツールを確認する'**
  String get guideLocalBridgeStep2;

  /// No description provided for @guideLocalBridgeStep2Detail.
  ///
  /// In ja, this message translates to:
  /// **'Node.js、Git、Codex・Claude Code・Antigravity などの導入状況と、インストール用コマンドを確認できます。'**
  String get guideLocalBridgeStep2Detail;

  /// No description provided for @guideLocalBridgeStep3.
  ///
  /// In ja, this message translates to:
  /// **'この Mac で接続・スマホで QR スキャン'**
  String get guideLocalBridgeStep3;

  /// No description provided for @guideLocalBridgeStep3Detail.
  ///
  /// In ja, this message translates to:
  /// **'「このアプリから接続」ですぐ使い始められます。スマホからも使う場合は、同じ画面の QR コードを読み取ります。'**
  String get guideLocalBridgeStep3Detail;

  /// No description provided for @guideLocalBridgeOpen.
  ///
  /// In ja, this message translates to:
  /// **'Bridgeの管理を開く'**
  String get guideLocalBridgeOpen;

  /// No description provided for @guideBridgeMacAppNote.
  ///
  /// In ja, this message translates to:
  /// **'Macをお使いなら、macOS版Sozoroを入れるとアプリからBridgeを起動でき、下のコマンドは不要です。'**
  String get guideBridgeMacAppNote;

  /// No description provided for @bridgeAuthRequiredLocalBody.
  ///
  /// In ja, this message translates to:
  /// **'{host} の Bridge が API キーを必要としています。このMacのBridgeの管理画面から、このアプリを接続できます。'**
  String bridgeAuthRequiredLocalBody(String host);

  /// No description provided for @localBridgeUnregister.
  ///
  /// In ja, this message translates to:
  /// **'自動起動を解除'**
  String get localBridgeUnregister;

  /// No description provided for @guideStepProgress.
  ///
  /// In ja, this message translates to:
  /// **'STEP {current} / {total}'**
  String guideStepProgress(int current, int total);

  /// No description provided for @guideCopyLink.
  ///
  /// In ja, this message translates to:
  /// **'リンクをコピー'**
  String get guideCopyLink;

  /// No description provided for @guideSendToMac.
  ///
  /// In ja, this message translates to:
  /// **'Mac に送る'**
  String get guideSendToMac;

  /// No description provided for @guideSendToPc.
  ///
  /// In ja, this message translates to:
  /// **'PC に送る'**
  String get guideSendToPc;

  /// No description provided for @guideOpenWebsite.
  ///
  /// In ja, this message translates to:
  /// **'ページを開く'**
  String get guideOpenWebsite;

  /// No description provided for @guideShareMacDownloadMessage.
  ///
  /// In ja, this message translates to:
  /// **'Sozoro for macOS: {url}'**
  String guideShareMacDownloadMessage(String url);

  /// No description provided for @guideShareBridgeCommandMessage.
  ///
  /// In ja, this message translates to:
  /// **'Sozoro Bridge:\n{command}'**
  String guideShareBridgeCommandMessage(String command);

  /// No description provided for @guideAboutDesktopTitle.
  ///
  /// In ja, this message translates to:
  /// **'Sozoro へようこそ'**
  String get guideAboutDesktopTitle;

  /// No description provided for @guideAboutMacDescription.
  ///
  /// In ja, this message translates to:
  /// **'この Mac の Codex・Claude・Antigravity を快適に操作でき、同じセッションをスマホからもそのまま続けられます。'**
  String get guideAboutMacDescription;

  /// No description provided for @guideAboutDesktopDescription.
  ///
  /// In ja, this message translates to:
  /// **'自分の Mac や PC で動く Codex・Claude・Antigravity を、このアプリやスマホから操作できます。'**
  String get guideAboutDesktopDescription;

  /// No description provided for @guideAboutDiagramDesktop.
  ///
  /// In ja, this message translates to:
  /// **'Mac / スマホ'**
  String get guideAboutDiagramDesktop;

  /// No description provided for @guideAboutHighlightLocal.
  ///
  /// In ja, this message translates to:
  /// **'コードも認証情報も自分の Mac / PC 内で完結'**
  String get guideAboutHighlightLocal;

  /// No description provided for @guideAboutHighlightMac.
  ///
  /// In ja, this message translates to:
  /// **'Mac なら専用アプリを入れるだけ（コマンド不要）'**
  String get guideAboutHighlightMac;

  /// No description provided for @guideAboutHighlightMacLocal.
  ///
  /// In ja, this message translates to:
  /// **'この Mac アプリから Bridge の起動・管理まで完結'**
  String get guideAboutHighlightMacLocal;

  /// No description provided for @guideAboutHighlightHandoff.
  ///
  /// In ja, this message translates to:
  /// **'CLI・Mac・スマホ間でセッションをそのまま継続'**
  String get guideAboutHighlightHandoff;

  /// No description provided for @guideHostSetupTitle.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC を準備する'**
  String get guideHostSetupTitle;

  /// No description provided for @guideHostSetupDescription.
  ///
  /// In ja, this message translates to:
  /// **'お使いの環境を選んでください。Mac をお使いなら macOS 版アプリが一番かんたんです。'**
  String get guideHostSetupDescription;

  /// No description provided for @guideHostTabMac.
  ///
  /// In ja, this message translates to:
  /// **'Mac（おすすめ）'**
  String get guideHostTabMac;

  /// No description provided for @guideHostTabCli.
  ///
  /// In ja, this message translates to:
  /// **'Linux / Windows / CLI'**
  String get guideHostTabCli;

  /// No description provided for @guideMacRecommendTitle.
  ///
  /// In ja, this message translates to:
  /// **'macOS 版 Sozoro'**
  String get guideMacRecommendTitle;

  /// No description provided for @guideMacRecommendSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'ターミナル操作や常時起動の設定は不要。Mac にアプリを入れるだけで Bridge が動きます。'**
  String get guideMacRecommendSubtitle;

  /// No description provided for @guideMacBenefit1.
  ///
  /// In ja, this message translates to:
  /// **'ボタン 1 つで Bridge 起動・ログイン時自動起動'**
  String get guideMacBenefit1;

  /// No description provided for @guideMacBenefit2.
  ///
  /// In ja, this message translates to:
  /// **'Node.js や各エージェントの導入状況を自動チェック'**
  String get guideMacBenefit2;

  /// No description provided for @guideMacBenefit3.
  ///
  /// In ja, this message translates to:
  /// **'アプリ内の QR コードをスマホで読むだけで接続'**
  String get guideMacBenefit3;

  /// No description provided for @guideMacInstallMethodDownload.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロードページ（.dmg）'**
  String get guideMacInstallMethodDownload;

  /// No description provided for @guideMacInstallMethodHomebrew.
  ///
  /// In ja, this message translates to:
  /// **'Homebrew でインストール'**
  String get guideMacInstallMethodHomebrew;

  /// No description provided for @guideMacAppleSiliconNote.
  ///
  /// In ja, this message translates to:
  /// **'Apple Silicon Mac（macOS 13 以降）対応。Intel Mac やコマンド派の方は「Linux / Windows / CLI」タブをご利用ください。'**
  String get guideMacAppleSiliconNote;

  /// No description provided for @guideMacAfterInstallTitle.
  ///
  /// In ja, this message translates to:
  /// **'Mac に入れたら 3 ステップ'**
  String get guideMacAfterInstallTitle;

  /// No description provided for @guideMacAfterInstallStep1.
  ///
  /// In ja, this message translates to:
  /// **'Mac で Sozoro を開き「この Mac の Bridge」を押す'**
  String get guideMacAfterInstallStep1;

  /// No description provided for @guideMacAfterInstallStep2.
  ///
  /// In ja, this message translates to:
  /// **'「Bridge を起動」を押し、不足ツールがあれば案内どおりに入れる'**
  String get guideMacAfterInstallStep2;

  /// No description provided for @guideMacAfterInstallStep3.
  ///
  /// In ja, this message translates to:
  /// **'表示された QR コードをこのスマホでスキャン'**
  String get guideMacAfterInstallStep3;

  /// No description provided for @guideCliPrerequisitesNote.
  ///
  /// In ja, this message translates to:
  /// **'Node.js 22.19 以上と、使いたいエージェント CLI（Codex / Claude / Antigravity のいずれか 1 つ以上）が必要です。'**
  String get guideCliPrerequisitesNote;

  /// No description provided for @guideCliRunTitle.
  ///
  /// In ja, this message translates to:
  /// **'ターミナルで Bridge を起動'**
  String get guideCliRunTitle;

  /// No description provided for @guideCliAutostartToggle.
  ///
  /// In ja, this message translates to:
  /// **'常時起動（自動起動）を設定したい場合'**
  String get guideCliAutostartToggle;

  /// No description provided for @guideCliAuthToggle.
  ///
  /// In ja, this message translates to:
  /// **'各エージェントの認証について'**
  String get guideCliAuthToggle;

  /// No description provided for @guideCliAuthCodex.
  ///
  /// In ja, this message translates to:
  /// **'Codex: 事前に codex でログイン（または OPENAI_API_KEY）'**
  String get guideCliAuthCodex;

  /// No description provided for @guideCliAuthClaude.
  ///
  /// In ja, this message translates to:
  /// **'Claude: ANTHROPIC_API_KEY を設定（サブスク利用は BRIDGE_ALLOW_CLAUDE_OAUTH=1）'**
  String get guideCliAuthClaude;

  /// No description provided for @guideCliAuthAntigravity.
  ///
  /// In ja, this message translates to:
  /// **'Antigravity: 事前に agy でログイン（または Gemini API キー）'**
  String get guideCliAuthAntigravity;

  /// No description provided for @guideTailscaleSectionTitle.
  ///
  /// In ja, this message translates to:
  /// **'外出先から使いたい場合（Tailscale）'**
  String get guideTailscaleSectionTitle;

  /// No description provided for @guideReadyScanQr.
  ///
  /// In ja, this message translates to:
  /// **'QR コードをスキャンして接続'**
  String get guideReadyScanQr;

  /// No description provided for @guideReadyLater.
  ///
  /// In ja, this message translates to:
  /// **'あとで接続してホームへ'**
  String get guideReadyLater;

  /// No description provided for @guideReadyDesktopTitle.
  ///
  /// In ja, this message translates to:
  /// **'スマホでも続けよう'**
  String get guideReadyDesktopTitle;

  /// No description provided for @guideReadyDesktopDescription.
  ///
  /// In ja, this message translates to:
  /// **'準備完了です！モバイル版 Sozoro を入れてペアリングすれば、外出先からも同じセッションを操作できます。'**
  String get guideReadyDesktopDescription;

  /// No description provided for @guideMobileAppCardTitle.
  ///
  /// In ja, this message translates to:
  /// **'モバイル版 Sozoro（iOS / Android）'**
  String get guideMobileAppCardTitle;

  /// No description provided for @guideMobileAppCardBody.
  ///
  /// In ja, this message translates to:
  /// **'インストールページを開くと App Store / Google Play へ移動します。'**
  String get guideMobileAppCardBody;

  /// No description provided for @guideDesktopLocalConnectTip.
  ///
  /// In ja, this message translates to:
  /// **'この PC の Bridge に接続するときは ws://127.0.0.1:8765 と起動時に表示される API キーを使います。'**
  String get guideDesktopLocalConnectTip;

  /// No description provided for @settingsCategoryLocalBridge.
  ///
  /// In ja, this message translates to:
  /// **'このMacのBridge'**
  String get settingsCategoryLocalBridge;

  /// No description provided for @settingsCategoryShortcuts.
  ///
  /// In ja, this message translates to:
  /// **'キーボードショートカット'**
  String get settingsCategoryShortcuts;

  /// No description provided for @settingsCategoryShortcutsSummary.
  ///
  /// In ja, this message translates to:
  /// **'ナビゲーション・セッション・表示のショートカット'**
  String get settingsCategoryShortcutsSummary;

  /// No description provided for @settingsConnectedBridgeSectionTitle.
  ///
  /// In ja, this message translates to:
  /// **'接続中の Mac / PC'**
  String get settingsConnectedBridgeSectionTitle;

  /// No description provided for @settingsEditBridgeMachine.
  ///
  /// In ja, this message translates to:
  /// **'接続設定を編集'**
  String get settingsEditBridgeMachine;

  /// No description provided for @settingsReconnectBridge.
  ///
  /// In ja, this message translates to:
  /// **'再接続'**
  String get settingsReconnectBridge;

  /// No description provided for @settingsCopyBridgeUrl.
  ///
  /// In ja, this message translates to:
  /// **'URLをコピー'**
  String get settingsCopyBridgeUrl;

  /// No description provided for @settingsSwitchBridge.
  ///
  /// In ja, this message translates to:
  /// **'接続先を切り替え'**
  String get settingsSwitchBridge;

  /// No description provided for @settingsBridgeDiagnosticsTitle.
  ///
  /// In ja, this message translates to:
  /// **'接続中のBridge情報'**
  String get settingsBridgeDiagnosticsTitle;

  /// No description provided for @settingsBridgeEndpointLabel.
  ///
  /// In ja, this message translates to:
  /// **'エンドポイント'**
  String get settingsBridgeEndpointLabel;

  /// No description provided for @settingsBridgeTransportLabel.
  ///
  /// In ja, this message translates to:
  /// **'通信方式'**
  String get settingsBridgeTransportLabel;

  /// No description provided for @settingsBridgeTransportSecure.
  ///
  /// In ja, this message translates to:
  /// **'WSS（暗号化）'**
  String get settingsBridgeTransportSecure;

  /// No description provided for @settingsBridgeTransportStandard.
  ///
  /// In ja, this message translates to:
  /// **'WS（標準）'**
  String get settingsBridgeTransportStandard;

  /// No description provided for @settingsBridgeTransportSshTunnel.
  ///
  /// In ja, this message translates to:
  /// **'SSHトンネル'**
  String get settingsBridgeTransportSshTunnel;

  /// No description provided for @settingsBridgeProtocolLabel.
  ///
  /// In ja, this message translates to:
  /// **'プロトコル'**
  String get settingsBridgeProtocolLabel;

  /// No description provided for @settingsBridgeAllowedDirsLabel.
  ///
  /// In ja, this message translates to:
  /// **'許可されたディレクトリ'**
  String get settingsBridgeAllowedDirsLabel;

  /// No description provided for @settingsBridgeAllowedDirsAll.
  ///
  /// In ja, this message translates to:
  /// **'制限なし (*)'**
  String get settingsBridgeAllowedDirsAll;

  /// No description provided for @settingsConnectedBridgeToolsTitle.
  ///
  /// In ja, this message translates to:
  /// **'接続先の Mac / PC のツール'**
  String get settingsConnectedBridgeToolsTitle;

  /// No description provided for @settingsConnectedBridgeToolsError.
  ///
  /// In ja, this message translates to:
  /// **'接続先の Mac / PC のツール状態を取得できませんでした'**
  String get settingsConnectedBridgeToolsError;

  /// No description provided for @settingsCheckForUpdates.
  ///
  /// In ja, this message translates to:
  /// **'アップデートを確認…'**
  String get settingsCheckForUpdates;

  /// No description provided for @settingsCheckingForUpdates.
  ///
  /// In ja, this message translates to:
  /// **'アップデートを確認中…'**
  String get settingsCheckingForUpdates;

  /// No description provided for @settingsUpToDate.
  ///
  /// In ja, this message translates to:
  /// **'最新バージョンです'**
  String get settingsUpToDate;

  /// No description provided for @settingsUpdateCheckFailed.
  ///
  /// In ja, this message translates to:
  /// **'アップデートの確認に失敗しました'**
  String get settingsUpdateCheckFailed;

  /// No description provided for @shortcutsDialogTitle.
  ///
  /// In ja, this message translates to:
  /// **'キーボードショートカット'**
  String get shortcutsDialogTitle;

  /// No description provided for @shortcutsGroupApplication.
  ///
  /// In ja, this message translates to:
  /// **'アプリケーション'**
  String get shortcutsGroupApplication;

  /// No description provided for @shortcutsGroupNavigation.
  ///
  /// In ja, this message translates to:
  /// **'ナビゲーション'**
  String get shortcutsGroupNavigation;

  /// No description provided for @shortcutsGroupSession.
  ///
  /// In ja, this message translates to:
  /// **'セッション'**
  String get shortcutsGroupSession;

  /// No description provided for @shortcutsGroupViewPanes.
  ///
  /// In ja, this message translates to:
  /// **'表示とペイン'**
  String get shortcutsGroupViewPanes;

  /// No description provided for @shortcutsGroupComposer.
  ///
  /// In ja, this message translates to:
  /// **'入力欄と編集'**
  String get shortcutsGroupComposer;

  /// No description provided for @shortcutOpenSettings.
  ///
  /// In ja, this message translates to:
  /// **'設定を開く'**
  String get shortcutOpenSettings;

  /// No description provided for @shortcutOpenLocalBridge.
  ///
  /// In ja, this message translates to:
  /// **'このMacのBridge設定'**
  String get shortcutOpenLocalBridge;

  /// No description provided for @shortcutShowShortcuts.
  ///
  /// In ja, this message translates to:
  /// **'キーボードショートカット一覧'**
  String get shortcutShowShortcuts;

  /// No description provided for @shortcutNewSession.
  ///
  /// In ja, this message translates to:
  /// **'新しいセッション'**
  String get shortcutNewSession;

  /// No description provided for @shortcutQuickSearch.
  ///
  /// In ja, this message translates to:
  /// **'クイック検索 / セッション切り替え'**
  String get shortcutQuickSearch;

  /// No description provided for @shortcutSwitchSessionNumber.
  ///
  /// In ja, this message translates to:
  /// **'1〜9番目のセッションに切り替え'**
  String get shortcutSwitchSessionNumber;

  /// No description provided for @shortcutCloseActive.
  ///
  /// In ja, this message translates to:
  /// **'現在の画面・セッション・ウィンドウを閉じる'**
  String get shortcutCloseActive;

  /// No description provided for @shortcutRefresh.
  ///
  /// In ja, this message translates to:
  /// **'セッション一覧・履歴を更新'**
  String get shortcutRefresh;

  /// No description provided for @shortcutApproveTool.
  ///
  /// In ja, this message translates to:
  /// **'保留中のツール実行を承認'**
  String get shortcutApproveTool;

  /// No description provided for @shortcutPermissionMode.
  ///
  /// In ja, this message translates to:
  /// **'権限モードメニューを開く'**
  String get shortcutPermissionMode;

  /// No description provided for @shortcutStopGeneration.
  ///
  /// In ja, this message translates to:
  /// **'生成を中断 / 停止'**
  String get shortcutStopGeneration;

  /// No description provided for @shortcutToggleSidebar.
  ///
  /// In ja, this message translates to:
  /// **'サイドバーの表示切替'**
  String get shortcutToggleSidebar;

  /// No description provided for @shortcutToggleGitPane.
  ///
  /// In ja, this message translates to:
  /// **'Git差分ペインの開閉'**
  String get shortcutToggleGitPane;

  /// No description provided for @shortcutToggleExplorerPane.
  ///
  /// In ja, this message translates to:
  /// **'ファイルエクスプローラーの開閉'**
  String get shortcutToggleExplorerPane;

  /// No description provided for @shortcutToggleGalleryPane.
  ///
  /// In ja, this message translates to:
  /// **'ギャラリーペインの開閉'**
  String get shortcutToggleGalleryPane;

  /// No description provided for @shortcutZoomIn.
  ///
  /// In ja, this message translates to:
  /// **'文字サイズを拡大'**
  String get shortcutZoomIn;

  /// No description provided for @shortcutZoomOut.
  ///
  /// In ja, this message translates to:
  /// **'文字サイズを縮小'**
  String get shortcutZoomOut;

  /// No description provided for @shortcutZoomReset.
  ///
  /// In ja, this message translates to:
  /// **'文字サイズをリセット'**
  String get shortcutZoomReset;

  /// No description provided for @shortcutSendMessage.
  ///
  /// In ja, this message translates to:
  /// **'メッセージを送信'**
  String get shortcutSendMessage;

  /// No description provided for @shortcutInsertNewline.
  ///
  /// In ja, this message translates to:
  /// **'改行を挿入'**
  String get shortcutInsertNewline;

  /// No description provided for @shortcutFindInBrowser.
  ///
  /// In ja, this message translates to:
  /// **'ファイル内で検索'**
  String get shortcutFindInBrowser;

  /// No description provided for @shortcutDismissOverlay.
  ///
  /// In ja, this message translates to:
  /// **'ポップアップやシートを閉じる'**
  String get shortcutDismissOverlay;

  /// No description provided for @menuFile.
  ///
  /// In ja, this message translates to:
  /// **'ファイル'**
  String get menuFile;

  /// No description provided for @menuView.
  ///
  /// In ja, this message translates to:
  /// **'表示'**
  String get menuView;

  /// No description provided for @menuSession.
  ///
  /// In ja, this message translates to:
  /// **'セッション'**
  String get menuSession;

  /// No description provided for @menuNewSession.
  ///
  /// In ja, this message translates to:
  /// **'新しいセッション'**
  String get menuNewSession;

  /// No description provided for @menuCloseWindow.
  ///
  /// In ja, this message translates to:
  /// **'ウィンドウを閉じる'**
  String get menuCloseWindow;

  /// No description provided for @menuCloseSession.
  ///
  /// In ja, this message translates to:
  /// **'セッションを閉じる'**
  String get menuCloseSession;

  /// No description provided for @menuCloseSettings.
  ///
  /// In ja, this message translates to:
  /// **'設定を閉じる'**
  String get menuCloseSettings;

  /// No description provided for @menuReconnect.
  ///
  /// In ja, this message translates to:
  /// **'再接続 / 更新'**
  String get menuReconnect;

  /// No description provided for @menuDisconnect.
  ///
  /// In ja, this message translates to:
  /// **'切断'**
  String get menuDisconnect;

  /// No description provided for @menuToggleSidebar.
  ///
  /// In ja, this message translates to:
  /// **'サイドバーを切り替え'**
  String get menuToggleSidebar;

  /// No description provided for @menuQuickSearch.
  ///
  /// In ja, this message translates to:
  /// **'クイック検索'**
  String get menuQuickSearch;

  /// No description provided for @menuGitDiff.
  ///
  /// In ja, this message translates to:
  /// **'Git差分'**
  String get menuGitDiff;

  /// No description provided for @menuFileExplorer.
  ///
  /// In ja, this message translates to:
  /// **'ファイルエクスプローラー'**
  String get menuFileExplorer;

  /// No description provided for @menuGallery.
  ///
  /// In ja, this message translates to:
  /// **'ギャラリー'**
  String get menuGallery;

  /// No description provided for @menuActualSize.
  ///
  /// In ja, this message translates to:
  /// **'実際のサイズ'**
  String get menuActualSize;

  /// No description provided for @menuZoomIn.
  ///
  /// In ja, this message translates to:
  /// **'拡大'**
  String get menuZoomIn;

  /// No description provided for @menuZoomOut.
  ///
  /// In ja, this message translates to:
  /// **'縮小'**
  String get menuZoomOut;

  /// No description provided for @menuStopGeneration.
  ///
  /// In ja, this message translates to:
  /// **'生成を停止'**
  String get menuStopGeneration;

  /// No description provided for @menuPermissionMode.
  ///
  /// In ja, this message translates to:
  /// **'権限モード…'**
  String get menuPermissionMode;

  /// No description provided for @menuLocalBridgeSettings.
  ///
  /// In ja, this message translates to:
  /// **'このMacのBridge…'**
  String get menuLocalBridgeSettings;

  /// No description provided for @menuCheckForUpdates.
  ///
  /// In ja, this message translates to:
  /// **'アップデートを確認…'**
  String get menuCheckForUpdates;

  /// No description provided for @menuKeyboardShortcuts.
  ///
  /// In ja, this message translates to:
  /// **'キーボードショートカット'**
  String get menuKeyboardShortcuts;

  /// No description provided for @menuSetupGuide.
  ///
  /// In ja, this message translates to:
  /// **'セットアップガイド'**
  String get menuSetupGuide;

  /// No description provided for @menuChangelog.
  ///
  /// In ja, this message translates to:
  /// **'変更履歴'**
  String get menuChangelog;

  /// No description provided for @menuGitHubRepo.
  ///
  /// In ja, this message translates to:
  /// **'GitHubリポジトリ'**
  String get menuGitHubRepo;

  /// No description provided for @plainText.
  ///
  /// In ja, this message translates to:
  /// **'プレーンテキスト'**
  String get plainText;

  /// No description provided for @resizeSidebar.
  ///
  /// In ja, this message translates to:
  /// **'サイドバーの幅を変更'**
  String get resizeSidebar;

  /// No description provided for @resizeRightPane.
  ///
  /// In ja, this message translates to:
  /// **'右ペインの幅を変更'**
  String get resizeRightPane;

  /// No description provided for @displayPresetAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get displayPresetAll;

  /// No description provided for @displayPresetRecommended.
  ///
  /// In ja, this message translates to:
  /// **'おすすめ'**
  String get displayPresetRecommended;

  /// No description provided for @displayPresetCustom.
  ///
  /// In ja, this message translates to:
  /// **'カスタム'**
  String get displayPresetCustom;

  /// No description provided for @displayPresetCustomSummary.
  ///
  /// In ja, this message translates to:
  /// **'カスタム ({enabled}/{total})'**
  String displayPresetCustomSummary(int enabled, int total);

  /// No description provided for @displayPresetAllDescription.
  ///
  /// In ja, this message translates to:
  /// **'すべてのツール操作・差分・実行結果を表示します。'**
  String get displayPresetAllDescription;

  /// No description provided for @displayPresetRecommendedDescription.
  ///
  /// In ja, this message translates to:
  /// **'Tasks・Thinking・サブエージェントは残しつつ、Bridgeから送るツールログや途中の画像を削減します。'**
  String get displayPresetRecommendedDescription;

  /// No description provided for @displayPresetCustomDescription.
  ///
  /// In ja, this message translates to:
  /// **'表示・受信する項目を個別に設定しています。'**
  String get displayPresetCustomDescription;

  /// No description provided for @displayItemsSectionTitle.
  ///
  /// In ja, this message translates to:
  /// **'表示する項目'**
  String get displayItemsSectionTitle;

  /// No description provided for @displayItemsAlwaysVisibleNote.
  ///
  /// In ja, this message translates to:
  /// **'メッセージ本文・プラン・承認・質問・生成画像・エラーは常に表示されます。'**
  String get displayItemsAlwaysVisibleNote;

  /// No description provided for @displayItemTasks.
  ///
  /// In ja, this message translates to:
  /// **'Tasks / TODO'**
  String get displayItemTasks;

  /// No description provided for @displayItemTasksSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'タスク一覧・進捗チェックリスト'**
  String get displayItemTasksSubtitle;

  /// No description provided for @displayItemThinking.
  ///
  /// In ja, this message translates to:
  /// **'Thinking（思考）'**
  String get displayItemThinking;

  /// No description provided for @displayItemThinkingSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'思考プロセスとストリーミング表示'**
  String get displayItemThinkingSubtitle;

  /// No description provided for @displayItemSubagents.
  ///
  /// In ja, this message translates to:
  /// **'サブエージェント / Swarm'**
  String get displayItemSubagents;

  /// No description provided for @displayItemSubagentsSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'サブエージェント起動・要約・Swarm会話'**
  String get displayItemSubagentsSubtitle;

  /// No description provided for @displayItemCodeEdits.
  ///
  /// In ja, this message translates to:
  /// **'コード編集・差分'**
  String get displayItemCodeEdits;

  /// No description provided for @displayItemCodeEditsSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'ファイルの作成・編集と差分カード'**
  String get displayItemCodeEditsSubtitle;

  /// No description provided for @displayItemOtherTools.
  ///
  /// In ja, this message translates to:
  /// **'その他のツール操作'**
  String get displayItemOtherTools;

  /// No description provided for @displayItemOtherToolsSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'コマンド実行・ファイル閲覧・検索・MCPなど'**
  String get displayItemOtherToolsSubtitle;

  /// No description provided for @displayItemToolResults.
  ///
  /// In ja, this message translates to:
  /// **'ツール結果・付随画像'**
  String get displayItemToolResults;

  /// No description provided for @displayItemToolResultsSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'ツールの出力本文やスクショ等の画像'**
  String get displayItemToolResultsSubtitle;

  /// No description provided for @stopSessionConfirmActive.
  ///
  /// In ja, this message translates to:
  /// **'このセッションは現在稼働中です。停止してもよろしいですか？'**
  String get stopSessionConfirmActive;

  /// No description provided for @stopSessionConfirmBackground.
  ///
  /// In ja, this message translates to:
  /// **'このセッションには実行中のバックグラウンドタスクが残っています。停止してもよろしいですか？'**
  String get stopSessionConfirmBackground;

  /// No description provided for @stopSessionConfirmActiveAndBackground.
  ///
  /// In ja, this message translates to:
  /// **'このセッションは稼働中で、実行中のバックグラウンドタスクも残っています。停止してもよろしいですか？'**
  String get stopSessionConfirmActiveAndBackground;

  /// No description provided for @settingsCategoryGallerySummary.
  ///
  /// In ja, this message translates to:
  /// **'保存された画像とスクリーンショット'**
  String get settingsCategoryGallerySummary;

  /// No description provided for @addMachine.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC を追加'**
  String get addMachine;

  /// No description provided for @openMacDownloadPage.
  ///
  /// In ja, this message translates to:
  /// **'Mac ダウンロードページを開く'**
  String get openMacDownloadPage;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In ja, this message translates to:
  /// **'Sozoro へようこそ'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'Mac や PC で動く Codex・Claude・Antigravity を、スマホから快適に操作できます。'**
  String get onboardingWelcomeSubtitle;

  /// No description provided for @onboardingMacRecommendedBadge.
  ///
  /// In ja, this message translates to:
  /// **'Mac ならアプリで簡単'**
  String get onboardingMacRecommendedBadge;

  /// No description provided for @onboardingSetupHostTitle.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC を準備する'**
  String get onboardingSetupHostTitle;

  /// No description provided for @onboardingSetupHostSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'初めての方はこちら。Mac ならアプリを入れるだけ（コマンド不要）、Linux / Windows は CLI で起動できます。'**
  String get onboardingSetupHostSubtitle;

  /// No description provided for @onboardingOpenSetupGuide.
  ///
  /// In ja, this message translates to:
  /// **'セットアップガイドを見る'**
  String get onboardingOpenSetupGuide;

  /// No description provided for @onboardingAlreadyReadyLabel.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC の準備はもう済んでいますか？'**
  String get onboardingAlreadyReadyLabel;

  /// No description provided for @onboardingAddMachineManually.
  ///
  /// In ja, this message translates to:
  /// **'手動で追加（IP / SSH）'**
  String get onboardingAddMachineManually;

  /// No description provided for @onboardingMacWelcomeSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'この Mac で Bridge を起動すると、Mac 本体からもスマホからも Codex・Claude・Antigravity を操作できます。'**
  String get onboardingMacWelcomeSubtitle;

  /// No description provided for @onboardingMacHeroTitle.
  ///
  /// In ja, this message translates to:
  /// **'この Mac ですぐに始める'**
  String get onboardingMacHeroTitle;

  /// No description provided for @onboardingMacHeroSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'内蔵 Bridge をワンクリックで起動し、スマホと連携するための QR コードを表示します。'**
  String get onboardingMacHeroSubtitle;

  /// No description provided for @clipboardConnectButton.
  ///
  /// In ja, this message translates to:
  /// **'コピーしたリンクから接続'**
  String get clipboardConnectButton;

  /// No description provided for @clipboardConnectEmpty.
  ///
  /// In ja, this message translates to:
  /// **'クリップボードが空です。Mac 版 Sozoro（または Bridge のターミナル）で接続リンクをコピーしてからもう一度お試しください。'**
  String get clipboardConnectEmpty;

  /// No description provided for @clipboardConnectInvalid.
  ///
  /// In ja, this message translates to:
  /// **'クリップボードに Sozoro の接続リンクが見つかりませんでした。Mac 版 Sozoro の「リンクをコピー」（ccpocket://connect?...）または Bridge の接続 URL をコピーしてください。'**
  String get clipboardConnectInvalid;

  /// No description provided for @guideMacHomebrewToggle.
  ///
  /// In ja, this message translates to:
  /// **'Homebrew で入れたい場合'**
  String get guideMacHomebrewToggle;

  /// No description provided for @guideClipboardHint.
  ///
  /// In ja, this message translates to:
  /// **'Mac で接続リンクをコピーすれば、ユニバーサルクリップボード経由でそのまま接続できます。'**
  String get guideClipboardHint;

  /// No description provided for @guideManualConnectToggle.
  ///
  /// In ja, this message translates to:
  /// **'手動入力・SSH で接続したい場合'**
  String get guideManualConnectToggle;

  /// No description provided for @guideOpenDocs.
  ///
  /// In ja, this message translates to:
  /// **'公式ドキュメントを開く'**
  String get guideOpenDocs;

  /// No description provided for @guideOpenDocsSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'セットアップ・エージェント設定・外出先からの接続・トラブル対処'**
  String get guideOpenDocsSubtitle;

  /// No description provided for @serverUnreachableMacStepTitle.
  ///
  /// In ja, this message translates to:
  /// **'macOS 版 Sozoro をお使いの場合'**
  String get serverUnreachableMacStepTitle;

  /// No description provided for @serverUnreachableMacStepBody.
  ///
  /// In ja, this message translates to:
  /// **'Mac 版アプリの「この Mac の Bridge」を開き、Bridge が起動中か確認してください。'**
  String get serverUnreachableMacStepBody;

  /// No description provided for @openTroubleshootingDocs.
  ///
  /// In ja, this message translates to:
  /// **'トラブルシューティング'**
  String get openTroubleshootingDocs;

  /// No description provided for @fileEditorDiscardTitle.
  ///
  /// In ja, this message translates to:
  /// **'変更を破棄しますか？'**
  String get fileEditorDiscardTitle;

  /// No description provided for @fileEditorDiscardBody.
  ///
  /// In ja, this message translates to:
  /// **'このファイルへの編集は保存されていません。'**
  String get fileEditorDiscardBody;

  /// No description provided for @fileEditorDiscard.
  ///
  /// In ja, this message translates to:
  /// **'破棄'**
  String get fileEditorDiscard;

  /// No description provided for @fileEditorConflictTitle.
  ///
  /// In ja, this message translates to:
  /// **'ファイルが変更されています'**
  String get fileEditorConflictTitle;

  /// No description provided for @fileEditorConflictBody.
  ///
  /// In ja, this message translates to:
  /// **'開いた後にこのファイルが書き換えられました。読み込み直して自分の編集を捨てるか、自分の編集で上書きできます。'**
  String get fileEditorConflictBody;

  /// No description provided for @fileEditorReload.
  ///
  /// In ja, this message translates to:
  /// **'読み込み直す'**
  String get fileEditorReload;

  /// No description provided for @fileEditorOverwrite.
  ///
  /// In ja, this message translates to:
  /// **'上書きする'**
  String get fileEditorOverwrite;

  /// No description provided for @fileEditorSaveFailed.
  ///
  /// In ja, this message translates to:
  /// **'ファイルを保存できませんでした'**
  String get fileEditorSaveFailed;

  /// No description provided for @fileEditorErrorTitle.
  ///
  /// In ja, this message translates to:
  /// **'このファイルは編集できません'**
  String get fileEditorErrorTitle;

  /// No description provided for @fileEditorErrorUnsupportedBody.
  ///
  /// In ja, this message translates to:
  /// **'この Bridge はまだファイルの編集に対応していません。Bridge を最新版に更新してから、もう一度試してください。'**
  String get fileEditorErrorUnsupportedBody;

  /// No description provided for @fileEditorErrorNotAllowedBody.
  ///
  /// In ja, this message translates to:
  /// **'この Bridge では、このファイルの編集は許可されていません。'**
  String get fileEditorErrorNotAllowedBody;

  /// No description provided for @fileEditorErrorTooLargeBody.
  ///
  /// In ja, this message translates to:
  /// **'1 MB を超えるファイルはここでは編集できません。'**
  String get fileEditorErrorTooLargeBody;

  /// No description provided for @fileEditorErrorNotTextBody.
  ///
  /// In ja, this message translates to:
  /// **'編集できるのは UTF-8 のテキストファイルだけです。'**
  String get fileEditorErrorNotTextBody;

  /// No description provided for @fileEditorErrorReadOnlyBody.
  ///
  /// In ja, this message translates to:
  /// **'このファイルは接続先の Mac / PC 上で読み取り専用です。'**
  String get fileEditorErrorReadOnlyBody;

  /// No description provided for @aiSettingsFilesTitle.
  ///
  /// In ja, this message translates to:
  /// **'AI 設定ファイル'**
  String get aiSettingsFilesTitle;

  /// No description provided for @aiSettingsFilesSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'Claude Code・Codex のグローバル設定とスキルを編集'**
  String get aiSettingsFilesSubtitle;

  /// No description provided for @aiSettingsFilesHostNote.
  ///
  /// In ja, this message translates to:
  /// **'接続先の Mac / PC 上のファイルです。'**
  String get aiSettingsFilesHostNote;

  /// No description provided for @aiSettingsFilesEmpty.
  ///
  /// In ja, this message translates to:
  /// **'設定ファイルが見つかりません。'**
  String get aiSettingsFilesEmpty;

  /// No description provided for @aiSettingsFilesTruncated.
  ///
  /// In ja, this message translates to:
  /// **'一部のファイルは表示されていません。'**
  String get aiSettingsFilesTruncated;

  /// No description provided for @aiSettingsFilesErrorTitle.
  ///
  /// In ja, this message translates to:
  /// **'設定ファイルを読み込めませんでした'**
  String get aiSettingsFilesErrorTitle;

  /// No description provided for @aiSettingsFilesUnsupportedBody.
  ///
  /// In ja, this message translates to:
  /// **'この Bridge はまだ AI 設定の編集に対応していません。Bridge を最新版に更新してから、もう一度試してください。'**
  String get aiSettingsFilesUnsupportedBody;

  /// No description provided for @aiSettingsFilesDisconnectedBody.
  ///
  /// In ja, this message translates to:
  /// **'AI 設定を編集するには Mac / PC に接続してください。'**
  String get aiSettingsFilesDisconnectedBody;

  /// No description provided for @quickConnectTitle.
  ///
  /// In ja, this message translates to:
  /// **'Mac / PC に接続'**
  String get quickConnectTitle;

  /// No description provided for @quickConnectDescription.
  ///
  /// In ja, this message translates to:
  /// **'接続先の接続リンク、URL、またはアドレスを入力します。'**
  String get quickConnectDescription;

  /// No description provided for @quickConnectFieldLabel.
  ///
  /// In ja, this message translates to:
  /// **'接続リンクまたはアドレス'**
  String get quickConnectFieldLabel;

  /// No description provided for @quickConnectPaste.
  ///
  /// In ja, this message translates to:
  /// **'貼り付け'**
  String get quickConnectPaste;

  /// No description provided for @quickConnectLinkWithKey.
  ///
  /// In ja, this message translates to:
  /// **'API キーを含むリンク'**
  String get quickConnectLinkWithKey;

  /// No description provided for @quickConnectClear.
  ///
  /// In ja, this message translates to:
  /// **'入力をクリア'**
  String get quickConnectClear;

  /// No description provided for @quickConnectInvalid.
  ///
  /// In ja, this message translates to:
  /// **'接続先を認識できませんでした。接続リンク、URL、または「ホスト名:ポート」の形式で入力してください。'**
  String get quickConnectInvalid;

  /// No description provided for @quickConnectUnreachable.
  ///
  /// In ja, this message translates to:
  /// **'{target} に接続できませんでした。Bridge が起動しているか、アドレスが正しいか確認してください。'**
  String quickConnectUnreachable(String target);

  /// No description provided for @quickConnectKeyRequired.
  ///
  /// In ja, this message translates to:
  /// **'この接続先は API キーが必要です。キーを入力して、もう一度接続してください。'**
  String get quickConnectKeyRequired;

  /// No description provided for @quickConnectLinkHint.
  ///
  /// In ja, this message translates to:
  /// **'リンクは、接続先で Bridge を起動したときにターミナルに表示されます。Mac 版 Sozoro では「接続リンクをコピー」で取得できます。'**
  String get quickConnectLinkHint;

  /// No description provided for @quickConnectAdvanced.
  ///
  /// In ja, this message translates to:
  /// **'SSH での起動などを詳しく設定'**
  String get quickConnectAdvanced;

  /// No description provided for @quickConnectChecking.
  ///
  /// In ja, this message translates to:
  /// **'確認中…'**
  String get quickConnectChecking;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'ko', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
