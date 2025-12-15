class Client {
  final String id;
  final String fullName;
  final String phone;
  final String email;
  final String cin;
  final String address;

  Client({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.cin,
    required this.address,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'],
      fullName: json['fullName'],
      phone: json['phone'],
      email: json['email'],
      cin: json['cin'],
      address: json['address'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'phone': phone,
      'email': email,
      'cin': cin,
      'address': address,
    };
  }
}
