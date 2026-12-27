import 'package:material_ui/material_ui.dart';

class SnackMessage {
  static void autoHideSnackBar(BuildContext context, String message,
      {int duration = 3}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      duration: Duration(seconds: duration),
    ));
  }
}
