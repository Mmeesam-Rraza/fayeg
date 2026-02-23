import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../widgets/app_scaffold.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'EV - Student Manager',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            const Text('Developed By: Meesam Raza'),
            const Text('Session: 2023–2026'),
            const Text('Roll No: 23ER101'),
            const Text('Program: DAE Electrical Engineering'),
            const Text('Government College of Technology Sahiwal'),
            const SizedBox(height: 12),
            Text('App Version: ${AppConstants.appVersion}'),
            Text('Build Version: ${AppConstants.buildVersion}'),
            const SizedBox(height: 12),
            const Text('Offline Academic Management System'),
          ],
        ),
      ),
    );
  }
}
