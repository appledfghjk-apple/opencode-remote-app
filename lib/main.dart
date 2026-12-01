import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const RemoteControllerApp());
}

class RemoteControllerApp extends StatelessWidget {
  const RemoteControllerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OpenCode Remote',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.dark,
      ),
      home: const RemoteHomePage(),
    );
  }
}

class RemoteHomePage extends StatefulWidget {
  const RemoteHomePage({super.key});

  @override
  State<RemoteHomePage> createState() => _RemoteHomePageState();
}

class _RemoteHomePageState extends State<RemoteHomePage> {
  final TextEditingController _urlController = TextEditingController();
  final TextEditingController _commandController = TextEditingController();
  
  String _outputResult = "결과가 여기에 표시됩니다...";
  bool _isLoading = false;

  Future<void> _sendCommand() async {
    final url = _urlController.text.trim();
    final command = _commandController.text.trim();

    if (url.isEmpty || command.isEmpty) {
      setState(() {
        _outputResult = "URL과 명령어를 모두 입력해주세요.";
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _outputResult = "명령 전송 중...";
    });

    try {
      final response = await http.post(
        Uri.parse('$url/execute'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'command': command}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _outputResult = "--- STDOUT ---\n${data['stdout']}\n\n--- STDERR ---\n${data['stderr']}";
        });
      } else {
        setState(() {
          _outputResult = "서버 에러 (${response.statusCode}): ${response.body}";
        });
      }
    } catch (e) {
      setState(() {
        _outputResult = "통신 실패: $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('OpenCode Remote Controller'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _urlController,
              decoration: const InputDecoration(
                labelText: 'ngrok 서버 주소 (예: https://xxxx.ngrok-free.app)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _commandController,
              decoration: const InputDecoration(
                labelText: '실행할 명령어 (예: dir 또는 python -V)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _sendCommand,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('PC로 명령 전송 및 실행', style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 20),
            const Text(
              '실행 결과:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade700),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _outputResult,
                    style: const TextStyle(fontFamily: 'monospace'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
