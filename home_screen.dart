import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const purple = Color(0xFF7652D6);
  static const background = Color(0xFFF8F6FF);

  @override
  Widget build(BuildContext context) {
    final email = Supabase.instance.isInitialized
        ? (Supabase.instance.client.auth.currentUser?.email ?? 'Student')
        : 'Student';

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        title: const Text('DayMate', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              if (Supabase.instance.isInitialized) {
                await Supabase.instance.client.auth.signOut();
              }
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [purple, Color(0xFF9A83E8)]),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Welcome back,', style: TextStyle(color: Colors.white70, fontSize: 16)),
                  const SizedBox(height: 6),
                  Text(email, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  const Text('Plan your day. Learn with purpose.', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Your study space', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            const _FeatureTile(icon: Icons.task_alt_rounded, title: 'My Tasks', subtitle: 'Keep track of your study tasks'),
            const _FeatureTile(icon: Icons.menu_book_rounded, title: 'Study Planner', subtitle: 'Organise your learning time'),
            const _FeatureTile(icon: Icons.school_rounded, title: 'Education', subtitle: 'Your school and study activities'),
            const _FeatureTile(icon: Icons.bar_chart_rounded, title: 'Progress', subtitle: 'Review your learning progress'),
          ],
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFECE6FF),
          child: Icon(icon, color: const Color(0xFF7652D6)),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
