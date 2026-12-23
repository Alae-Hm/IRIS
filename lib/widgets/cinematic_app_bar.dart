import 'package:material_ui/material_ui.dart';

class CinematicAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget> actions;
  final VoidCallback? onBack;
  final VoidCallback? onHome;
  final bool showBackButton;
  final bool showHomeButton;

  const CinematicAppBar({
    super.key,
    required this.title,
    this.actions = const [],
    this.onBack,
    this.onHome,
    this.showBackButton = true,
    this.showHomeButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: true,
      automaticallyImplyLeading: false,
      leading: showBackButton
          ? IconButton(
              tooltip: 'Retour',
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
            )
          : null,
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      actions: [
        ...actions,
        if (showHomeButton)
          IconButton(
            tooltip: "Retour à l'accueil",
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
              onHome?.call();
            },
            icon: const Icon(Icons.home_outlined),
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
