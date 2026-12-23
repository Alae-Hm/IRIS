import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/chat_mood_provider.dart';
import '../screens/chat_mood_screen.dart';

class ChatMoodWidget extends StatelessWidget {
  final bool launcherOnly;
  final bool showLauncher;

  const ChatMoodWidget({super.key, this.launcherOnly = false, this.showLauncher = true});

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatMoodProvider>();
    if (!chat.introTerminee || (!showLauncher && !launcherOnly)) {
      return const SizedBox.shrink();
    }
    final taille = launcherOnly || MediaQuery.sizeOf(context).width < 600 ? 35.0 : 50.0;
    return Semantics(
      label: 'Ouvrir ChatMood',
      button: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(builder: (_) => const ChatMoodScreen()),
          ),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Image.asset('assets/chatmood/RO_M.gif', width: taille, height: taille,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Icon(Icons.smart_toy, size: taille, color: Colors.white)),
          ),
        ),
      ),
    );
  }
}
