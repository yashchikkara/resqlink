// lib/screens/map_offline.dart
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../models/report_model.dart';
import 'package:hive/hive.dart';

class MapOfflineScreen extends StatefulWidget {
  const MapOfflineScreen({super.key});

  @override
  State<MapOfflineScreen> createState() => _MapOfflineScreenState();
}

class _MapOfflineScreenState extends State<MapOfflineScreen> {
  final MapController mapController = MapController();
  LatLng? userLocation;
  List<ReportModel> reports = [];

  @override
  void initState() {
    super.initState();
    _loadReports();
    _getUserLocation();
  }

  void _loadReports() {
    var box = Hive.box<ReportModel>('reports');
    setState(() {
      reports = box.values.toList();
    });
  }

  Future<void> _getUserLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    setState(() {
      userLocation = LatLng(position.latitude, position.longitude);
    });

    mapController.move(userLocation!, 15.0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Offline Map')),
      body: FlutterMap(
        mapController: mapController,
        options: MapOptions(
          initialCenter: userLocation ?? LatLng(19.0760, 72.8777),
          initialZoom: 13.0,
          maxZoom: 19,
          minZoom: 3,
        ),
        children: [
          TileLayer(
            urlTemplate: 'assets/tiles/{z}/{x}/{y}.png',
            tileProvider: AssetTileProvider(),
            maxZoom: 19,
          ),
          MarkerLayer(
            markers: [
              if (userLocation != null)
                Marker(
                  point: userLocation!,
                  width: 50,
                  height: 50,
                  child: const Icon(
                    Icons.my_location,
                    color: Colors.blue,
                    size: 40,
                  ),
                ),
              ...reports.map((r) => Marker(
                point: LatLng(r.latitude, r.longitude),
                width: 50,
                height: 50,
                child: const Icon(
                  Icons.location_on,
                  color: Colors.red,
                  size: 40,
                ),
              )),
            ],
          ),
        ],
      ),
    );
  }
}
