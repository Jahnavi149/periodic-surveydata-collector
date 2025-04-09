import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'welcome_screen.dart';
import 'package:ema_survey_app/config/api_config.dart'; // Import baseUrl
import 'package:http/http.dart' as http;

class SignUpScreen extends StatefulWidget {
  @override
  _SignUpScreenState createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _userIdController = TextEditingController();
  final TextEditingController _passwordController =
      TextEditingController(); // Added password controller

  Future<bool> validateUser(String username, String password) async {
    final url = Uri.parse('$baseUrl/validate_user/');
    final response = await http.post(url, body: {
      'username': username,
      'password': password,
    });

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['valid'] == true;
    }
    return false;
  }

  Future<void> _saveUserId() async {
    if (_userIdController.text.isNotEmpty &&
        _passwordController.text.isNotEmpty) {
      bool isValid =
          await validateUser(_userIdController.text, _passwordController.text);
      if (isValid) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_id', _userIdController.text);
        await prefs.setBool('is_first_time', false);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => WelcomeScreen(userId: _userIdController.text),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invalid User ID or Password')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _userIdController,
              decoration: InputDecoration(labelText: 'Enter User ID'),
            ),
            TextField(
              // Added password TextField
              controller: _passwordController,
              decoration: InputDecoration(labelText: 'Enter Password'),
              obscureText: true,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveUserId,
              child: Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}
