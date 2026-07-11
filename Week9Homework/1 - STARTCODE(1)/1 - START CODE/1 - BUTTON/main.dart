import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ButtonScreen(),
    ),
  );
}

//model
class ButtonStatus {
  final String title;
  final bool selection;

  ButtonStatus({required this.title, required this.selection});

  factory ButtonStatus.fromJson(Map<String, dynamic> json) {
    return ButtonStatus(
      title: json['title'] as String,
      selection: json['selection'] as bool,
    );
  }
}

// Async state helper
enum AsyncStatus { loading, success, error }

class AsyncData<T> {
  final AsyncStatus status;
  final T? value;
  final String? error;

  AsyncData.loading()
      : status = AsyncStatus.loading,
        value = null,
        error = null;

  AsyncData.success(this.value)
      : status = AsyncStatus.success,
        error = null;

  AsyncData.error(this.error)
      : status = AsyncStatus.error,
        value = null;
}

// Repository
class RepositoryException implements Exception {
  final String message;
  RepositoryException(this.message);
}

class ButtonRepository {
  final String baseUrl =
      'https://ronan-4551f-default-rtdb.asia-southeast1.firebasedatabase.app/';

  Future<ButtonStatus> getButtonStatus() async {
    try {
      final response = await http.get(Uri.parse('${baseUrl}data.json'));

      if (response.statusCode == 200) {
        if (response.body == 'null') {
          return ButtonStatus(
            title: "Default Button",
            selection: false,
          );
        }

        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return ButtonStatus.fromJson(data);
      } else {
        throw RepositoryException(
          "Failed to fetch data: ${response.statusCode}",
        );
      }
    } catch (e) {
      if (e is RepositoryException) rethrow;
      throw RepositoryException("No wifi !");
    }
  }

  // ADD THIS METHOD
  Future<void> updateButtonStatus(ButtonStatus status) async {
    try {
      final response = await http.put(
        Uri.parse('${baseUrl}data.json'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'title': status.title,
          'selection': status.selection,
        }),
      );

      if (response.statusCode != 200) {
        throw RepositoryException("Update failed");
      }
    } catch (e) {
      if (e is RepositoryException) rethrow;
      throw RepositoryException("No wifi !");
    }
  }
}

// Screen (Stateful)
class ButtonScreen extends StatefulWidget {
  const ButtonScreen({super.key});

  @override
  State<ButtonScreen> createState() => _ButtonScreenState();
}

class _ButtonScreenState extends State<ButtonScreen> {
  AsyncData<ButtonStatus> data = AsyncData.loading();
  final ButtonRepository repository = ButtonRepository();

  @override
  void initState() {
    super.initState();
    _fetchButtonData();
  }

  void _fetchButtonData() async {
    setState(() => data = AsyncData.loading());

    try {
      final status = await repository.getButtonStatus();
      setState(() => data = AsyncData.success(status));
    } on RepositoryException catch (e) {
      setState(() => data = AsyncData.error(e.message));
    } catch (e) {
      setState(() => data = AsyncData.error(e.toString()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Button Status Exercise'),
      ),
      body: Center(
        child: switch (data.status) {
          AsyncStatus.loading => const CircularProgressIndicator(),

          AsyncStatus.error => Text(
              'Error: ${data.error}',
              style: const TextStyle(color: Colors.red),
            ),

          AsyncStatus.success => SelectableButton(
              status: data.value!,
              onTap: () async {
                final newStatus = ButtonStatus(
                  title: data.value!.title,
                  selection: !data.value!.selection,
                );
                await repository.updateButtonStatus(newStatus);

              setState(() {
                data = AsyncData.success(newStatus);
              });
            },
          ),
        },
      ),
    );
  }
}

// Stateless Button Widget
class SelectableButton extends StatelessWidget {
  final ButtonStatus status;
  final VoidCallback onTap;

  const SelectableButton({
    super.key,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: status.selection ? Colors.blue : Colors.grey[300],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          status.title,
          style: TextStyle(
            color: status.selection ? Colors.white : Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
