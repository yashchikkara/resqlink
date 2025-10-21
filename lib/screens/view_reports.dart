import 'package:flutter/material.dart';
import 'package:resqlink2/localization/localization_service.dart';
import 'package:resqlink2/models/report_model.dart';
import 'package:resqlink2/screens/report_card.dart';
import 'package:resqlink2/services/storage_service.dart';

class ViewReportsScreen extends StatefulWidget {
  final Function(double lat, double lng) onReportSelected;

  const ViewReportsScreen({super.key, required this.onReportSelected});

  @override
  State<ViewReportsScreen> createState() => _ViewReportsScreenState();
}

class _ViewReportsScreenState extends State<ViewReportsScreen> {
  List<ReportModel> _reports = [];

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    try {
      final reports = StorageService.getAllReports();
      if (mounted) {
        setState(() {
          _reports = reports;
        });
      }
    } catch (e) {
      print('Error loading reports: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizer = LocalizationService.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizer.translate('view_reports')),
      ),
      body: _reports.isEmpty
          ? Center(child: Text(localizer.translate('no_reports')))
          : ListView.builder(
        itemCount: _reports.length,
        itemBuilder: (context, index) {
          final report = _reports[index];
          return GestureDetector(
            onTap: () {
              widget.onReportSelected(report.latitude, report.longitude);
              Navigator.pop(context);
            },
            child: ReportCard(report: report),
          );
        },
      ),
    );
  }
}
