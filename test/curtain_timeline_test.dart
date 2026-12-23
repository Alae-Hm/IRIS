import 'package:flutter_test/flutter_test.dart';
import 'package:moviemind/widgets/curtain_animation.dart';

void main() {
  test(
    'les rideaux restent fermés 1,2 s et terminent leur ouverture à 5,2 s',
    () {
      expect(CurtainIntroScope.phase(0, 1.2, 5.2), 0);
      expect(CurtainIntroScope.phase(1.2 / 5.5, 1.2, 5.2), 0);
      expect(CurtainIntroScope.phase(3.2 / 5.5, 1.2, 5.2), closeTo(0.5, 0.01));
      expect(CurtainIntroScope.phase(5.2 / 5.5, 1.2, 5.2), 1);
    },
  );

  test(
    'chaque élément respecte sa fenêtre et atteint sa visibilité finale',
    () {
      for (final interval in [(2.5, 4.5), (3.9, 5.0), (4.7, 5.5)]) {
        expect(
          CurtainIntroScope.phase(
            (interval.$1 - 0.1) / 5.5,
            interval.$1,
            interval.$2,
          ),
          0,
        );
        final middle = (interval.$1 + interval.$2) / 2;
        expect(
          CurtainIntroScope.phase(middle / 5.5, interval.$1, interval.$2),
          closeTo(0.5, 0.01),
        );
        expect(CurtainIntroScope.phase(1, interval.$1, interval.$2), 1);
      }
    },
  );
}
