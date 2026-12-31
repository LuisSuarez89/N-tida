import 'package:flutter/material.dart';

import '../../models/property.dart';

class PropertyFormDialog extends StatefulWidget {
  const PropertyFormDialog({required this.onSave, super.key});

  final Future<void> Function(Property property) onSave;

  @override
  State<PropertyFormDialog> createState() => _PropertyFormDialogState();
}

class _PropertyFormDialogState extends State<PropertyFormDialog> {
  static const _propertyTypes = ['Apartamento', 'Casa', 'Estudio', 'Otro'];

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _addressDetails = TextEditingController();
  final _city = TextEditingController(text: 'Bogotá');
  final _area = TextEditingController();
  String _propertyType = _propertyTypes.first;
  int _bedrooms = 2;
  int _bathrooms = 1;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _addressDetails.dispose();
    _city.dispose();
    _area.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Agregar inmueble'),
    content: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _textField(_name, 'Nombre para identificarlo'),
              const SizedBox(height: 12),
              _textField(_address, 'Dirección'),
              const SizedBox(height: 12),
              _textField(
                _addressDetails,
                'Complemento (apto, torre, interior)',
                required: false,
              ),
              const SizedBox(height: 12),
              _textField(_city, 'Ciudad o municipio'),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _propertyType,
                decoration: const InputDecoration(
                  labelText: 'Tipo de inmueble',
                ),
                items: _propertyTypes
                    .map(
                      (type) =>
                          DropdownMenuItem(value: type, child: Text(type)),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _propertyType = value ?? _propertyType),
              ),
              const SizedBox(height: 12),
              _textField(
                _area,
                'Área aproximada (m²)',
                keyboardType: TextInputType.number,
                validator: (value) {
                  final area = int.tryParse(value?.trim() ?? '');
                  return area != null && area > 0
                      ? null
                      : 'Ingresa un área válida';
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _countDropdown(
                      label: 'Habitaciones',
                      value: _bedrooms,
                      onChanged: (value) =>
                          setState(() => _bedrooms = value ?? _bedrooms),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _countDropdown(
                      label: 'Baños',
                      value: _bathrooms,
                      onChanged: (value) =>
                          setState(() => _bathrooms = value ?? _bathrooms),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _loading ? null : () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: _loading ? null : _save,
        child: Text(_loading ? 'Guardando…' : 'Guardar inmueble'),
      ),
    ],
  );

  Widget _textField(
    TextEditingController controller,
    String label, {
    bool required = true,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    textCapitalization: TextCapitalization.sentences,
    validator:
        validator ??
        (value) {
          final empty = value == null || value.trim().isEmpty;
          if (!required && empty) return null;
          return empty ? 'Este campo es obligatorio' : null;
        },
    decoration: InputDecoration(labelText: label),
  );

  Widget _countDropdown({
    required String label,
    required int value,
    required ValueChanged<int?> onChanged,
  }) => DropdownButtonFormField<int>(
    initialValue: value,
    decoration: InputDecoration(labelText: label),
    items: List.generate(8, (index) => index + 1)
        .map((count) => DropdownMenuItem(value: count, child: Text('$count')))
        .toList(),
    onChanged: onChanged,
  );

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final property = Property(
      id: 'PROP-${DateTime.now().microsecondsSinceEpoch}',
      name: _name.text.trim(),
      address: _address.text.trim(),
      addressDetails: _addressDetails.text.trim(),
      city: _city.text.trim(),
      propertyType: _propertyType,
      area: int.parse(_area.text.trim()),
      bedrooms: _bedrooms,
      bathrooms: _bathrooms,
    );
    try {
      await widget.onSave(property);
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar el inmueble: $error')),
      );
      return;
    }
    if (mounted) Navigator.pop(context);
  }
}
