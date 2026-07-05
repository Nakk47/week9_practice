import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/todo.dart';
import '../dto/todo_dto.dart';
import 'repository_exception.dart';

class TodoRepository {
  static final global = TodoRepository();   // unique instance

  final String baseUrl = 'https://flutter-hw-week9-default-rtdb.firebaseio.com';

  Future<List<Todo>> getTodos() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/todos.json'));
      if (response.statusCode == 200) {
        if (response.body == 'null') return [];
        final Map<String, dynamic> data = jsonDecode(response.body);
        return data.entries.map((entry) {
          return TodoDto.fromJson(entry.key, entry.value as Map<String, dynamic>);
        }).toList();
      } else {
        throw RepositoryException("Failed to fetch data: ${response.statusCode}");
      }
    } catch (e) {
      if (e is RepositoryException) rethrow;
      throw RepositoryException("No wifi !");
    }
  }

  Future<void> updateCompleted(String todoId, bool completed) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/todos/$todoId.json'),
        body: jsonEncode({TodoDto.completed: completed}),
      );
      if (response.statusCode != 200) {
        throw RepositoryException("Failed to update data: ${response.statusCode}");
      }
    } catch (e) {
      if (e is RepositoryException) rethrow;
      throw RepositoryException("No wifi !");
    }
  }
}
