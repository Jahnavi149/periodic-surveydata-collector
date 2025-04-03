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
  final TextEditingController _passwordController = TextEditingController(); // Added password controller

  Future<void> registerUser(String username, String password) async { // Updated to accept password
    final url = Uri.parse('$baseUrl/register_user/');  // Updated URL

    final response = await http.post(
      url,
      body: {'username': username, 'password': password}, // Sending password
    );

    if (response.statusCode == 200) {
      print('User registered successfully');
      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setString('user_id', username);
    } else if (response.statusCode == 400) {
      print('User already registered');
    } else {
      print('Failed to register user: ${response.body}');
    }
  }

  Future<void> _saveUserId() async {
    if (_userIdController.text.isNotEmpty && _passwordController.text.isNotEmpty) { // Check if password is not empty
      await registerUser(_userIdController.text, _passwordController.text);  // Register user before saving
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', _userIdController.text);
      await prefs.setBool('is_first_time', false);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => WelcomeScreen(userId: _userIdController.text),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sign Up')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _userIdController,
              decoration: InputDecoration(labelText: 'Enter User ID'),
            ),
            TextField( // Added password TextField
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
