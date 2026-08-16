import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/todo.dart';
import 'auth_service.dart';

class TodoService {

  // --------------------------------------------------
  // GET TODOS
  // --------------------------------------------------

  static Future<List<Todo>> getTodos() async {

    final token = await AuthService.getToken();

    final response = await http.get(
      Uri.parse(
        "${AppConfig.baseUrl}/api/todos",
      ),
      headers: {
        "Authorization": "Bearer $token",
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {

      final List todos = data["todos"];

      return todos
          .map(
            (todo) => Todo.fromJson(todo),
      )
          .toList();
    }

    throw Exception(
      data["message"] ?? "Failed to load todos",
    );
  }

  // --------------------------------------------------
  // CREATE TODO
  // --------------------------------------------------

  static Future<Todo> createTodo(
      String title,
      String description,
      ) async {

    final token = await AuthService.getToken();

    final response = await http.post(
      Uri.parse(
        "${AppConfig.baseUrl}/api/todos",
      ),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "title": title,
        "description": description,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {

      return Todo.fromJson(
        data["todo"],
      );
    }

    throw Exception(
      data["message"] ?? "Failed to create todo",
    );
  }

  // --------------------------------------------------
  // UPDATE TODO
  // --------------------------------------------------

  static Future<Todo> updateTodo(
      String id,
      String title,
      String description,
      bool completed,
      ) async {

    final token = await AuthService.getToken();

    final response = await http.put(
      Uri.parse(
        "${AppConfig.baseUrl}/api/todos/$id",
      ),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "title": title,
        "description": description,
        "completed": completed,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {

      return Todo.fromJson(
        data["todo"],
      );
    }

    throw Exception(
      data["message"] ?? "Failed to update todo",
    );
  }

  // --------------------------------------------------
  // DELETE TODO
  // --------------------------------------------------

  static Future<void> deleteTodo(
      String id,
      ) async {

    final token = await AuthService.getToken();

    final response = await http.delete(
      Uri.parse(
        "${AppConfig.baseUrl}/api/todos/$id",
      ),
      headers: {
        "Authorization": "Bearer $token",
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {

      throw Exception(
        data["message"] ?? "Failed to delete todo",
      );
    }
  }
}