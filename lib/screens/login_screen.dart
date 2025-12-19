import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../models/user.dart';
import 'staff/staff_dashboard_screen.dart';
import 'manager/manager_dashboard_screen.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mockService = ref.read(mockDataServiceProvider);
    final users = mockService.allUsers;

    return Scaffold(
      appBar: AppBar(title: const Text('ログイン (役割選択)')),
      body: ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return ListTile(
            title: Text(user.name),
            subtitle: Text(user.role == UserRole.manager ? '店長' : 'アルバイト'),
            leading: Icon(
              user.role == UserRole.manager
                  ? Icons.supervisor_account
                  : Icons.person,
            ),
            onTap: () async {
              await mockService.login(user.id);
              ref.read(currentUserProvider.notifier).state = user;

              if (!context.mounted) return;

              if (user.role == UserRole.manager) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => const ManagerDashboardScreen(),
                  ),
                );
              } else {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => const StaffDashboardScreen(),
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }
}
