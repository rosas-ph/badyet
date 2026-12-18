import 'package:material_ui/material_ui.dart';

/// Owns [TextEditingController] instances for the full route lifetime of a dialog,
/// disposing them strictly in [State.dispose] after route exit transitions complete.
class FormDialogHost extends StatefulWidget {
  const FormDialogHost({
    required this.controllerCount,
    required this.builder,
    super.key,
    this.initialTexts,
  });

  final int controllerCount;
  final List<String>? initialTexts;
  final Widget Function(
    BuildContext context,
    List<TextEditingController> controllers,
    StateSetter setState,
  ) builder;

  @override
  State<FormDialogHost> createState() => _FormDialogHostState();
}

class _FormDialogHostState extends State<FormDialogHost> {
  late final List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = List<TextEditingController>.generate(
      widget.controllerCount,
      (int i) => TextEditingController(
        text: widget.initialTexts != null && i < widget.initialTexts!.length
            ? widget.initialTexts![i]
            : '',
      ),
      growable: false,
    );
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _controllers, setState);
  }
}
