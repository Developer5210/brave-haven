import 'package:app/app/themes/app_styles.dart';
import 'package:flutter/material.dart';

class TranscriptionTile extends StatefulWidget {
  final String transcription;

  const TranscriptionTile({super.key, required this.transcription});

  @override
  State<TranscriptionTile> createState() => _TranscriptionTileState();
}

class _TranscriptionTileState extends State<TranscriptionTile> {
  static const int _maxPreviewLength = 150;
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final isLongText = widget.transcription.length > _maxPreviewLength;
    final displayText = !_isExpanded && isLongText
        ? '${widget.transcription.substring(0, _maxPreviewLength)}...'
        : widget.transcription;

    return InkWell(
      onTap: isLongText ? _toggleExpansion : null,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(isLongText),
            const SizedBox(height: 8),
            Text(displayText, style: AppStyles.body2()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isLongText) {
    return Row(
      children: [
        const Icon(Icons.transcribe, size: 16, color: Colors.black54),
        const SizedBox(width: 8),
        Text('Transcription', style: AppStyles.body2()),
        const Spacer(),
        if (isLongText)
          Icon(
            _isExpanded ? Icons.expand_less : Icons.expand_more,
            size: 18,
            color: Colors.black54,
          ),
      ],
    );
  }

  void _toggleExpansion() {
    setState(() => _isExpanded = !_isExpanded);
  }
}
