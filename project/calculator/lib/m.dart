import 'package:flutter/material.dart';

class RoleSelectionPage extends StatelessWidget {
  const RoleSelectionPage({super.key});

  void _navigateToDashboard(BuildContext context, String role) {
    // Replace with your Supabase role-based navigation logic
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
      appBar: AppBar(
        title: const Text('Select Your Role'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: GridView.builder(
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
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(role['icon'] as IconData, size: 50, color: Colors.blue),
                    const SizedBox(height: 10),
                    Text(
                      role['title']!,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}