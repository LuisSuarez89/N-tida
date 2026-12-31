import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../data/app_controller.dart';
import '../../models/property.dart';
import '../../models/service_request.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({
    required this.controller,
    required this.onSubmit,
    required this.onCompleted,
    required this.onAddProperty,
    super.key,
  });

  final AppController controller;
  final Future<void> Function(ServiceRequest request) onSubmit;
  final VoidCallback onCompleted;
  final VoidCallback onAddProperty;

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final _formKey = GlobalKey<FormState>();
  final _instructions = TextEditingController();
  final _observations = TextEditingController();
  final _accessInfo = TextEditingController();

  static const _services = [
    'Aseo general del hogar',
    'Aseo profundo',
    'Aseo de cocina',
    'Aseo de baños',
    'Aseo de apartamento desocupado',
    'Otro servicio',
  ];
  static const _timeSlots = [
    '8:00 a. m.',
    '9:00 a. m.',
    '10:00 a. m.',
    '1:00 p. m.',
    '2:00 p. m.',
  ];
  String _serviceType = _services.first;
  String? _selectedPropertyId;
  String _time = _timeSlots.first;
  DateTime _date = DateUtils.dateOnly(
    DateTime.now(),
  ).add(const Duration(days: 2));
  int _duration = 4;
  bool _loading = false;

  @override
  void dispose() {
    _instructions.dispose();
    _observations.dispose();
    _accessInfo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.controller,
    builder: (context, _) {
      final properties = widget.controller.properties;
      Property? selectedProperty;
      for (final property in properties) {
        if (property.id == _selectedPropertyId) {
          selectedProperty = property;
          break;
        }
      }
      selectedProperty ??= properties.isEmpty ? null : properties.first;
      return SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Solicitar un servicio',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Cuéntanos qué necesitas y cuándo te viene bien.',
              style: TextStyle(color: AppTheme.muted),
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth > 900;
                final form = Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _section(
                        context,
                        number: '01',
                        title: 'Tipo de servicio',
                        subtitle: 'Elige el tipo de aseo que necesitas.',
                        child: DropdownButtonFormField<String>(
                          initialValue: _serviceType,
                          decoration: const InputDecoration(
                            labelText: 'Servicio',
                            prefixIcon: Icon(Icons.cleaning_services_outlined),
                          ),
                          items: _services
                              .map(
                                (service) => DropdownMenuItem(
                                  value: service,
                                  child: Text(
                                    service,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _serviceType = value!),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _section(
                        context,
                        number: '02',
                        title: 'Información del inmueble',
                        subtitle: 'Selecciona uno de tus inmuebles guardados.',
                        child: properties.isEmpty
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Aún no tienes inmuebles guardados.',
                                    style: TextStyle(color: AppTheme.muted),
                                  ),
                                  const SizedBox(height: 12),
                                  OutlinedButton.icon(
                                    onPressed: widget.onAddProperty,
                                    icon: const Icon(Icons.add),
                                    label: const Text('Agregar inmueble'),
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  DropdownButtonFormField<String>(
                                    initialValue: selectedProperty!.id,
                                    decoration: const InputDecoration(
                                      labelText: 'Inmueble',
                                      prefixIcon: Icon(
                                        Icons.home_work_outlined,
                                      ),
                                    ),
                                    items: properties
                                        .map(
                                          (property) => DropdownMenuItem(
                                            value: property.id,
                                            child: Text(
                                              property.name,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (value) => setState(
                                      () => _selectedPropertyId = value,
                                    ),
                                  ),
                                  const SizedBox(height: 13),
                                  _propertyDetails(selectedProperty),
                                ],
                              ),
                      ),
                      const SizedBox(height: 16),
                      _section(
                        context,
                        number: '03',
                        title: 'Programación',
                        subtitle:
                            'Selecciona la fecha y el horario preferidos.',
                        child: Column(
                          children: [
                            LayoutBuilder(
                              builder: (context, rowConstraints) {
                                final compact = rowConstraints.maxWidth < 480;
                                final dateButton = OutlinedButton.icon(
                                  onPressed: _selectDate,
                                  icon: const Icon(
                                    Icons.calendar_month_outlined,
                                  ),
                                  label: Text(_formatDate(context, _date)),
                                  style: OutlinedButton.styleFrom(
                                    alignment: Alignment.centerLeft,
                                    minimumSize: const Size(
                                      double.infinity,
                                      54,
                                    ),
                                  ),
                                );
                                final timeDropdown =
                                    DropdownButtonFormField<String>(
                                      initialValue: _time,
                                      decoration: const InputDecoration(
                                        labelText: 'Horario preferido',
                                        prefixIcon: Icon(
                                          Icons.schedule_outlined,
                                        ),
                                      ),
                                      items: _timeSlots
                                          .map(
                                            (slot) => DropdownMenuItem(
                                              value: slot,
                                              child: Text(slot),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (value) =>
                                          setState(() => _time = value!),
                                    );
                                return compact
                                    ? Column(
                                        children: [
                                          dateButton,
                                          const SizedBox(height: 13),
                                          timeDropdown,
                                        ],
                                      )
                                    : Row(
                                        children: [
                                          Expanded(child: dateButton),
                                          const SizedBox(width: 12),
                                          Expanded(child: timeDropdown),
                                        ],
                                      );
                              },
                            ),
                            const SizedBox(height: 13),
                            DropdownButtonFormField<int>(
                              initialValue: _duration,
                              decoration: const InputDecoration(
                                labelText: 'Duración estimada',
                                prefixIcon: Icon(
                                  Icons.hourglass_bottom_outlined,
                                ),
                              ),
                              items: [2, 3, 4, 5, 6, 7, 8]
                                  .map(
                                    (hours) => DropdownMenuItem(
                                      value: hours,
                                      child: Text('$hours horas'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) =>
                                  setState(() => _duration = value!),
                            ),
                            const SizedBox(height: 13),
                            _textField(
                              _instructions,
                              'Instrucciones especiales (opcional)',
                              maxLines: 2,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _section(
                        context,
                        number: '04',
                        title: 'Información adicional',
                        subtitle:
                            'Comparte cualquier detalle que debamos saber.',
                        child: Column(
                          children: [
                            _textField(
                              _observations,
                              'Observaciones',
                              maxLines: 3,
                            ),
                            const SizedBox(height: 13),
                            _textField(
                              _accessInfo,
                              'Información de acceso al inmueble',
                              hint: 'Portería, citófono u otras indicaciones',
                              maxLines: 2,
                            ),
                          ],
                        ),
                      ),
                      if (!wide) ...[
                        const SizedBox(height: 16),
                        _summary(context, selectedProperty),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _loading || selectedProperty == null
                              ? null
                              : () => _submit(selectedProperty!),
                          icon: _loading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.send_outlined),
                          label: Text(
                            _loading
                                ? 'Enviando solicitud…'
                                : 'Solicitar servicio',
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'La disponibilidad y el valor se confirmarán manualmente.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.muted, fontSize: 12),
                      ),
                    ],
                  ),
                );
                if (!wide) return form;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: form),
                    const SizedBox(width: 18),
                    Expanded(
                      flex: 3,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 0),
                        child: _summary(context, selectedProperty),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
    },
  );

  Widget _section(
    BuildContext context, {
    required String number,
    required String title,
    required String subtitle,
    required Widget child,
  }) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppTheme.mint,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  number,
                  style: const TextStyle(
                    color: AppTheme.forest,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    ),
  );

  Widget _propertyDetails(Property property) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppTheme.mint,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          property.addressDetails.isEmpty
              ? '${property.address}, ${property.city}'
              : '${property.address}, ${property.addressDetails}, ${property.city}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 5),
        Text(
          '${property.propertyType} · ${property.area} m² · '
          '${property.bedrooms} habitaciones · ${property.bathrooms} baños',
          style: const TextStyle(color: AppTheme.muted, fontSize: 12),
        ),
      ],
    ),
  );

  Widget _summary(BuildContext context, Property? property) => Card(
    child: Padding(
      padding: const EdgeInsets.all(21),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.receipt_long_outlined, color: AppTheme.forest),
              SizedBox(width: 9),
              Text(
                'Resumen',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _summaryLine('Servicio', _serviceType),
          _summaryLine(
            'Inmueble',
            property?.name ?? 'Por seleccionar',
          ),
          if (property != null)
            _summaryLine('Dirección', '${property.address}, ${property.city}'),
          _summaryLine('Fecha', _formatDate(context, _date)),
          _summaryLine('Horario', _time),
          _summaryLine('Duración', '$_duration horas aprox.'),
          const Divider(height: 24),
          const Text(
            'Valor por confirmar',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          const Text(
            'La empresa verificará la disponibilidad y el valor antes de confirmar.',
            style: TextStyle(color: AppTheme.muted, fontSize: 12, height: 1.45),
          ),
        ],
      ),
    ),
  );

  Widget _summaryLine(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppTheme.muted, fontSize: 12),
        ),
        const SizedBox(height: 3),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );

  Widget _textField(
    TextEditingController controller,
    String label, {
    String? hint,
    int maxLines = 1,
  }) => TextFormField(
    controller: controller,
    maxLines: maxLines,
    textCapitalization: TextCapitalization.sentences,
    onChanged: (_) => setState(() {}),
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      alignLabelWithHint: maxLines > 1,
    ),
  );

  Future<void> _selectDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(today) ? today : _date,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      helpText: 'Selecciona la fecha del servicio',
      cancelText: 'Cancelar',
      confirmText: 'Elegir',
    );
    if (selected != null) setState(() => _date = selected);
  }

  String _formatDate(BuildContext context, DateTime date) =>
      MaterialLocalizations.of(context).formatMediumDate(date);

  Future<void> _submit(Property property) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final request = ServiceRequest(
      id: 'NT-${DateTime.now().millisecondsSinceEpoch}',
      type: _serviceType,
      address: property.address,
      addressDetails: property.addressDetails,
      city: property.city,
      propertyType: property.propertyType,
      area: property.area,
      bedrooms: property.bedrooms,
      bathrooms: property.bathrooms,
      date: _date,
      time: _time,
      duration: _duration,
      instructions: _instructions.text.trim(),
      observations: _observations.text.trim(),
      accessInfo: _accessInfo.text.trim(),
    );
    try {
      await widget.onSubmit(request);
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar la solicitud: $error')),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _loading = false);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_outline,
          color: AppTheme.forest,
          size: 42,
        ),
        title: const Text('Solicitud recibida'),
        content: Text(
          'Tu número de solicitud es ${request.id}. La disponibilidad y el valor se verificarán manualmente; recibirás confirmación antes de agendar.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
    if (mounted) widget.onCompleted();
  }
}
