import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/chat_mood_provider.dart';
import '../models/user_preferences.dart';
import '../models/chat_message.dart';
import '../models/film_recommande.dart';
import '../screens/movie_detail_screen.dart';
import '../theme/app_theme.dart';

class ChatMoodScreen extends StatefulWidget {
  const ChatMoodScreen({super.key});

  @override
  State<ChatMoodScreen> createState() => _ChatMoodScreenState();
}

class _ChatMoodScreenState extends State<ChatMoodScreen> {
  final controller = TextEditingController();
  final scrollController = ScrollController();

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  // Image du robot
  Widget robot(double taille) {
    return Image.asset(
      'assets/chatmood/RO_M.gif',
      width: taille,
      height: taille,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) =>
          Icon(Icons.smart_toy, size: taille, color: Colors.white),
    );
  }

  // Envoyer un message
  Future<void> envoyer(String texte) async {
    final chat = context.read<ChatMoodProvider>();
    final auth = context.read<AuthProvider>();
    final preferences = context.read<UserPreferences>();

    if (texte.trim().isEmpty || chat.chargement) return;

    controller.clear();

    final genresPreferes = preferences.favoriteGenres.isNotEmpty
        ? preferences.favoriteGenres.toList()
        : auth.genres;
    await chat.envoyerMessage(texte, genresPreferes);

    if (!mounted) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatMoodProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFF090608),
      appBar: AppBar(
        backgroundColor: const Color(0xFF090608),
        title: const Text('IRIS · ChatMood'),
        actions: [
          IconButton(
            tooltip: 'Nouvelle conversation',
            onPressed: chat.chargement ? null : chat.nouvelleConversation,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(20),
                    children: [
                      if (chat.messages.length == 1 && !chat.chargement) ...[
                        Center(child: Container(
                          width: 170, height: 170,
                          decoration: const BoxDecoration(
                            gradient: RadialGradient(colors: [Color(0xFF6A040F), Color(0xFF090608)]),
                          ),
                          child: Center(child: robot(140)),
                        )),
                        const Text('TON COMPAGNON CINÉMA', textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xFFB75A74), letterSpacing: 3, fontSize: 11)),
                        const SizedBox(height: 12),
                        const Text('Quel film pour ton humeur ?', textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                        const SizedBox(height: 8),
                        const Text('Chaque émotion mérite son histoire.', textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xFFC9ADB6))),
                        const SizedBox(height: 28),
                        construireEmotions(),
                      ] else ...chat.messages.map(construireMessage),
                      if (chat.chargement)
                        const Padding(padding: EdgeInsets.all(16), child: Text('ChatMood réfléchit...')),
                    ],
                  ),
                ),
                construireSaisie(chat),
                const Padding(padding: EdgeInsets.only(bottom: 10), child: Text('Gemini · Assistant cinéma',
                  style: TextStyle(color: Color(0xFFB75A74), fontSize: 11))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Choix rapides des émotions
  Widget construireEmotions() {
    final emotions = {
      '😊 Heureux': 'Je suis heureux',
      '😢 Triste': 'Je suis triste',
      '😰 Stressé': 'Je suis stressé',
      '❤️ Romantique': 'Je suis romantique',
      '😴 Fatigué': 'Je suis fatigué',
      '🔥 Action': 'Je veux un film d’action',
      '😂 Rire': 'Je veux rire',
      '😱 Frissons': 'Je veux un film d’horreur',
    };

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: emotions.entries.map((emotion) {
        return ActionChip(
  label: Text(emotion.key),
  backgroundColor: Colors.transparent,
  side: const BorderSide(color: Colors.white24),
  labelStyle: const TextStyle(color: Colors.white),
  onPressed: () => envoyer(emotion.value),
);
      }).toList(),
    );
  }

  // Messages de la discussion
  Widget construireMessage(ChatMessage message) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: message.estUtilisateur
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          children: [
            if (!message.estUtilisateur) robot(40),

            Flexible(
              child: Container(
                margin: const EdgeInsets.all(5),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: message.estUtilisateur
                      ? AppTheme.burgundy
                      : message.estErreur
                      ? AppTheme.darkBurgundy
                      : const Color(0xFF201A20),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  message.texte,
                  style: TextStyle(
                    color: message.estErreur ? const Color(0xFFFFC2C2) : null,
                  ),
                ),
              ),
            ),
          ],
        ),

        ...message.films.map(construireFilm),
      ],
    );
  }

  // Films recommandés
  Widget construireFilm(FilmRecommande recommandation) {
    final film = recommandation.film;

    return Card(
      color: const Color(0xFF201A20),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => MovieDetailScreen(movie: film),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                film.posterAsset,
                width: 75,
                height: 110,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox(
                  width: 75,
                  height: 110,
                  child: Icon(Icons.movie, size: 35),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      film.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                    Text(
                      film.genres.join(' • '),
                      style: const TextStyle(fontSize: 11),
                    ),

                    const SizedBox(height: 6),

                    const SizedBox(height: 6),

                    Text(
                      recommandation.explication,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Zone de saisie
  Widget construireSaisie(ChatMoodProvider chat) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              enabled: !chat.chargement,
              onSubmitted: envoyer,
              decoration: InputDecoration(
                hintText: 'Parle-moi de ton humeur...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          ),

          IconButton(
            onPressed: chat.chargement ? null : () => envoyer(controller.text),
            icon: const Icon(Icons.send_rounded),
            color: AppTheme.lightBurgundy,
          ),
        ],
      ),
    );
  }
}
