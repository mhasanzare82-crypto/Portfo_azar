import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:saf/saf.dart';
import '../services/gallery_picture_service.dart';

class GalleryPicturePage extends StatefulWidget {
  const GalleryPicturePage({super.key});
  @override
  State<GalleryPicturePage> createState() => _GalleryPicturePageState();
}

class _GalleryPicturePageState extends State<GalleryPicturePage> {
  final _service = GalleryPictureService();
  String? _rootUri;
  SafDocumentFile? _selectedCollection;
  List<SafDocumentFile> _collections = [];
  List<SafDocumentFile> _images = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _initialize(); }

  Future<void> _initialize() async {
    final root = await _service.getRootUri();
    if (root == null) {
      if (mounted) setState(() { _rootUri = null; _loading = false; });
      return;
    }
    try { await _refresh(root); }
    catch (_) { if (mounted) setState(() { _rootUri = null; _loading = false; }); }
  }

  Future<void> _refresh([String? root]) async {
    final target = root ?? _rootUri;
    if (target == null) return;
    if (mounted) setState(() => _loading = true);
    try {
      final folders = await _service.collections(target);
      SafDocumentFile? selected;
      if (_selectedCollection != null) {
        for (final folder in folders) {
          if (folder.uri == _selectedCollection!.uri) { selected = folder; break; }
        }
      }
      final photos = selected == null ? <SafDocumentFile>[] : await _service.images(selected.uri);
      if (!mounted) return;
      setState(() { _rootUri = target; _collections = folders; _selectedCollection = selected; _images = photos; _loading = false; });
    } catch (error) {
      if (mounted) setState(() => _loading = false);
      _message('خطا در خواندن پوشه‌ها: $error');
    }
  }

  void _message(String value) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  Future<void> _chooseRoot() async {
    try {
      final root = await _service.choosePicturesRoot();
      if (root != null) { _selectedCollection = null; await _refresh(root); }
    } catch (error) { _message(error.toString()); }
  }

  Future<String?> _askName({String title = 'نام مجموعه', String initial = ''}) async {
    final controller = TextEditingController(text: initial);
    final result = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(hintText: 'نام را وارد کنید')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('انصراف')),
        FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('ذخیره')),
      ],
    ));
    controller.dispose();
    return result;
  }

  Future<bool> _confirm(String title, String message) async =>
      await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
        title: Text(title), content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('انصراف')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('تأیید حذف')),
        ],
      )) ?? false;

  Future<void> _createCollection() async {
    final name = await _askName(title: 'ایجاد مجموعه');
    if (name == null || name.isEmpty || _rootUri == null) return;
    try { await _service.createCollection(_rootUri!, name); await _refresh(); }
    catch (error) { _message(error.toString()); }
  }

  Future<void> _renameCollection(SafDocumentFile folder) async {
    final name = await _askName(title: 'تغییر نام مجموعه', initial: _service.displayName(folder.name));
    if (name == null || name.isEmpty) return;
    try { await _service.renameCollection(folder, name); _selectedCollection = null; await _refresh(); }
    catch (error) { _message(error.toString()); }
  }

  Future<void> _deleteCollection(SafDocumentFile folder) async {
    final photos = await _service.images(folder.uri);
    if (!await _confirm('حذف مجموعه', 'این پوشه شامل ${photos.length} تصویر است. با تأیید، پوشه و تمام تصاویر داخل آن برای همیشه حذف می‌شوند.')) return;
    try { await _service.deleteCollection(folder); _selectedCollection = null; await _refresh(); }
    catch (error) { _message('حذف انجام نشد: $error'); }
  }

  Future<void> _openCollection(SafDocumentFile folder) async {
    final photos = await _service.images(folder.uri);
    if (mounted) setState(() { _selectedCollection = folder; _images = photos; });
  }

  Future<void> _addImages() async {
    final folder = _selectedCollection;
    if (folder == null) return;
    try { await _service.importImages(folder.uri); await _refresh(); }
    catch (error) { _message('افزودن تصویر انجام نشد: $error'); }
  }

  Future<void> _renameImage(SafDocumentFile image) async {
    final name = await _askName(title: 'تغییر نام تصویر', initial: image.name);
    if (name == null || name.isEmpty) return;
    try { await _service.renameImage(image, name); await _refresh(); }
    catch (error) { _message('تغییر نام انجام نشد: $error'); }
  }

  Future<void> _deleteImage(SafDocumentFile image) async {
    if (!await _confirm('حذف تصویر', 'تصویر «${image.name}» برای همیشه حذف شود؟')) return;
    try { await _service.deleteImage(image); await _refresh(); }
    catch (error) { _message('حذف تصویر انجام نشد: $error'); }
  }

  Future<void> _moveImage(SafDocumentFile image) async {
    final destinations = _collections.where((f) => f.uri != _selectedCollection?.uri).toList();
    if (destinations.isEmpty) { _message('مجموعهٔ دیگری برای انتقال وجود ندارد.'); return; }
    final destination = await showDialog<SafDocumentFile>(context: context, builder: (ctx) => SimpleDialog(
      title: const Text('انتقال به مجموعه'),
      children: destinations.map((folder) => SimpleDialogOption(
        onPressed: () => Navigator.pop(ctx, folder),
        child: Text(_service.displayName(folder.name)),
      )).toList(),
    ));
    if (destination == null) return;
    try { await _service.moveImage(image, destination.uri); await _refresh(); }
    catch (error) { _message('انتقال انجام نشد: $error'); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_selectedCollection == null ? 'تصاویر معاملاتی' : _service.displayName(_selectedCollection!.name)),
      leading: _selectedCollection == null ? null : IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () { setState(() { _selectedCollection = null; _images = []; }); _refresh(); },
      ),
      actions: [
        IconButton(tooltip: 'به‌روزرسانی', onPressed: _refresh, icon: const Icon(Icons.refresh)),
        if (_rootUri != null && _selectedCollection == null)
          IconButton(tooltip: 'ایجاد مجموعه', onPressed: _createCollection, icon: const Icon(Icons.create_new_folder_outlined)),
        if (_selectedCollection != null)
          IconButton(tooltip: 'افزودن تصویر', onPressed: _addImages, icon: const Icon(Icons.add_photo_alternate_outlined)),
      ],
    ),
    body: _loading ? const Center(child: CircularProgressIndicator())
      : _rootUri == null ? _emptyRoot()
      : _selectedCollection == null ? _collectionList() : _imageGrid(),
  );

  Widget _emptyRoot() => Center(child: Padding(
    padding: const EdgeInsets.all(24),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.folder_open_outlined, size: 56),
      const SizedBox(height: 12),
      const Text('برای نمایش مجموعه‌ها، پوشه Pictures گوشی را انتخاب کنید.', textAlign: TextAlign.center),
      const SizedBox(height: 16),
      FilledButton.icon(onPressed: _chooseRoot, icon: const Icon(Icons.folder), label: const Text('انتخاب پوشه Pictures')),
    ]),
  ));

  Widget _collectionList() {
    if (_collections.isEmpty) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('هنوز مجموعه‌ای ساخته نشده است.'),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: _createCollection, icon: const Icon(Icons.create_new_folder), label: const Text('ایجاد مجموعه')),
    ]));
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _collections.length,
      itemBuilder: (context, index) {
        final folder = _collections[index];
        return FutureBuilder<List<SafDocumentFile>>(
          future: _service.images(folder.uri),
          builder: (context, snapshot) => Card(child: ListTile(
            leading: const Icon(Icons.folder_outlined, size: 34),
            title: Text(_service.displayName(folder.name)),
            subtitle: Text('${snapshot.data?.length ?? 0} تصویر'),
            onTap: () => _openCollection(folder),
            trailing: PopupMenuButton<String>(
              onSelected: (action) {
                if (action == 'rename') _renameCollection(folder);
                if (action == 'delete') _deleteCollection(folder);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'rename', child: Text('تغییر نام')),
                PopupMenuItem(value: 'delete', child: Text('حذف مجموعه')),
              ],
            ),
          )),
        );
      },
    );
  }

  Widget _imageGrid() {
    if (_images.isEmpty) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('این مجموعه هنوز تصویری ندارد.'),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: _addImages, icon: const Icon(Icons.add_photo_alternate), label: const Text('افزودن تصویر')),
    ]));
    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8),
      itemCount: _images.length,
      itemBuilder: (context, index) {
        final image = _images[index];
        return Card(clipBehavior: Clip.antiAlias, child: Stack(fit: StackFit.expand, children: [
          FutureBuilder<Uint8List?>(
            future: _service.thumbnail(image),
            builder: (context, snapshot) => snapshot.data == null
              ? const Center(child: Icon(Icons.image_outlined, size: 36))
              : Image.memory(snapshot.data!, fit: BoxFit.cover),
          ),
          Positioned(left: 0, right: 0, bottom: 0, child: ColoredBox(
            color: Colors.black54,
            child: Text(image.name, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 10)),
          )),
          Positioned(top: 0, right: 0, child: PopupMenuButton<String>(
            onSelected: (action) {
              if (action == 'rename') _renameImage(image);
              if (action == 'move') _moveImage(image);
              if (action == 'delete') _deleteImage(image);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'rename', child: Text('تغییر نام')),
              PopupMenuItem(value: 'move', child: Text('انتقال به مجموعه دیگر')),
              PopupMenuItem(value: 'delete', child: Text('حذف تصویر')),
            ],
          )),
        ]));
      },
    );
  }
}
