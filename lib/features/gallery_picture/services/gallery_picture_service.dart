import 'dart:typed_data';
import 'package:saf/saf.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GalleryPictureService {
  GalleryPictureService({Saf? saf}) : _saf = saf ?? Saf();
  static const _rootKey = 'gallery_picture_root_uri';
  static const physicalPrefix = 'P.J(';
  final Saf _saf;

  Future<String?> getRootUri() async =>
      (await SharedPreferences.getInstance()).getString(_rootKey);

  Future<String?> choosePicturesRoot() async {
    final directory = await _saf.pickDirectory();
    if (directory == null) return null;
    if (directory.name.trim().toLowerCase() != 'pictures') {
      throw StateError('لطفاً خود پوشه Pictures را انتخاب کنید، نه پوشه‌ای داخل آن.');
    }
    await (await SharedPreferences.getInstance()).setString(_rootKey, directory.uri);
    return directory.uri;
  }

  String physicalName(String name) => '$physicalPrefix$name)';
  String displayName(String name) => name.startsWith(physicalPrefix) && name.endsWith(')')
      ? name.substring(physicalPrefix.length, name.length - 1) : name;

  Future<List<SafDocumentFile>> collections(String rootUri) async {
    final entries = await _saf.list(rootUri);
    return entries.where((e) => e.isDir && e.name.startsWith(physicalPrefix) && e.name.endsWith(')')).toList()
      ..sort((a, b) => displayName(a.name).toLowerCase().compareTo(displayName(b.name).toLowerCase()));
  }

  Future<List<SafDocumentFile>> images(String uri) async {
    final entries = await _saf.list(uri);
    return entries.where((e) => !e.isDir && RegExp(r'\.(jpg|jpeg|png|webp|gif|bmp|heic|heif)$', caseSensitive: false).hasMatch(e.name)).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  Future<SafDocumentFile> createCollection(String rootUri, String name) async {
    _validateName(name);
    final physical = physicalName(name.trim());
    if (await _saf.child(rootUri, [physical]) != null) throw StateError('مجموعه‌ای با این نام وجود دارد.');
    return _saf.mkdirp(rootUri, [physical]);
  }

  Future<void> renameCollection(SafDocumentFile folder, String name) async {
    _validateName(name);
    await _saf.rename(folder.uri, physicalName(name.trim()));
  }

  Future<void> deleteCollection(SafDocumentFile folder) => _saf.delete(folder.uri);

  Future<List<SafDocumentFile>> importImages(String folderUri) async {
    final selected = await _saf.pickFiles(mimeTypes: ['image/*']);
    final copied = <SafDocumentFile>[];
    for (final file in selected) {
      copied.add(await _saf.copyTo(file.uri, folderUri));
    }
    return copied;
  }

  Future<void> renameImage(SafDocumentFile image, String name) async {
    _validateName(name);
    await _saf.rename(image.uri, name.trim());
  }

  Future<void> deleteImage(SafDocumentFile image) => _saf.delete(image.uri);

  Future<void> moveImage(SafDocumentFile image, String destinationUri) async {
    // Copy first. The source is deleted only after destination verification.
    final copied = await _saf.copyTo(image.uri, destinationUri);
    final verified = await _saf.stat(copied.uri);
    if (verified == null || verified.isDir ||
        (image.length > 0 && verified.length != image.length)) {
      throw StateError('نسخه مقصد کامل تأیید نشد؛ فایل اصلی حذف نشده است.');
    }
    await _saf.delete(image.uri);
  }

  Future<Uint8List?> thumbnail(SafDocumentFile image) =>
      _saf.thumbnail(image.uri, 320, 320, 82);

  void _validateName(String value) {
    final name = value.trim();
    if (name.isEmpty || name.contains(RegExp(r'[/\\]')) || name == '.' || name == '..' || name.startsWith(physicalPrefix)) {
      throw ArgumentError('نام معتبر نیست.');
    }
  }
}
