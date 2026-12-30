import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:overmaps/core/services/network_error_stub.dart'
    if (dart.library.io) 'package:overmaps/core/services/network_error_io.dart';
import 'package:overmaps/core/utils/snack_bar.dart';

class ErrorService {
  static const String _defaultNetworkMessage =
      'Unable to connect to the server. Please check your internet connection.';
  static const String _defaultGenericMessage =
      'An error occurred. Please try again later.';

  static void log(
    dynamic error, {
    StackTrace? stackTrace,
    String? userMessage,
    String? networkErrorMessage,
    String? genericErrorMessage,
    bool showSnackBar = false,
    bool? reportToCrashlytics,
  }) {
    final isNetwork = isNetworkError(error);
    debugPrint(isNetwork ? '--- NETWORK ---' : '--- ERROR ---');
    debugPrint('Error: $error');
    if (stackTrace != null) {
      debugPrint('StackTrace: $stackTrace');
    }
    debugPrint('-------------');

    final shouldReport =
        reportToCrashlytics ?? _shouldReportAutomatically(error);

    final supportsCrashlytics = !kIsWeb &&
        Firebase.apps.isNotEmpty &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);

    if (shouldReport && supportsCrashlytics) {
      try {
        FirebaseCrashlytics.instance.recordError(
          error,
          stackTrace,
          reason: userMessage ?? 'General Error',
        );
      } catch (e) {
        debugPrint('Failed to report to Firebase Crashlytics: $e');
      }
    }

    if (showSnackBar) {
      final message = isNetwork
          ? (networkErrorMessage ?? _defaultNetworkMessage)
          : (userMessage != null && userMessage.isNotEmpty
              ? userMessage
              : (genericErrorMessage ?? _defaultGenericMessage));

      SnackMessage.showSnackBar(message);
    }
  }

  static bool isNetworkError(dynamic error) {
    if (isPlatformNetworkError(error) ||
        error is TimeoutException ||
        error is http.ClientException) {
      return true;
    }

    final msg = error.toString().toLowerCase();
    return msg.contains('socketexception') ||
        msg.contains('failed host lookup') ||
        msg.contains('network is unreachable') ||
        msg.contains('connection refused') ||
        msg.contains('connection reset') ||
        msg.contains('connection closed') ||
        msg.contains('connection timed out') ||
        msg.contains('clientexception') ||
        msg.contains('software caused connection abort');
  }

  static bool _shouldReportAutomatically(dynamic error) {
    if (isNetworkError(error)) {
      return false;
    }

    final msg = error.toString();
    if (msg.contains('permission-denied') ||
        msg.contains('PERMISSION_DENIED')) {
      return false;
    }

    if (error is PlatformException &&
        error.message?.contains('Unable to establish connection on channel') ==
            true &&
        error.message?.contains('FirebaseCoreHostApi.initializeCore') == true) {
      return false;
    }

    return true;
  }
}
