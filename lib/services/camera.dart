import 'package:image_picker/image_picker.dart';
import 'dart:io';

class CameraService {
  static final ImagePicker _picker = ImagePicker();

  static Future<File?> takePicture() async {
    final XFile? photo =
        await _picker.pickImage(source: ImageSource.camera, imageQuality: 80);
    return photo != null ? File(photo.path) : null;
  }

  static Future<File?> pickFromGallery() async {
    final XFile? photo =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    return photo != null ? File(photo.path) : null;
  }
}