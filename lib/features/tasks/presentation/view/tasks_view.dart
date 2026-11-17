import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class TasksView extends StatelessWidget {
  const TasksView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('home.navTasks'.tr())),
      body: const SizedBox.expand(),
    );
  }
}
