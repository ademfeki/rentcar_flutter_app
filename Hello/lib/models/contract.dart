class Contract {
  final String id;
  final String carId;
  final String clientId;
  final String startDate;
  final String endDate;
  final double deposit;
  final String status;

  Contract({
    required this.id,
    required this.carId,
    required this.clientId,
    required this.startDate,
    required this.endDate,
    required this.deposit,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'carId': carId,
        'clientId': clientId,
        'startDate': startDate,
        'endDate': endDate,
        'deposit': deposit,
        'status': status,
      };

  factory Contract.fromJson(Map<String, dynamic> json) => Contract(
        id: json['id'],
        carId: json['carId'],
        clientId: json['clientId'],
        startDate: json['startDate'],
        endDate: json['endDate'],
        deposit: (json['deposit'] as num).toDouble(),
        status: json['status'],
      );

  Contract copyWith({String? status}) {
    return Contract(
      id: id,
      carId: carId,
      clientId: clientId,
      startDate: startDate,
      endDate: endDate,
      deposit: deposit,
      status: status ?? this.status,
    );
  }
}
