import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../data/app_controller.dart';
import '../../models/service_request.dart';

class ServicesPage extends StatefulWidget {
  const ServicesPage({required this.controller, super.key});

  final AppController controller;

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage> {
  int _filter = 0;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.controller,
    builder: (context, _) {
      final all = [...widget.controller.requests]
        ..sort((a, b) => b.date.compareTo(a.date));
      final filtered = all.where((request) {
        if (_filter == 1) {
          return request.status != ServiceStatus.completed &&
              request.status != ServiceStatus.cancelled;
        }
        if (_filter == 2) {
          return request.status == ServiceStatus.completed ||
              request.status == ServiceStatus.cancelled;
        }
        return true;
      }).toList();
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1050),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mis servicios',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Consulta tus solicitudes y gestiona tus próximas visitas.',
                  style: TextStyle(color: AppTheme.muted),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  children: [
                    _filterChip('Todos', 0),
                    _filterChip('Activos', 1),
                    _filterChip('Historial', 2),
                  ],
                ),
                const SizedBox(height: 18),
                if (filtered.isEmpty)
                  _EmptyServices(isHistory: _filter == 2)
                else
                  ...filtered.map(
                    (request) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _ServiceCard(
                        request: request,
                        onDetails: () => _showDetails(request),
                        onReschedule: () => _reschedule(request),
                        onCancel: () => _cancel(request),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                const _ManualReviewNote(),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _filterChip(String label, int value) => ChoiceChip(
    label: Text(label),
    selected: _filter == value,
    onSelected: (_) => setState(() => _filter = value),
    selectedColor: AppTheme.mint,
    labelStyle: TextStyle(
      color: _filter == value ? AppTheme.forest : AppTheme.muted,
      fontWeight: _filter == value ? FontWeight.w700 : FontWeight.w500,
    ),
  );

  Future<void> _showDetails(ServiceRequest request) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detalle de la solicitud'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailLine('Número', request.id),
                _DetailLine('Servicio', request.type),
                _DetailLine(
                  'Dirección',
                  '${request.address}${request.addressDetails.isEmpty ? '' : ', ${request.addressDetails}'}, ${request.city}',
                ),
                _DetailLine(
                  'Inmueble',
                  '${request.propertyType} · ${request.area} m²',
                ),
                _DetailLine(
                  'Espacios',
                  '${request.bedrooms} habitaciones · ${request.bathrooms} baños',
                ),
                _DetailLine('Fecha', _date(request.date)),
                _DetailLine('Horario', request.time),
                _DetailLine('Duración estimada', '${request.duration} horas'),
                _DetailLine('Estado', request.status.label),
                _DetailLine('Valor', 'Por confirmar'),
                if (request.instructions.isNotEmpty)
                  _DetailLine('Instrucciones', request.instructions),
                if (request.observations.isNotEmpty)
                  _DetailLine('Observaciones', request.observations),
                if (request.accessInfo.isNotEmpty)
                  _DetailLine('Acceso', request.accessInfo),
                if (request.changeReason.isNotEmpty)
                  _DetailLine('Motivo enviado', request.changeReason),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _reschedule(ServiceRequest request) async {
    final today = DateUtils.dateOnly(DateTime.now());
    DateTime selectedDate = request.date.isBefore(today) ? today : request.date;
    String selectedTime = request.time;
    final reason = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Solicitar reprogramación'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Indica una nueva fecha y horario de preferencia. La empresa revisará la disponibilidad.',
                  style: TextStyle(color: AppTheme.muted, height: 1.45),
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: dialogContext,
                      initialDate: selectedDate.isBefore(today)
                          ? today
                          : selectedDate,
                      firstDate: today,
                      lastDate: today.add(const Duration(days: 365)),
                      helpText: 'Nueva fecha',
                    );
                    if (date != null) {
                      setDialogState(() => selectedDate = date);
                    }
                  },
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(_date(selectedDate)),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedTime,
                  decoration: const InputDecoration(labelText: 'Nuevo horario'),
                  items:
                      const [
                            '8:00 a. m.',
                            '9:00 a. m.',
                            '10:00 a. m.',
                            '1:00 p. m.',
                            '2:00 p. m.',
                          ]
                          .map(
                            (time) => DropdownMenuItem(
                              value: time,
                              child: Text(time),
                            ),
                          )
                          .toList(),
                  onChanged: (value) =>
                      setDialogState(() => selectedTime = value!),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reason,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Motivo (opcional)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Volver'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Enviar solicitud'),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true && mounted) {
      await _saveUpdate(
        request.copyWith(
          date: selectedDate,
          time: selectedTime,
          status: ServiceStatus.rescheduleRequested,
          changeReason: reason.text.trim(),
        ),
        'La solicitud de reprogramación fue enviada.',
      );
    }
    reason.dispose();
  }

  Future<void> _cancel(ServiceRequest request) async {
    final reason = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Solicitar cancelación'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'No eliminaremos tu servicio. Enviaremos una solicitud para que la empresa revise la cancelación.',
              style: TextStyle(color: AppTheme.muted, height: 1.45),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reason,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Motivo (opcional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirmar solicitud'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _saveUpdate(
        request.copyWith(
          status: ServiceStatus.cancellationRequested,
          changeReason: reason.text.trim(),
        ),
        'La solicitud de cancelación fue enviada.',
      );
    }
    reason.dispose();
  }

  Future<void> _saveUpdate(ServiceRequest request, String message) async {
    try {
      await widget.controller.updateRequest(request);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo actualizar el servicio: $error')),
      );
    }
  }

  String _date(DateTime date) =>
      MaterialLocalizations.of(context).formatMediumDate(date);
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.request,
    required this.onDetails,
    required this.onReschedule,
    required this.onCancel,
  });

  final ServiceRequest request;
  final VoidCallback onDetails;
  final VoidCallback onReschedule;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final canManage =
        request.status == ServiceStatus.pending ||
        request.status == ServiceStatus.confirmed;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 10,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppTheme.mint,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.cleaning_services_outlined,
                        color: AppTheme.forest,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.type,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Solicitud ${request.id}',
                          style: const TextStyle(
                            color: AppTheme.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                _StatusBadge(status: request.status),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 18,
              runSpacing: 10,
              children: [
                _InfoItem(
                  icon: Icons.location_on_outlined,
                  text: '${request.address}, ${request.city}',
                ),
                _InfoItem(
                  icon: Icons.calendar_month_outlined,
                  text:
                      '${MaterialLocalizations.of(context).formatMediumDate(request.date)} · ${request.time}',
                ),
                _InfoItem(
                  icon: Icons.schedule_outlined,
                  text: '${request.duration} horas aprox.',
                ),
                _InfoItem(
                  icon: Icons.payments_outlined,
                  text: 'Valor por confirmar',
                ),
              ],
            ),
            const Divider(height: 26),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: onDetails,
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: const Text('Ver detalles'),
                ),
                if (canManage) ...[
                  OutlinedButton.icon(
                    onPressed: onReschedule,
                    icon: const Icon(Icons.edit_calendar_outlined, size: 18),
                    label: const Text('Reagendar'),
                  ),
                  TextButton.icon(
                    onPressed: onCancel,
                    icon: const Icon(Icons.cancel_outlined, size: 18),
                    label: const Text('Solicitar cancelación'),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF9A4E42),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final ServiceStatus status;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      ServiceStatus.pending => (
        const Color(0xFFFFF3D8),
        const Color(0xFF8A6415),
      ),
      ServiceStatus.confirmed => (AppTheme.mint, AppTheme.forest),
      ServiceStatus.rescheduleRequested => (
        const Color(0xFFEAF0FF),
        const Color(0xFF405C9B),
      ),
      ServiceStatus.cancellationRequested => (
        const Color(0xFFFFEFE8),
        const Color(0xFF9A4E42),
      ),
      ServiceStatus.completed => (
        const Color(0xFFEDF0EE),
        const Color(0xFF58645F),
      ),
      ServiceStatus.cancelled => (
        const Color(0xFFFFEFEF),
        const Color(0xFF9C4848),
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: AppTheme.muted),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          text,
          style: const TextStyle(color: AppTheme.muted, fontSize: 12),
        ),
      ),
    ],
  );
}

class _DetailLine extends StatelessWidget {
  const _DetailLine(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 13),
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
}

class _EmptyServices extends StatelessWidget {
  const _EmptyServices({required this.isHistory});
  final bool isHistory;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      child: Center(
        child: Column(
          children: [
            const Icon(
              Icons.event_busy_outlined,
              color: AppTheme.muted,
              size: 42,
            ),
            const SizedBox(height: 12),
            Text(
              isHistory
                  ? 'Aún no tienes servicios en tu historial.'
                  : 'No tienes solicitudes activas.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ManualReviewNote extends StatelessWidget {
  const _ManualReviewNote();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppTheme.mint,
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline, color: AppTheme.forest, size: 20),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            'Los cambios de fecha y las cancelaciones son solicitudes. Nuestro equipo revisará cada caso y confirmará la disponibilidad.',
            style: TextStyle(color: AppTheme.ink, fontSize: 12, height: 1.5),
          ),
        ),
      ],
    ),
  );
}
