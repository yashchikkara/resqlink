import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:hive/hive.dart';
import '../models/message_model.dart';

class BluetoothService {
  // Singleton
  BluetoothService._privateConstructor();
  static final BluetoothService shared = BluetoothService._privateConstructor();

  final StreamController<MessageModel> _messageController = StreamController<MessageModel>.broadcast();
  Stream<MessageModel> get messages => _messageController.stream;

  BluetoothConnection? _connection;
  BluetoothDevice? _connectedDevice;

  String? myId;
  late Box<MessageModel> _messageBox;

  Future<void> initService() async {
    await _initMyId();
    _messageBox = await Hive.openBox<MessageModel>('messages');
  }

  Future<void> _initMyId() async {
    final prefs = await SharedPreferences.getInstance();
    myId = prefs.getString('myId');
    if (myId == null) {
      myId = const Uuid().v4();
      await prefs.setString('myId', myId!);
    }
  }

  /// Get paired devices only
  Future<List<BluetoothDevice>> getPairedDevices() async {
    final List<BluetoothDevice> devices = await FlutterBluetoothSerial.instance.getBondedDevices();
    return devices;
  }

  Future<void> connect(BluetoothDevice device) async {
    _connectedDevice = device;
    _connection = await BluetoothConnection.toAddress(device.address);
    _connection!.input!.listen((Uint8List data) {
      final msg = utf8.decode(data);
      final message = MessageModel(
        senderId: device.address,
        message: msg,
        timestamp: DateTime.now(),
        isSentByMe: false,
      );
      _messageController.add(message);
      _messageBox.add(message);
    }).onDone(() {
      _connection = null;
      _connectedDevice = null;
    });
  }

  Future<void> sendMessage(String text) async {
    if (_connection == null) return;
    _connection!.output.add(utf8.encode(text + "\n"));
    await _connection!.output.allSent;

    final message = MessageModel(
      senderId: myId ?? 'me',
      message: text,
      timestamp: DateTime.now(),
      isSentByMe: true,
    );
    _messageController.add(message);
    _messageBox.add(message);
  }

  List<MessageModel> loadSavedMessages() => _messageBox.values.toList();

  Future<void> disconnect() async {
    await _connection?.close();
    _connection = null;
    _connectedDevice = null;
  }

  void dispose() {
    _messageController.close();
    disconnect();
  }
}
