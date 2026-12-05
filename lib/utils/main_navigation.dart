import 'package:flutter/material.dart';

import '../screens/main_home.dart';

/// Shows the main screens as the only route once a radio has connected.
///
/// In Simple Mode, or during first-time setup, that is the Simple Mode
/// screen instead ([MainHome] decides).
void navigateToMainAfterConnect(BuildContext context) {
  showMainHome(context);
}

/// Replaces every route with [MainHome], for example after the mode changed.
void showMainHome(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const MainHome()),
    (_) => false,
  );
}
