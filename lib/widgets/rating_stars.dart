import 'package:material_ui/material_ui.dart';

class RatingStars extends StatelessWidget {
  final int? rating;
  final ValueChanged<int> onChanged;

  const RatingStars({super.key, required this.rating, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          IconButton(
            tooltip: 'Noter $i/5',
            onPressed: () => onChanged(i),
            icon: Icon(
              (rating ?? 0) >= i ? Icons.star : Icons.star_border,
              color: const Color(0xFFFFD166),
              size: 32,
            ),
          ),
      ],
    );
  }
}
