import 'dart:io';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../core/calculations/germination_calculator.dart';
import '../core/constants/strings.dart';
import '../core/utils/date_utils.dart';
import '../data/model/experiment.dart';
import '../data/model/observation.dart';

class _ReportPhoto {
  const _ReportPhoto({required this.day, required this.image});

  final int day;
  final pw.MemoryImage image;
}

class ReportPdfService {
  static const _green = PdfColor.fromInt(0xFF2E6B3F);
  static const _lightGreen = PdfColor.fromInt(0xFFE6F0E8);

  String fileName(Experiment experiment) {
    final name = experiment.displayName.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
    return 'seedlab_${name}_${AppDateUtils.toKey(experiment.startDate)}.pdf';
  }

  Future<void> share(Uint8List bytes, String filename) {
    return Printing.sharePdf(bytes: bytes, filename: filename);
  }

  Future<Uint8List> build({
    required Experiment experiment,
    required List<Observation> observations,
    required bool includePhotos,
    required bool includeChart,
    void Function(double progress)? onProgress,
  }) async {
    onProgress?.call(0.05);

    final sorted = [...observations]..sort((a, b) => a.date.compareTo(b.date));
    final counts = sorted
        .map((o) => ObservationCount(
      dayNumber:
      GerminationCalculator.dayNumber(experiment.startDate, o.date),
      newGerminated: o.newGerminated,
      failed: o.failed,
    ))
        .toList();
    final result = GerminationCalculator.calculate(
      sampleSize: experiment.sampleSize,
      observations: counts,
    );

    final photos = <_ReportPhoto>[];
    if (includePhotos) {
      final total = sorted.fold<int>(0, (sum, o) => sum + o.photos.length);
      var done = 0;
      for (var i = 0; i < sorted.length; i++) {
        for (final photo in sorted[i].photos) {
          try {
            final file = File(photo.localPath);
            if (await file.exists()) {
              final bytes = await file.readAsBytes();
              photos.add(_ReportPhoto(
                day: counts[i].dayNumber,
                image: pw.MemoryImage(bytes),
              ));
            }
          } catch (_) {}
          done++;
          onProgress?.call(0.1 + 0.6 * (done / (total == 0 ? 1 : total)));
        }
      }
    }

    onProgress?.call(0.75);

    final doc = pw.Document(
      title: 'SeedLab report - ${experiment.displayName}',
      author: 'SeedLab Notebook',
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'SeedLab Notebook - page ${context.pageNumber} of ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ),
        build: (context) => [
          _header(experiment),
          pw.SizedBox(height: 16),
          _heading('Batch details'),
          _table([
            ['Plant', experiment.displayName],
            ['Got', '${experiment.acquiredType.label} on ${AppDateUtils.format(experiment.acquiredDate)}'],
            ['Kept in', experiment.storageCondition.label],
          ]),
          pw.SizedBox(height: 14),
          _heading('Test setup'),
          _table([
            ['Sample size', '${experiment.sampleSize} seeds'],
            ['Medium', experiment.medium.label],
            ['Temperature', '${experiment.temperatureC.toStringAsFixed(1)} C'],
            ['Start date', AppDateUtils.format(experiment.startDate)],
            ['Status', experiment.status.label],
            if (experiment.notes.isNotEmpty) ['Notes', experiment.notes],
          ]),
          pw.SizedBox(height: 14),
          _heading('Results'),
          _table([
            ['Germination', '${result.germinationPercent.toStringAsFixed(1)}%'],
            [
              'Average days',
              result.meanGerminationDays == null
                  ? AppStrings.notAvailable
                  : '${result.meanGerminationDays!.toStringAsFixed(1)} days',
            ],
            ['Germinated', '${result.totalGerminated}'],
            ['Failed', '${result.totalFailed}'],
            ['Seeds left', '${result.seedsLeft}'],
          ]),
          pw.SizedBox(height: 14),
          _heading('Observations'),
          _observationTable(sorted, counts),
          if (includeChart) ...[
            pw.SizedBox(height: 14),
            _heading('Germination over time'),
            _chart(experiment, counts),
          ],
          if (includePhotos && photos.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            _heading('Photos'),
            pw.Wrap(
              spacing: 8,
              runSpacing: 8,
              children: photos
                  .map(
                    (p) => pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Container(
                      width: 150,
                      height: 150,
                      child: pw.Image(p.image, fit: pw.BoxFit.cover),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text('Day ${p.day}',
                        style: const pw.TextStyle(fontSize: 9)),
                  ],
                ),
              )
                  .toList(),
            ),
          ],
          pw.SizedBox(height: 18),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: const pw.BoxDecoration(color: _lightGreen),
            child: pw.Text(
              AppStrings.resultsNotice,
              style: const pw.TextStyle(fontSize: 10),
            ),
          ),
        ],
      ),
    );

    onProgress?.call(0.9);
    final bytes = await doc.save();
    onProgress?.call(1);
    return bytes;
  }

  pw.Widget _header(Experiment experiment) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: const pw.BoxDecoration(color: _green),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'SeedLab Notebook',
            style: const pw.TextStyle(color: PdfColors.white, fontSize: 11),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            experiment.displayName,
            style: pw.TextStyle(
              color: PdfColors.white,
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _heading(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 13,
          color: _green,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  pw.Widget _cell(String text, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  pw.Widget _table(List<List<String>> rows) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      columnWidths: const {
        0: pw.FlexColumnWidth(1),
        1: pw.FlexColumnWidth(2),
      },
      children: rows
          .map(
            (r) => pw.TableRow(
          children: [_cell(r[0], bold: true), _cell(r[1])],
        ),
      )
          .toList(),
    );
  }

  pw.Widget _observationTable(
      List<Observation> observations,
      List<ObservationCount> counts,
      ) {
    if (observations.isEmpty) {
      return pw.Text('No observations recorded.',
          style: const pw.TextStyle(fontSize: 10));
    }
    final rows = <pw.TableRow>[
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: _lightGreen),
        children: [
          _cell('Day', bold: true),
          _cell('Date', bold: true),
          _cell('New germinated', bold: true),
          _cell('Failed', bold: true),
          _cell('Note', bold: true),
        ],
      ),
    ];
    for (var i = 0; i < observations.length; i++) {
      final o = observations[i];
      rows.add(
        pw.TableRow(
          children: [
            _cell('${counts[i].dayNumber}'),
            _cell(AppDateUtils.format(o.date)),
            _cell('${o.newGerminated}'),
            _cell('${o.failed}'),
            _cell(o.note.isEmpty ? '-' : o.note),
          ],
        ),
      );
    }
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      columnWidths: const {
        0: pw.FlexColumnWidth(0.6),
        1: pw.FlexColumnWidth(1.3),
        2: pw.FlexColumnWidth(1.2),
        3: pw.FlexColumnWidth(0.8),
        4: pw.FlexColumnWidth(2),
      },
      children: rows,
    );
  }

  pw.Widget _chart(Experiment experiment, List<ObservationCount> counts) {
    final totals = GerminationCalculator.runningTotals(counts);
    if (totals.isEmpty) {
      return pw.Text('No data yet.', style: const pw.TextStyle(fontSize: 10));
    }

    final points = <pw.PointChartValue>[];
    if (totals.first.day != 0) points.add(const pw.PointChartValue(0, 0));
    for (final t in totals) {
      points.add(pw.PointChartValue(t.day.toDouble(), t.totalGerminated.toDouble()));
    }

    final maxDay = totals.last.day < 1 ? 1 : totals.last.day;
    final xStep = (maxDay / 6).ceil();
    final xs = <double>[];
    for (var x = 0; x < maxDay; x += xStep) {
      xs.add(x.toDouble());
    }
    xs.add(maxDay.toDouble());

    final sample = experiment.sampleSize < 1 ? 1 : experiment.sampleSize;
    final yStep = (sample / 5).ceil();
    final ys = <double>[];
    for (var y = 0; y < sample; y += yStep) {
      ys.add(y.toDouble());
    }
    ys.add(sample.toDouble());

    return pw.SizedBox(
      height: 200,
      child: pw.Chart(
        grid: pw.CartesianGrid(
          xAxis: pw.FixedAxis(xs, format: (v) => v.toInt().toString()),
          yAxis: pw.FixedAxis(ys, format: (v) => v.toInt().toString()),
        ),
        datasets: [
          pw.LineDataSet(
            data: points,
            color: _green,
            drawPoints: true,
          ),
        ],
      ),
    );
  }
}