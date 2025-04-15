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
/*
This is responsible for the Sign Up Screen of the app.
It allows users to enter their User ID and Password.
It validates the User ID and Password against the server.
If valid, it saves the User ID and navigates to the Welcome Screen.
It also handles the case where the User ID and Password are invalid.
It uses SharedPreferences to store the User ID and a flag indicating if it's the first time the user is logging in.
It also uses the http package to make API calls to the server for validation.

It also uses the json package to decode the response from the server.
It also uses the Material package for UI components.
The contollers are used to get the text from the TextFields.
 */
class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _userIdController = TextEditingController();
  final TextEditingController _passwordController =
      TextEditingController(); // Added password controller


  // validateUser function to validate the user ID and password
  Future<bool> validateUser(String username, String password) async {
    final url = Uri.parse('$baseUrl/validate_user/');
    final response = await http.post(url, body: {
      'username': username,
      'password': password,
    });

    // if data['valid'] is true, return true, else return false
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
        await prefs.setString('user_id', _userIdController.text); // the user id is saved in the shared preferences, so that we can use it later to upload any data for that user to the server.
        await prefs.setBool('is_first_time', false); // so that when next time the user opens the app, it will not show the login screen again.
        
        // Opens the Welcome Screen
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
