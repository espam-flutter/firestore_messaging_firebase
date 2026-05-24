import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/item.dart';
import '../viewmodels/input_view_model.dart';

/// Formulario de ingesta: crea o edita documentos en la colección `items`.
class InputScreen extends StatefulWidget {
  const InputScreen({super.key, this.item});

  final Item? item;

  bool get isEditing => item != null;

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.item?.title ?? '');
    _descriptionController = TextEditingController(
      text: widget.item?.description ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    final viewModel = context.read<InputViewModel>();
    final success = await viewModel.saveItem(
      title: _titleController.text,
      description: _descriptionController.text,
      itemId: widget.item?.id,
    );

    if (!mounted) return;

    if (success) {
      if (widget.isEditing) {
        Navigator.of(context).pop();
      } else {
        _titleController.clear();
        _descriptionController.clear();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'Item actualizado.'
                : 'Item guardado. Si estás sin conexión, se sincronizará al volver en línea.',
          ),
        ),
      );
    } else if (viewModel.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(viewModel.errorMessage!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<InputViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Editar item' : 'Nuevo item'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
                enabled: !viewModel.isLoading,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa un título';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
                enabled: !viewModel.isLoading,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa una descripción';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: viewModel.isLoading ? null : _onSave,
                icon: viewModel.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(widget.isEditing ? Icons.check : Icons.save),
                label: Text(
                  viewModel.isLoading
                      ? 'Guardando...'
                      : widget.isEditing
                      ? 'Actualizar'
                      : 'Guardar',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
