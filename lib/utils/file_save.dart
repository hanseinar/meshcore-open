import 'dart:convert';
import 'dart:ui' show Rect;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'platform_info.dart';

/// Saves [text] as [fileName]: a download on web, a save dialog on desktop
/// (share_plus cannot share files on Linux), and the share sheet on phones
/// (which have no save dialog).
///
/// Returns where the file went (the chosen path on desktop, [fileName]
/// elsewhere), or null when the user cancels. Errors are thrown.
Future<String?> saveTextFile(
  String text, {
  required String fileName,
  required String mimeType,
  required XTypeGroup typeGroup,
  String? shareText,
  String? subject,
  Rect? sharePositionOrigin,
}) async {
  final file = _textFile(text, fileName, mimeType);
  if (PlatformInfo.isWeb) {
    await file.saveTo(fileName);
    return fileName;
  }
  if (PlatformInfo.isDesktop) {
    final location = await getSaveLocation(
      suggestedName: fileName,
      acceptedTypeGroups: [typeGroup],
    );
    if (location == null) return null;
    await file.saveTo(location.path);
    return location.path;
  }
  return shareTextFile(
    text,
    fileName: fileName,
    mimeType: mimeType,
    shareText: shareText,
    subject: subject,
    sharePositionOrigin: sharePositionOrigin,
  );
}

/// Opens the share sheet with [text] as [fileName]. Returns [fileName], or
/// null when the user closes the sheet. Errors are thrown.
Future<String?> shareTextFile(
  String text, {
  required String fileName,
  required String mimeType,
  String? shareText,
  String? subject,
  Rect? sharePositionOrigin,
}) async {
  final result = await SharePlus.instance.share(
    ShareParams(
      text: shareText,
      subject: subject,
      files: [_textFile(text, fileName, mimeType)],
      fileNameOverrides: [fileName],
      sharePositionOrigin: sharePositionOrigin,
    ),
  );
  return result.status == ShareResultStatus.dismissed ? null : fileName;
}

XFile _textFile(String text, String fileName, String mimeType) =>
    XFile.fromData(utf8.encode(text), name: fileName, mimeType: mimeType);

const _saveDocumentChannel = MethodChannel('meshcore_open/save_document');

/// The name the user gave a file in Android's save dialog, and where it is:
/// a folder ("Download"), or the app that keeps it ("Drive"). [location] is
/// null when Android doesn't tell.
typedef SavedDocument = ({String name, String? location});

/// Android only: saves [text] with the system's save dialog, where the user
/// picks the folder. Returns null when the user cancels. Errors are thrown.
Future<SavedDocument?> saveTextDocument(
  String text, {
  required String fileName,
  required String mimeType,
}) async {
  final saved = await _saveDocumentChannel.invokeMapMethod<String, String?>(
    'save',
    {'name': fileName, 'mimeType': mimeType, 'bytes': utf8.encode(text)},
  );
  if (saved == null) return null;
  return (name: saved['name']!, location: saved['location']);
}
