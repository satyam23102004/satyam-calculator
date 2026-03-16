import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Role Selection',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const RoleSelectionPage(),
      routes: {
        '/studentDashboard': (context) => const Scaffold(body: Center(child: Text('Student Dashboard'))),
        '/teacherDashboard': (context) => const Scaffold(body: Center(child: Text('Teacher Dashboard'))),
        '/parentDashboard': (context) => const Scaffold(body: Center(child: Text('Parent Dashboard'))),
      },
    );
  }
}

class RoleSelectionPage extends StatelessWidget {
  const RoleSelectionPage({super.key});

  void _navigateToDashboard(BuildContext context, String role) {
    Navigator.pushNamed(context, '/${role.toLowerCase()}Dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final roles = [
      {'title': 'Student', 'icon': Icons.school},
      {'title': 'Teacher', 'icon': Icons.person},
      {'title': 'Parent', 'icon': Icons.family_restroom},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Select Your Role')),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: roles.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 20,
          crossAxisSpacing: 20,
        ),
        itemBuilder: (context, index) {
          final role = roles[index];
          return GestureDetector(
            onTap: () => _navigateToDashboard(context, role['title']!),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(role['icon'] as IconData, size: 50, color: Colors.blue),
                  const SizedBox(height: 10),
                  Text(role['title']!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}