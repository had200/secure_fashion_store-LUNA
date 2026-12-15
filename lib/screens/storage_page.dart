import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/app_preferences.dart';

class StoragePage extends StatefulWidget {
  const StoragePage({super.key});

  @override
  State<StoragePage> createState() => _StoragePageState();
}

class _StoragePageState extends State<StoragePage> {
  final prefs = SharedPreferencesAsync();
  final storage = const FlutterSecureStorage();

  final addressctl = TextEditingController();
  final searchDraftCtl = TextEditingController();

  Future<String>? operation;
  late String _selectedLanguage;
  late String _selectedColorKey;
  late bool _darkMode;

  @override
  void initState() {
    super.initState();
    final config = AppPreferences.instance;
    _selectedLanguage = config.language;
    _selectedColorKey = config.themeColorKey;
    _darkMode = config.darkMode;
  }

  Future<String> saveLanguagePref(String lang) async {
    await AppPreferences.instance.setLanguage(lang);
    return AppPreferences.instance.text(
      'Langue enregistrée ($lang) dans SharedPreferences.',
      'Language saved ($lang) in SharedPreferences.',
    );
  }

  Future<String> readLanguagePref() async {
    final language = await prefs.getString(AppPreferences.keyLanguage);
    debugPrint(language ?? 'No saved language');
    return language == null
        ? AppPreferences.instance.text(
            'Aucune langue enregistrée.',
            'No saved language.',
          )
        : AppPreferences.instance.text(
            'Langue lue : $language',
            'Read language: $language',
          );
  }

  Future<String> removeLanguagePref() async {
    await AppPreferences.instance.removeLanguage();
    setState(() {
      _selectedLanguage = AppPreferences.instance.language;
    });
    return AppPreferences.instance.text(
      'Préférence de langue supprimée.',
      'Language preference removed.',
    );
  }

  Future<String> saveThemePrefs(String colorKey, bool darkMode) async {
    await AppPreferences.instance.setThemeColor(colorKey);
    await AppPreferences.instance.setDarkMode(darkMode);
    return AppPreferences.instance.text(
      'Couleur ($colorKey) et thème enregistrés.',
      'Color ($colorKey) and theme saved.',
    );
  }

  Future<String> removeThemePrefs() async {
    await AppPreferences.instance.removeThemeColor();
    await AppPreferences.instance.removeDarkMode();
    setState(() {
      _selectedColorKey = AppPreferences.instance.themeColorKey;
      _darkMode = AppPreferences.instance.darkMode;
    });
    return AppPreferences.instance.text(
      'Préférences de couleur et thème supprimées.',
      'Color and theme preferences removed.',
    );
  }

  // ── Course Section 1: Explicit secure-storage save & delete ────
  Future<String> saveAddress(String address) async {
    if (address.trim().isEmpty) {
      return AppPreferences.instance.text(
        'Saisis une adresse avant d’enregistrer.',
        'Enter an address before saving.',
      );
    }
    await storage.write(
      key: AppPreferences.keyDeliveryAddress,
      value: address.trim(),
    );
    return AppPreferences.instance.text(
      'Adresse enregistrée sur ce téléphone (stockage sécurisé).',
      'Address saved on this phone',
    );
  }

  Future<String> loadAddressToEdit() async {
    final saved = await storage.read(key: AppPreferences.keyDeliveryAddress);
    if (saved == null || saved.isEmpty) {
      return AppPreferences.instance.text(
        'Aucune adresse enregistrée.',
        'No saved address',
      );
    }
    addressctl.text = saved;
    return AppPreferences.instance.text(
      'Adresse chargée pour modification.',
      'Saved address loaded for editing.',
    );
  }

  Future<String> deleteAddress() async {
    await storage.delete(key: AppPreferences.keyDeliveryAddress);
    addressctl.clear();
    return AppPreferences.instance.text(
      'Adresse enregistrée supprimée.',
      'Saved address deleted',
    );
  }

  Future<String> saveSearchDraft(String query) async {
    if (query.trim().isEmpty) {
      return AppPreferences.instance.text(
        'Saisis une recherche avant d’enregistrer.',
        'Enter a search query before saving.',
      );
    }
    await storage.write(
      key: AppPreferences.keySavedSearch,
      value: query.trim(),
    );
    return AppPreferences.instance.text(
      'Recherche enregistrée dans le stockage sécurisé.',
      'Search saved in secure storage.',
    );
  }

  Future<String> loadSearchDraftToEdit() async {
    final saved = await storage.read(key: AppPreferences.keySavedSearch);
    if (saved == null || saved.isEmpty) {
      return AppPreferences.instance.text(
        'Aucune recherche enregistrée.',
        'No saved search.',
      );
    }
    searchDraftCtl.text = saved;
    return AppPreferences.instance.text(
      'Recherche chargée pour modification.',
      'Saved search loaded for editing.',
    );
  }

  Future<String> deleteSearchDraft() async {
    await storage.delete(key: AppPreferences.keySavedSearch);
    searchDraftCtl.clear();
    return AppPreferences.instance.text(
      'Recherche enregistrée supprimée.',
      'Saved search deleted.',
    );
  }

  Future<String> deleteUsernameDraft() async {
    await storage.delete(key: AppPreferences.keySavedUsernameDraft);
    return AppPreferences.instance.text(
      'Brouillon de formulaire supprimé.',
      'Saved form draft deleted.',
    );
  }

  @override
  void dispose() {
    addressctl.dispose();
    searchDraftCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = AppPreferences.instance;

    return ListenableBuilder(
      listenable: config,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              config.text('Stockage & Préférences', 'Storage & Preferences'),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ── 1. Ordinary Preferences (SharedPreferencesAsync) ──
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        config.text(
                          '1. Configurations (SharedPreferences)',
                          '1. App Configurations (SharedPreferences)',
                        ),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedLanguage,
                        decoration: InputDecoration(
                          labelText: config.text('Langue', 'Language'),
                          border: const OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'fr', child: Text('Français (fr)')),
                          DropdownMenuItem(value: 'en', child: Text('English (en)')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedLanguage = value);
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton(
                            onPressed: () {
                              setState(() {
                                operation = saveLanguagePref(_selectedLanguage);
                              });
                            },
                            child: Text(config.text('Enregistrer / Modifier', 'Save / Modify')),
                          ),
                          OutlinedButton(
                            onPressed: () {
                              setState(() {
                                operation = readLanguagePref();
                              });
                            },
                            child: Text(config.text('Lire', 'Read')),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                operation = removeLanguagePref();
                              });
                            },
                            child: Text(config.text('Supprimer', 'Remove')),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Text(
                        config.text('Couleur principale', 'Theme Color'),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: AppPreferences.themePalette.entries.map((entry) {
                          final selected = _selectedColorKey == entry.key;
                          return ChoiceChip(
                            label: Text(entry.key.toUpperCase()),
                            selected: selected,
                            avatar: CircleAvatar(
                              backgroundColor: entry.value,
                              radius: 8,
                            ),
                            onSelected: (_) {
                              setState(() => _selectedColorKey = entry.key);
                            },
                          );
                        }).toList(),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(config.text('Mode sombre', 'Dark mode')),
                        value: _darkMode,
                        onChanged: (value) {
                          setState(() => _darkMode = value);
                        },
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton(
                            onPressed: () {
                              setState(() {
                                operation = saveThemePrefs(
                                  _selectedColorKey,
                                  _darkMode,
                                );
                              });
                            },
                            child: Text(config.text('Appliquer & Sauver', 'Save Theme')),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                operation = removeThemePrefs();
                              });
                            },
                            child: Text(config.text('Réinitialiser', 'Remove Theme')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── 2. Secure Storage (Delivery address + filled search/forms) ──
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        config.text(
                          '2. Stockage sécurisé (Formulaires & Recherches)',
                          '2. Secure Storage (Forms & Searches)',
                        ),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: addressctl,
                        autocorrect: false,
                        enableSuggestions: false,
                        enableIMEPersonalizedLearning: false,
                        autofillHints: null,
                        decoration: InputDecoration(
                          labelText: config.text(
                            'Adresse de livraison',
                            'Delivery address',
                          ),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton(
                            onPressed: () {
                              final address = addressctl.text;
                              setState(() {
                                operation = saveAddress(address);
                              });
                            },
                            child: Text(
                              config.text(
                                'Enregistrer sur ce téléphone',
                                'Save on this phone',
                              ),
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () {
                              setState(() {
                                operation = loadAddressToEdit();
                              });
                            },
                            child: Text(config.text('Charger / Modifier', 'Load / Modify')),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                operation = deleteAddress();
                              });
                            },
                            child: Text(config.text('Supprimer l’adresse', 'Delete address')),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      TextField(
                        controller: searchDraftCtl,
                        autocorrect: false,
                        enableSuggestions: false,
                        enableIMEPersonalizedLearning: false,
                        autofillHints: null,
                        decoration: InputDecoration(
                          labelText: config.text(
                            'Recherche enregistrée',
                            'Saved search draft',
                          ),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton(
                            onPressed: () {
                              final q = searchDraftCtl.text;
                              setState(() {
                                operation = saveSearchDraft(q);
                              });
                            },
                            child: Text(config.text('Sauver recherche', 'Save search')),
                          ),
                          OutlinedButton(
                            onPressed: () {
                              setState(() {
                                operation = loadSearchDraftToEdit();
                              });
                            },
                            child: Text(config.text('Charger', 'Load')),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                operation = deleteSearchDraft();
                              });
                            },
                            child: Text(config.text('Supprimer', 'Delete')),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () {
                            setState(() {
                              operation = deleteUsernameDraft();
                            });
                          },
                          icon: const Icon(Icons.delete_sweep_outlined),
                          label: Text(
                            config.text(
                              'Supprimer le brouillon de formulaire de connexion',
                              'Remove saved login form draft',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── FutureBuilder result display (Slide 75) ──
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: FutureBuilder<String>(
                    future: operation,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Text(config.text('Veuillez patienter...', 'Please wait...'));
                      }
                      if (snapshot.hasError) {
                        return Text(
                          config.text(
                            'Échec de l’opération de stockage',
                            'Storage operation failed',
                          ),
                          style: const TextStyle(color: Colors.red),
                        );
                      }
                      return Text(
                        snapshot.data ??
                            config.text('Aucun résultat pour le moment', 'No result yet'),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
