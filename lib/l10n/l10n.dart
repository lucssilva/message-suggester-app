import 'package:flutter/widgets.dart';
import 'package:message_suggester_app/l10n/gen/app_localizations.dart';

export 'package:message_suggester_app/l10n/gen/app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
