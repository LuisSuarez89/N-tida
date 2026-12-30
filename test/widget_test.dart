import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ntida/app.dart';
import 'package:ntida/data/app_controller.dart';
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

    await tester.tap(find.text('Solicitar servicio'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Calle 80 # 10-20',
    );
    await tester.enterText(find.byType(TextFormField).at(3), '72');
    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Solicitar servicio'),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Solicitar servicio'));
    await tester.pumpAndSettle();

    expect(find.text('Solicitud recibida'), findsOneWidget);
    expect(controller.requests.first.type, 'Aseo general del hogar');
    await tester.tap(find.text('Entendido'));
    await tester.pumpAndSettle();
    expect(find.text('Mis servicios'), findsWidgets);
  });
}
