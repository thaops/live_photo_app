import 'package:flutter/material.dart';

class CaptionField extends StatefulWidget {
  const CaptionField({super.key, required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<CaptionField> createState() => _CaptionFieldState();
}

class _CaptionFieldState extends State<CaptionField> {
  late final _ctrl = TextEditingController(text: widget.value);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Chú thích', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        TextField(
          controller: _ctrl,
          onChanged: widget.onChanged,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Thêm chú thích...'),
        ),
      ],
    );
  }
}
