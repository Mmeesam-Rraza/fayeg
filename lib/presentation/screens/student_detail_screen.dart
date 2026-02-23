import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/providers/data_providers.dart';
import '../../core/providers/settings_providers.dart';
import '../../core/services/pdf_service.dart';
import '../../core/utils/color_tags.dart';
import '../../core/utils/date_formatters.dart';
import '../../domain/entities/student_entity.dart';
import '../routes/app_routes.dart';
import '../routes/route_args.dart';
import '../widgets/app_scaffold.dart';
import 'camera_capture_screen.dart';

class StudentDetailScreen extends ConsumerStatefulWidget {
  final StudentDetailArgs args;

  const StudentDetailScreen({super.key, required this.args});

  @override
  ConsumerState<StudentDetailScreen> createState() =>
      _StudentDetailScreenState();
}

class _StudentDetailScreenState extends ConsumerState<StudentDetailScreen> {
  final _nameController = TextEditingController();
  final _fatherController = TextEditingController();
  final _contactController = TextEditingController();
  final _addressController = TextEditingController();
  final _commentsController = TextEditingController();
  final _attendanceController = TextEditingController();

  ColorTag _selectedTag = ColorTag.none;
  String _photoPath = '';
  bool _loading = true;
  int _studentId = 0;
  String _lastUpdated = '';
  DateTime? _pressStart;

  @override
  void initState() {
    super.initState();
    _loadStudent();
  }

  Future<void> _loadStudent() async {
    final student = await ref.read(studentProvider(
      StudentKey(widget.args.classId, widget.args.rollNumber),
    ).future);
    if (student != null) {
      _studentId = student.id;
      _nameController.text = student.name;
      _fatherController.text = student.fatherName;
      _contactController.text = student.contact;
      _addressController.text = student.address;
      _commentsController.text = student.comments;
      _attendanceController.text =
          student.attendancePercentage?.toString() ?? '';
      _selectedTag = ColorTagX.fromValue(student.colorTag);
      _photoPath = student.photoPath;
      _lastUpdated = student.lastUpdated;
    } else {
      _lastUpdated = formatDateTime(DateTime.now());
    }
    if (mounted) {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    final attendance = double.tryParse(_attendanceController.text);
    final updated = formatDateTime(DateTime.now());
    final student = StudentEntity(
      id: _studentId,
      classId: widget.args.classId,
      rollNumber: widget.args.rollNumber,
      name: _nameController.text.trim(),
      fatherName: _fatherController.text.trim(),
      contact: _contactController.text.trim(),
      address: _addressController.text.trim(),
      comments: _commentsController.text.trim(),
      colorTag: _selectedTag.value,
      photoPath: _photoPath,
      attendancePercentage: attendance,
      lastUpdated: updated,
    );
    await ref.read(studentRepositoryProvider).upsertStudent(student);
    setState(() {
      _lastUpdated = updated;
    });
    ref.invalidate(studentProvider(
      StudentKey(widget.args.classId, widget.args.rollNumber),
    ));
    ref.invalidate(rollViewsProvider(widget.args.classId));
    ref.invalidate(classStatsByIdProvider(widget.args.classId));
    ref.invalidate(classStatsProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student saved')),
      );
    }
  }

  Future<void> _capturePhoto() async {
    final path = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const CameraCaptureScreen(),
      ),
    );
    if (path == null) {
      return;
    }
    final directory = await getApplicationDocumentsDirectory();
    final newPath =
        '${directory.path}${Platform.pathSeparator}student_${widget.args.classId}_${widget.args.rollNumber}.jpg';
    final file = await File(path).copy(newPath);
    setState(() {
      _photoPath = file.path;
    });
  }

  Future<void> _deletePhoto() async {
    if (_photoPath.isEmpty) {
      return;
    }
    final file = File(_photoPath);
    if (await file.exists()) {
      await file.delete();
    }
    setState(() {
      _photoPath = '';
    });
  }

  Future<void> _callNumber(String number) async {
    final uri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
      return;
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot place a call')),
      );
    }
  }

  Future<void> _smsNumber(String number, String message) async {
    final uri = Uri(
      scheme: 'sms',
      path: number,
      queryParameters: {'body': message},
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
      return;
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot send SMS')),
      );
    }
  }

  Future<void> _whatsapp(String number, String message) async {
    final uri = Uri.parse('https://wa.me/$number?text=${Uri.encodeComponent(message)}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('WhatsApp not available')),
      );
    }
  }

  String _messageTemplate(String hodName) {
    return 'Name: ${_nameController.text}\n'
        'Roll: ${widget.args.rollNumber}\n'
        'Class: ${widget.args.className}\n'
        'Status: ${_selectedTag.value}\n'
        'Comment: ${_commentsController.text}\n'
        'Attendance: ${_attendanceController.text}\n'
        'Sent by HOD: $hodName\n'
        'Government College of Technology Sahiwal';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _fatherController.dispose();
    _contactController.dispose();
    _addressController.dispose();
    _commentsController.dispose();
    _attendanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hodName = ref.watch(hodNameProvider);
    if (_loading) {
      return const AppScaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return AppScaffold(
      actions: [
        IconButton(
          icon: const Icon(Icons.picture_as_pdf),
          onPressed: () async {
            final student = await ref.read(studentProvider(
              StudentKey(widget.args.classId, widget.args.rollNumber),
            ).future);
            await PdfService.generateStudentPdf(
              context,
              args: widget.args,
              student: student,
              hodName: hodName,
            );
          },
        ),
      ],
      body: Container(
        color: _selectedTag.shade,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: GestureDetector(
                onTap: _photoPath.isNotEmpty
                    ? () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => _PhotoPreview(path: _photoPath),
                          ),
                        );
                      }
                    : null,
                child: CircleAvatar(
                  radius: 56,
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  backgroundImage:
                      _photoPath.isEmpty ? null : FileImage(File(_photoPath)),
                  child: _photoPath.isEmpty
                      ? const Icon(Icons.person, size: 56)
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _capturePhoto,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Capture'),
                ),
                TextButton(
                  onPressed: _deletePhoto,
                  child: const Text('Delete Photo'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _field('Name', _nameController),
            _field('Father Name', _fatherController),
            _field('Contact', _contactController,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly]),
            _field('Address', _addressController, maxLines: 2),
            _field('Comments', _commentsController, maxLines: 3),
            _field('Attendance Percentage', _attendanceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                ]),
            const SizedBox(height: 16),
            Text('Color Tag', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ColorTag.values
                  .where((tag) => tag != ColorTag.none)
                  .map(
                    (tag) => ChoiceChip(
                      label: Text(tag.value),
                      selected: _selectedTag == tag,
                      selectedColor: tag.color.withOpacity(0.2),
                      onSelected: (_) {
                        setState(() {
                          _selectedTag = tag;
                        });
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),
            Text('Last Updated: $_lastUpdated'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _save,
              child: const Text('Save Student'),
            ),
            const SizedBox(height: 12),
            if (_contactController.text.isNotEmpty)
              GestureDetector(
                onTapDown: (_) => _pressStart = DateTime.now(),
                onTapCancel: () => _pressStart = null,
                onTapUp: (_) async {
                  final start = _pressStart;
                  _pressStart = null;
                  if (start == null) return;
                  final number = _contactController.text;
                  if (DateTime.now().difference(start).inSeconds < 2) {
                    await _callNumber(number);
                    return;
                  }
                  final message = _messageTemplate(hodName);
                  final action = await showModalBottomSheet<String>(
                    context: context,
                    builder: (context) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          title: const Text('Call'),
                          onTap: () => Navigator.of(context).pop('call'),
                        ),
                        ListTile(
                          title: const Text('SMS'),
                          onTap: () => Navigator.of(context).pop('sms'),
                        ),
                        ListTile(
                          title: const Text('WhatsApp'),
                          onTap: () => Navigator.of(context).pop('whatsapp'),
                        ),
                      ],
                    ),
                  );
                  if (action == 'call') {
                    await _callNumber(number);
                  } else if (action == 'sms') {
                    await _smsNumber(number, message);
                  } else if (action == 'whatsapp') {
                    await _whatsapp(number, message);
                  }
                },
                child: ListTile(
                  title: const Text('Call'),
                  subtitle: Text(_contactController.text),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

class _PhotoPreview extends StatelessWidget {
  final String path;

  const _PhotoPreview({required this.path});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Container(
        color: Colors.black,
        child: Center(
          child: Image.file(File(path)),
        ),
      ),
    );
  }
}
