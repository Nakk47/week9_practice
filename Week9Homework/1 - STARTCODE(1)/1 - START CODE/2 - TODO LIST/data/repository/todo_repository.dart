import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../models/todo.dart';
import 'repository_exception.dart';


class TodoDto {
  static Todo fromJson(String id, Map<String, dynamic> json) {
    if (json['title'] == null || json['completed'] == null) {
      throw Exception("Wrong todo JSON structure");
    }

    return Todo(
      id: id,
      title: json['title'] as String,
      completed: json['completed'] as bool,
    );
  }
}
// Repository
class TodoRepository {
  static TodoRepository global = TodoRepository();

  final String baseUrl =
      'https://week9-1ec5e-default-rtdb.asia-southeast1.firebasedatabase.app';

  // GET all todos
  Future<List<Todo>> getTodos() async {
    try {
      final url = Uri.parse('$baseUrl/todos.json');
      final response = await http.get(url);

      if (response.statusCode != 200) {
        throw RepositoryException(
          "Failed to fetch todos (HTTP ${response.statusCode})",
        );
      }

      if (response.body == 'null') {
        return [];
      }

      final decoded = jsonDecode(response.body);
      List<Todo> todos = [];

      // If Firebase returns a Map (keys like "t1", "t2")
      if (decoded is Map<String, dynamic>) {
        decoded.forEach((key, value) {
          if (value != null) {
            todos.add(TodoDto.fromJson(key, value as Map<String, dynamic>));
          }
        });
      }
      // If Firebase returns a List (keys like 0, 1, 2)
      else if (decoded is List) {
        for (int i = 0; i < decoded.length; i++) {
          final value = decoded[i];
          if (value != null) {
            todos.add(
              TodoDto.fromJson(i.toString(), value as Map<String, dynamic>),
            );
          }
        }
      }

      return todos;
    } catch (e) {
      if (e is RepositoryException) rethrow;
      throw RepositoryException("Error: ${e.toString()}");
    }
  }

  // PATCH to update only 'completed' field
  Future<void> updateCompleted(String id, bool completed) async {
    try {
      final url = Uri.parse('$baseUrl/todos/$id.json');

      final response = await http.patch(
        url,
        body: jsonEncode({'completed': completed}),
      );

      if (response.statusCode != 200) {
        throw RepositoryException(
          "Failed to update todo (HTTP ${response.statusCode})",
        );
      }
    } catch (e) {
      if (e is RepositoryException) rethrow;
      throw RepositoryException("Failed to update: ${e.toString()}");
    }
  }
}
