import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/l10n.dart';
import '../utils/platform_info.dart';
import 'mesh_ui.dart';

/// Where a photo to send comes from. On Android and iOS a sheet offers
/// **Take Photo** and **Choose from Gallery**; elsewhere there is no camera
/// to pick from, so the gallery (file picker) opens directly.
///
/// Returns null when the sheet is dismissed.
Future<ImageSource?> chooseImageSource(BuildContext context) async {
  if (!PlatformInfo.isMobile) return ImageSource.gallery;
  final l10n = context.l10n;
  return showMeshSheet<ImageSource>(
    context,
    isScrollControlled: false,
    builder: (sheetContext) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BottomSheetHeader(title: l10n.chat_imageSourceTitle),
        ListTile(
          minTileHeight: 56,
          leading: const Icon(Icons.photo_camera_outlined),
          title: Text(l10n.chat_imageSourceCamera),
          onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
        ),
        ListTile(
          minTileHeight: 56,
          leading: const Icon(Icons.photo_library_outlined),
          title: Text(l10n.chat_imageSourceGallery),
          onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
        ),
        const SizedBox(height: 8),
      ],
    ),
  );
}
