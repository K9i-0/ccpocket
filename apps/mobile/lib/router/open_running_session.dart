import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../providers/bridge_cubits.dart';
import '../widgets/app_toast.dart';
import 'app_router.dart';
import 'session_stack_navigation.dart';

/// Show a session that runs on the connected Bridge, the way a notification
/// tap does: bring its screen forward when it is already open, otherwise
/// open it. Says so when the session has ended.
void openRunningSession(
  BuildContext context, {
  required String sessionId,
  required String provider,
}) {
  final sessions = context.read<ActiveSessionsCubit?>()?.state ?? const [];
  if (!sessions.any((session) => session.id == sessionId)) {
    AppToast.of(context)
        .show(AppLocalizations.of(context).sessionMessageSenderGone);
    return;
  }
  final router = AutoRouter.of(context).root;
  if (SessionStackNavigation.revealStackedSession(
    router,
    sessionId: sessionId,
    provider: provider,
  )) {
    return;
  }
  router.push(
    SessionLinkRoute(
      key: UniqueKey(),
      sessionId: sessionId,
      provider: provider,
    ),
  );
}
