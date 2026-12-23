import 'dart:typed_data';

import 'profile_image_picker_native.dart'
    if (dart.library.html) 'profile_image_picker_web.dart'
    as picker;

export 'profile_image_picker_constraints.dart';

Future<Uint8List?> pickProfileImage() => picker.pickProfileImage();
