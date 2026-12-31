import 'package:flutter/material.dart';

import '../../core/app_config.dart';
import '../../core/app_theme.dart';
import '../../data/app_controller.dart';
import '../../models/service_request.dart';
import '../booking/booking_page.dart';
import '../services/services_page.dart';
import 'property_form_dialog.dart';

class CustomerShell extends StatefulWidget {
  const CustomerShell({required this.controller, super.key});

  final AppController controller;

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  int _selectedIndex = 0;

  static const _destinations = [
    (label: 'Inicio', icon: Icons.grid_view_rounded),
    (label: 'Solicitar servicio', icon: Icons.add_circle_outline_rounded),
    (label: 'Mis servicios', icon: Icons.calendar_month_outlined),
    (label: 'Mi perfil', icon: Icons.person_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final user = widget.controller.currentUser!;
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (wide) _sidebar(user.firstName),
            Expanded(
              child: Column(
                children: [
                  _topBar(user.firstName, user.email, showBrand: !wide),
                  Expanded(child: _page()),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: _destinations
                  .map(
                    (destination) => NavigationDestination(
                      icon: Icon(destination.icon),
                      label: destination.label,
                    ),
                  )
                  .toList(),
            ),
    );
  }

  Widget _sidebar(String firstName) => Container(
    width: 250,
    color: Colors.white,
    padding: const EdgeInsets.fromLTRB(20, 28, 16, 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 8, bottom: 42),
          child: _SidebarBrand(),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 14),
          child: Text(
            'MENÚ PRINCIPAL',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppTheme.muted,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        for (var i = 0; i < _destinations.length; i++)
          _SidebarItem(
            label: _destinations[i].label,
            icon: _destinations[i].icon,
            selected: i == _selectedIndex,
            onTap: () => setState(() => _selectedIndex = i),
          ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.mint,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.waving_hand_outlined, color: AppTheme.forest),
              const SizedBox(height: 10),
              Text(
                'Hola, $firstName',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              const Text(
                'Tu hogar está en buenas manos.',
                style: TextStyle(color: AppTheme.muted, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SidebarItem(
          label: 'Cerrar sesión',
          icon: Icons.logout_rounded,
          selected: false,
          onTap: widget.controller.signOut,
        ),
      ],
    ),
  );

  Widget _topBar(String firstName, String email, {required bool showBrand}) =>
      Container(
        height: 76,
        padding: const EdgeInsets.symmetric(horizontal: 28),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(bottom: BorderSide(color: Color(0xFFECF0ED))),
        ),
        child: Row(
          children: [
            if (showBrand) const _SidebarBrand(),
            const Spacer(),
            if (MediaQuery.sizeOf(context).width > 600)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text(
                  'Hola, $firstName',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.ink,
                  ),
                ),
              ),
            PopupMenuButton<String>(
              tooltip: 'Opciones de cuenta',
              onSelected: (value) {
                if (value == 'profile') {
                  setState(() => _selectedIndex = 3);
                } else {
                  widget.controller.signOut();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'profile',
                  child: ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: const Text('Mi perfil'),
                    subtitle: Text(email, overflow: TextOverflow.ellipsis),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuItem(
                  value: 'logout',
                  child: ListTile(
                    leading: Icon(Icons.logout),
                    title: Text('Cerrar sesión'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
              child: CircleAvatar(
                radius: 19,
                backgroundColor: AppTheme.mint,
                child: Text(
                  firstName.isEmpty ? 'N' : firstName[0].toUpperCase(),
                  style: const TextStyle(
                    color: AppTheme.forest,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _page() => switch (_selectedIndex) {
    0 => _HomePage(
      controller: widget.controller,
      onBook: () => setState(() => _selectedIndex = 1),
      onServices: () => setState(() => _selectedIndex = 2),
    ),
    1 => BookingPage(
      controller: widget.controller,
      onSubmit: (request) async {
        await widget.controller.addRequest(request);
      },
      onCompleted: () => setState(() => _selectedIndex = 2),
      onAddProperty: () => setState(() => _selectedIndex = 3),
    ),
    2 => ServicesPage(controller: widget.controller),
    _ => _ProfilePage(
      controller: widget.controller,
      onSignOut: widget.controller.signOut,
    ),
  };
}

class _SidebarBrand extends StatelessWidget {
  const _SidebarBrand();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppTheme.mint,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.spa_outlined, color: AppTheme.forest, size: 22),
      ),
      const SizedBox(width: 10),
      Text(
        AppConfig.businessName,
        style: TextStyle(
          color: AppTheme.forest,
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.7,
        ),
      ),
    ],
  );
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: ListTile(
      selected: selected,
      selectedTileColor: AppTheme.mint,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      leading: Icon(icon, color: selected ? AppTheme.forest : AppTheme.muted),
      title: Text(
        label,
        style: TextStyle(
          color: selected ? AppTheme.forest : AppTheme.ink,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          fontSize: 14,
        ),
      ),
      onTap: onTap,
    ),
  );
}

class _HomePage extends StatelessWidget {
  const _HomePage({
    required this.controller,
    required this.onBook,
    required this.onServices,
  });

  final AppController controller;
  final VoidCallback onBook;
  final VoidCallback onServices;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final active = controller.requests
            .where(
              (request) =>
                  request.status != ServiceStatus.completed &&
                  request.status != ServiceStatus.cancelled,
            )
            .toList();
        final upcoming =
            active
                .where((request) => !request.date.isBefore(DateTime.now()))
                .toList()
              ..sort((a, b) => a.date.compareTo(b.date));
        final next = upcoming.isEmpty ? null : upcoming.first;
        final user = controller.currentUser!;
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 30),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Buenos días, ${user.firstName} 👋',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '¿Qué podemos hacer por tu hogar hoy?',
                    style: TextStyle(color: AppTheme.muted, fontSize: 15),
                  ),
                  const SizedBox(height: 26),
                  _HeroCard(onBook: onBook),
                  const SizedBox(height: 24),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxWidth < 650;
                      final cards = [
                        _MetricCard(
                          icon: Icons.pending_actions_outlined,
                          title: 'Solicitudes activas',
                          value: '${active.length}',
                          caption: 'En seguimiento',
                        ),
                        _MetricCard(
                          icon: Icons.event_available_outlined,
                          title: 'Próximo servicio',
                          value: next == null
                              ? 'Sin agendar'
                              : _dateLabel(next.date),
                          caption: next?.time ?? 'Agenda cuando quieras',
                        ),
                      ];
                      return compact
                          ? Column(
                              children: [
                                cards[0],
                                const SizedBox(height: 14),
                                cards[1],
                              ],
                            )
                          : Row(
                              children: [
                                Expanded(child: cards[0]),
                                const SizedBox(width: 16),
                                Expanded(child: cards[1]),
                              ],
                            );
                    },
                  ),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Tu próximo servicio',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      TextButton(
                        onPressed: onServices,
                        child: const Text('Ver mis servicios'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (next == null)
                    _EmptyNextCard(onBook: onBook)
                  else
                    _NextServiceCard(request: next, onTap: onServices),
                  const SizedBox(height: 28),
                  const _TrustNote(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _dateLabel(DateTime date) {
    const months = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sep',
      'oct',
      'nov',
      'dic',
    ];
    return '${date.day} ${months[date.month - 1]}';
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.onBook});
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(30),
    decoration: BoxDecoration(
      color: AppTheme.forest,
      borderRadius: BorderRadius.circular(24),
    ),
    child: LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'UN RESPIRO PARA TI',
                    style: TextStyle(
                      color: Color(0xFFD7E8E2),
                      fontSize: 11,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Más tiempo para lo que importa.',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Agenda tu servicio de aseo en pocos pasos.',
                  style: TextStyle(color: Color(0xFFD7E8E2), height: 1.5),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onBook,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.forest,
                    minimumSize: const Size(196, 48),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Solicitar un servicio'),
                ),
              ],
            ),
          ),
          if (constraints.maxWidth > 520)
            Padding(
              padding: const EdgeInsets.only(left: 24, right: 28),
              child: Container(
                width: 124,
                height: 124,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.home_work_outlined,
                  color: Color(0xFFC5E4D7),
                  size: 64,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.caption,
  });

  final IconData icon;
  final String title;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(19),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppTheme.mint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppTheme.forest),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: AppTheme.muted, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                Text(
                  caption,
                  style: const TextStyle(color: AppTheme.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _NextServiceCard extends StatelessWidget {
  const _NextServiceCard({required this.request, required this.onTap});
  final ServiceRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: AppTheme.mint,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.cleaning_services_outlined,
                color: AppTheme.forest,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request.type,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${request.address}, ${request.city}',
                    style: const TextStyle(color: AppTheme.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            if (MediaQuery.sizeOf(context).width > 540)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${request.date.day}/${request.date.month}/${request.date.year}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    request.time,
                    style: const TextStyle(color: AppTheme.muted),
                  ),
                ],
              ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: AppTheme.muted),
          ],
        ),
      ),
    ),
  );
}

class _EmptyNextCard extends StatelessWidget {
  const _EmptyNextCard({required this.onBook});
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Row(
        children: [
          const Icon(
            Icons.event_note_outlined,
            color: AppTheme.muted,
            size: 32,
          ),
          const SizedBox(width: 14),
          const Expanded(child: Text('Todavía no tienes servicios próximos.')),
          TextButton(onPressed: onBook, child: const Text('Agendar')),
        ],
      ),
    ),
  );
}

class _TrustNote extends StatelessWidget {
  const _TrustNote();

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFECF0ED)),
    ),
    child: const Row(
      children: [
        Icon(Icons.info_outline, color: AppTheme.forest, size: 20),
        SizedBox(width: 11),
        Expanded(
          child: Text(
            'Cada solicitud queda pendiente hasta confirmar disponibilidad y valor.',
            style: TextStyle(color: AppTheme.muted, fontSize: 13, height: 1.4),
          ),
        ),
      ],
    ),
  );
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage({required this.controller, required this.onSignOut});
  final AppController controller;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final user = controller.currentUser!;
      return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mi perfil',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tu información de contacto para gestionar tus servicios.',
                style: TextStyle(color: AppTheme.muted),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: AppTheme.mint,
                        child: Text(
                          user.firstName.isEmpty
                              ? 'N'
                              : user.firstName[0].toUpperCase(),
                          style: const TextStyle(
                            color: AppTheme.forest,
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user.fullName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: const TextStyle(color: AppTheme.muted),
                      ),
                      const Divider(height: 32),
                      _ProfileRow(
                        icon: Icons.badge_outlined,
                        label: 'Documento',
                        value: user.documentNumber.isEmpty
                            ? 'No registrado'
                            : '${user.documentType} · ${user.documentNumber}',
                      ),
                      _ProfileRow(
                        icon: Icons.phone_outlined,
                        label: 'Teléfono / WhatsApp',
                        value: user.phone.isEmpty
                            ? 'No registrado'
                            : user.phone,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Mis inmuebles',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          FilledButton.tonalIcon(
                            onPressed: () => showDialog<void>(
                              context: context,
                              builder: (_) => PropertyFormDialog(
                                onSave: controller.addProperty,
                              ),
                            ),
                            icon: const Icon(Icons.add),
                            label: const Text('Agregar'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (controller.properties.isEmpty)
                        const Text(
                          'Agrega tus inmuebles para seleccionarlos al solicitar un servicio.',
                          style: TextStyle(color: AppTheme.muted),
                        )
                      else
                        for (final property in controller.properties)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.home_work_outlined,
                              color: AppTheme.forest,
                            ),
                            title: Text(property.name),
                            subtitle: Text(
                              '${property.address}, ${property.city}\n'
                              '${property.propertyType} · ${property.area} m² · '
                              '${property.bedrooms} habitaciones · '
                              '${property.bathrooms} baños',
                            ),
                            isThreeLine: true,
                            trailing: IconButton(
                              tooltip: 'Eliminar inmueble',
                              onPressed: () => _removeProperty(
                                context,
                                property.id,
                              ),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.lock_outline,
                    color: AppTheme.forest,
                  ),
                  title: const Text('Modo de demostración'),
                  subtitle: const Text(
                    'Esta cuenta y tus solicitudes se guardan localmente en este dispositivo.',
                  ),
                ),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: onSignOut,
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Cerrar sesión'),
              ),
            ],
          ),
        ),
      ),
    );
    },
  );

  Future<void> _removeProperty(BuildContext context, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar inmueble'),
        content: const Text(
          '¿Quieres eliminar este inmueble de tu perfil?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await controller.removeProperty(id);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo eliminar el inmueble: $error')),
      );
    }
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      children: [
        Icon(icon, color: AppTheme.forest, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: const TextStyle(color: AppTheme.muted)),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}
