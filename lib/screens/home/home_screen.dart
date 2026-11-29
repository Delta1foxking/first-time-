import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _chatController = TextEditingController();
  List<Map<String, String>> messages = [];
  String _groqKey = "";

  @override
  void initState() {
    super.initState();
    _loadKey();
  }

  Future<void> _loadKey() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _groqKey = prefs.getString('groq_key') ?? "";
    });
  }

  Future<void> _saveKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('groq_key', key);
    setState(() {
      _groqKey = key;
    });
  }

  Future<void> _sendMessage() async {
    String text = _chatController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      messages.add({"role": "user", "text": text});
      _chatController.clear();
    });
    if (_groqKey.isEmpty) {
      setState(() {
        messages.add({"role": "jarvis", "text": "Tap + and enter your Groq key first to chat with me!"});
      });
      return;
    }
    try {
      final res = await http.post(
        Uri.parse("https://api.groq.com/openai/v1/chat/completions"),
        headers: {
          "Authorization": "Bearer $_groqKey",
          "Content-Type": "application/json"
        },
        body: jsonEncode({
          "model": "openai/gpt-oss-120b",
          "messages": [
            {
              "role": "system",
              "content": "You are Children's JARVIS, a kind, safe, fun assistant for kids. Explain simply, never give harmful content."
            },
            {"role": "user", "content": text}
          ]
        }),
      );
      final data = jsonDecode(res.body);
      String reply = data["choices"][0]["message"]["content"];
      setState(() {
        messages.add({"role": "jarvis", "text": reply});
      });
    } catch (e) {
      setState(() {
        messages.add({"role": "jarvis", "text": "Oops! Check your key or internet. Error: $e"});
      });
    }
  }

  void _showPlusMenu() {
    TextEditingController keyCtrl = TextEditingController(text: _groqKey);
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0A0A1A),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Groq API Key", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 10),
            const Text("Your key is saved ONLY inside your app, NOT in GitHub code.", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 10),
            TextField(
              controller: keyCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Paste gsk_... here",
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                _saveKey(keyCtrl.text.trim());
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
              child: const Text("Save Key"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050510),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A1A),
        title: Row(
          children: const [
            CircleAvatar(backgroundColor: Colors.cyan, child: Icon(Icons.smart_toy, color: Colors.black)),
            SizedBox(width: 10),
            Text("Children's JARVIS", style: TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          Chip(
            label: Text(_groqKey.isEmpty ? "NO KEY" : "GROQ READY", style: const TextStyle(color: Colors.white)),
            backgroundColor: _groqKey.isEmpty ? Colors.red : Colors.green,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: messages.length,
              itemBuilder: (c, i) {
                bool isUser = messages[i]["role"] == "user";
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.cyan : Colors.white10,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(messages[i]["text"]!, style: TextStyle(color: isUser ? Colors.black : Colors.white)),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                IconButton(icon: const Icon(Icons.add_circle, color: Colors.cyan, size: 36), onPressed: _showPlusMenu),
                Expanded(
                  child: TextField(
                    controller: _chatController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Ask JARVIS anything...",
                      hintStyle: const TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: Colors.white10,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                  ),
                ),
                IconButton(icon: const Icon(Icons.send, color: Colors.cyan), onPressed: _sendMessage),
              ],
            ),
          ),
        ],
      ),
    );
  }
}