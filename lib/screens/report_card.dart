// lib/screens/report_card.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:resqlink2/constants/enum.dart';
import 'package:resqlink2/models/report_model.dart';

class ReportCard extends StatelessWidget {
  final ReportModel report;
  final VoidCallback? onAccept;
  final VoidCallback? onComplete;

  const ReportCard({
    super.key,
    required this.report,
    this.onAccept,
    this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    // Optional: color based on confidence
    Color confidenceColor;
    if (report.confidenceScore >= 0.75) {
      confidenceColor = Colors.green;
    } else if (report.confidenceScore >= 0.4) {
      confidenceColor = Colors.orange;
    } else {
      confidenceColor = Colors.red;
    }

    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              report.description,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text('Location: ${report.latitude.toStringAsFixed(4)}, '
                '${report.longitude.toStringAsFixed(4)}'),
            Text('Reported by: ${report.userPhone}'),
            Text('Status: ${report.status.name.toUpperCase()}'),
            Text('Time: ${DateFormat.yMd().add_jm().format(report.timestamp)}'),
            const SizedBox(height: 4),
            // Confidence display
            Row(
              children: [
                const Text('Confidence: '),
                Text(
                  '${(report.confidenceScore * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: confidenceColor,
                  ),
                ),
              ],
            ),
            if (onAccept != null || onComplete != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  if (onAccept != null && report.status == ReportStatus.pending)
                    ElevatedButton(
                      onPressed: onAccept,
                      child: const Text('Accept'),
                    ),
                  if (onComplete != null && report.status == ReportStatus.accepted)
                    ElevatedButton(
                      onPressed: onComplete,
                      child: const Text('Complete'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
