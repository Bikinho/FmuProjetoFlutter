import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'capture_screen.dart';
import 'manage_users_screen.dart';
import 'presence_history_screen.dart';
import 'reports_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    final bool isAdmin = user?.userType == 'admin';

    return Scaffold(
      appBar: AppBar(
        title: Text('Bem-vindo, ${user?.email ?? 'Usuário'}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Provider.of<AuthProvider>(context, listen: false).logout(),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _MainButton(
              icon: Icons.camera_alt,
              label: 'Marcar Presença',
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CaptureScreen())),
            ),
            const SizedBox(height: 16),
            _MainButton(
              icon: Icons.history,
              label: 'Histórico de Presença',
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PresenceHistoryScreen())),
            ),
            if (isAdmin) ...[
              const SizedBox(height: 16),
              _MainButton(
                icon: Icons.people,
                label: 'Gerenciar Usuários',
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ManageUsersScreen())),
              ),
              const SizedBox(height: 16),
              _MainButton(
                icon: Icons.bar_chart,
                label: 'Relatórios',
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReportsScreen())),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MainButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _MainButton({required this.icon, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      icon: Icon(icon),
      label: Text(label),
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: const TextStyle(fontSize: 16),
      ),
    );
  }
}
