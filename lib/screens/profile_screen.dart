import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/library_list.dart';
import '../providers/auth_provider.dart';
import '../providers/library_provider.dart';
import '../providers/review_provider.dart';
import '../widgets/content_width.dart';

/// Hesap bilgileri, kullanıcının sayıları ve çıkış.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    // Diyalog, seçilen düğmenin değerini bu ekrana geri döndürür.
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Çıkış yapılsın mı?'),
        content: const Text('Listelerin ve puanların hesabında kalır.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Çıkış yap'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final library = context.watch<LibraryProvider>();
    final reviews = context.watch<ReviewProvider>().reviews;
    if (user == null) return const SizedBox.shrink();

    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ContentWidth(
          maxWidth: 560,
          child: Column(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: colors.primaryContainer,
                child: Text(
                  user.name.characters.first.toUpperCase(),
                  style: text.headlineMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user.name,
                style: text.headlineSmall,
                textAlign: TextAlign.center,
              ),
              Text(
                user.email,
                style: text.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Card(
                child: Column(
                  children: [
                    _buildCount(
                      Icons.favorite_border,
                      'Favoriler',
                      library.moviesIn(LibraryList.favorites).length,
                    ),
                    _buildCount(
                      Icons.bookmark_border,
                      'İzleneceklerim',
                      library.moviesIn(LibraryList.watchlist).length,
                    ),
                    _buildCount(
                      Icons.star_border,
                      'Puanladıklarım',
                      reviews.length,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => _confirmSignOut(context),
                icon: const Icon(Icons.logout),
                label: const Text('Çıkış yap'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCount(IconData icon, String label, int count) => ListTile(
    leading: Icon(icon),
    title: Text(label),
    trailing: Text('$count'),
  );
}
