import 'package:flutter/services.dart';

/// Invokes the native Android share sheet via MethodChannel and copies to clipboard as fallback.
class ShareService {
  const ShareService();

  static const MethodChannel _channel = MethodChannel('com.playmint.app/share');

  /// Shares referral text natively on Android; falls back cleanly to Clipboard elsewhere.
  /// Returns `true` if native share sheet opened, `false` if copied via fallback.
  Future<bool> shareText({
    required String text,
    String subject = 'Join me on PlayMint!',
  }) async {
    await Clipboard.setData(ClipboardData(text: text));
    try {
      final shared = await _channel.invokeMethod<bool>(
        'shareText',
        <String, dynamic>{
          'text': text,
          'subject': subject,
        },
      );
      return shared ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> copyToClipboard(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
  }
}
