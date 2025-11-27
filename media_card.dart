import 'package:flutter/material.dart';
import 'package:velox/theme/theme.dart';
import 'package:velox/widgets/glass_container.dart';

class MediaCard extends StatefulWidget {
  final String title;
  final String channel;
  final String duration;
  final String thumbnailUrl;
  final List<Map<String, dynamic>> formats;
  final Function(String?, String?) onDownload; // formatId, quality

  const MediaCard({
    super.key,
    required this.title,
    required this.channel,
    required this.duration,
    required this.thumbnailUrl,
    required this.formats,
    required this.onDownload,
  });

  @override
  State<MediaCard> createState() => _MediaCardState();
}

class _MediaCardState extends State<MediaCard> {
  String _selectedFormat = 'Video';
  String? _selectedQuality;
  String? _selectedFormatId;

  @override
  Widget build(BuildContext context) {
    // Filter formats based on selection
    final availableFormats = widget.formats.where((f) {
      if (_selectedFormat == 'Video') {
        return f['type'] == 'video';
      } else {
        return f['type'] == 'audio';
      }
    }).toList();

    // Deduplicate qualities
    final qualities = availableFormats
        .map((f) => f['quality'] as String)
        .toSet()
        .toList();

    // Sort qualities (simple string sort for now, could be improved)
    qualities.sort((a, b) => b.compareTo(a));

    if (_selectedQuality == null || !qualities.contains(_selectedQuality)) {
      if (qualities.isNotEmpty) {
        _selectedQuality = qualities.first;
      } else {
        _selectedQuality = null;
      }
    }

    // Find format ID for selected quality
    if (_selectedQuality != null) {
      final selected = availableFormats.firstWhere(
        (f) => f['quality'] == _selectedQuality,
        orElse: () => availableFormats.first,
      );
      _selectedFormatId = selected['id'];
    }

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 500;
          return isNarrow
              ? _buildVerticalLayout(qualities)
              : _buildHorizontalLayout(qualities);
        },
      ),
    );
  }

  Widget _buildHorizontalLayout(List<String> qualities) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildThumbnail(),
        const SizedBox(width: 24),
        Expanded(child: _buildDetails()),
        const SizedBox(width: 24),
        _buildActions(qualities),
      ],
    );
  }

  Widget _buildVerticalLayout(List<String> qualities) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildThumbnail(),
            const SizedBox(width: 16),
            Expanded(child: _buildDetails()),
          ],
        ),
        const SizedBox(height: 24),
        _buildActions(qualities),
      ],
    );
  }

  Widget _buildThumbnail() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        widget.thumbnailUrl,
        width: 160,
        height: 90,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: 160,
          height: 90,
          color: AppColors.carbon,
          child: const Icon(Icons.broken_image, color: AppColors.ash),
        ),
      ),
    );
  }

  Widget _buildDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.title,
          style: AppTextStyles.h2.copyWith(fontSize: 20),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Flexible(
              child: Text(
                widget.channel,
                style: AppTextStyles.body.copyWith(color: AppColors.ash),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 16),
            const Icon(Icons.timer, size: 16, color: AppColors.ash),
            const SizedBox(width: 4),
            Text(
              widget.duration,
              style: AppTextStyles.body.copyWith(color: AppColors.ash),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActions(List<String> qualities) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Format Selector
        Container(
          decoration: BoxDecoration(
            color: AppColors.voidColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          padding: const EdgeInsets.all(4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _FormatButton(
                label: 'Video',
                isSelected: _selectedFormat == 'Video',
                onTap: () => setState(() {
                  _selectedFormat = 'Video';
                  _selectedQuality = null; // Reset quality
                }),
              ),
              _FormatButton(
                label: 'Audio',
                isSelected: _selectedFormat == 'Audio',
                onTap: () => setState(() {
                  _selectedFormat = 'Audio';
                  _selectedQuality = null; // Reset quality
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Quality Dropdown
        if (qualities.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.carbon.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedQuality,
                dropdownColor: AppColors.carbon,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.cyanRay,
                ),
                style: AppTextStyles.button.copyWith(fontSize: 12),
                items: qualities.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (newValue) {
                  if (newValue != null) {
                    setState(() => _selectedQuality = newValue);
                  }
                },
              ),
            ),
          ),
        const SizedBox(height: 16),

        // Download Button
        ElevatedButton(
          onPressed: () =>
              widget.onDownload(_selectedFormatId, _selectedQuality),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.electricIndigo,
            foregroundColor: AppColors.mist,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 8,
            shadowColor: AppColors.electricIndigo.withOpacity(0.4),
          ),
          child: Text('DOWNLOAD', style: AppTextStyles.button),
        ),
      ],
    );
  }
}

class _FormatButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FormatButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.carbon : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: AppTextStyles.button.copyWith(
            color: isSelected ? AppColors.mist : AppColors.ash,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
