import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/entities/class_entity.dart';
import '../../domain/entities/class_stats.dart';
import '../../domain/entities/roll_view.dart';
import '../../domain/entities/student_entity.dart';
import '../../presentation/routes/route_args.dart';

class PdfService {
  static Future<void> generateStudentPdf(
    BuildContext context, {
    required StudentDetailArgs args,
    required StudentEntity? student,
    required String hodName,
  }) async {
    final doc = pw.Document();
    final data = student ??
        StudentEntity(
          id: 0,
          classId: args.classId,
          rollNumber: args.rollNumber,
          name: '',
          fatherName: '',
          contact: '',
          address: '',
          comments: '',
          colorTag: '',
          photoPath: '',
          attendancePercentage: null,
          lastUpdated: '',
        );
    pw.ImageProvider? photo;
    if (data.photoPath.isNotEmpty) {
      final file = File(data.photoPath);
      if (await file.exists()) {
        photo = pw.MemoryImage(await file.readAsBytes());
      }
    }
    doc.addPage(
      pw.Page(
        build: (context) => _buildStudentPage(args, data, hodName, photo),
      ),
    );
    await _sharePdf(doc, 'student_${args.className}_${args.rollNumber}.pdf');
  }

  static Future<void> generateClassPdf(
    BuildContext context, {
    required ClassScreenArgs classArgs,
    required List<RollView> rolls,
    required ClassStats? stats,
    required String hodName,
  }) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        build: (context) => [
          _header('Class Report'),
          pw.Text('Class: ${classArgs.className}'),
          pw.Text('Year: ${classArgs.year}'),
          pw.Text(
            'Tutor: ${classArgs.tutorName.isEmpty ? 'Not set' : classArgs.tutorName}',
          ),
          if (stats != null)
            pw.Text(
              'R ${stats.red} | Y ${stats.yellow} | G ${stats.green} | T ${stats.total}',
            ),
          pw.SizedBox(height: 12),
          pw.Table.fromTextArray(
            headers: ['Roll', 'Name', 'Color'],
            data: rolls
                .map(
                  (roll) => [
                    roll.rollNumber.toString(),
                    roll.name.isEmpty ? '-' : roll.name,
                    roll.colorTag,
                  ],
                )
                .toList(),
          ),
          _footer('Prepared by: $hodName'),
        ],
      ),
    );
    await _sharePdf(doc, 'class_${classArgs.className}.pdf');
  }

  static Future<void> generateAllClassesSummary(
    BuildContext context,
    List<ClassEntity> classes,
    Map<int, ClassStats> statsMap,
    String hodName,
  ) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        build: (context) => [
          _header('All Classes Summary'),
          pw.Table.fromTextArray(
            headers: ['Class', 'Year', 'Tutor', 'Red', 'Yellow', 'Green', 'Total'],
            data: classes.map((c) {
              final stats = statsMap[c.id];
              return [
                c.name,
                c.year,
                c.tutorName.isEmpty ? '-' : c.tutorName,
                stats?.red.toString() ?? '0',
                stats?.yellow.toString() ?? '0',
                stats?.green.toString() ?? '0',
                stats?.total.toString() ?? '0',
              ];
            }).toList(),
          ),
          _footer('Prepared by: $hodName'),
        ],
      ),
    );
    await _sharePdf(doc, 'all_classes_summary.pdf');
  }

  static pw.Widget _buildStudentPage(
    StudentDetailArgs args,
    StudentEntity student,
    String hodName,
    pw.ImageProvider? photo,
  ) {
    final tagColor = _tagColor(student.colorTag);
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _header('Student Report'),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Class: ${args.className}'),
                  pw.Text('Year: ${args.year}'),
                  pw.Text('Roll: ${args.rollNumber}'),
                ],
              ),
            ),
            if (photo != null)
              pw.Container(
                width: 90,
                height: 90,
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey),
                ),
                child: pw.Image(photo, fit: pw.BoxFit.cover),
              ),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Text('Name: ${student.name}'),
        pw.Text('Father Name: ${student.fatherName}'),
        pw.Text('Contact: ${student.contact}'),
        pw.Text('Address: ${student.address}'),
        pw.Text('Comments: ${student.comments}'),
        pw.Row(
          children: [
            pw.Text('Color Tag: ${student.colorTag}'),
            pw.SizedBox(width: 8),
            pw.Container(width: 20, height: 10, color: tagColor),
          ],
        ),
        pw.Text('Attendance: ${student.attendancePercentage ?? ''}'),
        pw.Text('Last Updated: ${student.lastUpdated}'),
        pw.SizedBox(height: 12),
        _footer('Prepared by: $hodName'),
        pw.SizedBox(height: 16),
        pw.Text('Signature: __________________________'),
      ],
    );
  }

  static PdfColor _tagColor(String tag) {
    switch (tag.toLowerCase()) {
      case 'red':
        return PdfColors.red;
      case 'yellow':
        return PdfColors.yellow;
      case 'green':
        return PdfColors.green;
      case 'blue':
        return PdfColors.blue;
      case 'purple':
        return PdfColors.purple;
      default:
        return PdfColors.grey;
    }
  }

  static pw.Widget _header(String title) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      color: PdfColor.fromInt(0xFF006400),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Government College of Technology Sahiwal',
            style: pw.TextStyle(color: PdfColors.white, fontSize: 14),
          ),
          pw.Text(
            title,
            style: pw.TextStyle(color: PdfColors.white, fontSize: 18),
          ),
        ],
      ),
    );
  }

  static pw.Widget _footer(String label) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(height: 12),
        pw.Text('$label'),
        pw.Text('Date: ${DateTime.now().toLocal()}'),
        pw.Text('Government College of Technology Sahiwal'),
        pw.Text('Official Academic Record'),
      ],
    );
  }

  static Future<void> _sharePdf(pw.Document doc, String filename) async {
    final bytes = await doc.save();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(bytes);
    await Printing.sharePdf(bytes: bytes, filename: filename);
    await Share.shareXFiles([XFile(file.path)], text: filename);
  }
}
