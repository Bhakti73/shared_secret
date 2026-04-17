import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/files_bloc.dart';
import '../models/models.dart';
import '../theme/theme.dart';

class FilesScreen extends StatelessWidget {
  const FilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FilesBloc()..add(LoadFiles()),
      child: Scaffold(
        backgroundColor: bgPrimary,
        appBar: _buildAppBar(),
        body: const _FilesBody(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: accentRed,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text('My Files', style: AppTypography.body(size: 16, weight: FontWeight.w600)),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.more_vert, color: textMuted),
          onPressed: () {},
        ),
      ],
    );
  }
}

class _FilesBody extends StatelessWidget {
  const _FilesBody();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: _buildSearchBar(context),
        ),
        const SizedBox(height: 12),
        _buildFilterRow(),
        const SizedBox(height: 12),
        Expanded(
          child: BlocBuilder<FilesBloc, FilesState>(
            builder: (context, state) {
              if (state.status == FilesStatus.loading) {
                return const Center(child: CircularProgressIndicator(color: accentRed));
              }
              if (state.filteredFiles.isEmpty) {
                return _buildEmptyState();
              }
              return _buildFileList(state.filteredFiles);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return TextField(
      onChanged: (query) => context.read<FilesBloc>().add(SearchFiles(query)),
      style: AppTypography.body(size: 14),
      decoration: InputDecoration(
        hintText: 'Search secrets...',
        prefixIcon: const Icon(Icons.search, color: textDim, size: 18),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }

  Widget _buildFilterRow() {
    return SizedBox(
      height: 32,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        children: const [
          _FilterChip(label: 'All', selected: true),
          SizedBox(width: 8),
          _FilterChip(label: 'Sharded', selected: false),
          SizedBox(width: 8),
          _FilterChip(label: 'Await Partner', selected: false),
          SizedBox(width: 8),
          _FilterChip(label: 'Local Only', selected: false),
        ],
      ),
    );
  }

  Widget _buildFileList(List<SecretFile> files) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      itemCount: files.length,
      itemBuilder: (context, index) => _FileRow(file: files[index]),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_outlined, size: 48, color: textDim.withOpacity(0.5)),
          const SizedBox(height: 12),
          Text(
            'No files yet',
            style: AppTypography.body(size: 14, color: textMuted),
          ),
          const SizedBox(height: 4),
          Text(
            'Create a new secret to get started',
            style: AppTypography.body(size: 12, color: textDim),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;

  const _FilterChip({required this.label, required this.selected});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      backgroundColor: selected ? accentRed.withOpacity(0.2) : bgSurface,
      side: BorderSide(color: selected ? accentRed : borderColor),
      labelStyle: AppTypography.mono(size: 10, color: selected ? accentRed : textMuted),
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

class _FileRow extends StatelessWidget {
  final SecretFile file;

  const _FileRow({required this.file});

  Color get _badgeBg {
    switch (file.type) {
      case FileType.image: return badgeImgBg;
      case FileType.document: return badgeDocBg;
      case FileType.video: return badgeDocBg;
      case FileType.audio: return badgeAudBg;
      case FileType.encrypted: return badgeAudBg;
      case FileType.unknown: return badgeFileBg;
    }
  }

  Color get _badgeText {
    switch (file.type) {
      case FileType.image: return badgeImgText;
      case FileType.document: return badgeDocText;
      case FileType.video: return badgeDocText;
      case FileType.audio: return badgeAudText;
      case FileType.encrypted: return badgeAudText;
      case FileType.unknown: return badgeFileText;
    }
  }

  Color get _statusBg {
    switch (file.status) {
      case FileStatus.sharded: return const Color(0xFF1A0808);
      case FileStatus.linked: return const Color(0xFF0A1A2A);
      case FileStatus.local: return const Color(0xFF1A1A1A);
    }
  }

  Color get _statusText {
    switch (file.status) {
      case FileStatus.sharded: return accentRed;
      case FileStatus.linked: return statusBlue;
      case FileStatus.local: return textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = _formatSize(file.sizeBytes);
    final date = _formatDate(file.createdAt);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      height: 56,
      decoration: BoxDecoration(
        color: bgSurface,
        borderRadius: BorderRadius.circular(4),
        border: file.status == FileStatus.linked
            ? Border.all(color: statusBlue.withOpacity(0.5))
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: double.infinity,
            decoration: BoxDecoration(
              color: _badgeBg,
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(4)),
            ),
            alignment: Alignment.center,
            child: Text(
              file.typeLabel,
              style: AppTypography.mono(size: 9, color: _badgeText, weight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.filename,
                  style: AppTypography.body(size: 13, weight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 2),
                Text(
                  '$size · $date',
                  style: AppTypography.body(size: 11, color: textDim),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: _statusBg,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              file.statusLabel,
              style: AppTypography.mono(size: 8, color: _statusText, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
