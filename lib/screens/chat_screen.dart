import 'package:flutter/material.dart';
import 'dart:async';
import '../models/message_model.dart';
import '../services/bluetooth_service.dart' as myBT;
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';

class ChatScreen extends StatefulWidget {
  final String myId;
  const ChatScreen({super.key, required this.myId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final myBT.BluetoothService _bluetoothService = myBT.BluetoothService.shared;
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<MessageModel> _messages = [];
  List<BluetoothDiscoveryResult> _discoveredDevices = [];
  BluetoothDevice? _connectedDevice;
  bool _isConnected = false;
  bool _isDiscovering = false;
  bool _isConnecting = false;
  late final StreamSubscription<MessageModel> _messageSub;

  @override
  void initState() {
    super.initState();
    _initService();
  }

  Future<void> _initService() async {
    await _bluetoothService.initService();
    _messages = _bluetoothService.loadSavedMessages();

    _messageSub = _bluetoothService.messages.listen((msg) {
      setState(() => _messages.add(msg));
      _scrollToBottom();
    });
  }

  /// Scan for nearby devices
  void _startDiscovery() {
    setState(() {
      _discoveredDevices.clear();
      _isDiscovering = true;
    });

    FlutterBluetoothSerial.instance.startDiscovery().listen((result) {
      setState(() {
        if (!_discoveredDevices.any(
                (r) => r.device.address == result.device.address)) {
          _discoveredDevices.add(result);
        }
      });
    }).onDone(() {
      setState(() => _isDiscovering = false);
    });
  }

  /// Connect to a selected device
  Future<void> _connectToDevice(BluetoothDevice device) async {
    setState(() => _isConnecting = true);
    try {
      if (device.isBonded != true) {
        bool? bondedResult = await FlutterBluetoothSerial.instance
            .bondDeviceAtAddress(device.address);
        bool bonded = bondedResult ?? false;
        if (!bonded) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Pairing failed.")),
          );
          setState(() => _isConnecting = false);
          return;
        }
      }

      await _bluetoothService.connect(device);
      setState(() {
        _connectedDevice = device;
        _isConnected = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
            Text('Connected to ${device.name ?? device.address}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Connection failed.")),
      );
    } finally {
      setState(() => _isConnecting = false);
    }
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (!_isConnected || text.isEmpty) return;

    _bluetoothService.sendMessage(text);

    setState(() {
      _messages.add(MessageModel(
        senderId: widget.myId,
        message: text,
        timestamp: DateTime.now(),
        isSentByMe: true,
      ));
    });

    _controller.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _messageSub.cancel();
    _controller.dispose();
    _scrollController.dispose();
    _bluetoothService.dispose();
    super.dispose();
  }

  Widget _deviceTile(BluetoothDiscoveryResult result) {
    final device = result.device;
    return ListTile(
      title: Text(device.name ?? device.address),
      subtitle: Text(device.address),
      trailing: ElevatedButton(
        onPressed: _isConnected || _isConnecting
            ? null
            : () => _connectToDevice(device),
        child: _isConnecting
            ? const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
              strokeWidth: 2, color: Colors.white),
        )
            : Text(_isConnected && _connectedDevice == device
            ? 'Connected'
            : 'Connect'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_connectedDevice != null
            ? "Chat with ${_connectedDevice!.name ?? _connectedDevice!.address}"
            : "Bluetooth Chat"),
      ),
      body: Column(
        children: [
          // Scan button
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton.icon(
              onPressed: _isDiscovering ? null : _startDiscovery,
              icon: _isDiscovering
                  ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
                  : const Icon(Icons.search),
              label: const Text("Scan Nearby Devices"),
            ),
          ),

          Expanded(
            child: ListView(
              controller: _scrollController,
              children: [
                if (_discoveredDevices.isNotEmpty)
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text("Discovered Devices",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ..._discoveredDevices.map((r) => _deviceTile(r)),

                const Divider(),

                // Chat messages
                ..._messages.map((msg) {
                  return Align(
                    alignment: msg.isSentByMe
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                          vertical: 4, horizontal: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color:
                        msg.isSentByMe ? Colors.blue[200] : Colors.grey[300],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(msg.message),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),

          // Message input
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration:
                    const InputDecoration(hintText: "Type message..."),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
