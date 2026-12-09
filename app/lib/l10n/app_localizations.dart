import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Siegel'**
  String get appTitle;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Siegel'**
  String get welcomeTitle;

  /// No description provided for @historyNotice.
  ///
  /// In en, this message translates to:
  /// **'Your messages are stored only on this phone. If you lose it, reset it or delete the app, your chat history is gone for good. There are no backups.'**
  String get historyNotice;

  /// No description provided for @phoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Your phone number'**
  String get phoneTitle;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'+34 600 000 000'**
  String get phoneHint;

  /// No description provided for @ageConfirm.
  ///
  /// In en, this message translates to:
  /// **'I am at least {age} years old'**
  String ageConfirm(int age);

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @codeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to {phone}'**
  String codeTitle(String phone);

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get codeLabel;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @pinTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration Lock'**
  String get pinTitle;

  /// No description provided for @pinHelp.
  ///
  /// In en, this message translates to:
  /// **'This number is protected by a PIN. Enter it to continue.'**
  String get pinHelp;

  /// No description provided for @pinLabel.
  ///
  /// In en, this message translates to:
  /// **'4-digit PIN'**
  String get pinLabel;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get profileTitle;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'@username'**
  String get usernameLabel;

  /// No description provided for @usernameHelp.
  ///
  /// In en, this message translates to:
  /// **'4 to 32 characters: a–z, 0–9, _ and . Starts with a letter. This is how people find you.'**
  String get usernameHelp;

  /// No description provided for @displayNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayNameLabel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @lockOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect your account with a PIN'**
  String get lockOfferTitle;

  /// No description provided for @lockOfferBody.
  ///
  /// In en, this message translates to:
  /// **'If someone takes over your phone number, they will also need this PIN to register it. Don\'t forget it.'**
  String get lockOfferBody;

  /// No description provided for @setPin.
  ///
  /// In en, this message translates to:
  /// **'Set PIN'**
  String get setPin;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @skipWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Skip the PIN?'**
  String get skipWarningTitle;

  /// No description provided for @skipWarningBody.
  ///
  /// In en, this message translates to:
  /// **'Without a PIN, anyone who gets control of your phone number (for example through a SIM swap) can take over your account and @username.'**
  String get skipWarningBody;

  /// No description provided for @skipAnyway.
  ///
  /// In en, this message translates to:
  /// **'Skip anyway'**
  String get skipAnyway;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @homeRegistered.
  ///
  /// In en, this message translates to:
  /// **'You are @{username}'**
  String homeRegistered(String username);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your account, @username and all data on our server are deleted, and this phone is wiped. This cannot be undone.'**
  String get deleteConfirmBody;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @errPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look like a valid phone number.'**
  String get errPhoneInvalid;

  /// No description provided for @errRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait and try again later.'**
  String get errRateLimited;

  /// No description provided for @errOtpInvalid.
  ///
  /// In en, this message translates to:
  /// **'Wrong or expired code.'**
  String get errOtpInvalid;

  /// No description provided for @errLockInvalid.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN.'**
  String get errLockInvalid;

  /// No description provided for @errLockLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong PINs. Try again in 24 hours.'**
  String get errLockLocked;

  /// No description provided for @errUsernameInvalid.
  ///
  /// In en, this message translates to:
  /// **'That username isn\'t allowed.'**
  String get errUsernameInvalid;

  /// No description provided for @errUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'That username is taken.'**
  String get errUsernameTaken;

  /// No description provided for @errUsernameTooSoon.
  ///
  /// In en, this message translates to:
  /// **'You can change your username once every 30 days.'**
  String get errUsernameTooSoon;

  /// No description provided for @errPinInvalid.
  ///
  /// In en, this message translates to:
  /// **'The PIN must be exactly 4 digits.'**
  String get errPinInvalid;

  /// No description provided for @errDisplayNameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a name of 1 to 64 characters.'**
  String get errDisplayNameInvalid;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your connection.'**
  String get errNetwork;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errGeneric;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @appLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Require your fingerprint, face or phone passcode to open Siegel.'**
  String get appLockSubtitle;

  /// No description provided for @lockAfter.
  ///
  /// In en, this message translates to:
  /// **'Lock after'**
  String get lockAfter;

  /// No description provided for @lockImmediately.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get lockImmediately;

  /// No description provided for @lockMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String lockMinutes(int count);

  /// No description provided for @lockHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String lockHours(int count);

  /// No description provided for @screenSecurity.
  ///
  /// In en, this message translates to:
  /// **'Screen security'**
  String get screenSecurity;

  /// No description provided for @screenSecuritySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Block screenshots and screen recording of Siegel.'**
  String get screenSecuritySubtitle;

  /// No description provided for @lockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Siegel is locked'**
  String get lockedTitle;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Siegel'**
  String get unlockReason;

  /// No description provided for @errNoDeviceLock.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t verify it\'s you. Set up a screen lock on your phone first.'**
  String get errNoDeviceLock;

  /// No description provided for @appLogo.
  ///
  /// In en, this message translates to:
  /// **'Siegel logo'**
  String get appLogo;

  /// No description provided for @chatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get chatsTitle;

  /// No description provided for @newChat.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get newChat;

  /// No description provided for @noChats.
  ///
  /// In en, this message translates to:
  /// **'No chats yet. Start one with someone\'s @username.'**
  String get noChats;

  /// No description provided for @newContact.
  ///
  /// In en, this message translates to:
  /// **'New contact'**
  String get newContact;

  /// No description provided for @messageHint.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageHint;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @startChat.
  ///
  /// In en, this message translates to:
  /// **'Start chat'**
  String get startChat;

  /// No description provided for @errUsernameNotFound.
  ///
  /// In en, this message translates to:
  /// **'No one has that username.'**
  String get errUsernameNotFound;

  /// No description provided for @errNoKeyPackages.
  ///
  /// In en, this message translates to:
  /// **'That account can\'t receive messages right now. Try again later.'**
  String get errNoKeyPackages;

  /// No description provided for @errTextInvalid.
  ///
  /// In en, this message translates to:
  /// **'Messages can be up to 64 KB of text.'**
  String get errTextInvalid;

  /// No description provided for @messageRequests.
  ///
  /// In en, this message translates to:
  /// **'Message requests'**
  String get messageRequests;

  /// No description provided for @messageRequestsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 message request} other{{count} message requests}}'**
  String messageRequestsCount(int count);

  /// No description provided for @noRequests.
  ///
  /// In en, this message translates to:
  /// **'No message requests.'**
  String get noRequests;

  /// No description provided for @requestBanner.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to chat with you. They won\'t see your name or know you read this until you accept.'**
  String requestBanner(String name);

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @blockConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String blockConfirmTitle(String name);

  /// No description provided for @blockConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'They won\'t be able to message you or start new chats, and they won\'t be told.'**
  String get blockConfirmBody;

  /// No description provided for @errRequestPending.
  ///
  /// In en, this message translates to:
  /// **'Accept the request before replying.'**
  String get errRequestPending;

  /// No description provided for @reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reply;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editing.
  ///
  /// In en, this message translates to:
  /// **'Editing message'**
  String get editing;

  /// No description provided for @edited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get edited;

  /// No description provided for @editHistory.
  ///
  /// In en, this message translates to:
  /// **'Edit history'**
  String get editHistory;

  /// No description provided for @deleteForMe.
  ///
  /// In en, this message translates to:
  /// **'Delete for me'**
  String get deleteForMe;

  /// No description provided for @deleteForEveryone.
  ///
  /// In en, this message translates to:
  /// **'Delete for everyone'**
  String get deleteForEveryone;

  /// No description provided for @deleteForEveryoneBody.
  ///
  /// In en, this message translates to:
  /// **'The message is replaced with \"This message was deleted\" for everyone in this chat. Someone using a modified app could still keep a copy.'**
  String get deleteForEveryoneBody;

  /// No description provided for @messageDeleted.
  ///
  /// In en, this message translates to:
  /// **'This message was deleted'**
  String get messageDeleted;

  /// No description provided for @originalMissing.
  ///
  /// In en, this message translates to:
  /// **'Original message not available'**
  String get originalMissing;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @typing.
  ///
  /// In en, this message translates to:
  /// **'typing…'**
  String get typing;

  /// No description provided for @notSentRetry.
  ///
  /// In en, this message translates to:
  /// **'Not sent. Tap to retry.'**
  String get notSentRetry;

  /// No description provided for @statusSending.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get statusSending;

  /// No description provided for @statusSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get statusSent;

  /// No description provided for @statusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get statusDelivered;

  /// No description provided for @statusRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get statusRead;

  /// No description provided for @readReceipts.
  ///
  /// In en, this message translates to:
  /// **'Read receipts'**
  String get readReceipts;

  /// No description provided for @readReceiptsHelp.
  ///
  /// In en, this message translates to:
  /// **'If you turn these off, you won\'t see when others read your messages either.'**
  String get readReceiptsHelp;

  /// No description provided for @sendingFiles.
  ///
  /// In en, this message translates to:
  /// **'Sending files…'**
  String get sendingFiles;

  /// No description provided for @linkPreviews.
  ///
  /// In en, this message translates to:
  /// **'Link previews'**
  String get linkPreviews;

  /// No description provided for @linkPreviewsHelp.
  ///
  /// In en, this message translates to:
  /// **'Your phone fetches a card for the first link you send, so that site sees your connection. Siegel\'s server never sees the link, and the people you send it to don\'t load anything.'**
  String get linkPreviewsHelp;

  /// No description provided for @typingIndicators.
  ///
  /// In en, this message translates to:
  /// **'Typing indicators'**
  String get typingIndicators;

  /// No description provided for @typingIndicatorsHelp.
  ///
  /// In en, this message translates to:
  /// **'If you turn these off, you won\'t see when others are typing either.'**
  String get typingIndicatorsHelp;

  /// No description provided for @errNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'That\'s no longer possible for this message.'**
  String get errNotAllowed;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @safetyNumber.
  ///
  /// In en, this message translates to:
  /// **'Safety number'**
  String get safetyNumber;

  /// No description provided for @safetyNumberHelp.
  ///
  /// In en, this message translates to:
  /// **'Compare these numbers with {name}, or scan their code when you\'re together. If they match, nobody is in the middle of your chat.'**
  String safetyNumberHelp(String name);

  /// No description provided for @safetyNumberUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The safety number isn\'t available yet.'**
  String get safetyNumberUnavailable;

  /// No description provided for @scanCode.
  ///
  /// In en, this message translates to:
  /// **'Scan their code'**
  String get scanCode;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @verifiedDone.
  ///
  /// In en, this message translates to:
  /// **'Verified. The safety number matches.'**
  String get verifiedDone;

  /// No description provided for @verifyMismatch.
  ///
  /// In en, this message translates to:
  /// **'This code doesn\'t match. Make sure you scan {name}\'s code for this chat.'**
  String verifyMismatch(String name);

  /// No description provided for @keyChanged.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s safety number changed, for example because they reinstalled Siegel or got a new phone. Tap to compare.'**
  String keyChanged(String name);

  /// No description provided for @blockedPeople.
  ///
  /// In en, this message translates to:
  /// **'Blocked people'**
  String get blockedPeople;

  /// No description provided for @noBlocked.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked anyone.'**
  String get noBlocked;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @notificationChannel.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get notificationChannel;

  /// No description provided for @errAttestation.
  ///
  /// In en, this message translates to:
  /// **'This copy of Siegel couldn\'t be verified. Install it from Google Play and try again.'**
  String get errAttestation;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @themeSiegel.
  ///
  /// In en, this message translates to:
  /// **'Seal. The green of our logo.'**
  String get themeSiegel;

  /// No description provided for @themeDrache.
  ///
  /// In en, this message translates to:
  /// **'Dragon. Deep red, a little fierce.'**
  String get themeDrache;

  /// No description provided for @themeLoewe.
  ///
  /// In en, this message translates to:
  /// **'Lion. Old gold, like a coat of arms.'**
  String get themeLoewe;

  /// No description provided for @themeLindwurm.
  ///
  /// In en, this message translates to:
  /// **'The serpent dragon of Alpine legend. Teal and scales.'**
  String get themeLindwurm;

  /// No description provided for @themeSchnee.
  ///
  /// In en, this message translates to:
  /// **'Snow. Quiet, pale blue.'**
  String get themeSchnee;

  /// No description provided for @themeKrampus.
  ///
  /// In en, this message translates to:
  /// **'The Alpine winter demon. Ember orange.'**
  String get themeKrampus;

  /// No description provided for @themeNordlicht.
  ///
  /// In en, this message translates to:
  /// **'Northern lights. Violet with a shimmer.'**
  String get themeNordlicht;

  /// No description provided for @themeFernweh.
  ///
  /// In en, this message translates to:
  /// **'The longing for faraway places. Open-sea blue.'**
  String get themeFernweh;

  /// No description provided for @mute.
  ///
  /// In en, this message translates to:
  /// **'Mute notifications'**
  String get mute;

  /// No description provided for @messageInfo.
  ///
  /// In en, this message translates to:
  /// **'Message info'**
  String get messageInfo;

  /// No description provided for @sentAt.
  ///
  /// In en, this message translates to:
  /// **'Sent {when}'**
  String sentAt(String when);

  /// No description provided for @newGroup.
  ///
  /// In en, this message translates to:
  /// **'New group'**
  String get newGroup;

  /// No description provided for @groupName.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get groupName;

  /// No description provided for @group.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get group;

  /// No description provided for @addPeople.
  ///
  /// In en, this message translates to:
  /// **'Add people'**
  String get addPeople;

  /// No description provided for @addPeopleHint.
  ///
  /// In en, this message translates to:
  /// **'@username, then Add'**
  String get addPeopleHint;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @membersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String membersCount(int count);

  /// No description provided for @groupInfo.
  ///
  /// In en, this message translates to:
  /// **'Group info'**
  String get groupInfo;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get admin;

  /// No description provided for @makeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Make admin'**
  String get makeAdmin;

  /// No description provided for @removeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Remove as admin'**
  String get removeAdmin;

  /// No description provided for @removeFromGroup.
  ///
  /// In en, this message translates to:
  /// **'Remove from group'**
  String get removeFromGroup;

  /// No description provided for @leaveGroup.
  ///
  /// In en, this message translates to:
  /// **'Leave group'**
  String get leaveGroup;

  /// No description provided for @leaveGroupBody.
  ///
  /// In en, this message translates to:
  /// **'You won\'t get new messages from this group. The chat stays on this phone.'**
  String get leaveGroupBody;

  /// No description provided for @leftGroup.
  ///
  /// In en, this message translates to:
  /// **'You\'re no longer in this group.'**
  String get leftGroup;

  /// No description provided for @onlyAdminsEditInfo.
  ///
  /// In en, this message translates to:
  /// **'Only admins can edit the group name and photo'**
  String get onlyAdminsEditInfo;

  /// No description provided for @onlyAdminsAdd.
  ///
  /// In en, this message translates to:
  /// **'Only admins can add members'**
  String get onlyAdminsAdd;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @isTyping.
  ///
  /// In en, this message translates to:
  /// **'{name} is typing…'**
  String isTyping(String name);

  /// No description provided for @someone.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get someone;

  /// No description provided for @evCreated.
  ///
  /// In en, this message translates to:
  /// **'{actor} created the group'**
  String evCreated(String actor);

  /// No description provided for @evAdded.
  ///
  /// In en, this message translates to:
  /// **'{actor} added {targets}'**
  String evAdded(String actor, String targets);

  /// No description provided for @evRemoved.
  ///
  /// In en, this message translates to:
  /// **'{actor} removed {targets}'**
  String evRemoved(String actor, String targets);

  /// No description provided for @evLeft.
  ///
  /// In en, this message translates to:
  /// **'{actor} left'**
  String evLeft(String actor);

  /// No description provided for @evRenamed.
  ///
  /// In en, this message translates to:
  /// **'{actor} renamed the group to {targets}'**
  String evRenamed(String actor, String targets);

  /// No description provided for @evAdminAdded.
  ///
  /// In en, this message translates to:
  /// **'{actor} made {targets} an admin'**
  String evAdminAdded(String actor, String targets);

  /// No description provided for @evAdminRemoved.
  ///
  /// In en, this message translates to:
  /// **'{actor} removed {targets} as admin'**
  String evAdminRemoved(String actor, String targets);

  /// No description provided for @evSettings.
  ///
  /// In en, this message translates to:
  /// **'{actor} changed the group settings'**
  String evSettings(String actor);

  /// No description provided for @inviteBanner.
  ///
  /// In en, this message translates to:
  /// **'You were added to this group by someone who isn\'t in your contacts. Members won\'t see your name until you accept.'**
  String get inviteBanner;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @groupAdds.
  ///
  /// In en, this message translates to:
  /// **'Who can add me to groups'**
  String get groupAdds;

  /// No description provided for @groupAddsEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get groupAddsEveryone;

  /// No description provided for @groupAddsContacts.
  ///
  /// In en, this message translates to:
  /// **'My contacts'**
  String get groupAddsContacts;

  /// No description provided for @groupAddsHelp.
  ///
  /// In en, this message translates to:
  /// **'Anyone else sends you an invite to accept or decline.'**
  String get groupAddsHelp;

  /// No description provided for @muteFor8h.
  ///
  /// In en, this message translates to:
  /// **'For 8 hours'**
  String get muteFor8h;

  /// No description provided for @muteFor1w.
  ///
  /// In en, this message translates to:
  /// **'For 1 week'**
  String get muteFor1w;

  /// No description provided for @muteAlways.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get muteAlways;

  /// No description provided for @unmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get unmute;

  /// No description provided for @mutedUntil.
  ///
  /// In en, this message translates to:
  /// **'Muted until {when}'**
  String mutedUntil(String when);

  /// No description provided for @muted.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get muted;

  /// No description provided for @errGroupLeft.
  ///
  /// In en, this message translates to:
  /// **'You\'re no longer in this group.'**
  String get errGroupLeft;

  /// No description provided for @errGroupTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Groups can have up to 256 members.'**
  String get errGroupTooLarge;

  /// No description provided for @errNameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Group names have 1 to 64 characters.'**
  String get errNameInvalid;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @orStartChat.
  ///
  /// In en, this message translates to:
  /// **'Or start a chat with someone\'s @username'**
  String get orStartChat;

  /// No description provided for @errPeerOutdated.
  ///
  /// In en, this message translates to:
  /// **'Someone you added has an old version of Siegel. They need to update before joining a group.'**
  String get errPeerOutdated;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {time}'**
  String resendIn(String time);

  /// No description provided for @codeResent.
  ///
  /// In en, this message translates to:
  /// **'Code sent again.'**
  String get codeResent;

  /// No description provided for @errResendTooSoon.
  ///
  /// In en, this message translates to:
  /// **'Please wait a little before asking for another code.'**
  String get errResendTooSoon;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'A new version of Siegel is available.'**
  String get updateAvailable;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @updateRequired.
  ///
  /// In en, this message translates to:
  /// **'This version of Siegel is no longer supported. Update to keep using it.'**
  String get updateRequired;

  /// No description provided for @myLink.
  ///
  /// In en, this message translates to:
  /// **'My link'**
  String get myLink;

  /// No description provided for @myLinkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'People who open it chat with you straight away, no request.'**
  String get myLinkSubtitle;

  /// No description provided for @myLinkHelp.
  ///
  /// In en, this message translates to:
  /// **'Anyone with this link or code can start a chat with you, without a message request. Scanning it in person also verifies you.'**
  String get myLinkHelp;

  /// No description provided for @showLink.
  ///
  /// In en, this message translates to:
  /// **'Show code'**
  String get showLink;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @resetLink.
  ///
  /// In en, this message translates to:
  /// **'Reset link'**
  String get resetLink;

  /// No description provided for @resetLinkBody.
  ///
  /// In en, this message translates to:
  /// **'Your old link and code stop skipping the message request. Share the new one with people you want to hear from.'**
  String get resetLinkBody;

  /// No description provided for @scanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR code'**
  String get scanQr;

  /// No description provided for @errLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'That isn\'t a Siegel link.'**
  String get errLinkInvalid;

  /// No description provided for @errLinkKeyMismatch.
  ///
  /// In en, this message translates to:
  /// **'This link doesn\'t match this person\'s key. Don\'t trust this chat; ask them for a new link.'**
  String get errLinkKeyMismatch;

  /// No description provided for @joinGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Join {name}?'**
  String joinGroupTitle(String name);

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @inviteLinks.
  ///
  /// In en, this message translates to:
  /// **'Invite links'**
  String get inviteLinks;

  /// No description provided for @newInviteLink.
  ///
  /// In en, this message translates to:
  /// **'Create invite link'**
  String get newInviteLink;

  /// No description provided for @inviteLinkHelp.
  ///
  /// In en, this message translates to:
  /// **'Anyone with this link or code can join the group straight away, for one week. You can remove people afterwards, or revoke the link.'**
  String get inviteLinkHelp;

  /// No description provided for @expiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires {when}'**
  String expiresOn(String when);

  /// No description provided for @revoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get revoke;

  /// No description provided for @errLinkStale.
  ///
  /// In en, this message translates to:
  /// **'The group just changed. Try the link again in a moment.'**
  String get errLinkStale;

  /// No description provided for @errGroupOutOfSync.
  ///
  /// In en, this message translates to:
  /// **'This group is out of sync on this device, so changes to it can\'t be sent. Another admin can make the change for now.'**
  String get errGroupOutOfSync;

  /// No description provided for @errInviteNotFound.
  ///
  /// In en, this message translates to:
  /// **'This link has expired or was revoked.'**
  String get errInviteNotFound;

  /// No description provided for @errAlreadyMember.
  ///
  /// In en, this message translates to:
  /// **'You\'re already in this group.'**
  String get errAlreadyMember;

  /// No description provided for @voiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Voice message'**
  String get voiceMessage;

  /// No description provided for @recordVoice.
  ///
  /// In en, this message translates to:
  /// **'Record a voice message'**
  String get recordVoice;

  /// No description provided for @recording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get recording;

  /// No description provided for @attachAudio.
  ///
  /// In en, this message translates to:
  /// **'Send an audio file'**
  String get attachAudio;

  /// No description provided for @micDenied.
  ///
  /// In en, this message translates to:
  /// **'Siegel needs the microphone to record voice messages. You can allow it in the system settings.'**
  String get micDenied;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @errAttachmentExpired.
  ///
  /// In en, this message translates to:
  /// **'This attachment is no longer on the server. Ask the sender to send it again.'**
  String get errAttachmentExpired;

  /// No description provided for @errAttachmentCorrupt.
  ///
  /// In en, this message translates to:
  /// **'This attachment was damaged on the way and can\'t be opened.'**
  String get errAttachmentCorrupt;

  /// No description provided for @errAttachmentTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Files can be up to 1 GB.'**
  String get errAttachmentTooLarge;

  /// No description provided for @keepTabOpen.
  ///
  /// In en, this message translates to:
  /// **'Keep this tab open until it\'s sent: closing or leaving it stops the upload.'**
  String get keepTabOpen;

  /// No description provided for @errUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'The upload didn\'t finish. Try again.'**
  String get errUploadFailed;

  /// No description provided for @profilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get profilePhoto;

  /// No description provided for @choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get choosePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @errAvatarInvalid.
  ///
  /// In en, this message translates to:
  /// **'That picture can\'t be used. Try another one.'**
  String get errAvatarInvalid;

  /// No description provided for @evAvatar.
  ///
  /// In en, this message translates to:
  /// **'{actor} changed the group photo'**
  String evAvatar(String actor);

  /// No description provided for @themeEdelweiss.
  ///
  /// In en, this message translates to:
  /// **'Edelweiss, the Alpine star flower. Snow white into silver.'**
  String get themeEdelweiss;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get video;

  /// No description provided for @file.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get file;

  /// No description provided for @attach.
  ///
  /// In en, this message translates to:
  /// **'Attach'**
  String get attach;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @saveToDevice.
  ///
  /// In en, this message translates to:
  /// **'Save to device'**
  String get saveToDevice;

  /// No description provided for @forward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get forward;

  /// No description provided for @forwardTo.
  ///
  /// In en, this message translates to:
  /// **'Forward to…'**
  String get forwardTo;

  /// No description provided for @forwarded.
  ///
  /// In en, this message translates to:
  /// **'Forwarded'**
  String get forwarded;

  /// No description provided for @compressVideoMust.
  ///
  /// In en, this message translates to:
  /// **'This video is over 1 GB, the most Siegel can send. Pick a smaller quality to send it.'**
  String get compressVideoMust;

  /// No description provided for @videoQuality.
  ///
  /// In en, this message translates to:
  /// **'Send the video in'**
  String get videoQuality;

  /// No description provided for @qualityStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard quality'**
  String get qualityStandard;

  /// No description provided for @qualityStandardHelp.
  ///
  /// In en, this message translates to:
  /// **'Smaller and quickest to send'**
  String get qualityStandardHelp;

  /// No description provided for @qualityHd.
  ///
  /// In en, this message translates to:
  /// **'HD'**
  String get qualityHd;

  /// No description provided for @qualityHdHelp.
  ///
  /// In en, this message translates to:
  /// **'Sharper, about twice the size'**
  String get qualityHdHelp;

  /// No description provided for @qualityOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get qualityOriginal;

  /// No description provided for @qualityOriginalHelp.
  ///
  /// In en, this message translates to:
  /// **'As it is: {size}'**
  String qualityOriginalHelp(String size);

  /// No description provided for @autoDownload.
  ///
  /// In en, this message translates to:
  /// **'Auto-download'**
  String get autoDownload;

  /// No description provided for @autoDownloadHelp.
  ///
  /// In en, this message translates to:
  /// **'What downloads by itself when it arrives. Voice messages download when you play them.'**
  String get autoDownloadHelp;

  /// No description provided for @onWifi.
  ///
  /// In en, this message translates to:
  /// **'On Wi-Fi'**
  String get onWifi;

  /// No description provided for @onMobile.
  ///
  /// In en, this message translates to:
  /// **'On mobile data'**
  String get onMobile;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @videos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get videos;

  /// No description provided for @files.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get files;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'Nothing'**
  String get none;

  /// No description provided for @errAttachmentInvalid.
  ///
  /// In en, this message translates to:
  /// **'That file can\'t be sent.'**
  String get errAttachmentInvalid;

  /// No description provided for @findContacts.
  ///
  /// In en, this message translates to:
  /// **'Find contacts'**
  String get findContacts;

  /// No description provided for @findContactsIntro.
  ///
  /// In en, this message translates to:
  /// **'See which people in your phone\'s contacts use Siegel and turned on \"Let people who have my number find me\". Their numbers are checked in a way that hides them from the server, and nothing from your contacts is stored there.'**
  String get findContactsIntro;

  /// No description provided for @checkContacts.
  ///
  /// In en, this message translates to:
  /// **'Check my contacts'**
  String get checkContacts;

  /// No description provided for @contactsDenied.
  ///
  /// In en, this message translates to:
  /// **'Siegel can\'t read your contacts. You can allow it in your phone\'s settings.'**
  String get contactsDenied;

  /// No description provided for @noContactsFound.
  ///
  /// In en, this message translates to:
  /// **'None of your contacts can be found yet. People show up here once they turn on \"Let people who have my number find me\".'**
  String get noContactsFound;

  /// No description provided for @discoverable.
  ///
  /// In en, this message translates to:
  /// **'Let people who have my number find me'**
  String get discoverable;

  /// No description provided for @discoverableHelp.
  ///
  /// In en, this message translates to:
  /// **'People with your number in their contacts can see your @username. Your number isn\'t shown to anyone.'**
  String get discoverableHelp;

  /// No description provided for @myNumberTitle.
  ///
  /// In en, this message translates to:
  /// **'Your phone number'**
  String get myNumberTitle;

  /// No description provided for @myNumberHelp.
  ///
  /// In en, this message translates to:
  /// **'The number you registered with'**
  String get myNumberHelp;

  /// No description provided for @errPhoneMismatch.
  ///
  /// In en, this message translates to:
  /// **'That isn\'t the number this account was registered with.'**
  String get errPhoneMismatch;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get sourceCode;

  /// No description provided for @sourceCodeHelp.
  ///
  /// In en, this message translates to:
  /// **'Siegel is free software (AGPL-3.0)'**
  String get sourceCodeHelp;

  /// No description provided for @changeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get changeNumber;

  /// No description provided for @changeNumberHelp.
  ///
  /// In en, this message translates to:
  /// **'Your chats, groups, contacts and @username stay as they are. Nobody is told your new number.'**
  String get changeNumberHelp;

  /// No description provided for @newNumber.
  ///
  /// In en, this message translates to:
  /// **'New phone number'**
  String get newNumber;

  /// No description provided for @numberChanged.
  ///
  /// In en, this message translates to:
  /// **'Your number is now {number}.'**
  String numberChanged(String number);

  /// No description provided for @noNumber.
  ///
  /// In en, this message translates to:
  /// **'No phone number: add one so you can recover your account'**
  String get noNumber;

  /// No description provided for @numberRemovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your number moved to another account'**
  String get numberRemovedTitle;

  /// No description provided for @numberRemovedBody.
  ///
  /// In en, this message translates to:
  /// **'Your number was verified on another Siegel account. Your account still works; add a number in Settings so you can recover it later.'**
  String get numberRemovedBody;

  /// No description provided for @errNumberChangeTooSoon.
  ///
  /// In en, this message translates to:
  /// **'You can change your number once every 7 days.'**
  String get errNumberChangeTooSoon;

  /// No description provided for @errNumberSame.
  ///
  /// In en, this message translates to:
  /// **'That\'s already your number.'**
  String get errNumberSame;

  /// No description provided for @skTitle.
  ///
  /// In en, this message translates to:
  /// **'What Siegel knows about me'**
  String get skTitle;

  /// No description provided for @skHelp.
  ///
  /// In en, this message translates to:
  /// **'Everything the server holds about your account'**
  String get skHelp;

  /// No description provided for @skIntro.
  ///
  /// In en, this message translates to:
  /// **'This is everything Siegel\'s server holds about your account, fetched just now. It can\'t read your messages, your contacts or your profile.'**
  String get skIntro;

  /// No description provided for @skAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get skAccount;

  /// No description provided for @skCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created'**
  String get skCreated;

  /// No description provided for @skPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get skPhone;

  /// No description provided for @skPhoneHash.
  ///
  /// In en, this message translates to:
  /// **'Kept only as a code that can\'t be turned back into your number: {hash}'**
  String skPhoneHash(String hash);

  /// No description provided for @skNumberChanged.
  ///
  /// In en, this message translates to:
  /// **'Number last changed'**
  String get skNumberChanged;

  /// No description provided for @skUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get skUsername;

  /// No description provided for @skUsernameSince.
  ///
  /// In en, this message translates to:
  /// **'@{username}, since {day}'**
  String skUsernameSince(String username, String day);

  /// No description provided for @skReleased.
  ///
  /// In en, this message translates to:
  /// **'Old usernames you can still take back'**
  String get skReleased;

  /// No description provided for @skIdentityKey.
  ///
  /// In en, this message translates to:
  /// **'Identity key'**
  String get skIdentityKey;

  /// No description provided for @skIdentityKeyHelp.
  ///
  /// In en, this message translates to:
  /// **'Public. Others use it to check that messages really come from you: {key}'**
  String skIdentityKeyHelp(String key);

  /// No description provided for @skOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get skOn;

  /// No description provided for @skOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get skOff;

  /// No description provided for @skProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get skProfile;

  /// No description provided for @skProfileStored.
  ///
  /// In en, this message translates to:
  /// **'Your name and about, encrypted. Only people you chat with can read them.'**
  String get skProfileStored;

  /// No description provided for @skProfilePicture.
  ///
  /// In en, this message translates to:
  /// **'Profile picture'**
  String get skProfilePicture;

  /// No description provided for @skPictureStored.
  ///
  /// In en, this message translates to:
  /// **'Encrypted. Only people you chat with can see it.'**
  String get skPictureStored;

  /// No description provided for @skChecked.
  ///
  /// In en, this message translates to:
  /// **'Contact numbers checked recently'**
  String get skChecked;

  /// No description provided for @skCheckedCount.
  ///
  /// In en, this message translates to:
  /// **'{count}. Only how many, never which ones.'**
  String skCheckedCount(int count);

  /// No description provided for @skDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get skDevices;

  /// No description provided for @skThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This phone'**
  String get skThisDevice;

  /// No description provided for @skOtherDevice.
  ///
  /// In en, this message translates to:
  /// **'Another device'**
  String get skOtherDevice;

  /// No description provided for @skLastSeen.
  ///
  /// In en, this message translates to:
  /// **'{platform}, last connected {day}'**
  String skLastSeen(String platform, String day);

  /// No description provided for @skQueued.
  ///
  /// In en, this message translates to:
  /// **'Encrypted messages waiting: {count}'**
  String skQueued(int count);

  /// No description provided for @skKeys.
  ///
  /// In en, this message translates to:
  /// **'Keys for starting chats: {count}'**
  String skKeys(int count);

  /// No description provided for @skPushYes.
  ///
  /// In en, this message translates to:
  /// **'Notification token: stored'**
  String get skPushYes;

  /// No description provided for @skPushNo.
  ///
  /// In en, this message translates to:
  /// **'Notification token: none'**
  String get skPushNo;

  /// No description provided for @skCopyJson.
  ///
  /// In en, this message translates to:
  /// **'Copy as JSON'**
  String get skCopyJson;

  /// No description provided for @unreadCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unread message} other{{count} unread messages}}'**
  String unreadCount(int count);

  /// No description provided for @messageOptions.
  ///
  /// In en, this message translates to:
  /// **'Message options'**
  String get messageOptions;

  /// No description provided for @themeKraehe.
  ///
  /// In en, this message translates to:
  /// **'Crow. Midnight blue into black.'**
  String get themeKraehe;

  /// No description provided for @chatBackground.
  ///
  /// In en, this message translates to:
  /// **'Chat background'**
  String get chatBackground;

  /// No description provided for @backgroundPattern.
  ///
  /// In en, this message translates to:
  /// **'The theme\'s pattern'**
  String get backgroundPattern;

  /// No description provided for @backgroundPlain.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get backgroundPlain;

  /// No description provided for @backgroundPhoto.
  ///
  /// In en, this message translates to:
  /// **'My photo'**
  String get backgroundPhoto;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @unarchive.
  ///
  /// In en, this message translates to:
  /// **'Unarchive'**
  String get unarchive;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// No description provided for @noArchived.
  ///
  /// In en, this message translates to:
  /// **'No archived chats.'**
  String get noArchived;

  /// No description provided for @unreadChats.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 chat with unread messages} other{{count} chats with unread messages}}'**
  String unreadChats(int count);

  /// No description provided for @deleteChat.
  ///
  /// In en, this message translates to:
  /// **'Delete chat'**
  String get deleteChat;

  /// No description provided for @deleteChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the chat with {name}?'**
  String deleteChatTitle(String name);

  /// No description provided for @deleteChatBody.
  ///
  /// In en, this message translates to:
  /// **'Its messages are deleted from this phone. If they write again, the chat comes back.'**
  String get deleteChatBody;

  /// No description provided for @leaveAndDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave {name} and delete the chat?'**
  String leaveAndDeleteTitle(String name);

  /// No description provided for @leaveAndDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Members see that you left. The messages are deleted from this phone.'**
  String get leaveAndDeleteBody;

  /// No description provided for @moreReactions.
  ///
  /// In en, this message translates to:
  /// **'More reactions'**
  String get moreReactions;

  /// No description provided for @sticker.
  ///
  /// In en, this message translates to:
  /// **'Sticker'**
  String get sticker;

  /// No description provided for @stickers.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get stickers;

  /// No description provided for @emoji.
  ///
  /// In en, this message translates to:
  /// **'Emoji'**
  String get emoji;

  /// No description provided for @keyboard.
  ///
  /// In en, this message translates to:
  /// **'Keyboard'**
  String get keyboard;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @textSizeDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get textSizeDefault;

  /// No description provided for @textSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textSizeLarge;

  /// No description provided for @textSizeXl.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get textSizeXl;

  /// No description provided for @myStickers.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get myStickers;

  /// No description provided for @noStickers.
  ///
  /// In en, this message translates to:
  /// **'Make one from a photo, or long-press a sticker in a chat and add it here.'**
  String get noStickers;

  /// No description provided for @stickerFromPhoto.
  ///
  /// In en, this message translates to:
  /// **'From a photo'**
  String get stickerFromPhoto;

  /// No description provided for @importStickerPack.
  ///
  /// In en, this message translates to:
  /// **'Import pack'**
  String get importStickerPack;

  /// No description provided for @removeStickerPack.
  ///
  /// In en, this message translates to:
  /// **'Remove the pack {pack}'**
  String removeStickerPack(String pack);

  /// No description provided for @removeSticker.
  ///
  /// In en, this message translates to:
  /// **'Remove this sticker?'**
  String get removeSticker;

  /// No description provided for @addToMyStickers.
  ///
  /// In en, this message translates to:
  /// **'Add to my stickers'**
  String get addToMyStickers;

  /// No description provided for @stickerAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to your stickers.'**
  String get stickerAdded;

  /// No description provided for @errStickerInvalid.
  ///
  /// In en, this message translates to:
  /// **'That can\'t be a sticker: WebP or PNG, up to 1 MB.'**
  String get errStickerInvalid;

  /// No description provided for @termsAndGuidelines.
  ///
  /// In en, this message translates to:
  /// **'Terms and community guidelines'**
  String get termsAndGuidelines;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get terms;

  /// No description provided for @guidelines.
  ///
  /// In en, this message translates to:
  /// **'Guidelines'**
  String get guidelines;

  /// No description provided for @agreeToTerms.
  ///
  /// In en, this message translates to:
  /// **'By continuing you accept our'**
  String get agreeToTerms;

  /// No description provided for @birthMonth.
  ///
  /// In en, this message translates to:
  /// **'Birth month'**
  String get birthMonth;

  /// No description provided for @birthYear.
  ///
  /// In en, this message translates to:
  /// **'Birth year'**
  String get birthYear;

  /// No description provided for @birthTitle.
  ///
  /// In en, this message translates to:
  /// **'When were you born?'**
  String get birthTitle;

  /// No description provided for @birthWhy.
  ///
  /// In en, this message translates to:
  /// **'Siegel protects people under 18: strangers can\'t find them by @username, and only their contacts can add them to groups. Your birth date stays on this phone; we only learn whether you\'re under 18.'**
  String get birthWhy;

  /// No description provided for @tooYoung.
  ///
  /// In en, this message translates to:
  /// **'Siegel is for people aged {age} and over.'**
  String tooYoung(int age);

  /// No description provided for @groupAddsMinor.
  ///
  /// In en, this message translates to:
  /// **'Contacts only: you\'re under 18.'**
  String get groupAddsMinor;

  /// No description provided for @skMinor.
  ///
  /// In en, this message translates to:
  /// **'Under 18'**
  String get skMinor;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @tapToView.
  ///
  /// In en, this message translates to:
  /// **'From someone you haven\'t accepted. Tap to view.'**
  String get tapToView;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @reportGroup.
  ///
  /// In en, this message translates to:
  /// **'Report group'**
  String get reportGroup;

  /// No description provided for @reportWhy.
  ///
  /// In en, this message translates to:
  /// **'What\'s wrong?'**
  String get reportWhy;

  /// No description provided for @reportSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or scam'**
  String get reportSpam;

  /// No description provided for @reportHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment or threats'**
  String get reportHarassment;

  /// No description provided for @reportHate.
  ///
  /// In en, this message translates to:
  /// **'Hate'**
  String get reportHate;

  /// No description provided for @reportChildSafety.
  ///
  /// In en, this message translates to:
  /// **'Sexual content involving a minor'**
  String get reportChildSafety;

  /// No description provided for @reportNonConsensual.
  ///
  /// In en, this message translates to:
  /// **'Other sexual content without consent'**
  String get reportNonConsensual;

  /// No description provided for @reportViolence.
  ///
  /// In en, this message translates to:
  /// **'Violence or terrorism'**
  String get reportViolence;

  /// No description provided for @reportImpersonation.
  ///
  /// In en, this message translates to:
  /// **'Pretending to be someone else'**
  String get reportImpersonation;

  /// No description provided for @reportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportOther;

  /// No description provided for @reportChildSafetyHelp.
  ///
  /// In en, this message translates to:
  /// **'We look at these first, within 24 hours. If you\'re under 18, please also tell an adult you trust. You\'ve done nothing wrong.'**
  String get reportChildSafetyHelp;

  /// No description provided for @reportMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages to send ({count} of {max})'**
  String reportMessages(int count, int max);

  /// No description provided for @reportReadable.
  ///
  /// In en, this message translates to:
  /// **'These messages will be sent to Siegel\'s moderators, readable. The person isn\'t told who reported them.'**
  String get reportReadable;

  /// No description provided for @reportNote.
  ///
  /// In en, this message translates to:
  /// **'Anything else we should know? (optional)'**
  String get reportNote;

  /// No description provided for @reportAlsoBlock.
  ///
  /// In en, this message translates to:
  /// **'Also block {name}'**
  String reportAlsoBlock(String name);

  /// No description provided for @reportSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get reportSend;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Thanks. Your report was sent.'**
  String get reportSent;

  /// No description provided for @reportAndBlock.
  ///
  /// In en, this message translates to:
  /// **'Report and block'**
  String get reportAndBlock;

  /// No description provided for @errReportsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Reporting isn\'t available yet. Write to us at the address on the Terms page.'**
  String get errReportsUnavailable;

  /// No description provided for @errReportInvalid.
  ///
  /// In en, this message translates to:
  /// **'That report couldn\'t be sent.'**
  String get errReportInvalid;

  /// No description provided for @suspendedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account is suspended'**
  String get suspendedTitle;

  /// No description provided for @suspendedUntil.
  ///
  /// In en, this message translates to:
  /// **'You can\'t send or receive messages until {date}.'**
  String suspendedUntil(String date);

  /// No description provided for @noticeRule.
  ///
  /// In en, this message translates to:
  /// **'Rule: {rule}'**
  String noticeRule(String rule);

  /// No description provided for @appealHow.
  ///
  /// In en, this message translates to:
  /// **'Think this is a mistake? Write to the address on our Terms page. A person reviews every appeal.'**
  String get appealHow;

  /// No description provided for @usernameRemoved.
  ///
  /// In en, this message translates to:
  /// **'Your @username was removed by our moderators. Choose a new one.'**
  String get usernameRemoved;

  /// No description provided for @errNumberBanned.
  ///
  /// In en, this message translates to:
  /// **'This number can\'t use Siegel. Think this is a mistake? Write to the address on our Terms page.'**
  String get errNumberBanned;

  /// No description provided for @stickerText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get stickerText;

  /// No description provided for @editSticker.
  ///
  /// In en, this message translates to:
  /// **'Edit sticker'**
  String get editSticker;

  /// No description provided for @addText.
  ///
  /// In en, this message translates to:
  /// **'Add text'**
  String get addText;

  /// No description provided for @stickerTextHelp.
  ///
  /// In en, this message translates to:
  /// **'Drag text to move it; double-tap to change it.'**
  String get stickerTextHelp;

  /// No description provided for @removeText.
  ///
  /// In en, this message translates to:
  /// **'Remove text'**
  String get removeText;

  /// No description provided for @importStickers.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importStickers;

  /// No description provided for @fromWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'From WhatsApp'**
  String get fromWhatsApp;

  /// No description provided for @whatsappStickers.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp stickers'**
  String get whatsappStickers;

  /// No description provided for @noWhatsAppStickers.
  ///
  /// In en, this message translates to:
  /// **'No WhatsApp stickers there. Next time, choose the folder named “WhatsApp Stickers”.'**
  String get noWhatsAppStickers;

  /// No description provided for @stickersAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No stickers found there.} =1{1 sticker added.} other{{count} stickers added.}}'**
  String stickersAdded(int count);

  /// No description provided for @reportsReviewed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{We reviewed your report. Thank you for telling us.} other{We reviewed {count} of your reports. Thank you for telling us.}}'**
  String reportsReviewed(int count);

  /// No description provided for @linkedDevices.
  ///
  /// In en, this message translates to:
  /// **'Linked devices'**
  String get linkedDevices;

  /// No description provided for @linkedDevicesHint.
  ///
  /// In en, this message translates to:
  /// **'Use Siegel in a browser'**
  String get linkedDevicesHint;

  /// No description provided for @linkedDevicesHelp.
  ///
  /// In en, this message translates to:
  /// **'Use Siegel on up to 4 other devices, like a browser at web.siegel.schlk.in. They get new messages from the moment you link them, not your history.'**
  String get linkedDevicesHelp;

  /// No description provided for @thisIsLinked.
  ///
  /// In en, this message translates to:
  /// **'This is a linked device. Link or unlink devices from your phone.'**
  String get thisIsLinked;

  /// No description provided for @mainPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get mainPhone;

  /// No description provided for @thisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get thisDevice;

  /// No description provided for @lastActive.
  ///
  /// In en, this message translates to:
  /// **'Last active {day}'**
  String lastActive(String day);

  /// No description provided for @linkDevice.
  ///
  /// In en, this message translates to:
  /// **'Link a device'**
  String get linkDevice;

  /// No description provided for @linkDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Link {name}?'**
  String linkDeviceTitle(String name);

  /// No description provided for @linkDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'It will be able to read and send your messages from now on, until you unlink it. Only link devices you trust.'**
  String get linkDeviceBody;

  /// No description provided for @deviceLinked.
  ///
  /// In en, this message translates to:
  /// **'{name} is linked.'**
  String deviceLinked(String name);

  /// No description provided for @unlink.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get unlink;

  /// No description provided for @unlinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlink {name}?'**
  String unlinkTitle(String name);

  /// No description provided for @unlinkBody.
  ///
  /// In en, this message translates to:
  /// **'It stops receiving your messages at once and forgets everything on it.'**
  String get unlinkBody;

  /// No description provided for @tooManyDevices.
  ///
  /// In en, this message translates to:
  /// **'You can link up to 4 devices. Unlink one first.'**
  String get tooManyDevices;

  /// No description provided for @errLinkExpired.
  ///
  /// In en, this message translates to:
  /// **'That code has expired. Show a new one on the device and scan again.'**
  String get errLinkExpired;

  /// No description provided for @searchCountry.
  ///
  /// In en, this message translates to:
  /// **'Search for a country or code'**
  String get searchCountry;

  /// No description provided for @chooseCountry.
  ///
  /// In en, this message translates to:
  /// **'Choose your country'**
  String get chooseCountry;

  /// No description provided for @phoneHintNational.
  ///
  /// In en, this message translates to:
  /// **'Your number, as you\'d dial it at home'**
  String get phoneHintNational;

  /// No description provided for @smsGoesTo.
  ///
  /// In en, this message translates to:
  /// **'We\'ll text {number} ({country}).'**
  String smsGoesTo(String number, String country);

  /// No description provided for @webPinCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a PIN for this browser'**
  String get webPinCreateTitle;

  /// No description provided for @webPinCreateBody.
  ///
  /// In en, this message translates to:
  /// **'Siegel asks for it each time you open it here. 4 to 6 digits. It stays in this browser; if you forget it, link the browser again.'**
  String get webPinCreateBody;

  /// No description provided for @webPinConfirm.
  ///
  /// In en, this message translates to:
  /// **'Enter it again'**
  String get webPinConfirm;

  /// No description provided for @webPinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The PINs don\'t match.'**
  String get webPinMismatch;

  /// No description provided for @webPinEnterTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get webPinEnterTitle;

  /// No description provided for @webPinWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN. {left} tries left before Siegel forgets this browser.'**
  String webPinWrong(int left);

  /// No description provided for @webUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get webUnlock;

  /// No description provided for @webForgotPin.
  ///
  /// In en, this message translates to:
  /// **'Forgot the PIN? Link again'**
  String get webForgotPin;

  /// No description provided for @webLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Link this browser'**
  String get webLinkTitle;

  /// No description provided for @webLinkBody.
  ///
  /// In en, this message translates to:
  /// **'On your phone, open Siegel → Settings → Linked devices → Link a device, and scan this code.'**
  String get webLinkBody;

  /// No description provided for @webLinkWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your phone…'**
  String get webLinkWaiting;

  /// No description provided for @webExpired.
  ///
  /// In en, this message translates to:
  /// **'This browser wasn\'t used for 14 days, so it was unlinked. Link it again from your phone.'**
  String get webExpired;

  /// No description provided for @unlinkThisBrowser.
  ///
  /// In en, this message translates to:
  /// **'Unlink this browser'**
  String get unlinkThisBrowser;

  /// No description provided for @unlinkThisBrowserBody.
  ///
  /// In en, this message translates to:
  /// **'Siegel forgets your chats in this browser. Your phone and your account stay as they are.'**
  String get unlinkThisBrowserBody;

  /// No description provided for @webPinLabel.
  ///
  /// In en, this message translates to:
  /// **'PIN (4 to 6 digits)'**
  String get webPinLabel;

  /// No description provided for @errVideoCompress.
  ///
  /// In en, this message translates to:
  /// **'This video couldn\'t be made smaller, or it\'s still over 1 GB. Trim it first, or send a shorter one.'**
  String get errVideoCompress;

  /// No description provided for @mostUsedStickers.
  ///
  /// In en, this message translates to:
  /// **'Most used'**
  String get mostUsedStickers;

  /// No description provided for @webNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications in this browser'**
  String get webNotifications;

  /// No description provided for @webNotificationsHelp.
  ///
  /// In en, this message translates to:
  /// **'When the tab is closed, a notice says a message is waiting. It can\'t say who or what: our server doesn\'t know.'**
  String get webNotificationsHelp;

  /// No description provided for @webNotificationsBlocked.
  ///
  /// In en, this message translates to:
  /// **'The browser didn\'t allow notifications for Siegel. Allow them in the site\'s settings, then try again.'**
  String get webNotificationsBlocked;

  /// No description provided for @noChatOpen.
  ///
  /// In en, this message translates to:
  /// **'Choose a chat on the left.'**
  String get noChatOpen;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @viewOnce.
  ///
  /// In en, this message translates to:
  /// **'View once'**
  String get viewOnce;

  /// No description provided for @viewOncePhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo · view once'**
  String get viewOncePhoto;

  /// No description provided for @viewOnceOpened.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get viewOnceOpened;

  /// No description provided for @viewOnceExpired.
  ///
  /// In en, this message translates to:
  /// **'Not opened in time'**
  String get viewOnceExpired;

  /// No description provided for @viewOnceOpenHint.
  ///
  /// In en, this message translates to:
  /// **'Opens once, then it is gone'**
  String get viewOnceOpenHint;

  /// No description provided for @viewOnceOnPhone.
  ///
  /// In en, this message translates to:
  /// **'View-once photos open on your phone only.'**
  String get viewOnceOnPhone;

  /// No description provided for @viewOnceHelp.
  ///
  /// In en, this message translates to:
  /// **'They can open it once, on their phone, with screenshots blocked; then it\'s gone for both of you. Not opened within 14 days, it\'s gone too. Someone could still photograph the screen with another camera.'**
  String get viewOnceHelp;

  /// No description provided for @errViewOnceGone.
  ///
  /// In en, this message translates to:
  /// **'This view-once photo can\'t be opened again.'**
  String get errViewOnceGone;

  /// No description provided for @gifs.
  ///
  /// In en, this message translates to:
  /// **'GIFs'**
  String get gifs;

  /// No description provided for @searchGifs.
  ///
  /// In en, this message translates to:
  /// **'Search GIPHY'**
  String get searchGifs;

  /// No description provided for @noGifs.
  ///
  /// In en, this message translates to:
  /// **'No GIFs found.'**
  String get noGifs;

  /// No description provided for @gifsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'GIFs aren\'t available right now. Try again later.'**
  String get gifsUnavailable;

  /// No description provided for @gifsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Searches go through Siegel\'s server, so GIPHY never sees you. The GIF is sent end-to-end encrypted, like a photo.'**
  String get gifsPrivacy;

  /// No description provided for @savedMessages.
  ///
  /// In en, this message translates to:
  /// **'Saved messages'**
  String get savedMessages;

  /// No description provided for @scrollToBottom.
  ///
  /// In en, this message translates to:
  /// **'Scroll to the newest message'**
  String get scrollToBottom;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInHelp.
  ///
  /// In en, this message translates to:
  /// **'Moving to a new phone? Enter your account\'s number. Your @username stays, so people can still reach you, and groups add you back as their members come online. If you set a Registration Lock PIN, you\'ll be asked for it.\n\nChats and contacts don\'t move: they\'re only ever on your phone. Your old phone is signed out and its chats are erased.'**
  String get signInHelp;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in maps'**
  String get openInMaps;

  /// No description provided for @sendLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Send your location?'**
  String get sendLocationTitle;

  /// No description provided for @sendLocationBody.
  ///
  /// In en, this message translates to:
  /// **'Accurate to about {meters} m. Everyone in this chat will see it.'**
  String sendLocationBody(int meters);

  /// No description provided for @errLocation.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find your location. Check that location is on and Siegel may use it.'**
  String get errLocation;

  /// No description provided for @searchMessages.
  ///
  /// In en, this message translates to:
  /// **'Search messages'**
  String get searchMessages;

  /// No description provided for @noMessagesFound.
  ///
  /// In en, this message translates to:
  /// **'No messages found'**
  String get noMessagesFound;

  /// No description provided for @noAppToOpen.
  ///
  /// In en, this message translates to:
  /// **'No app on this phone opens this kind of file. Save it with the download button instead.'**
  String get noAppToOpen;

  /// No description provided for @liveLocation.
  ///
  /// In en, this message translates to:
  /// **'Live location'**
  String get liveLocation;

  /// No description provided for @liveUntil.
  ///
  /// In en, this message translates to:
  /// **'Live until {time}'**
  String liveUntil(String time);

  /// No description provided for @liveEnded.
  ///
  /// In en, this message translates to:
  /// **'Live location ended'**
  String get liveEnded;

  /// No description provided for @stopSharing.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing'**
  String get stopSharing;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get currentLocation;

  /// No description provided for @liveFor.
  ///
  /// In en, this message translates to:
  /// **'Live, {minutes} min'**
  String liveFor(int minutes);

  /// No description provided for @sharingLiveLocation.
  ///
  /// In en, this message translates to:
  /// **'Sharing your live location'**
  String get sharingLiveLocation;

  /// No description provided for @savePhotos.
  ///
  /// In en, this message translates to:
  /// **'Save downloaded photos'**
  String get savePhotos;

  /// No description provided for @savePhotosHelp.
  ///
  /// In en, this message translates to:
  /// **'A photo you download with its arrow also goes to your phone\'s gallery (Pictures/Siegel).'**
  String get savePhotosHelp;

  /// No description provided for @savedToGallery.
  ///
  /// In en, this message translates to:
  /// **'Saved to your gallery'**
  String get savedToGallery;

  /// No description provided for @viewPhoto.
  ///
  /// In en, this message translates to:
  /// **'View photo'**
  String get viewPhoto;

  /// No description provided for @archivedHint.
  ///
  /// In en, this message translates to:
  /// **'Archived. Pull down the chat list to see archived chats.'**
  String get archivedHint;

  /// No description provided for @sendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to…'**
  String get sendTo;

  /// No description provided for @addToStickers.
  ///
  /// In en, this message translates to:
  /// **'Add to my stickers'**
  String get addToStickers;

  /// No description provided for @reactions.
  ///
  /// In en, this message translates to:
  /// **'Reactions'**
  String get reactions;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @searchInChat.
  ///
  /// In en, this message translates to:
  /// **'Search this chat'**
  String get searchInChat;

  /// No description provided for @repairChat.
  ///
  /// In en, this message translates to:
  /// **'Repair chat'**
  String get repairChat;

  /// No description provided for @repairChatHelp.
  ///
  /// In en, this message translates to:
  /// **'If your messages stop reaching this person while theirs still reach you, this starts a fresh secure session with them and sends again the messages they haven\'t received. Your chat history stays.'**
  String get repairChatHelp;

  /// No description provided for @chatRepaired.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Chat repaired.} =1{Chat repaired. 1 message sent again.} other{Chat repaired. {count} messages sent again.}}'**
  String chatRepaired(int count);

  /// No description provided for @tapToRemove.
  ///
  /// In en, this message translates to:
  /// **'Tap to remove'**
  String get tapToRemove;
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
      <String>['de', 'en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
