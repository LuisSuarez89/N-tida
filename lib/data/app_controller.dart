import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/property.dart';
import '../models/service_request.dart';
import '../models/user_profile.dart';

class AppController extends ChangeNotifier {
  AppController._(this._preferences, this.requests);

  static const _requestsKey = 'nitida_service_requests';
  static const _propertiesKeyPrefix = 'nitida_properties_';

  final SharedPreferences _preferences;
  final List<ServiceRequest> requests;
  List<Property> properties = [];
  UserProfile? currentUser;

  static Future<AppController> create() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_requestsKey);
    final requests = stored == null
        ? _demoRequests()
        : (jsonDecode(stored) as List<dynamic>)
              .map(
                (item) => ServiceRequest.fromJson(item as Map<String, dynamic>),
              )
              .toList();
    final controller = AppController._(preferences, requests);
    if (stored == null) {
      await controller._saveRequests();
    }
    return controller;
  }

  void signIn(String email) {
    final normalized = email.trim();
    final name = normalized.split('@').first.replaceAll(RegExp(r'[._-]'), ' ');
    currentUser = UserProfile(
      firstName: name.isEmpty ? 'Cliente' : _capitalize(name.split(' ').first),
      lastName: '',
      email: normalized,
    );
    properties = _loadProperties(_propertiesKey(normalized));
    notifyListeners();
  }

  void register(UserProfile user) {
    currentUser = user;
    properties = _loadProperties(_propertiesKey(user.email));
    notifyListeners();
  }

  void signOut() {
    currentUser = null;
    properties = [];
    notifyListeners();
  }

  Future<void> addProperty(Property property) async {
    final email = currentUser?.email;
    if (email == null) {
      throw StateError('Debes iniciar sesión para agregar un inmueble.');
    }
    properties.add(property);
    try {
      await _saveProperties(_propertiesKey(email));
    } catch (_) {
      properties.remove(property);
      rethrow;
    }
    notifyListeners();
  }

  Future<void> removeProperty(String id) async {
    final email = currentUser?.email;
    if (email == null) {
      throw StateError('Debes iniciar sesión para eliminar un inmueble.');
    }
    final index = properties.indexWhere((property) => property.id == id);
    if (index == -1) {
      throw StateError('No se encontró el inmueble $id.');
    }
    final removed = properties.removeAt(index);
    try {
      await _saveProperties(_propertiesKey(email));
    } catch (_) {
      properties.insert(index, removed);
      rethrow;
    }
    notifyListeners();
  }

  Future<void> addRequest(ServiceRequest request) async {
    requests.insert(0, request);
    try {
      await _saveRequests();
    } catch (_) {
      requests.removeAt(0);
      rethrow;
    }
    notifyListeners();
  }

  Future<void> updateRequest(ServiceRequest updated) async {
    final index = requests.indexWhere((request) => request.id == updated.id);
    if (index == -1) {
      throw StateError('No se encontró la solicitud ${updated.id}.');
    }
    final previous = requests[index];
    requests[index] = updated;
    try {
      await _saveRequests();
    } catch (_) {
      requests[index] = previous;
      rethrow;
    }
    notifyListeners();
  }

  Future<void> _saveRequests() async {
    await _preferences.setString(
      _requestsKey,
      jsonEncode(requests.map((request) => request.toJson()).toList()),
    );
  }

  List<Property> _loadProperties(String email) {
    final stored = _preferences.getString(email);
    if (stored == null) return [];
    return (jsonDecode(stored) as List<dynamic>)
        .map((item) => Property.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveProperties(String email) async {
    await _preferences.setString(
      email,
      jsonEncode(properties.map((property) => property.toJson()).toList()),
    );
  }

  String _propertiesKey(String email) =>
      '$_propertiesKeyPrefix${email.trim().toLowerCase()}';

  static String _capitalize(String value) =>
      value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';

  static List<ServiceRequest> _demoRequests() {
    final today = DateTime.now();
    return [
      ServiceRequest(
        id: 'NT-10482',
        type: 'Aseo general del hogar',
        address: 'Calle 93 # 14-28',
        addressDetails: 'Apto 502, Torre B',
        city: 'Bogotá',
        propertyType: 'Apartamento',
        area: 82,
        bedrooms: 3,
        bathrooms: 2,
        date: DateTime(today.year, today.month, today.day + 3),
        time: '8:00 a. m.',
        duration: 4,
        status: ServiceStatus.confirmed,
      ),
      ServiceRequest(
        id: 'NT-10397',
        type: 'Aseo profundo',
        address: 'Carrera 11 # 82-10',
        addressDetails: 'Casa',
        city: 'Bogotá',
        propertyType: 'Casa',
        area: 125,
        bedrooms: 4,
        bathrooms: 3,
        date: DateTime(today.year, today.month, today.day - 14),
        time: '9:00 a. m.',
        duration: 6,
        status: ServiceStatus.completed,
      ),
    ];
  }
}
