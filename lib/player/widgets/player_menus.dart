import 'package:material_ui/material_ui.dart';

import '../movie_player_controller.dart';
import '../player_theme.dart';

/// Playback speed selector (popup menu, selected speed highlighted).
class SpeedMenuButton extends StatelessWidget {
  const SpeedMenuButton({super.key, required this.controller});

  final MoviePlayerController controller;

  static String _label(double s) => s == 1.0 ? '1.0x (Normal)' : '${s}x';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        return Theme(
          data: PlayerTheme.popupTheme(Theme.of(context)),
          child: PopupMenuButton<double>(
            tooltip: 'Playback speed',
            initialValue: controller.speed,
            onOpened: controller.holdControls,
            onCanceled: controller.releaseControls,
            onSelected: (double v) {
              controller.setSpeed(v);
              controller.releaseControls();
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<double>>[
              for (final double s in MoviePlayerController.speeds)
                PopupMenuItem<double>(
                  value: s,
                  height: 40,
                  padding: EdgeInsets.zero,
                  child: _SpeedRow(
                    label: _label(s),
                    selected: s == controller.speed,
                  ),
                ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.speed_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${controller.speed}x',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SpeedRow extends StatelessWidget {
  const _SpeedRow({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: selected ? PlayerTheme.accentTint : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 24,
            child: selected
                ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
                : null,
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

/// Volume button. Tap opens a slider popup (with a mute toggle),
/// long-press toggles mute directly.
class VolumeMenuButton extends StatelessWidget {
  const VolumeMenuButton({super.key, required this.controller});

  final MoviePlayerController controller;

  static IconData iconFor(double volume) {
    if (volume == 0) return Icons.volume_off_rounded;
    if (volume < 0.5) return Icons.volume_down_rounded;
    return Icons.volume_up_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        return Theme(
          data: PlayerTheme.popupTheme(Theme.of(context)),
          child: GestureDetector(
            onLongPress: controller.toggleMute,
            child: PopupMenuButton<double>(
              tooltip: controller.isMuted ? 'Unmute' : 'Volume',
              onOpened: controller.holdControls,
              onCanceled: controller.releaseControls,
              onSelected: (_) => controller.releaseControls(),
              itemBuilder: (BuildContext context) => <PopupMenuEntry<double>>[
                _VolumeSliderEntry(controller: controller),
              ],
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  iconFor(controller.volume),
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _VolumeSliderEntry extends PopupMenuEntry<double> {
  const _VolumeSliderEntry({required this.controller});

  final MoviePlayerController controller;

  @override
  double get height => 52;

  @override
  bool represents(double? value) => false;

  @override
  State<_VolumeSliderEntry> createState() => _VolumeSliderEntryState();
}

class _VolumeSliderEntryState extends State<_VolumeSliderEntry> {
  @override
  Widget build(BuildContext context) {
    final MoviePlayerController c = widget.controller;
    return ListenableBuilder(
      listenable: c,
      builder: (BuildContext context, Widget? _) {
        return SizedBox(
          width: 230,
          child: Row(
            children: <Widget>[
              IconButton(
                tooltip: c.isMuted ? 'Unmute' : 'Mute',
                icon: Icon(
                  VolumeMenuButton.iconFor(c.volume),
                  color: Colors.white,
                ),
                onPressed: c.toggleMute,
              ),
              Expanded(
                child: Semantics(
                  label: 'Volume',
                  value: '${(c.volume * 100).round()} percent',
                  child: Slider(value: c.volume, onChanged: c.setVolume),
                ),
              ),
              SizedBox(
                width: 36,
                child: Text(
                  '${(c.volume * 100).round()}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
