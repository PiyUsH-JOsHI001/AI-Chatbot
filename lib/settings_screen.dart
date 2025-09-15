import 'package:flutter/material.dart';
import 'services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsService _settingsService = SettingsService();
  final TextEditingController _apiKeyController = TextEditingController();
  bool _useMockMode = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final apiKey = await _settingsService.getApiKey();
    final useMockMode = await _settingsService.getUseMockMode();
    
    setState(() {
      _apiKeyController.text = apiKey ?? '';
      _useMockMode = useMockMode;
      _isLoading = false;
    });
  }

  Future<void> _saveSettings() async {
    final apiKey = _apiKeyController.text.trim();
    
    // Validate API key when mock mode is OFF
    if (!_useMockMode && (apiKey.isEmpty)) {
      _showApiKeyRequiredDialog();
      return;
    }
    
    await _settingsService.saveApiKey(apiKey);
    await _settingsService.setUseMockMode(_useMockMode);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved successfully!')),
      );
      Navigator.pop(context);
    }
  }

  void _showApiKeyRequiredDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('API Key Required'),
          content: const Text('You need to enter API key or back to mock mode'),
          actions: [
            TextButton(
              onPressed: () async {
                // Go back to mock mode
                setState(() {
                  _useMockMode = true;
                });
                await _settingsService.setUseMockMode(true);
                if (mounted) {
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Back to Mock Mode'),
            ),
            TextButton(
              onPressed: () {
                // Stay on settings to enter API key
                Navigator.of(context).pop();
              },
              child: const Text('Enter API Key'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chat Mode',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      title: const Text('Use Mock Mode'),
                      subtitle: const Text('Enable for testing without API key'),
                      value: _useMockMode,
                      onChanged: (value) {
                        setState(() {
                          _useMockMode = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    if (!_useMockMode) ...[
                      const Text(
                        'OpenAI API Key',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _apiKeyController,
                        decoration: const InputDecoration(
                          labelText: 'API Key',
                          hintText: 'Enter your OpenAI API key',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.key),
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Get your API key from: https://platform.openai.com/api-keys',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveSettings,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[600],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Save Settings'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }
}
