import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DummyJSON Login',
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final Dio _dio = Dio();
  final TextEditingController _usernameController =
      TextEditingController();
  final TextEditingController _passwordController =
      TextEditingController();

  bool _loading = false;
  String _resultMessage = "";

  Future<void> login() async {
    setState(() {
      _loading = true;
      _resultMessage = "";
    });

    try {
      final response = await _dio.post(
        'https://dummyjson.com/auth/login',
        data: {
          "username": _usernameController.text,
          "password": _passwordController.text,
        },
        options: Options(
          headers: {"Content-Type": "application/json"},
        ),
      );

      // SUCCESS
      setState(() {
        _resultMessage =
            "✅ Login Success\n\nUser: ${response.data['username']}\nToken: ${response.data['token']}";
      });
    } on DioException catch (e) {
      // FAILURE
      if (e.response != null) {
        setState(() {
          _resultMessage =
              "❌ Login Failed\n${e.response?.data['message']}";
        });
      } else {
        setState(() {
          _resultMessage = "❌ Network Error";
        });
      }
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DummyJSON Login'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Username',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _loading ? null : login,
                child: _loading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text('Login'),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _resultMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _resultMessage.startsWith("✅")
                    ? Colors.green
                    : Colors.red,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
