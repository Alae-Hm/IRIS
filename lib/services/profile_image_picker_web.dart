import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'profile_image_picker_constraints.dart';

Future<Uint8List?> pickProfileImage() async {
  final body = web.document.body;
  if (body == null) {
    throw StateError('The browser document is not ready.');
  }

  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'image/*'
    ..style.display = 'none';
  body.appendChild(input);

  final selection = Completer<Uint8List?>();
  final onSelection = ((web.Event event) {
    if (selection.isCompleted) return;
    final selectedInput = event.target as web.HTMLInputElement;
    final file = selectedInput.files?.item(0);
    if (file == null) {
      selection.complete(null);
      return;
    }
    if (file.size > profileImageMaximumBytes) {
      selection.completeError(const ProfileImageTooLargeException());
      return;
    }

    final reader = web.FileReader();
    final onReadComplete = ((web.Event _) {
      if (selection.isCompleted) return;
      final result = reader.result;
      if (result == null) {
        selection.completeError(
          StateError('The selected image is unreadable.'),
        );
        return;
      }
      selection.complete((result as JSArrayBuffer).toDart.asUint8List());
    }).toJS;
    reader.addEventListener('loadend', onReadComplete);
    reader.readAsArrayBuffer(file);
  }).toJS;
  final onCancel = ((web.Event _) {
    if (!selection.isCompleted) selection.complete(null);
  }).toJS;
  input.addEventListener('change', onSelection);
  input.addEventListener('cancel', onCancel);
  input.click();
  try {
    return await selection.future;
  } finally {
    input.removeEventListener('change', onSelection);
    input.removeEventListener('cancel', onCancel);
    input.remove();
  }
}
