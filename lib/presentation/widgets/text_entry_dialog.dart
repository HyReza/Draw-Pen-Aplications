import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/text_annotation.dart';

class TextEntryDialog extends StatefulWidget {
  final Offset position;
  final ValueChanged<TextAnnotation> onTextSubmitted;

  const TextEntryDialog({
    super.key,
    required this.position,
    required this.onTextSubmitted,
  });

  @override
  State<TextEntryDialog> createState() => _TextEntryDialogState();
}

class _TextEntryDialogState extends State<TextEntryDialog> {
  final TextEditingController _textController = TextEditingController();
  Color _selectedColor = AppColors.primary;
  double _fontSize = 18.0;
  bool _isBold = false;
  bool _hasBackground = true;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E1E22),
      title: const Text('Tambah Catatan Teks', style: TextStyle(fontSize: 18, color: Colors.white)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _textController,
              autofocus: true,
              maxLines: 3,
              style: TextStyle(
                color: Colors.white,
                fontSize: _fontSize,
                fontWeight: _isBold ? FontWeight.bold : FontWeight.normal,
              ),
              decoration: InputDecoration(
                hintText: 'Ketik catatan di sini...',
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.format_bold, color: _isBold ? AppColors.primary : Colors.white60),
                  onPressed: () => setState(() => _isBold = !_isBold),
                ),
                IconButton(
                  icon: Icon(Icons.palette_outlined, color: _hasBackground ? AppColors.primary : Colors.white60),
                  onPressed: () => setState(() => _hasBackground = !_hasBackground),
                  tooltip: 'Background Badge',
                ),
                const Spacer(),
                const Text('Ukuran: ', style: TextStyle(fontSize: 12, color: Colors.white60)),
                Text('${_fontSize.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            Slider(
              value: _fontSize,
              min: 12.0,
              max: 36.0,
              onChanged: (v) => setState(() => _fontSize = v),
            ),
            // Color Selector Row
            Wrap(
              spacing: 8,
              children: AppColors.standardPalette.take(6).map((color) {
                final isSelected = _selectedColor.value == color.value;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = color),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? Colors.white : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal', style: TextStyle(color: Colors.white60)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () {
            final text = _textController.text.trim();
            if (text.isNotEmpty) {
              final annotation = TextAnnotation(
                text: text,
                position: widget.position,
                color: _selectedColor,
                fontSize: _fontSize,
                isBold: _isBold,
                backgroundColor: _hasBackground ? Colors.black.withOpacity(0.7) : null,
              );
              widget.onTextSubmitted(annotation);
            }
            Navigator.pop(context);
          },
          child: const Text('Tambahkan', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
