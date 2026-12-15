import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../services/app_preferences.dart';

class PrivacyPage extends StatefulWidget {
  const PrivacyPage({super.key});

  @override
  State<PrivacyPage> createState() => _PrivacyPageState();
}

class _PrivacyPageState extends State<PrivacyPage> {
  final storage = const FlutterSecureStorage();
  late final Future<String?> address =
      storage.read(key: AppPreferences.keyDeliveryAddress);
  late final Future<String?> savedSearch =
      storage.read(key: AppPreferences.keySavedSearch);
  late final Future<String?> savedForm =
      storage.read(key: AppPreferences.keySavedUsernameDraft);

  bool revealed = false;
  bool searchRevealed = false;
  late AppLifecycleListener listener;

  @override
  void initState() {
    super.initState();
    listener = AppLifecycleListener(
      onStateChange: (state) {
        if (state != AppLifecycleState.resumed) {
          setState(() {
            revealed = false;
            searchRevealed = false;
          });
        }
      },
    );
  }

  @override
  void dispose() {
    listener.dispose();
    super.dispose();
  }

  Future<void> _copyPublicCode() async {
    await Clipboard.setData(const ClipboardData(text: 'P-001'));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppPreferences.instance.text(
            'Code produit public P-001 copié dans le presse-papiers.',
            'Public product code P-001 copied to clipboard.',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = AppPreferences.instance;

    return Scaffold(
      appBar: AppBar(
        title: Text(config.text('Confidentialité & Aperçu', 'Private View')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    config.text(
                      'Adresse de livraison privée',
                      'Private delivery address',
                    ),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<String?>(
                    future: address,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const CircularProgressIndicator();
                      }
                      if (snapshot.hasError) {
                        return Text(
                          config.text(
                            'Impossible de charger l’adresse',
                            'Address could not be loaded',
                          ),
                        );
                      }
                      return Text(
                        revealed
                            ? snapshot.data ??
                                config.text('Aucune adresse enregistrée', 'No saved address')
                            : config.text('Adresse masquée', 'Address hidden'),
                        style: const TextStyle(fontSize: 16),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () {
                      setState(() => revealed = !revealed);
                    },
                    icon: Icon(
                      revealed ? Icons.visibility_off : Icons.visibility,
                    ),
                    label: Text(
                      config.text(
                        'Afficher / masquer l’adresse',
                        'Show / hide address',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    config.text(
                      'Recherches & formulaires enregistrés',
                      'Saved search & form draft',
                    ),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<String?>(
                    future: savedSearch,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Text(config.text('Erreur de lecture', 'Could not load search'));
                      }
                      return Text(
                        searchRevealed
                            ? '${config.text("Recherche", "Search")}: ${snapshot.data ?? config.text("Aucune", "None")}'
                            : config.text('Recherche masquée', 'Search hidden'),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  FutureBuilder<String?>(
                    future: savedForm,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Text(config.text('Erreur de lecture', 'Could not load draft'));
                      }
                      return Text(
                        searchRevealed
                            ? '${config.text("Formulaire", "Form draft")}: ${snapshot.data ?? config.text("Aucun", "None")}'
                            : config.text('Brouillon masqué', 'Form draft hidden'),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () {
                      setState(() => searchRevealed = !searchRevealed);
                    },
                    icon: Icon(
                      searchRevealed ? Icons.visibility_off : Icons.visibility,
                    ),
                    label: Text(
                      config.text(
                        'Afficher / masquer les champs enregistrés',
                        'Show / hide saved fields',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    config.text(
                      'Presse-papiers sécurisé & captures d’écran',
                      'Safe Clipboard & Screen Protection',
                    ),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    config.text(
                      'Seul le code produit public (P-001) peut être copié. L’adresse privée n’est jamais copiée. FLAG_SECURE protège cette fenêtre contre les captures d’écran et les aperçus en arrière-plan.',
                      'Only the public product code (P-001) can be copied. Private addresses are never placed in the clipboard. FLAG_SECURE protects this window from screenshots and app-switcher previews.',
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _copyPublicCode,
                    icon: const Icon(Icons.copy_outlined),
                    label: Text(
                      config.text(
                        'Copier le code produit public (P-001)',
                        'Copy public product code (P-001)',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
