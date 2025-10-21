// lib/screens/bluetooth_chat_screen.dart
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';

class ChatScreen extends StatefulWidget {
  final String myId;
  const ChatScreen({super.key, required this.myId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  List<BluetoothDevice> _devices = [];
  BluetoothDevice? _selectedDevice;
  BluetoothConnection? _connection;
  bool _isConnected = false;
  final TextEditingController _controller = TextEditingController();
  List<String> _messages = [];

  @override
  void initState() {
    super.initState();
    _getPairedDevices();
  }

  Future<void> _getPairedDevices() async {
    try {
      _devices = await FlutterBluetoothSerial.instance.getBondedDevices();
      setState(() {});
    } catch (e) {
      debugPrint("Error getting paired devices: $e");
    }
  }

  Future<void> _connect() async {
    if (_selectedDevice == null) return;
    try {
      _connection = await BluetoothConnection.toAddress(_selectedDevice!.address);
      setState(() => _isConnected = true);

      _connection!.input?.listen((data) {
        final text = String.fromCharCodes(data).trim();
        setState(() => _messages.add("Friend: $text"));
      }).onDone(() {
        setState(() => _isConnected = false);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Connected to ${_selectedDevice!.name ?? _selectedDevice!.address}")),
      );
    } catch (e) {
      debugPrint("Failed to connect: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to connect. Make sure the device is paired.")),
      );
    }
  }

  void _sendMessage() {
    if (!_isConnected || _controller.text.isEmpty) return;
    final text = _controller.text.trim();
    _connection?.output.add(Uint8List.fromList(text.codeUnits));
    setState(() => _messages.add("Me: $text"));
    _controller.clear();
  }

  @override
  void dispose() {
    _connection?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Bluetooth Chat")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButton<BluetoothDevice>(
                    hint: const Text("Select Device"),
                    value: _selectedDevice,
                    isExpanded: true,
                    items: _devices.map(
                          (d) => DropdownMenuItem(
                        value: d,
                        child: Text(d.name ?? d.address),
                      ),
                    ).toList(),
                    onChanged: (d) => setState(() => _selectedDevice = d),
                  ),
                ),
                ElevatedButton(
                  onPressed: _selectedDevice == null || _isConnected ? null : _connect,
                  child: Text(_isConnected ? "Connected" : "Connect"),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              reverse: true,
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[_messages.length - 1 - index];
                final isMe = msg.startsWith("Me:");
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.blue[200] : Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(msg),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(hintText: "Type a message..."),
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
