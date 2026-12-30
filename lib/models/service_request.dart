enum ServiceStatus {
  pending,
  confirmed,
  rescheduleRequested,
  cancellationRequested,
  completed,
  cancelled,
}

extension ServiceStatusLabel on ServiceStatus {
  String get label => switch (this) {
    ServiceStatus.pending => 'Pendiente de confirmación',
    ServiceStatus.confirmed => 'Confirmado',
    ServiceStatus.rescheduleRequested => 'Reprogramación solicitada',
    ServiceStatus.cancellationRequested => 'Cancelación solicitada',
    ServiceStatus.completed => 'Finalizado',
    ServiceStatus.cancelled => 'Cancelado',
  };
}

class ServiceRequest {
  const ServiceRequest({
    required this.id,
    required this.type,
    required this.address,
    required this.city,
    required this.propertyType,
    required this.area,
    required this.bedrooms,
    required this.bathrooms,
    required this.date,
    required this.time,
    required this.duration,
    this.addressDetails = '',
    this.instructions = '',
    this.observations = '',
    this.accessInfo = '',
    this.status = ServiceStatus.pending,
    this.changeReason = '',
  });

  final String id;
  final String type;
  final String address;
  final String addressDetails;
  final String city;
  final String propertyType;
  final int area;
  final int bedrooms;
  final int bathrooms;
  final DateTime date;
  final String time;
  final int duration;
  final String instructions;
  final String observations;
  final String accessInfo;
  final ServiceStatus status;
  final String changeReason;

  ServiceRequest copyWith({
    String? time,
    DateTime? date,
    ServiceStatus? status,
    String? changeReason,
  }) => ServiceRequest(
    id: id,
    type: type,
    address: address,
    addressDetails: addressDetails,
    city: city,
    propertyType: propertyType,
    area: area,
    bedrooms: bedrooms,
    bathrooms: bathrooms,
    date: date ?? this.date,
    time: time ?? this.time,
    duration: duration,
    instructions: instructions,
    observations: observations,
    accessInfo: accessInfo,
    status: status ?? this.status,
    changeReason: changeReason ?? this.changeReason,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'type': type,
    'address': address,
    'addressDetails': addressDetails,
    'city': city,
    'propertyType': propertyType,
    'area': area,
    'bedrooms': bedrooms,
    'bathrooms': bathrooms,
    'date': date.toIso8601String(),
    'time': time,
    'duration': duration,
    'instructions': instructions,
    'observations': observations,
    'accessInfo': accessInfo,
    'status': status.name,
    'changeReason': changeReason,
  };

  factory ServiceRequest.fromJson(Map<String, dynamic> json) {
    final statusName = json['status'] as String? ?? 'pending';
    return ServiceRequest(
      id: json['id'] as String,
      type: json['type'] as String,
      address: json['address'] as String,
      addressDetails: json['addressDetails'] as String? ?? '',
      city: json['city'] as String,
      propertyType: json['propertyType'] as String,
      area: json['area'] as int,
      bedrooms: json['bedrooms'] as int,
      bathrooms: json['bathrooms'] as int,
      date: DateTime.parse(json['date'] as String),
      time: json['time'] as String,
      duration: json['duration'] as int,
      instructions: json['instructions'] as String? ?? '',
      observations: json['observations'] as String? ?? '',
      accessInfo: json['accessInfo'] as String? ?? '',
      status: ServiceStatus.values.firstWhere(
        (status) => status.name == statusName,
        orElse: () => ServiceStatus.pending,
      ),
      changeReason: json['changeReason'] as String? ?? '',
    );
  }
}
