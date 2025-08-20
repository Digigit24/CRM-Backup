import 'dart:convert';

class ContactModel {
  final String id;
  final String? uid;
  final String? phoneNumber;
  final String? firstName;
  final String? lastName;
  final String? displayName;
  final String? email;
  final Map<String, dynamic>? meta;

  const ContactModel({
    required this.id,
    this.uid,
    this.phoneNumber,
    this.firstName,
    this.lastName,
    this.displayName,
    this.email,
    this.meta,
  });

  String get title {
    if (displayName != null && displayName!.trim().isNotEmpty) {
      return displayName!.trim();
    }
    final name = [firstName, lastName]
        .whereType<String>()
        .where((e) => e.trim().isNotEmpty)
        .join(' ')
        .trim();
    if (name.isNotEmpty) return name;
    return (phoneNumber ?? uid ?? id);
  }

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      id: (json['id'] ?? json['contact_id'] ?? json['uid'] ?? json['uuid'] ?? json['phone_number'] ?? '').toString(),
      uid: json['uid']?.toString(),
      phoneNumber: json['phone_number']?.toString() ?? json['phone']?.toString(),
      firstName: json['first_name']?.toString(),
      lastName: json['last_name']?.toString(),
      displayName: json['display_name']?.toString() ?? json['name']?.toString(),
      email: json['email']?.toString(),
      meta: json,
    );
  }

  static List<ContactModel> fromAnyResponseBody(String body) {
    final decoded = jsonDecode(body);
    final list = decoded is List
        ? decoded
        : (decoded is Map && decoded['data'] is List)
            ? decoded['data']
            : (decoded is Map && decoded['contacts'] is List)
                ? decoded['contacts']
                : <dynamic>[];
    return list.map<ContactModel>((e) => ContactModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }
}
