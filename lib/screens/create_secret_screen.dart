import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart' as fp;
import 'package:go_router/go_router.dart';
import 'package:mime/mime.dart';
import '../theme/theme.dart';
import '../models/models.dart';

class CreateSecretScreen extends StatefulWidget {
  const CreateSecretScreen({super.key});

  @override
  State<CreateSecretScreen> createState() => _CreateSecretScreenState();
}

class _CreateSecretScreenState extends State<CreateSecretScreen> {
  String? _selectedPath;
  String? _selectedName;
  int? _selectedSize;
  String? _selectedMimeType;

  Future<void> _pickFile() async {
    final result = await fp.FilePicker.platform.pickFiles(type: fp.FileType.any);
    if (result != null && result.files.isNotEmpty) {
      final file = result.files.first;
      final mimeType = lookupMimeType(file.name) ?? 'application/octet-stream';
      setState(() {
        _selectedPath = file.path;
        _selectedName = file.name;
        _selectedSize = file.size;
        _selectedMimeType = mimeType;
      });
    }
  }

  void _continue() {
    if (_selectedPath != null) {
      context.push('/create/configure', extra: {
        'path': _selectedPath,
        'name': _selectedName,
        'size': _selectedSize,
        'mimeType': _selectedMimeType,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: textMuted),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Create a', style: AppTypography.display()),
            Text('new secret', style: AppTypography.displayItalic()),
            const SizedBox(height: 8),
            Text(
              'Follow steps to split, encrypt, and share your file.',
              style: AppTypography.body(size: 11, color: textDim),
            ),
            const SizedBox(height: 20),
            _buildProgressIndicator(),
            const SizedBox(height: 24),
            if (_selectedPath == null)
              _buildFileDropZone()
            else
              _buildSelectedFilePreview(),
            const SizedBox(height: 24),
            _buildStepInfo(),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selectedPath != null ? _continue : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedPath != null ? accentRed : bgSurface2,
                  disabledBackgroundColor: bgSurface2,
                  disabledForegroundColor: textDim,
                ),
                child: const Text('CONTINUE →'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: 0.33,
          backgroundColor: bgSurface2,
          valueColor: const AlwaysStoppedAnimation(accentRed),
          minHeight: 3,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildStepDot(isActive: true),
            const SizedBox(width: 8),
            _buildStepDot(isActive: false),
            const SizedBox(width: 8),
            _buildStepDot(isActive: false),
          ],
        ),
      ],
    );
  }

  Widget _buildStepDot({required bool isActive}) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: isActive ? accentRed : bgSurface2,
        shape: BoxShape.circle,
        border: Border.all(color: isActive ? accentRed : textDim),
      ),
    );
  }

  Widget _buildFileDropZone() {
    return GestureDetector(
      onTap: _pickFile,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: bgSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor, style: BorderStyle.solid),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.upload_file_outlined, size: 40, color: textDim.withOpacity(0.5)),
            const SizedBox(height: 12),
            Text('Choose a file', style: AppTypography.body(size: 13, color: textMuted)),
            const SizedBox(height: 4),
            Text('Tap to browse', style: AppTypography.body(size: 11, color: textDim)),
            Text('Any format supported', style: AppTypography.body(size: 11, color: textDim)),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedFilePreview() {
    final type = SecretFile.fromMimeType(_selectedMimeType!);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accentRed.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: badgeDocBg,
              borderRadius: BorderRadius.circular(4),
            ),
            alignment: Alignment.center,
            child: Text(
              type.name.toUpperCase().substring(0, 3),
              style: AppTypography.mono(size: 9, color: badgeDocText, weight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedName!,
                  style: AppTypography.body(size: 13, weight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${(_selectedSize! / 1024).toStringAsFixed(1)} KB',
                  style: AppTypography.body(size: 11, color: textDim),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: textDim, size: 18),
            onPressed: () => setState(() {
              _selectedPath = null;
              _selectedName = null;
              _selectedSize = null;
              _selectedMimeType = null;
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildStepInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'STEP 01',
          style: AppTypography.mono(size: 10, color: accentRed, weight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          'Select your file',
          style: AppTypography.body(size: 14, weight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          'Choose the file you want to protect. Any type. It will never leave your device unencrypted.',
          style: AppTypography.body(size: 11, color: textDim),
        ),
      ],
    );
  }
}
