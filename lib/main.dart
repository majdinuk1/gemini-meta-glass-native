import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_meta_wearables_dat/flutter_meta_wearables_dat.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  WakelockPlus.enable();
  runApp(const GeminiMetaApp());
}

class GeminiMetaApp extends StatelessWidget {
  const GeminiMetaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gemini Meta Native',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.blueAccent,
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const MainNavigator(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  @override
  void initState() {
    super.initState();
    _initMetaSDK();
  }

  Future<void> _initMetaSDK() async {
    try {
      await MetaWearablesDat.initialize();
      print("Meta SDK Initialized");
    } catch (e) {
      print("Meta SDK Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.glasses, size: 100, color: Colors.blueAccent),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MetaGlassScreen())),
              icon: const Icon(Icons.cast_connected),
              label: const Text("Connect Meta Glasses"),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(20)),
            ),
          ],
        ),
      ),
    );
  }
}

class MetaGlassScreen extends StatefulWidget {
  const MetaGlassScreen({super.key});

  @override
  State<MetaGlassScreen> createState() => _MetaGlassScreenState();
}

class _MetaGlassScreenState extends State<MetaGlassScreen> {
  String _status = "Disconnected";
  bool _isStreaming = false;
  int? _textureId;
  WearableDevice? _connectedDevice;
  final List<Map<String, String>> _messages = [];
  late GenerativeModel _model;
  final String _apiKey = "AIzaSyCcKAT53P6Tqb_Il6KqUv0WgE-5-uLjIro";

  @override
  void initState() {
    super.initState();
    _model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _apiKey);
    _connectToGlasses();
  }

  Future<void> _connectToGlasses() async {
    setState(() => _status = "Requesting Permissions...");
    await [Permission.bluetoothScan, Permission.bluetoothConnect, Permission.location, Permission.camera, Permission.microphone].request();

    try {
      setState(() => _status = "Searching for Glasses...");
      final device = await MetaWearablesDat.register();
      setState(() {
        _connectedDevice = device;
        _status = "Connected to ${device.name}";
      });
      _startStream();
    } catch (e) {
      setState(() => _status = "Connection Failed: $e");
    }
  }

  Future<void> _startStream() async {
    if (_connectedDevice == null) return;
    try {
      final textureId = await MetaWearablesDat.startStreamSession(_connectedDevice!.uuid);
      setState(() {
        _textureId = textureId;
        _isStreaming = true;
      });
    } catch (e) {
      setState(() => _status = "Stream Error: $e");
    }
  }

  Future<void> _captureAndAsk() async {
    if (_connectedDevice == null) return;
    setState(() => _status = "Gemini is looking...");
    try {
      final imageBytes = await MetaWearablesDat.capturePhoto(_connectedDevice!.uuid);
      final prompt = "What do you see through my glasses? Describe it concisely.";
      
      setState(() => _messages.add({"role": "user", "text": "Look and Tell triggered"}));

      final content = [
        Content.multi([
          TextPart(prompt),
          DataPart('image/jpeg', imageBytes),
        ])
      ];

      final response = await _model.generateContent(content);
      setState(() {
        _messages.add({"role": "bot", "text": response.text ?? "I can't see clearly."});
        _status = "Connected";
      });
      
      // Send text to glasses display
      await MetaWearablesDat.sendNotification(
        _connectedDevice!.uuid, 
        title: "Gemini", 
        message: response.text ?? ""
      );

    } catch (e) {
      setState(() => _status = "Capture Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_status, style: const TextStyle(fontSize: 14))),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: _isStreaming && _textureId != null
                ? Container(
                    margin: const EdgeInsets.all(10),
                    decoration: BoxDecoration(border: Border.all(color: Colors.blueAccent)),
                    child: Texture(textureId: _textureId!),
                  )
                : const Center(child: Text("Waiting for POV Stream...")),
          ),
          Expanded(
            flex: 3,
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _messages.length,
              itemBuilder: (context, i) {
                final m = _messages[i];
                return Align(
                  alignment: m['role'] == 'user' ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    decoration: BoxDecoration(
                      color: m['role'] == 'user' ? Colors.blueAccent : Colors.white10,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(m['text'] ?? ""),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.large(
        onPressed: _captureAndAsk,
        backgroundColor: Colors.blueAccent,
        child: const Icon(Icons.remove_red_eye),
      ),
    );
  }
}
