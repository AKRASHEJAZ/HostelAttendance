// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter

import 'dart:html' as html;
import 'dart:typed_data';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

Widget buildPlatformReportPreviewContent({
  required String fileName,
  required Future<Uint8List> Function() documentBuilder,
}) {
  return _WebReportPreviewContent(
    fileName: fileName,
    documentBuilder: documentBuilder,
  );
}

class _WebReportPreviewContent extends StatefulWidget {
  const _WebReportPreviewContent({
    required this.fileName,
    required this.documentBuilder,
  });

  final String fileName;
  final Future<Uint8List> Function() documentBuilder;

  @override
  State<_WebReportPreviewContent> createState() => _WebReportPreviewContentState();
}

class _WebReportPreviewContentState extends State<_WebReportPreviewContent> {
  Uint8List? _bytes;
  String? _objectUrl;
  String? _viewType;
  String? _error;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    if (_objectUrl != null) {
      html.Url.revokeObjectUrl(_objectUrl!);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(child: Text(_error!));
    }

    if (_bytes == null || _objectUrl == null || _viewType == null) {
      return const Center(child: Text('Unable to display the document.'));
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ElevatedButton.icon(
                onPressed: _download,
                icon: const Icon(Icons.download_outlined),
                label: const Text('Download PDF'),
              ),
              OutlinedButton.icon(
                onPressed: _openInNewTab,
                icon: const Icon(Icons.open_in_new_outlined),
                label: const Text('Open in new tab'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: HtmlElementView(viewType: _viewType!),
        ),
      ],
    );
  }

  Future<void> _load() async {
    try {
      final bytes = await widget.documentBuilder();
      final blob = html.Blob(<dynamic>[bytes], 'application/pdf');
      final objectUrl = html.Url.createObjectUrlFromBlob(blob);
      final viewType = 'report-preview-${DateTime.now().microsecondsSinceEpoch}';
      final iframe = html.IFrameElement()
        ..src = objectUrl
        ..style.border = '0'
        ..style.width = '100%'
        ..style.height = '100%';

      ui_web.platformViewRegistry.registerViewFactory(viewType, (viewId) => iframe);

      if (!mounted) {
        html.Url.revokeObjectUrl(objectUrl);
        return;
      }

      setState(() {
        _bytes = bytes;
        _objectUrl = objectUrl;
        _viewType = viewType;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = 'Unable to generate the PDF preview.';
        _isLoading = false;
      });
    }
  }

  void _download() {
    if (_objectUrl == null) {
      return;
    }

    final anchor = html.AnchorElement(href: _objectUrl)
      ..download = widget.fileName
      ..click();
    anchor.remove();
  }

  void _openInNewTab() {
    if (_objectUrl == null) {
      return;
    }

    html.window.open(_objectUrl!, '_blank');
  }
}
