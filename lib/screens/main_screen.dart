import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import '../theme/screens/main_screen_theme.dart';
import 'catalog_screen.dart';
import 'contact_screen.dart';
import 'favorites_screen.dart';
import 'for_you_screen.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'me_screen.dart';
import 'preferences_screen.dart';
import 'signup_screen.dart';
import 'watchlist_screen.dart';
import '../widgets/chat_mood_widget.dart';

class MainScreen extends StatefulWidget {
  final VoidCallback? onReturnToWelcome;

  const MainScreen({super.key, this.onReturnToWelcome});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;

  void goToTab(int index) {
    if (index == 4) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PreferencesScreen(
            onBack: () => Navigator.of(context).maybePop(),
            onHome: () => goToTab(0),
          ),
        ),
      );
      return;
    }
    setState(() => currentIndex = index);
  }

  void _openFavorites() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FavoritesScreen(
          onBrowseCatalog: () {
            Navigator.of(context).pop();
            goToTab(1);
          },
          onBack: () => Navigator.of(context).maybePop(),
          onHome: () => goToTab(0),
        ),
      ),
    );
  }

  void _openWatchlist() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WatchlistScreen(
          titleOf: (movie) => (movie as Movie).title,
          posterUrlOf: (movie) => (movie as Movie).posterAsset,
          yearOf: (movie) => (movie as Movie).year.toString(),
          genresOf: (movie) => (movie as Movie).genres.join(' • '),
        ),
      ),
    );
  }

  void _openPage(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(onOpenTab: goToTab, onOpenFavorites: _openFavorites),
      CatalogScreen(onHome: () => goToTab(0)),
      ForYouScreen(
        onHome: () => goToTab(0),
        onEditPreferences: () => goToTab(4),
      ),
      MeScreen(
        onHome: () => goToTab(0),
        onWelcome: widget.onReturnToWelcome,
        onLogin: () => _openPage(const LoginScreen()),
        onSignup: () => _openPage(
          SignupScreen(
            onOpenLogin: (email) => _openPage(LoginScreen(initialEmail: email)),
          ),
        ),
        onContact: () => _openPage(const ContactScreen()),
        onFavorites: _openFavorites,
        onWatchlist: _openWatchlist,
        onPreferences: () => goToTab(4),
      ),
    ];
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(index: currentIndex, children: screens),
          const Positioned(
            right: 12,
            bottom: 12,
            child: ChatMoodWidget(showLauncher: false),
          ),
        ],
      ),
      bottomNavigationBar: SizedBox(
        height: 72,
        child: DecoratedBox(
          decoration: MainScreenTheme.navigationDecoration,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 400;
              return Row(
                children: [
                  Expanded(
                    child: NavigationBar(
                      labelBehavior: compact
                          ? NavigationDestinationLabelBehavior.onlyShowSelected
                          : NavigationDestinationLabelBehavior.alwaysShow,
                      selectedIndex: currentIndex,
                      onDestinationSelected: goToTab,
                      destinations: [
                        const NavigationDestination(
                          icon: Icon(Icons.home_outlined),
                          selectedIcon: Icon(Icons.home),
                          label: 'Accueil',
                        ),
                        const NavigationDestination(
                          icon: Icon(Icons.grid_view),
                          selectedIcon: Icon(Icons.grid_view_rounded),
                          label: 'Catalogue',
                        ),
                        const NavigationDestination(
                          icon: Icon(Icons.auto_awesome_outlined),
                          selectedIcon: Icon(Icons.auto_awesome),
                          label: 'Pour vous',
                        ),
                        const NavigationDestination(
                          icon: Icon(Icons.person_outline_rounded),
                          selectedIcon: Icon(Icons.person_rounded),
                          label: 'Moi',
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: compact ? 52 : 64,
                    child: Center(child: ChatMoodWidget(launcherOnly: true)),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
