// lib/screens/home.dart
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:latlong2/latlong.dart';
import 'package:share_plus/share_plus.dart';
import '../constants/enum.dart';
import '../models/report_model.dart';
import '../models/social_post_model.dart';
import '../services/social_service.dart';
import '../services/sos_service.dart';
import 'role_selection.dart';
import 'bluetooth_chat_screen.dart';
import 'report_form.dart';

class HomeScreen extends StatefulWidget {
  final UserType userType;
  final void Function(Locale) setLocale;

  const HomeScreen({super.key, required this.userType, required this.setLocale});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LatLng _hardcodedLocation = const LatLng(12.8241, 80.0447); // SRM KTR
  bool _isSendingSOS = false;
  late final MapController _mapController;
  double _locationMarkerSize = 40.0;

  // Filters
  HazardType? _filterHazard;
  int? _filterSeverity;
  String? _filterConfidence;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }

  // ===== SOS & share functions =====
  Future<void> _sendSOS() async {
    setState(() {
      _isSendingSOS = true;
      _locationMarkerSize += 8; // Marker grows
    });

    try {
      await SOSService().sendEmergencyAlert(
        location: _hardcodedLocation,
        userType: widget.userType,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('🚨 SOS sent successfully!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error sending SOS: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSendingSOS = false);
    }
  }

  Future<void> _shareReport() async {
    String? description = await showDialog<String>(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          title: const Text("Name your emergency"),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: "Enter emergency name"),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () => Navigator.pop(context,
                  controller.text.trim().isEmpty ? null : controller.text.trim()),
              child: const Text("Share"),
            ),
          ],
        );
      },
    );

    if (description == null) return;

    final newPost = SocialPostModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      platform: "offline",
      content: description,
      timestamp: DateTime.now(),
      userType: widget.userType,
    );
    await SocialService.savePost(newPost);

    await Share.share("${newPost.content}\n📱 Shared via ResQLink App", subject: "Emergency Alert");

    newPost.posted = true;
    await SocialService.savePost(newPost);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("📤 Report shared successfully!"), backgroundColor: Colors.purple),
      );
    }
  }

  void _openBluetoothChat() {
    // Removed const to allow full rebuild and display of Scan button
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ChatScreen(myId: 'test_user')),
    );
  }

  void _openReportForm() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ReportFormScreen()),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: "ResQLink",
      applicationVersion: "1.0.0",
      applicationIcon: const Icon(Icons.sos, color: Colors.red, size: 40),
      children: const [
        Padding(
          padding: EdgeInsets.only(top: 16),
          child: Text(
            "ResQLink is an offline-first safety app.\n\n"
                "• Send SOS alerts when in danger 🚨\n"
                "• Report hazards and emergencies 📝\n"
                "• Share reports offline & online 📤\n"
                "• Communicate via Bluetooth when no internet is available 📡\n\n"
                "Stay safe, stay connected – even without a network.\n"
                "ResQLink is an independent solution developed by PseudoCoders.\n"
                "It supports collaboration with INCOIS, MoES early warning systems.\n\n"
                "Note: ResQLink is not an official app of INCOIS/MoES.",
            style: TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildFloatingButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.userType == UserType.victim)
          FloatingActionButton(
            heroTag: 'sos_fab',
            backgroundColor: Colors.red,
            onPressed: _isSendingSOS ? null : _sendSOS,
            tooltip: 'Send SOS',
            child: _isSendingSOS
                ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                : const Icon(Icons.sos, size: 28),
          ),
        const SizedBox(height: 16),
        if (widget.userType == UserType.victim)
          FloatingActionButton(
            heroTag: 'report_issue_fab',
            backgroundColor: Colors.blue,
            onPressed: _openReportForm,
            tooltip: 'Report Issue',
            child: const Icon(Icons.report_problem, size: 24),
          ),
        const SizedBox(height: 16),
        if (widget.userType != UserType.admin)
          FloatingActionButton(
            heroTag: 'offline_msg_fab',
            backgroundColor: Colors.green,
            onPressed: _openBluetoothChat,
            tooltip: 'Offline Messaging',
            child: const Icon(Icons.bluetooth, size: 24),
          ),
        const SizedBox(height: 16),
        if (widget.userType == UserType.victim)
          FloatingActionButton(
            heroTag: 'share_report_fab',
            backgroundColor: Colors.purple,
            onPressed: _shareReport,
            tooltip: 'Share Report',
            child: const Icon(Icons.share, size: 24),
          ),
      ],
    );
  }

  // ===== Merge reports helper =====
  List<ReportModel> _mergeReports(List<ReportModel> reports) {
    final List<ReportModel> mergedReports = [];
    final visited = <String>{};

    for (var r in reports) {
      if (visited.contains(r.id)) continue;

      final nearby = reports.where((other) {
        if (r.id == other.id) return false;
        final dLat = (r.latitude - other.latitude).abs();
        final dLng = (r.longitude - other.longitude).abs();
        return dLat < 0.01 && dLng < 0.01 && r.hazardType == other.hazardType;
      }).toList();

      if (nearby.isNotEmpty) r.mergeWith(nearby);
      mergedReports.add(r);

      visited.add(r.id);
      visited.addAll(nearby.map((e) => e.id));
    }

    return mergedReports;
  }

  List<Marker> _buildMarkers(List<ReportModel> reports) {
    final mergedReports = _mergeReports(reports);

    final filteredReports = mergedReports.where((r) {
      if (_filterHazard != null && r.hazardType != _filterHazard) return false;
      if (_filterSeverity != null && r.severity != _filterSeverity) return false;
      if (_filterConfidence != null) {
        if (_filterConfidence == "< 50%" && r.confidenceScore >= 0.5) return false;
        if (_filterConfidence == "≥ 50%" && r.confidenceScore < 0.5) return false;
      }
      return true;
    }).toList();

    final markers = filteredReports.map((report) {
      double size = 40 + (report.severity * 5) + (report.confidenceScore * 20);
      Color color = report.confidenceScore >= 0.5 ? Colors.green : Colors.red;

      return Marker(
        width: size,
        height: size,
        point: LatLng(report.latitude, report.longitude),
        child: Column(
          children: [
            Icon(Icons.location_on, color: color, size: size * 0.8),
            if (report.mediaUrl != null && report.mediaUrl!.isNotEmpty)
              const Icon(Icons.image, size: 12, color: Colors.orange),
          ],
        ),
      );
    }).toList();

    // Add victim location
    if (widget.userType == UserType.victim) {
      markers.add(
        Marker(
          width: _locationMarkerSize,
          height: _locationMarkerSize,
          point: _hardcodedLocation,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            width: _locationMarkerSize,
            height: _locationMarkerSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.blue.withOpacity(0.3),
              border: Border.all(color: Colors.blue, width: 3),
            ),
            child: Center(
              child: Icon(Icons.my_location, color: Colors.blue, size: _locationMarkerSize * 0.4),
            ),
          ),
        ),
      );
    }

    return markers;
  }

  Widget _buildConfidenceLegend() {
    return Positioned(
      top: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Row(children: [Icon(Icons.circle, color: Colors.green, size: 14), SizedBox(width: 4), Text("≥ 50%")]),
            SizedBox(height: 4),
            Row(children: [Icon(Icons.circle, color: Colors.red, size: 14), SizedBox(width: 4), Text("< 50%")]),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          DropdownButton<HazardType>(
            value: _filterHazard,
            hint: const Text("Hazard"),
            items: [null, ...HazardType.values].map((h) {
              return DropdownMenuItem(value: h, child: Text(h == null ? "All" : h.name.toUpperCase()));
            }).toList(),
            onChanged: (v) => setState(() => _filterHazard = v),
          ),
          const SizedBox(width: 8),
          DropdownButton<int>(
            value: _filterSeverity,
            hint: const Text("Severity"),
            items: [null, 1, 2, 3].map((s) {
              return DropdownMenuItem(
                value: s,
                child: Text(s == null ? "All" : s == 1 ? "Low" : s == 2 ? "Medium" : "High"),
              );
            }).toList(),
            onChanged: (v) => setState(() => _filterSeverity = v),
          ),
          const SizedBox(width: 8),
          DropdownButton<String>(
            value: _filterConfidence,
            hint: const Text("Confidence"),
            items: [null, "< 50%", "≥ 50%"].map((level) {
              return DropdownMenuItem(value: level, child: Text(level ?? "All"));
            }).toList(),
            onChanged: (v) => setState(() => _filterConfidence = v),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () => setState(() {
              _filterHazard = null;
              _filterSeverity = null;
              _filterConfidence = null;
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminReportPanel() {
    final reportsBox = Hive.box<ReportModel>('reports');
    final pendingReports = reportsBox.values.where((r) => r.status == ReportStatus.pending).toList();
    final mergedReports = _mergeReports(pendingReports);

    if (mergedReports.isEmpty) return const Center(child: Text("No pending reports"));

    return ListView.builder(
      itemCount: mergedReports.length,
      itemBuilder: (context, index) {
        final report = mergedReports[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: ListTile(
            title: Text(report.description),
            subtitle: Text(
                "User: ${report.userPhone}\nHazard: ${report.hazardType.name.toUpperCase()}\nSeverity: ${report.severity}\nConfidence: ${(report.confidenceScore * 100).toStringAsFixed(0)}%\n${report.mediaUrl != null && report.mediaUrl!.isNotEmpty ? '📷 Image attached' : ''}"
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.check, color: Colors.green),
                  onPressed: () async {
                    report.status = ReportStatus.accepted;
                    await report.save();
                    setState(() {});
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  onPressed: () async {
                    report.status = ReportStatus.rejected;
                    await report.save();
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final reportsBox = Hive.box<ReportModel>('reports');

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.userType.name.toUpperCase()} Dashboard'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => RoleSelectionScreen(setLocale: widget.setLocale)));
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: "About ResQLink",
            onPressed: _showAboutDialog,
          ),
        ],
      ),
      body: widget.userType == UserType.admin
          ? Column(
        children: [_buildFilterBar(), Expanded(child: _buildAdminReportPanel())],
      )
          : ValueListenableBuilder(
        valueListenable: reportsBox.listenable(),
        builder: (context, Box<ReportModel> box, _) {
          final reports = box.values.toList();
          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(initialCenter: _hardcodedLocation, initialZoom: 16),
                children: [
                  TileLayer(urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png"),
                  MarkerLayer(markers: _buildMarkers(reports)),
                ],
              ),
              _buildConfidenceLegend(),
            ],
          );
        },
      ),
      floatingActionButton: widget.userType == UserType.admin
          ? FloatingActionButton(
        heroTag: 'admin_reports_fab',
        backgroundColor: Colors.orange,
        tooltip: 'View All Reports',
        child: const Icon(Icons.list),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminAllReportsScreen()),
          );
        },
      )
          : _buildFloatingButtons(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

// ============ Admin All Reports Screen ============

class AdminAllReportsScreen extends StatefulWidget {
  const AdminAllReportsScreen({super.key});

  @override
  State<AdminAllReportsScreen> createState() => _AdminAllReportsScreenState();
}

class _AdminAllReportsScreenState extends State<AdminAllReportsScreen> {
  String? _confidenceFilter; // null = all, "<50%" , "≥50%"

  @override
  Widget build(BuildContext context) {
    final reportsBox = Hive.box<ReportModel>('reports');
    final allReports = reportsBox.values
        .where((r) => r.status == ReportStatus.accepted || r.status == ReportStatus.rejected)
        .toList();

    final filteredReports = allReports.where((r) {
      if (_confidenceFilter == "<50%" && r.confidenceScore >= 0.5) return false;
      if (_confidenceFilter == "≥50%" && r.confidenceScore < 0.5) return false;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("All Admin Reports"),
        actions: [
          DropdownButton<String>(
            value: _confidenceFilter,
            hint: const Text("Confidence", style: TextStyle(color: Colors.white)),
            dropdownColor: Colors.blueGrey[50],
            items: [null, "<50%", "≥50%"].map((level) {
              return DropdownMenuItem(value: level, child: Text(level ?? "All"));
            }).toList(),
            onChanged: (v) => setState(() => _confidenceFilter = v),
          ),
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () => setState(() => _confidenceFilter = null),
          )
        ],
      ),
      body: filteredReports.isEmpty
          ? const Center(child: Text("No reports found"))
          : ListView.builder(
        itemCount: filteredReports.length,
        itemBuilder: (context, index) {
          final report = filteredReports[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            child: ListTile(
              title: Text(report.description),
              subtitle: Text(
                "User: ${report.userPhone}\n"
                    "Hazard: ${report.hazardType.name.toUpperCase()}\n"
                    "Severity: ${report.severity}\n"
                    "Confidence: ${(report.confidenceScore * 100).toStringAsFixed(0)}%\n"
                    "Status: ${report.status.name.toUpperCase()}",
              ),
            ),
          );
        },
      ),
    );
  }
}
