import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_log.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/repositories/transaction_photo_repository.dart';

/// Ảnh hoá đơn chỉ cần đọc được chữ; để nguyên cỡ máy chụp thì mỗi tấm nặng cả chục MB.
const double _maxSide = 1600;
const int _quality = 80;

/// Chụp hoặc chọn tối đa [limit] ảnh. Trả về rỗng khi người dùng thôi không chọn.
Future<List<Uint8List>> pickPhotos(BuildContext context, {required int limit}) async {
  final l10n = AppLocalizations.of(context)!;
  final picker = ImagePicker();

  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: AppTheme.cardColor,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (source, icon, label) in [
            (ImageSource.camera, Icons.photo_camera_outlined, l10n.takePhoto),
            (ImageSource.gallery, Icons.photo_library_outlined, l10n.chooseFromLibrary),
          ])
            if (picker.supportsImageSource(source))
              ListTile(
                leading: Icon(icon, color: AppTheme.primaryColor),
                title: Text(label, style: TextStyle(color: AppTheme.textPrimary)),
                onTap: () => Navigator.pop(sheetContext, source),
              ),
        ],
      ),
    ),
  );
  if (source == null || !context.mounted) return const [];

  try {
    final files = source == ImageSource.gallery && limit > 1
        ? await picker.pickMultiImage(
            maxWidth: _maxSide,
            maxHeight: _maxSide,
            imageQuality: _quality,
            limit: limit,
            // Vị trí chụp không liên quan gì tới khoản chi, đừng xin cũng đừng gửi đi.
            requestFullMetadata: false,
          )
        : [
            ?await picker.pickImage(
              source: source,
              maxWidth: _maxSide,
              maxHeight: _maxSide,
              imageQuality: _quality,
              requestFullMetadata: false,
            ),
          ];

    // Vài máy bỏ qua `limit` và trả về nhiều hơn.
    final photos = [for (final file in files.take(limit)) await file.readAsBytes()];
    final usable = photos.where(isUsablePhoto).toList();
    if (usable.length < photos.length && context.mounted) {
      await _tell(
        context,
        l10n.photoUnsupported(TransactionPhotoRepository.maxBytes ~/ (1024 * 1024)),
      );
    }
    return usable;
  } catch (e) {
    AppLog.error('Không lấy được ảnh', e);
    if (context.mounted) await _tell(context, l10n.photoOpenFailed);
    return const [];
  }
}

/// Cùng luật với server. Kiểm ở đây vì ảnh gửi sau, server từ chối thì không ai thấy.
bool isUsablePhoto(Uint8List bytes) {
  bool startsWith(List<int> signature, [int offset = 0]) =>
      bytes.length >= offset + signature.length &&
      [for (var i = 0; i < signature.length; i++) bytes[offset + i] == signature[i]]
          .every((match) => match);

  return bytes.length <= TransactionPhotoRepository.maxBytes &&
      (startsWith(const [0xFF, 0xD8, 0xFF]) ||
          startsWith(const [0x89, 0x50, 0x4E, 0x47]) ||
          (startsWith('RIFF'.codeUnits) && startsWith('WEBP'.codeUnits, 8)));
}

Future<void> _tell(BuildContext context, String message) => showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppLocalizations.of(dialogContext)!.close),
          ),
        ],
      ),
    );

/// Hàng ảnh nhỏ, bấm vào thì xem to. [onRemove] và [onAdd] để null là chỉ xem.
class PhotoStrip extends StatelessWidget {
  final List<Future<Uint8List>> photos;
  final ValueChanged<int>? onRemove;
  final VoidCallback? onAdd;

  const PhotoStrip({super.key, required this.photos, this.onRemove, this.onAdd});

  static const double _size = 72;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final (index, photo) in photos.indexed)
          Stack(
            clipBehavior: Clip.none,
            children: [
              Semantics(
                button: true,
                label: l10n.photoCounter(index + 1, photos.length),
                child: InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => _PhotoViewer(photos: photos, initial: index),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox.square(
                      dimension: _size,
                      child: ColoredBox(
                        color: AppTheme.subtleColor,
                        child: _PhotoImage(photo: photo, fit: BoxFit.cover, cacheWidth: 216),
                      ),
                    ),
                  ),
                ),
              ),
              if (onRemove case final onRemove?)
                PositionedDirectional(
                  top: -10,
                  end: -10,
                  child: IconButton(
                    onPressed: () => onRemove(index),
                    tooltip: l10n.removePhoto,
                    constraints: const BoxConstraints.tightFor(width: 32, height: 32),
                    padding: EdgeInsets.zero,
                    icon: Icon(Icons.cancel, size: 22, color: AppTheme.textSecondary),
                  ),
                ),
            ],
          ),
        if (onAdd case final onAdd?)
          Tooltip(
            message: l10n.addPhoto,
            child: InkWell(
              onTap: onAdd,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: _size,
                height: _size,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Icon(Icons.add_a_photo_outlined, color: AppTheme.primaryColor),
              ),
            ),
          ),
      ],
    );
  }
}

class _PhotoImage extends StatelessWidget {
  final Future<Uint8List> photo;
  final BoxFit fit;
  final int? cacheWidth;

  const _PhotoImage({required this.photo, required this.fit, this.cacheWidth});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: photo,
      builder: (context, snapshot) {
        if (snapshot.data case final bytes?) {
          return Image.memory(
            bytes,
            fit: fit,
            cacheWidth: cacheWidth,
            errorBuilder: (_, _, _) => const _BrokenPhoto(),
          );
        }
        if (snapshot.hasError) return const _BrokenPhoto();
        return const Center(
          child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
        );
      },
    );
  }
}

class _BrokenPhoto extends StatelessWidget {
  const _BrokenPhoto();

  @override
  Widget build(BuildContext context) => Center(
        child: Tooltip(
          message: AppLocalizations.of(context)!.photoLoadFailed,
          child: Icon(Icons.cloud_off_outlined, color: AppTheme.textSecondary),
        ),
      );
}

class _PhotoViewer extends StatefulWidget {
  final List<Future<Uint8List>> photos;
  final int initial;

  const _PhotoViewer({required this.photos, required this.initial});

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final PageController _controller = PageController(initialPage: widget.initial);
  late int _index = widget.initial;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          l10n.photoCounter(_index + 1, widget.photos.length),
          style: TextStyle(fontSize: 16, color: AppTheme.textPrimary),
        ),
      ),
      body: PageView(
        controller: _controller,
        onPageChanged: (index) => setState(() => _index = index),
        children: [
          for (final photo in widget.photos)
            InteractiveViewer(
              maxScale: 5,
              child: SizedBox.expand(child: _PhotoImage(photo: photo, fit: BoxFit.contain)),
            ),
        ],
      ),
    );
  }
}
