import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';
import '../models/channel.dart';
import '../services/app_settings_service.dart';

/// Hides [channel] from the channel list and offers Undo.
///
/// The channel stays active: it still receives messages and notifies. It
/// shows in the list again when a message arrives.
void hideChannelFromList(BuildContext context, Channel channel) {
  final settings = context.read<AppSettingsService>();
  final l10n = context.l10n;
  final previous = settings.channelHiddenAt(channel.muteKey);
  final label = channel.name.isEmpty
      ? l10n.channels_channelIndex(channel.index)
      : channel.name;
  settings.hideChannel(channel.muteKey);
  showDismissibleSnackBar(
    context,
    content: Text(l10n.channels_hiddenSnack(label)),
    duration: const Duration(seconds: 6),
    // Newer Flutter persists snackbars with an action unless told not to.
    persist: false,
    action: SnackBarAction(
      label: l10n.common_undo,
      onPressed: () {
        if (previous == null) {
          settings.unhideChannel(channel.muteKey);
        } else {
          settings.hideChannel(channel.muteKey, at: previous);
        }
      },
    ),
  );
}
