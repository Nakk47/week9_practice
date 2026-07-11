import 'package:flutter/material.dart';

import '../../../models/todo.dart';
import '../../theme/app_screen.dart';

class TodoCard extends StatelessWidget {
  const TodoCard({super.key, required this.todo, required this.onTap});

  final Todo todo;
  final ValueChanged<Todo> onTap;

  @override
  Widget build(BuildContext context) {
    TextDecoration? textDecoration;
    if (todo.completed) {
      textDecoration = TextDecoration.lineThrough;
    } else {
      textDecoration = null;
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: GestureDetector(
        onTap: () => onTap(todo),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(width: 2, color: AppTheme.yellowColor),
          ),
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Row(
              children: [
                CheckBox(checked: todo.completed),
                const SizedBox(width: 10),
                Text(
                  todo.title,
                  style: AppTheme.paragraph.copyWith(
                    decoration: textDecoration,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CheckBox extends StatelessWidget {
  const CheckBox({super.key, required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    Border? border;
    Color backgroundColor;
    Widget? icon;

    if (checked) {
      border = null;
      backgroundColor = AppTheme.greenColor;
      icon = const Icon(Icons.check, color: Colors.white);
    } else {
      border = Border.all(width: 2, color: AppTheme.yellowColor);
      backgroundColor = Colors.white;
      icon = null;
    }

    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        border: border,
        color: backgroundColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: icon,
    );
  }
}
