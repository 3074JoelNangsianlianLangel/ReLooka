
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:relooka/core/app_colors.dart';
import 'package:relooka/core/app_theme.dart';
import 'package:relooka/models/product_model.dart';

class VirtualTryOnScreen extends StatefulWidget {
  final Product product;

  const VirtualTryOnScreen({
    super.key,
    required this.product,
  });

  @override
  State<VirtualTryOnScreen> createState() =>
      _VirtualTryOnScreenState();
}

class _VirtualTryOnScreenState extends State<VirtualTryOnScreen> {
  final ImagePicker _picker = ImagePicker();

  Uint8List? _personPhoto;
  bool _loading = false;

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      setState(() => _loading = true);

      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() => _personPhoto = bytes);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not select photo: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Choose Your Photo',
                style: AppTheme.heading(size: 20),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.brown,
                ),
                title: const Text('Take a Photo'),
                subtitle: const Text('Use your device camera'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickPhoto(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColors.brown,
                ),
                title: const Text('Choose from Gallery'),
                subtitle: const Text('Upload an existing photograph'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickPhoto(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _generatePreview() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Your photo and outfit are ready. '
          'AI virtual try-on will be enabled after service integration.',
        ),
        duration: Duration(seconds: 4),
      ),
    );
  }

  Widget _garmentImage() {
    final url = widget.product.imageUrl;

    if (url == null || url.isEmpty) {
      return const Center(
        child: Icon(
          Icons.checkroom_outlined,
          size: 65,
          color: AppColors.textSecondary,
        ),
      );
    }

    final isNetwork = url.startsWith('http://') ||
        url.startsWith('https://');

    return isNetwork
        ? Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.checkroom_outlined,
              size: 65,
              color: AppColors.textSecondary,
            ),
          )
        : Image.asset(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.checkroom_outlined,
              size: 65,
              color: AppColors.textSecondary,
            ),
          );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.dark,
        elevation: 0,
        title: Text(
          'Virtual Try-On',
          style: AppTheme.heading(size: 21),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'See how it looks on you',
                style: AppTheme.heading(size: 27),
              ),
              const SizedBox(height: 8),
              const Text(
                'Upload a full-body photograph or take a new one '
                'to preview your selected outfit.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),

              Text(
                'SELECTED OUTFIT',
                style: AppTheme.heading(
                  size: 14,
                  weight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 90,
                        height: 110,
                        child: _garmentImage(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.product.name,
                            style: AppTheme.heading(size: 17),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            widget.product.category,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            widget.product.fabric,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              Text(
                'YOUR PHOTO',
                style: AppTheme.heading(
                  size: 14,
                  weight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),

              GestureDetector(
                onTap: _loading ? null : _showPhotoOptions,
                child: Container(
                  width: double.infinity,
                  height: 340,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.border,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _loading
                      ? const Center(
                          child: CircularProgressIndicator(),
                        )
                      : _personPhoto != null
                          ? Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.memory(
                                  _personPhoto!,
                                  fit: BoxFit.contain,
                                ),
                                Positioned(
                                  right: 12,
                                  top: 12,
                                  child: IconButton.filled(
                                    onPressed: _showPhotoOptions,
                                    icon: const Icon(Icons.edit),
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.add_a_photo_outlined,
                                  size: 55,
                                  color: AppColors.brown,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Add Your Photograph',
                                  style: AppTheme.heading(size: 18),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Tap here to open camera or gallery',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Tip: Use a clear, full-body photograph with '
                'good lighting and a simple background.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _personPhoto == null || _loading
                      ? null
                      : _generatePreview,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Generate Try-On Preview'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.dark,
                    padding: const EdgeInsets.symmetric(
                      vertical: 17,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              if (_personPhoto != null)
                Center(
                  child: TextButton.icon(
                    onPressed: () {
                      setState(() => _personPhoto = null);
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Remove Photograph'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
