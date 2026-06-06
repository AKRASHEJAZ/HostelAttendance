import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../app/router.dart';
import '../../../core/widgets/app_entrance.dart';
import '../../../core/widgets/app_empty_state_card.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_panel.dart';
import '../../../core/widgets/theme_mode_button.dart';
import '../../../data/db/app_database.dart';
import '../../../data/models/student_record.dart';
import '../../../data/repositories/attendance_repository.dart';
import '../../../data/repositories/student_repository.dart';
import '../services/database_backup_service.dart';
import '../services/report_pdf_service.dart';
import 'report_preview_screen.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final AttendanceRepository _attendanceRepository =
      AttendanceRepository(AppDatabase.instance);
  final StudentRepository _studentRepository =
      StudentRepository(AppDatabase.instance);
  final ReportPdfService _pdfService = ReportPdfService();
  final DatabaseBackupService _backupService =
      DatabaseBackupService(AppDatabase.instance);

  DateTime _dailyDate = _normalizeDate(DateTime.now());
  DateTime _studentFrom = _normalizeDate(DateTime.now());
  DateTime _studentTo = _normalizeDate(DateTime.now());
  bool _isLoading = true;
  bool _isExportingBackup = false;
  bool _isImportingBackup = false;
  List<StudentRecord> _students = const [];
  int? _selectedStudentId;

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: const [
          ThemeModeButton(),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadStudents,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                children: [
                  const AppEntrance(
                    child: AppPageHeader(
                      title: 'Reports',
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppEntrance(
                    delay: const Duration(milliseconds: 50),
                    child: AppPanel(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Daily report',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _formatDate(_dailyDate),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          _DatePickerTile(
                            label: 'Report date',
                            value: _formatDate(_dailyDate),
                            onTap: _pickDailyDate,
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _openDailyReportPreview,
                              icon: const Icon(Icons.picture_as_pdf_outlined),
                              label: const Text('Daily PDF'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppEntrance(
                    delay: const Duration(milliseconds: 100),
                    child: AppPanel(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Student attendance report',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Student report',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          if (_students.isEmpty)
                            const AppEmptyStateCard(
                              icon: Icons.person_search_outlined,
                              title: 'No students',
                            )
                          else ...[
                            DropdownButtonFormField<int>(
                              initialValue: _selectedStudentId,
                              decoration: const InputDecoration(
                                labelText: 'Student',
                              ),
                              items: _students
                                  .map(
                                    (student) => DropdownMenuItem<int>(
                                      value: student.id,
                                      child: Text(
                                        '${student.name} • ${student.registrationNo}',
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedStudentId = value;
                                });
                              },
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _DatePickerTile(
                                    label: 'From',
                                    value: _formatDate(_studentFrom),
                                    onTap: _pickStudentFrom,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _DatePickerTile(
                                    label: 'To',
                                    value: _formatDate(_studentTo),
                                    onTap: _pickStudentTo,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _selectedStudentId == null
                                    ? null
                                    : _openStudentReportPreview,
                                icon: const Icon(Icons.picture_as_pdf_outlined),
                                label: const Text('Student PDF'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppEntrance(
                    delay: const Duration(milliseconds: 150),
                    child: AppPanel(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Backup',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            kIsWeb ? 'Unavailable on web' : 'Database backup',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _canUseBackup ? _exportBackup : null,
                                  icon: _isExportingBackup
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.download_outlined),
                                  label: Text(
                                    _isExportingBackup ? 'Exporting...' : 'Export DB',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _canUseBackup ? _importBackup : null,
                                  icon: _isImportingBackup
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.upload_file_outlined),
                                  label: Text(
                                    _isImportingBackup ? 'Importing...' : 'Import DB',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _loadStudents() async {
    final students = await _studentRepository.getStudents();
    if (!mounted) {
      return;
    }
    setState(() {
      _students = students;
      _selectedStudentId = students.isEmpty ? null : students.first.id;
      _isLoading = false;
    });
  }

  Future<void> _pickDailyDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dailyDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _dailyDate = _normalizeDate(picked);
      });
    }
  }

  Future<void> _pickStudentFrom() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _studentFrom,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _studentFrom = _normalizeDate(picked);
      });
    }
  }

  Future<void> _pickStudentTo() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _studentTo,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _studentTo = _normalizeDate(picked);
      });
    }
  }

  Future<void> _openDailyReportPreview() async {
    final sections = await _attendanceRepository.getDailyRoomReport(_dailyDate);
    if (!mounted) {
      return;
    }

    if (sections.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No daily attendance data found for that date.')),
      );
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ReportPreviewScreen(
          title: 'Daily Report Preview',
          fileName: 'daily-room-report-${_formatDate(_dailyDate)}.pdf',
          documentBuilder: () => _pdfService.buildDailyRoomReport(
            date: _dailyDate,
            sections: sections,
          ),
        ),
      ),
    );
  }

  Future<void> _openStudentReportPreview() async {
    final studentId = _selectedStudentId;
    if (studentId == null) {
      return;
    }

    if (_studentFrom.isAfter(_studentTo)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The start date must be before the end date.')),
      );
      return;
    }

    final student = await _studentRepository.getStudentById(studentId);
    if (!mounted || student == null) {
      return;
    }

    final report = await _attendanceRepository.getStudentPeriodReport(
      studentId: studentId,
      studentName: student.name,
      registrationNo: student.registrationNo,
      dateFrom: _studentFrom,
      dateTo: _studentTo,
    );

    if (!mounted) {
      return;
    }

    if (report == null || report.entries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No student attendance data found for that period.')),
      );
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ReportPreviewScreen(
          title: 'Student Report Preview',
          fileName: 'student-report-${student.registrationNo}-${_formatDate(_studentFrom)}-${_formatDate(_studentTo)}.pdf',
          documentBuilder: () => _pdfService.buildStudentPeriodReport(
            report: report,
          ),
        ),
      ),
    );
  }

  static DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  bool get _canUseBackup =>
      _backupService.isSupported && !_isExportingBackup && !_isImportingBackup;

  Future<void> _exportBackup() async {
    setState(() {
      _isExportingBackup = true;
    });

    try {
      final outputPath = await _backupService.exportDatabase();
      if (!mounted || outputPath == null) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Backup saved: $outputPath')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Backup failed: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isExportingBackup = false;
        });
      }
    }
  }

  Future<void> _importBackup() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Import backup'),
          content: const Text('Replace current data with the selected backup?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Import'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    setState(() {
      _isImportingBackup = true;
    });

    try {
      final importedPath = await _backupService.importDatabase();
      if (!mounted || importedPath == null) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Backup imported.')),
      );

      await Future<void>.delayed(const Duration(milliseconds: 200));

      if (!mounted) {
        return;
      }

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const AppRouter()),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Import failed: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isImportingBackup = false;
        });
      }
    }
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}

class _DatePickerTile extends StatelessWidget {
  const _DatePickerTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: AppPanel(
        shadowOffset: const Offset(4, 4),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 6),
            Text(value),
          ],
        ),
      ),
    );
  }
}
