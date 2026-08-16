import 'package:flutter/material.dart';

import '../models/todo.dart';
import '../services/auth_service.dart';
import '../services/todo_service.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() =>
      _HomeScreenState();
}

class _HomeScreenState
    extends State<HomeScreen> {

  List<Todo> todos = [];

  bool loading = true;

  String userName = "";

  @override
  void initState() {
    super.initState();

    loadData();
  }

  // --------------------------------------------------
  // LOAD USER + TODOS
  // --------------------------------------------------

  Future<void> loadData() async {

    try {

      final user =
      await AuthService.getCurrentUser();

      final todoList =
      await TodoService.getTodos();

      if (!mounted) return;

      setState(() {

        userName =
            user["user"]["name"] ?? "";

        todos = todoList;

        loading = false;
      });

    } catch (e) {

      if (!mounted) return;

      setState(() {
        loading = false;
      });

      showMessage(
        e.toString().replaceFirst(
          "Exception: ",
          "",
        ),
      );
    }
  }

  // --------------------------------------------------
  // LOGOUT
  // --------------------------------------------------

  Future<void> logout() async {

    final shouldLogout =
    await showDialog<bool>(
      context: context,

      builder: (context) {

        return AlertDialog(
          title: const Text(
            "Logout",
          ),

          content: const Text(
            "Are you sure you want to logout?",
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text(
                "CANCEL",
              ),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child: const Text(
                "LOGOUT",
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) {
      return;
    }

    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) =>
        const LoginScreen(),
      ),
          (route) => false,
    );
  }

  // --------------------------------------------------
  // ADD TODO
  // --------------------------------------------------

  Future<void> showAddTodoDialog() async {

    final titleController =
    TextEditingController();

    final descriptionController =
    TextEditingController();

    final result =
    await showDialog<bool>(
      context: context,

      builder: (context) {

        return AlertDialog(
          title: const Text(
            "Add Todo",
          ),

          content: SingleChildScrollView(
            child: Column(
              children: [

                TextField(
                  controller:
                  titleController,

                  decoration:
                  const InputDecoration(
                    labelText: "Title",
                    border:
                    OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                TextField(
                  controller:
                  descriptionController,

                  maxLines: 3,

                  decoration:
                  const InputDecoration(
                    labelText: "Description",
                    border:
                    OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text(
                "CANCEL",
              ),
            ),

            ElevatedButton(
              onPressed: () async {

                final title =
                titleController.text
                    .trim();

                final description =
                descriptionController.text
                    .trim();

                if (title.isEmpty) {

                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "Title is required",
                      ),
                    ),
                  );

                  return;
                }

                try {

                  final todo =
                  await TodoService
                      .createTodo(
                    title,
                    description,
                  );

                  if (!context.mounted) {
                    return;
                  }

                  setState(() {
                    todos.insert(0, todo);
                  });

                  Navigator.pop(
                    context,
                    true,
                  );

                } catch (e) {

                  if (!context.mounted) {
                    return;
                  }

                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(
                    SnackBar(
                      content: Text(
                        e.toString(),
                      ),
                    ),
                  );
                }
              },
              child: const Text(
                "ADD",
              ),
            ),
          ],
        );
      },
    );

    titleController.dispose();
    descriptionController.dispose();
  }

  // --------------------------------------------------
  // EDIT TODO
  // --------------------------------------------------

  Future<void> showEditTodoDialog(
      Todo todo,
      ) async {

    final titleController =
    TextEditingController(
      text: todo.title,
    );

    final descriptionController =
    TextEditingController(
      text: todo.description,
    );

    bool completed =
        todo.completed;

    await showDialog(
      context: context,

      builder: (context) {

        return StatefulBuilder(
          builder: (
              context,
              setDialogState,
              ) {

            return AlertDialog(
              title: const Text(
                "Edit Todo",
              ),

              content:
              SingleChildScrollView(
                child: Column(
                  children: [

                    TextField(
                      controller:
                      titleController,

                      decoration:
                      const InputDecoration(
                        labelText: "Title",
                        border:
                        OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    TextField(
                      controller:
                      descriptionController,

                      maxLines: 3,

                      decoration:
                      const InputDecoration(
                        labelText:
                        "Description",
                        border:
                        OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 8),

                    CheckboxListTile(
                      value: completed,

                      onChanged: (value) {

                        setDialogState(() {
                          completed =
                              value ?? false;
                        });
                      },

                      title: const Text(
                        "Completed",
                      ),
                    ),
                  ],
                ),
              ),

              actions: [

                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },

                  child: const Text(
                    "CANCEL",
                  ),
                ),

                ElevatedButton(
                  onPressed: () async {

                    final title =
                    titleController.text
                        .trim();

                    final description =
                    descriptionController
                        .text
                        .trim();

                    if (title.isEmpty) {
                      return;
                    }

                    try {

                      final updatedTodo =
                      await TodoService
                          .updateTodo(
                        todo.id,
                        title,
                        description,
                        completed,
                      );

                      if (!context.mounted) {
                        return;
                      }

                      final index =
                      todos.indexWhere(
                            (item) =>
                        item.id ==
                            todo.id,
                      );

                      if (index != -1) {

                        setState(() {
                          todos[index] =
                              updatedTodo;
                        });
                      }

                      Navigator.pop(context);

                    } catch (e) {

                      if (!context.mounted) {
                        return;
                      }

                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(
                        SnackBar(
                          content:
                          Text(e.toString()),
                        ),
                      );
                    }
                  },

                  child: const Text(
                    "SAVE",
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    descriptionController.dispose();
  }

  // --------------------------------------------------
  // DELETE TODO
  // --------------------------------------------------

  Future<void> deleteTodo(
      Todo todo,
      ) async {

    final confirmed =
    await showDialog<bool>(
      context: context,

      builder: (context) {

        return AlertDialog(
          title: const Text(
            "Delete Todo",
          ),

          content: const Text(
            "Are you sure you want to delete this todo?",
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text(
                "CANCEL",
              ),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child: const Text(
                "DELETE",
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    try {

      await TodoService.deleteTodo(
        todo.id,
      );

      if (!mounted) return;

      setState(() {
        todos.removeWhere(
              (item) => item.id == todo.id,
        );
      });

      showMessage(
        "Todo deleted",
      );

    } catch (e) {

      showMessage(
        e.toString(),
      );
    }
  }

  // --------------------------------------------------
  // TOGGLE COMPLETE
  // --------------------------------------------------

  Future<void> toggleTodo(
      Todo todo,
      ) async {

    try {

      final updatedTodo =
      await TodoService.updateTodo(
        todo.id,
        todo.title,
        todo.description,
        !todo.completed,
      );

      if (!mounted) return;

      final index =
      todos.indexWhere(
            (item) => item.id == todo.id,
      );

      if (index != -1) {

        setState(() {
          todos[index] =
              updatedTodo;
        });
      }

    } catch (e) {

      showMessage(
        e.toString(),
      );
    }
  }

  // --------------------------------------------------
  // MESSAGE
  // --------------------------------------------------

  void showMessage(
      String message,
      ) {

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // --------------------------------------------------
  // BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text(
          "My Todo List",
        ),

        actions: [

          PopupMenuButton<String>(

            onSelected: (value) {

              if (value == "logout") {
                logout();
              }
            },

            itemBuilder: (context) {

              return [

                const PopupMenuItem(
                  value: "logout",
                  child: Row(
                    children: [

                      Icon(
                        Icons.logout,
                      ),

                      SizedBox(width: 10),

                      Text(
                        "Logout",
                      ),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),

      floatingActionButton:
      FloatingActionButton(
        onPressed:
        showAddTodoDialog,

        child: const Icon(
          Icons.add,
        ),
      ),

      body: loading
          ? const Center(
        child:
        CircularProgressIndicator(),
      )

          : RefreshIndicator(
        onRefresh: loadData,

        child: todos.isEmpty
            ? ListView(
          children: [

            const SizedBox(
              height: 150,
            ),

            const Icon(
              Icons
                  .checklist_outlined,
              size: 80,
            ),

            const SizedBox(
              height: 20,
            ),

            const Center(
              child: Text(
                "No todos yet",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            const Center(
              child: Text(
                "Tap + to add your first todo",
              ),
            ),
          ],
        )

            : ListView.builder(
          padding:
          const EdgeInsets.all(
            16,
          ),

          itemCount:
          todos.length,

          itemBuilder:
              (context, index) {

            final todo =
            todos[index];

            return Card(
              margin:
              const EdgeInsets
                  .only(
                bottom: 12,
              ),

              child: ListTile(

                leading:
                Checkbox(
                  value:
                  todo.completed,

                  onChanged: (_) {
                    toggleTodo(
                      todo,
                    );
                  },
                ),

                title: Text(
                  todo.title,

                  style: TextStyle(
                    fontWeight:
                    FontWeight.bold,

                    decoration:
                    todo.completed
                        ? TextDecoration
                        .lineThrough
                        : null,
                  ),
                ),

                subtitle:
                todo.description
                    .isNotEmpty
                    ? Text(
                  todo
                      .description,
                  maxLines: 2,
                  overflow:
                  TextOverflow
                      .ellipsis,
                )
                    : null,

                trailing:
                PopupMenuButton<
                    String>(
                  onSelected:
                      (value) {

                    if (value ==
                        "edit") {

                      showEditTodoDialog(
                        todo,
                      );

                    } else if (
                    value ==
                        "delete") {

                      deleteTodo(
                        todo,
                      );
                    }
                  },

                  itemBuilder:
                      (context) {

                    return [

                      const PopupMenuItem(
                        value: "edit",
                        child: Row(
                          children: [

                            Icon(
                              Icons
                                  .edit_outlined,
                            ),

                            SizedBox(
                              width: 10,
                            ),

                            Text(
                              "Edit",
                            ),
                          ],
                        ),
                      ),

                      const PopupMenuItem(
                        value: "delete",
                        child: Row(
                          children: [

                            Icon(
                              Icons
                                  .delete_outline,
                            ),

                            SizedBox(
                              width: 10,
                            ),

                            Text(
                              "Delete",
                            ),
                          ],
                        ),
                      ),
                    ];
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}