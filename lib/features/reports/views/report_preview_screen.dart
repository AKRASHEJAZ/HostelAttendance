import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'report_preview_content.dart';

class ReportPreviewScreen extends StatelessWidget {
  const ReportPreviewScreen({
    super.key,
    required this.title,
    required this.fileName,
    required this.documentBuilder,
  });

  final String title;
  final String fileName;
  final Future<Uint8List> Function() documentBuilder;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: buildReportPreviewContent(
        fileName: fileName,
        documentBuilder: documentBuilder,
      ),
    );
  }
}
