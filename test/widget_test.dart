import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntida/app.dart';
import 'package:ntida/data/app_controller.dart';
import 'package:ntida/models/property.dart';
import 'package:ntida/models/service_request.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('service requests persist between controller instances', () async {
    final controller = await AppController.create();
    expect(controller.requests, hasLength(2));

    final request = ServiceRequest(
      id: 'NT-TEST-1',
      type: 'Aseo de cocina',
      address: 'Calle 10 # 20-30',
      city: 'Bogotá',
      propertyType: 'Apartamento',
      area: 65,
      bedrooms: 2,
      bathrooms: 1,
      date: DateTime(2027, 1, 10),
      time: '9:00 a. m.',
      duration: 3,
    );
    await controller.addRequest(request);

    final reloaded = await AppController.create();
    expect(reloaded.requests.first.id, 'NT-TEST-1');
    expect(reloaded.requests.first.status, ServiceStatus.pending);
  });

  test('properties persist per customer account', () async {
    final controller = await AppController.create();
    controller.signIn('cliente@nitida.co');
    await controller.addProperty(
      const Property(
        id: 'PROP-1',
        name: 'Casa familiar',
        address: 'Calle 10 # 20-30',
        city: 'Bogotá',
        propertyType: 'Casa',
        area: 120,
        bedrooms: 3,
        bathrooms: 2,
      ),
    );

    final reloaded = await AppController.create();
    reloaded.signIn('CLIENTE@NITIDA.CO');
    expect(reloaded.properties, hasLength(1));
    expect(reloaded.properties.first.name, 'Casa familiar');

    reloaded.signIn('otra@nitida.co');
    expect(reloaded.properties, isEmpty);
  });

  testWidgets('demo login opens the customer dashboard', (tester) async {
    final controller = await AppController.create();
    await tester.pumpWidget(NitidaApp(controller: controller));

    expect(find.text('Qué bueno tenerte aquí'), findsOneWidget);
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('Buenos días, Hola 👋'), findsOneWidget);
    expect(find.text('Solicitar un servicio'), findsOneWidget);
  });

  testWidgets('customer can submit a service request', (tester) async {
    final controller = await AppController.create();
    await tester.pumpWidget(NitidaApp(controller: controller));
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await controller.addProperty(
      const Property(
        id: 'PROP-1',
        name: 'Apartamento norte',
        address: 'Calle 80 # 10-20',
        addressDetails: 'Apto 502',
        city: 'Bogotá',
        propertyType: 'Apartamento',
        area: 72,
        bedrooms: 2,
        bathrooms: 1,
      ),
    );
    await controller.addProperty(
      const Property(
        id: 'PROP-2',
        name: 'Casa familiar',
        address: 'Carrera 20 # 30-40',
        city: 'Chía',
        propertyType: 'Casa',
        area: 120,
        bedrooms: 3,
        bathrooms: 2,
      ),
    );

    await tester.tap(find.text('Solicitar servicio'));
    await tester.pumpAndSettle();
    expect(find.text('Apartamento norte'), findsWidgets);
    await tester.tap(find.byType(DropdownButtonFormField<String>).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Casa familiar').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Solicitar servicio'),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Solicitar servicio'));
    await tester.pumpAndSettle();

    expect(find.text('Solicitud recibida'), findsOneWidget);
    expect(controller.requests.first.type, 'Aseo general del hogar');
    expect(controller.requests.first.address, 'Carrera 20 # 30-40');
    expect(controller.requests.first.city, 'Chía');
    await tester.tap(find.text('Entendido'));
    await tester.pumpAndSettle();
    expect(find.text('Mis servicios'), findsWidgets);
  });
}
