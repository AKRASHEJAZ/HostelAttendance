import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:printing/printing.dart';

Widget buildPlatformReportPreviewContent({
  required String fileName,
  required Future<Uint8List> Function() documentBuilder,
}) {
  return PdfPreview(
    build: (format) => documentBuilder(),
    allowPrinting: true,
    allowSharing: true,
    pdfFileName: fileName,
  );
}
