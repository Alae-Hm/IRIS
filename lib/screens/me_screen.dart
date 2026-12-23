import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/auth_provider.dart';
import '../services/profile_image_picker.dart';
import '../theme/screens/me_screen_theme.dart';
import '../widgets/cinematic_app_bar.dart';

class MeScreen extends StatefulWidget {
  final VoidCallback onHome;
  final VoidCallback? onWelcome;
  final VoidCallback onLogin;
  final VoidCallback onSignup;
  final VoidCallback onContact;
  final VoidCallback onFavorites;
  final VoidCallback onWatchlist;
  final VoidCallback onPreferences;

  const MeScreen({
    super.key,
    required this.onHome,
    this.onWelcome,
    required this.onLogin,
    required this.onSignup,
    required this.onContact,
    required this.onFavorites,
    required this.onWatchlist,
    required this.onPreferences,
  });

  @override
  State<MeScreen> createState() => _MeScreenState();
}

class _MeScreenState extends State<MeScreen> {
  static const _avatarKeyPrefix = 'iris_profile_avatar_';

  String? _avatarOwner;
  String? _avatarData;
  bool _avatarLoading = false;
  bool _signingOut = false;

  Future<void> _loadAvatar(String owner) async {
    _avatarLoading = true;
    try {
      final preferences = await SharedPreferences.getInstance();
      final avatar = preferences.getString('$_avatarKeyPrefix$owner');
      if (!mounted || _avatarOwner != owner) return;
      setState(() {
        _avatarData = avatar;
        _avatarLoading = false;
      });
    } on PlatformException catch (error, stackTrace) {
      debugPrint('Profile photo load failed: $error\n$stackTrace');
      if (!mounted || _avatarOwner != owner) return;
      setState(() => _avatarLoading = false);
    } on MissingPluginException catch (error, stackTrace) {
      debugPrint('Profile photo storage is unavailable: $error\n$stackTrace');
      if (!mounted || _avatarOwner != owner) return;
      setState(() => _avatarLoading = false);
    }
  }

  Future<void> _chooseAvatar() async {
    final owner = _avatarOwner ?? 'guest';
    try {
      final bytes = await pickProfileImage();
      if (bytes == null) return;
      if (bytes.isEmpty) {
        _showMessage('Impossible de lire cette image.');
        return;
      }
      if (bytes.length > profileImageMaximumBytes) {
        _showMessage('Choisissez une image de 2 Mo maximum.');
        return;
      }

      final encoded = base64Encode(bytes);
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setString(
        '$_avatarKeyPrefix$owner',
        encoded,
      );
      if (!saved) {
        _showMessage('La photo n’a pas pu être enregistrée sur cet appareil.');
        return;
      }
      if (!mounted || _avatarOwner != owner) return;
      setState(() => _avatarData = encoded);
      _showMessage('Photo de profil mise à jour.');
    } on PlatformException catch (error, stackTrace) {
      debugPrint('Profile photo selection failed: $error\n$stackTrace');
      _showMessage('Impossible de sélectionner cette photo. Réessayez.');
    } on UnimplementedError catch (error, stackTrace) {
      debugPrint('Profile photo picker is not registered: $error\n$stackTrace');
      _showMessage(
        'Le sélecteur photo n’est pas initialisé. Arrêtez puis relancez '
        'complètement l’application.',
      );
    } on ProfileImageTooLargeException {
      _showMessage('Choisissez une image de 2 Mo maximum.');
    } on StateError catch (error, stackTrace) {
      debugPrint('Profile photo could not be read: $error\n$stackTrace');
      _showMessage('Impossible de lire cette image.');
    } on MissingPluginException catch (error, stackTrace) {
      debugPrint('Profile photo picker is unavailable: $error\n$stackTrace');
      _showMessage('La sélection de photos n’est pas disponible ici.');
    }
  }

  Future<void> _signOut() async {
    if (_signingOut) return;
    setState(() => _signingOut = true);
    try {
      await context.read<AuthProvider>().deconnexion();
    } on UserAuthException catch (error) {
      _showMessage(error.message);
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final avatarOwner = auth.uid ?? 'guest';
    if (_avatarOwner != avatarOwner) {
      _avatarOwner = avatarOwner;
      _avatarData = null;
      _avatarLoading = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _avatarOwner == avatarOwner) {
          _loadAvatar(avatarOwner);
        }
      });
    }
    final signedIn = auth.isSignedIn;
    final name = auth.displayName.trim();
    final email = auth.email.trim();
    final displayName = signedIn
        ? name.isNotEmpty
              ? name
              : 'Cinéphile IRIS'
        : 'Bienvenue sur IRIS';

    return Scaffold(
      appBar: CinematicAppBar(
        title: 'Moi',
        onBack: widget.onHome,
        onHome: widget.onHome,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: MeScreenTheme.profileCard,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 440;
                    final avatar = _buildAvatar(auth);
                    final identity = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: MeScreenTheme.text,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          signedIn ? email : 'Connectez-vous pour retrouver votre espace cinéma.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: MeScreenTheme.mutedText),
                        ),
                      ],
                    );

                    if (compact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          avatar,
                          const SizedBox(height: 16),
                          identity,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        avatar,
                        const SizedBox(width: 18),
                        Expanded(child: identity),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              _SectionLabel(
                title: signedIn ? 'Mon compte' : 'Rejoindre IRIS',
                icon: Icons.account_circle_outlined,
              ),
              const SizedBox(height: 8),
              if (!signedIn) ...[
                _MeActionTile(
                  icon: Icons.login_rounded,
                  title: 'Se connecter',
                  subtitle: 'Retrouver votre compte et vos préférences',
                  onTap: widget.onLogin,
                ),
                _MeActionTile(
                  icon: Icons.person_add_alt_1_rounded,
                  title: 'Créer un compte',
                  subtitle: 'Rejoindre votre communauté cinéma',
                  onTap: widget.onSignup,
                ),
              ] else
                _MeActionTile(
                  icon: Icons.logout_rounded,
                  title: 'Se déconnecter',
                  subtitle: 'Fermer votre session IRIS',
                  onTap: _signingOut ? null : _signOut,
                  trailing: _signingOut
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                ),
              const SizedBox(height: 20),
              const _SectionLabel(
                title: 'Ma collection',
                icon: Icons.local_movies_outlined,
              ),
              const SizedBox(height: 8),
              _MeActionTile(
                icon: Icons.favorite_outline_rounded,
                title: 'Favoris',
                subtitle: 'Vos films préférés',
                onTap: widget.onFavorites,
              ),
              _MeActionTile(
                icon: Icons.bookmark_outline_rounded,
                title: 'Liste à regarder',
                subtitle: 'Les films à découvrir plus tard',
                onTap: widget.onWatchlist,
              ),
              const SizedBox(height: 20),
              const _SectionLabel(
                title: 'Espace personnel',
                icon: Icons.tune_rounded,
              ),
              const SizedBox(height: 8),
              _MeActionTile(
                icon: Icons.tune_rounded,
                title: 'Préférences',
                subtitle: 'Genres et recommandations',
                onTap: widget.onPreferences,
              ),
              _MeActionTile(
                icon: Icons.mail_outline_rounded,
                title: 'Contact',
                subtitle: 'Écrire à l’équipe IRIS',
                onTap: widget.onContact,
              ),
              if (widget.onWelcome != null) ...[
                const SizedBox(height: 20),
                const _SectionLabel(
                  title: 'Navigation',
                  icon: Icons.explore_outlined,
                ),
                const SizedBox(height: 8),
                _MeActionTile(
                  icon: Icons.waving_hand_outlined,
                  title: 'Retour à l’écran de bienvenue',
                  subtitle: 'Revenir à l’accueil de départ d’IRIS',
                  onTap: widget.onWelcome,
                ),
              ],
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(AuthProvider auth) {
    Widget image = Icon(
      _avatarLoading ? Icons.hourglass_top_rounded : Icons.person_rounded,
      size: 44,
      color: MeScreenTheme.text,
    );
    if (_avatarData != null) {
      try {
        image = Image.memory(
          base64Decode(_avatarData!),
          width: 86,
          height: 86,
          fit: BoxFit.cover,
          errorBuilder: (_, error, stackTrace) {
            debugPrint('Profile photo decode failed: $error\n$stackTrace');
            return _avatarPlaceholder();
          },
        );
      } on FormatException catch (error, stackTrace) {
        debugPrint('Profile photo data is invalid: $error\n$stackTrace');
        image = _avatarPlaceholder();
      }
    } else if (auth.photoUrl?.isNotEmpty ?? false) {
      image = Image.network(
        auth.photoUrl!,
        width: 86,
        height: 86,
        fit: BoxFit.cover,
        errorBuilder: (_, error, stackTrace) {
          debugPrint('Remote profile photo load failed: $error\n$stackTrace');
          return _avatarPlaceholder();
        },
      );
    }

    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: 43,
            backgroundColor: const Color(0xFF32101A),
            child: ClipOval(
              child: SizedBox(width: 86, height: 86, child: image),
            ),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Material(
              color: MeScreenTheme.rose,
              shape: const CircleBorder(),
              child: IconButton(
                tooltip: 'Choisir une photo de profil',
                onPressed: _chooseAvatar,
                icon: const Icon(Icons.photo_camera_outlined),
                color: Colors.white,
                iconSize: 17,
                constraints: const BoxConstraints.tightFor(
                  width: 32,
                  height: 32,
                ),
                padding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatarPlaceholder() => const Center(
    child: Icon(Icons.person_rounded, size: 44, color: MeScreenTheme.text),
  );
}

class _SectionLabel extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionLabel({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: MeScreenTheme.rose),
        const SizedBox(width: 9),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: MeScreenTheme.text,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _MeActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _MeActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        leading: Container(
          width: 42,
          height: 42,
          decoration: MeScreenTheme.actionIcon,
          child: Icon(icon, color: MeScreenTheme.rose, size: 21),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: MeScreenTheme.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: MeScreenTheme.mutedText),
        ),
        trailing:
            trailing ??
            const Icon(Icons.chevron_right_rounded, color: MeScreenTheme.rose),
      ),
    );
  }
}
