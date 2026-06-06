import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../data/models/attendance_status.dart';
import '../../../data/models/daily_room_report.dart';
import '../../../data/models/student_period_report.dart';

class ReportPdfService {
  static const PdfColor _bg = PdfColor.fromInt(0xFFF4F1E8);
  static const PdfColor _panel = PdfColor.fromInt(0xFFFDFBF5);
  static const PdfColor _ink = PdfColor.fromInt(0xFF0F1012);
  static const PdfColor _muted = PdfColor.fromInt(0xFF52565C);
  static const PdfColor _yellow = PdfColor.fromInt(0xFFFFE100);
  static const PdfColor _cyan = PdfColor.fromInt(0xFF69F7EE);
  static const PdfColor _red = PdfColor.fromInt(0xFFE84545);

  Future<Uint8List> buildDailyRoomReport({
    required DateTime date,
    required List<DailyRoomReportSection> sections,
  }) async {
    final document = pw.Document(
      theme: pw.ThemeData.withFont(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
      ),
    );

    document.addPage(
      pw.MultiPage(
        pageTheme: _pageTheme(),
        header: (context) => _reportHeader(
          title: 'DAILY ROOM REPORT',
          subtitle: 'ROOM-WISE ATTENDANCE SNAPSHOT',
          metaLeft: 'DATE // ${_formatDate(date)}',
          metaRight: 'SECTIONS // ${sections.length}',
        ),
        footer: (context) => _footer(context),
        build: (context) => [
          _highlightStrip(
            'Attendance grouped by room. Each section lists assigned students and their saved daily status.',
          ),
          pw.SizedBox(height: 14),
          for (final section in sections) ...[
            _roomSection(section),
            pw.SizedBox(height: 18),
          ],
        ],
      ),
    );

    return document.save();
  }

  Future<Uint8List> buildStudentPeriodReport({
    required StudentPeriodReport report,
  }) async {
    final document = pw.Document(
      theme: pw.ThemeData.withFont(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
      ),
    );

    document.addPage(
      pw.MultiPage(
        pageTheme: _pageTheme(),
        header: (context) => _reportHeader(
          title: 'STUDENT ATTENDANCE REPORT',
          subtitle: '${report.studentName.toUpperCase()} // ${report.registrationNo}',
          metaLeft: 'FROM // ${_formatDate(report.dateFrom)}',
          metaRight: 'TO // ${_formatDate(report.dateTo)}',
        ),
        footer: (context) => _footer(context),
        build: (context) => [
          _highlightStrip(
            'Attendance history for the selected student across the chosen reporting period.',
          ),
          pw.SizedBox(height: 14),
          _statsGrid(
            total: report.entries.length,
            present: report.presentCount,
            absent: report.absentCount,
            leave: report.leaveCount,
          ),
          pw.SizedBox(height: 18),
          _tablePanel(
            title: 'EVENT LOG',
            child: pw.TableHelper.fromTextArray(
              border: pw.TableBorder.all(color: _ink, width: 1.1),
              headerDecoration: const pw.BoxDecoration(color: _yellow),
              headerStyle: _tableHeaderStyle(),
              cellStyle: _tableCellStyle(),
              cellAlignment: pw.Alignment.centerLeft,
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 7,
              ),
              rowDecoration: const pw.BoxDecoration(color: _panel),
              oddRowDecoration: const pw.BoxDecoration(color: _bg),
              headers: const ['DATE', 'ROOM', 'STATUS'],
              data: report.entries
                  .map(
                    (entry) => [
                      _formatDate(entry.date),
                      entry.roomName,
                      _statusLabel(entry.status),
                    ],
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );

    return document.save();
  }

  pw.PageTheme _pageTheme() {
    return pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(24, 24, 24, 28),
      buildBackground: (context) => pw.FullPage(
        ignoreMargins: true,
        child: pw.Container(color: _bg),
      ),
    );
  }

  pw.Widget _reportHeader({
    required String title,
    required String subtitle,
    required String metaLeft,
    required String metaRight,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: pw.BoxDecoration(
            color: _ink,
            border: pw.Border.all(color: _ink, width: 2),
          ),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      title,
                      style: pw.TextStyle(
                        color: _yellow,
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 1.4,
                      ),
                    ),
                    pw.SizedBox(height: 6),
                    pw.Text(
                      subtitle,
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 10,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              pw.Container(
                width: 20,
                height: 20,
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: _cyan, width: 2),
                ),
              ),
            ],
          ),
        ),
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: pw.BoxDecoration(
            color: _yellow,
            border: pw.Border.all(color: _ink, width: 1.4),
          ),
          child: pw.Row(
            children: [
              pw.Expanded(
                child: pw.Text(
                  metaLeft,
                  style: pw.TextStyle(
                    color: _ink,
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              pw.Text(
                metaRight,
                style: pw.TextStyle(
                  color: _ink,
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 12),
      ],
    );
  }

  pw.Widget _highlightStrip(String text) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: pw.BoxDecoration(
        color: _panel,
        border: pw.Border(
          left: pw.BorderSide(color: _yellow, width: 6),
          top: pw.BorderSide(color: _ink, width: 1.2),
          right: pw.BorderSide(color: _ink, width: 1.2),
          bottom: pw.BorderSide(color: _ink, width: 1.2),
        ),
      ),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          color: _ink,
          fontSize: 10,
          height: 1.35,
        ),
      ),
    );
  }

  pw.Widget _roomSection(DailyRoomReportSection section) {
    final presentCount = section.students
        .where((student) => student.status == AttendanceStatus.present)
        .length;
    final absentCount = section.students
        .where((student) => student.status == AttendanceStatus.absent)
        .length;
    final leaveCount = section.students
        .where((student) => student.status == AttendanceStatus.leave)
        .length;

    return _tablePanel(
      title: section.roomName.toUpperCase(),
      trailing: 'STUDENTS // ${section.totalStudents}',
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _statsBar(
            total: section.totalStudents,
            present: presentCount,
            absent: absentCount,
            leave: leaveCount,
          ),
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            border: pw.TableBorder.all(color: _ink, width: 1.1),
            headerDecoration: const pw.BoxDecoration(color: _yellow),
            headerStyle: _tableHeaderStyle(),
            cellStyle: _tableCellStyle(),
            cellAlignment: pw.Alignment.centerLeft,
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 7,
            ),
            rowDecoration: const pw.BoxDecoration(color: _panel),
            oddRowDecoration: const pw.BoxDecoration(color: _bg),
            headers: const ['STUDENT', 'REGISTRATION', 'STATUS'],
            data: section.students
                .map(
                  (student) => [
                    student.studentName,
                    student.registrationNo,
                    _statusLabel(student.status),
                  ],
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  pw.Widget _tablePanel({
    required String title,
    String? trailing,
    required pw.Widget child,
  }) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _ink, width: 1.5),
        color: _panel,
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: const pw.BoxDecoration(
              color: _ink,
              border: pw.Border(
                bottom: pw.BorderSide(color: _yellow, width: 2),
              ),
            ),
            child: pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Text(
                    title,
                    style: pw.TextStyle(
                      color: _yellow,
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                if (trailing != null)
                  pw.Text(
                    trailing,
                    style: pw.TextStyle(
                      color: _cyan,
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 0.7,
                    ),
                  ),
              ],
            ),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.all(10),
            child: child,
          ),
        ],
      ),
    );
  }

  pw.Widget _statsBar({
    required int total,
    required int present,
    required int absent,
    required int leave,
  }) {
    return pw.Row(
      children: [
        _microStat('TOTAL', total, accent: _yellow),
        pw.SizedBox(width: 8),
        _microStat('PRESENT', present, accent: _cyan),
        pw.SizedBox(width: 8),
        _microStat('ABSENT', absent, accent: _red),
        pw.SizedBox(width: 8),
        _microStat('LEAVE', leave, accent: _muted),
      ],
    );
  }

  pw.Widget _statsGrid({
    required int total,
    required int present,
    required int absent,
    required int leave,
  }) {
    return pw.Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _macroStat('TOTAL EVENTS', total, accent: _yellow),
        _macroStat('PRESENT', present, accent: _cyan),
        _macroStat('ABSENT', absent, accent: _red),
        _macroStat('LEAVE', leave, accent: _muted),
      ],
    );
  }

  pw.Widget _macroStat(String label, int value, {required PdfColor accent}) {
    return pw.Container(
      width: 120,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: _panel,
        border: pw.Border.all(color: _ink, width: 1.4),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: 24,
            height: 4,
            color: accent,
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            '$value',
            style: pw.TextStyle(
              color: _ink,
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            label,
            style: pw.TextStyle(
              color: _muted,
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _microStat(String label, int value, {required PdfColor accent}) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: _ink, width: 1.1),
          color: _bg,
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(height: 3, width: 18, color: accent),
            pw.SizedBox(height: 6),
            pw.Text(
              '$value',
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: 7,
                color: _muted,
                fontWeight: pw.FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  pw.Widget _footer(pw.Context context) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 12),
      padding: const pw.EdgeInsets.only(top: 8),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(color: _ink, width: 1),
        ),
      ),
      child: pw.Row(
        children: [
          pw.Text(
            'HOSTEL ATTENDANCE // GENERATED REPORT',
            style: pw.TextStyle(
              color: _muted,
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
              letterSpacing: 0.7,
            ),
          ),
          pw.Spacer(),
          pw.Text(
            'PAGE ${context.pageNumber}',
            style: pw.TextStyle(
              color: _muted,
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }

  pw.TextStyle _tableHeaderStyle() {
    return pw.TextStyle(
      color: _ink,
      fontWeight: pw.FontWeight.bold,
      fontSize: 9,
      letterSpacing: 0.7,
    );
  }

  pw.TextStyle _tableCellStyle() {
    return pw.TextStyle(
      color: _ink,
      fontSize: 9,
    );
  }

  String _statusLabel(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.present:
        return 'PRESENT';
      case AttendanceStatus.absent:
        return 'ABSENT';
      case AttendanceStatus.leave:
        return 'LEAVE';
    }
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
