import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Uuid _uuid = const Uuid();

  // Usamos XFile para que sea 100% compatible con Web, Android e iOS
  Future<List<String>> uploadImages(List<XFile> images, String userId) async {
    List<String> downloadUrls = [];

    for (var image in images) {
      try {
        String fileName = '${_uuid.v4()}.jpg';
        Reference ref = _storage.ref().child('publicaciones/$userId/$fileName');

        // readAsBytes() es la forma segura de leer archivos tanto en Web como en móvil
        final bytes = await image.readAsBytes();

        // Le decimos a Firebase que es una imagen
        final metadata = SettableMetadata(contentType: 'image/jpeg');

        UploadTask uploadTask = ref.putData(bytes, metadata);
        TaskSnapshot snapshot = await uploadTask;

        String url = await snapshot.ref.getDownloadURL();
        downloadUrls.add(url);
      } catch (e) {
        throw Exception('Error al subir imagen: $e');
      }
    }
    return downloadUrls;
  }
}
