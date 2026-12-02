import 'package:flutter/services.dart';

/// Fallback file transfer implementation for non-web targets: copies export to clipboard.
Future<bool> downloadTextFile({
  required String filename,
  required String content,
  String mimeType = 'application/json',
}) async {
  await Clipboard.setData(ClipboardData(text: content));
  return false; // indicates copied to clipboard instead of browser file download
}

Future<String?> pickTextFile({String accept = '.json,.txt,.csv'}) async {
  return null;
}
