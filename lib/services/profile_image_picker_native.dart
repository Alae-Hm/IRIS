import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

Future<Uint8List?> pickProfileImage() async {
  final file = await FilePicker.pickFile(type: FileType.image);
  return file?.readAsBytes();
}
