import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class HomeworkField extends StatefulWidget {
  final int index;
  final double value;
  final ValueChanged<String> onChanged;
  final VoidCallback? onRemove;

  const HomeworkField({
    super.key,
    required this.index,
    required this.value,
    required this.onChanged,
    this.onRemove,
  });

  @override
  State<HomeworkField> createState() => _HomeworkFieldState();
}

class _HomeworkFieldState extends State<HomeworkField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value.toStringAsFixed(0));
  }

  @override
  void didUpdateWidget(HomeworkField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != double.tryParse(_controller.text)) {
      _controller.text = widget.value.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              'Homework ${widget.index + 1}',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}(\.\d{0,1})?$')),
              ],
              onChanged: widget.onChanged,
              decoration: const InputDecoration(
                labelText: 'Grade',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),
          if (widget.onRemove != null) ...[
            const SizedBox(width: 8),
            IconButton(
              onPressed: widget.onRemove,
              icon: const Icon(Icons.delete, color: Colors.red),
              tooltip: 'Remove Homework',
            ),
          ],
        ],
      ),
    );
  }
}