
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';

import '../services/app_preferences.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';
import 'register_screen.dart';
import 'storage_page.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _checkingSession = true;
  String? _errorMessage;
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onStateChange: (state) {
        if (state != AppLifecycleState.resumed && !_obscurePassword) {
          setState(() => _obscurePassword = true);
        }
      },
    );
    _checkExistingSession();
  }

  Future<void> _checkExistingSession() async {
    try {
      final user = await AuthService.validateSession();

      if (!mounted) return;

      if (user != null) {
        _openHome(user: user);
        return;
      }
    } catch (_) {
      if (mounted) {
        _errorMessage =
            'Impossible de vérifier la session. Vérifie que le serveur fonctionne.';
      }
    }

    if (mounted) {
      setState(() => _checkingSession = false);
    }
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await AuthService.login(
        username: _usernameController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;
      final user = data['user'] as Map<String, dynamic>?;
      _openHome(user: user);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Login error ($apiBaseUrl): $e');
      }
      if (!mounted) return;

      String message =
          'Connexion impossible. Vérifie le serveur et réessaie.';

      if (e.toString().contains('Identifiants incorrects')) {
        message = 'Nom d’utilisateur ou mot de passe incorrect.';
      } else if (e.toString().contains('informations saisies')) {
        message = 'Vérifie les informations saisies.';
      }

      setState(() => _errorMessage = message);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _openHome({Map<String, dynamic>? user}) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => HomeScreen(currentUser: user),
      ),
      (route) => false,
    );
  }

  Future<void> _openRegister() async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const RegisterScreen(),
      ),
    );

    if (!mounted) return;

    if (result != null && result.isNotEmpty) {
      setState(() {
        _usernameController.text = result;
        _passwordController.clear();
        _errorMessage = null;
      });
    }
  }

  Future<void> _saveUsernameDraft() async {
    final text = _usernameController.text.trim();
    if (text.isEmpty) return;
    await AppPreferences.instance.saveUsernameDraft(text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppPreferences.instance.text(
            'Nom d’utilisateur enregistré dans le stockage sécurisé.',
            'Username draft saved in secure storage.',
          ),
        ),
      ),
    );
  }

  Future<void> _loadUsernameDraft() async {
    final saved = await AppPreferences.instance.readUsernameDraft();
    if (!mounted) return;
    if (saved == null || saved.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppPreferences.instance.text(
              'Aucun brouillon enregistré.',
              'No saved form draft.',
            ),
          ),
        ),
      );
      return;
    }
    setState(() {
      _usernameController.text = saved;
    });
  }

  Future<void> _deleteUsernameDraft() async {
    await AppPreferences.instance.deleteUsernameDraft();
    if (!mounted) return;
    setState(() {
      _usernameController.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppPreferences.instance.text(
            'Brouillon supprimé du stockage sécurisé.',
            'Saved form draft deleted.',
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = AppPreferences.instance;

    if (_checkingSession) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return ListenableBuilder(
      listenable: config,
      builder: (context, _) {
        final accent = Theme.of(context).colorScheme.primary;
        return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: config.text('Paramètres & Stockage', 'Settings & Storage'),
            icon: const Icon(Icons.tune_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StoragePage()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.checkroom_outlined,
                      size: 64,
                      color: accent,
                    ),
                    const SizedBox(height: 16),

                    Text(
                      'LUNA',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 5,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 8),

                    const Text(
                      'TON STYLE, TA SIGNATURE.',
                      textAlign: TextAlign.center,
                      style: TextStyle(letterSpacing: 1.5),
                    ),
                    const SizedBox(height: 36),

                    Text(
                      config.text('Bienvenue', 'Welcome'),
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Text(
                      config.text(
                        'Connecte-toi pour accéder à la boutique.',
                        'Sign in to access the store.',
                      ),
                    ),
                    const SizedBox(height: 24),

                    TextFormField(
                      controller: _usernameController,
                      enabled: !_isLoading,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      enableSuggestions: false,
                      enableIMEPersonalizedLearning: false,
                      autofillHints: null,
                      decoration: InputDecoration(
                        labelText: config.text('Nom d’utilisateur', 'Username'),
                        prefixIcon: const Icon(Icons.person_outline),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return config.text(
                            'Saisis ton nom d’utilisateur.',
                            'Enter your username.',
                          );
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        TextButton.icon(
                          onPressed: _isLoading ? null : _saveUsernameDraft,
                          icon: const Icon(Icons.save_outlined, size: 18),
                          label: Text(config.text('Sauver brouillon', 'Save draft')),
                        ),
                        TextButton.icon(
                          onPressed: _isLoading ? null : _loadUsernameDraft,
                          icon: const Icon(Icons.download_outlined, size: 18),
                          label: Text(config.text('Charger', 'Load')),
                        ),
                        TextButton.icon(
                          onPressed: _isLoading ? null : _deleteUsernameDraft,
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: Text(config.text('Effacer', 'Clear')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    TextFormField(
                      controller: _passwordController,
                      enabled: !_isLoading,
                      obscureText: _obscurePassword,
                      autocorrect: false,
                      enableSuggestions: false,
                      enableIMEPersonalizedLearning: false,
                      autofillHints: null,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _login(),
                      decoration: InputDecoration(
                        labelText: config.text('Mot de passe', 'Password'),
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? config.text('Afficher le mot de passe', 'Show password')
                              : config.text('Masquer le mot de passe', 'Hide password'),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return config.text(
                            'Saisis ton mot de passe.',
                            'Enter your password.',
                          );
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    if (_errorMessage != null) ...[
                      Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Bouton de connexion
                    FilledButton(
                      onPressed: _isLoading ? null : _login,
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(config.text('Se connecter', 'Sign in')),
                    ),

                    const SizedBox(height: 12),

                    // Bouton de création de compte
                    OutlinedButton.icon(
                      onPressed: _isLoading ? null : _openRegister,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: accent,
                        side: BorderSide(color: accent),
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                      ),
                      icon: const Icon(Icons.person_add_outlined),
                      label: Text(config.text('Créer un compte', 'Create account')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
        );
      },
    );
  }
}

