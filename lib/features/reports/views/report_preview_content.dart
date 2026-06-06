import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'report_preview_content_native.dart'
    if (dart.library.html) 'report_preview_content_web.dart';

Widget buildReportPreviewContent({
  required String fileName,
  required Future<Uint8List> Function() documentBuilder,
}) {
  return buildPlatformReportPreviewContent(
    fileName: fileName,
    documentBuilder: documentBuilder,
  );
}
