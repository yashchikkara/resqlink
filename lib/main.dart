import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:resqlink2/services/storage_service.dart';
import 'package:resqlink2/screens/role_selection.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await StorageService.init(); // Must be called AFTER Hive.initFlutter()

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    initBluetooth();
  }

  /// Initialize Bluetooth and request enabling if disabled
  Future<void> initBluetooth() async {
    try {
      bool isEnabled = await FlutterBluetoothSerial.instance.isEnabled ?? false;

      if (!isEnabled) {
        bool requested = (await FlutterBluetoothSerial.instance.isEnabled) ?? false;
        if (!requested) {
          print("Bluetooth not enabled. Some features may not work.");
        }
      }

      // Optional: print paired devices
      List<BluetoothDevice> devices = await FlutterBluetoothSerial.instance.getBondedDevices();
      for (var device in devices) {
        print('Paired device: ${device.name} (${device.address})');
      }
    } catch (e) {
      print("Error initializing Bluetooth: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ResQlink 2',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: RoleSelectionScreen(
        setLocale: (locale) {},
      ),
    );
  }
}
