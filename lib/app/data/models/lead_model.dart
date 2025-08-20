class LeadModel {
  final int id;
  final String? name;
  final String phone;
  final String? email;
  final String? company;
  final String? title;
  final int statusId;
  final String priority;
  final double? valueAmount;
  final String valueCurrency;
  final String? source;
  final String? ownerUserId;
  final DateTime? lastContactedAt;
  final DateTime? nextFollowUpAt;
  final String? notes;
  final String? city;
  final String? state;
  final String? country;
  final String? postalCode;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  LeadModel({
    required this.id,
    required this.phone,

    this.name,
    this.email,
    this.company,
    this.title,

    required this.statusId,
    required this.priority,
    this.lastContactedAt,
    this.valueAmount,
    required this.valueCurrency,

    this.source,
    this.ownerUserId,

    this.nextFollowUpAt,
    this.notes,

    this.city,
    this.state,
    this.country,
    this.postalCode,

    this.createdAt,
    this.updatedAt,
  });

  factory LeadModel.fromJson(Map<String, dynamic> json) {
    return LeadModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      company: json['company'] as String? ?? '',
      title: json['title'] as String? ?? '',
      statusId: json['status_id'] as int? ?? 0,
      priority: json['priority'] as String? ?? 'medium',
      valueAmount: json['value_amount'] != null
          ? (json['value_amount'] as num).toDouble()
          : 0.0,
      valueCurrency: json['value_currency'] as String? ?? 'INR',
      source: json['source'] as String? ?? '',
      ownerUserId: json['owner_user_id'] as String? ?? '',
      lastContactedAt: json['last_contacted_at'] != null
          ? DateTime.parse(json['last_contacted_at'] as String)
          : null,
      nextFollowUpAt: json['next_follow_up_at'] != null
          ? DateTime.parse(json['next_follow_up_at'] as String)
          : null,
      notes: json['notes'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      country: json['country'] as String?,
      postalCode: json['postal_code'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'company': company,
      'title': title,
      'status_id': statusId,
      'priority': priority,
      'value_amount': valueAmount,
      'value_currency': valueCurrency,
      'source': source,
      'owner_user_id': ownerUserId,
      'last_contacted_at': lastContactedAt?.toIso8601String(),
      'next_follow_up_at': nextFollowUpAt?.toIso8601String(),
      'notes': notes,
      'city': city,
      'state': state,
      'country': country,
      'postal_code': postalCode,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toInsertJson() {
    final json = <String, dynamic>{
      'name': name,
      'phone': phone,
      'email': email,
      'company': company,
      'title': title,
      'status_id': statusId,
      'priority': priority,
      'value_amount': valueAmount,
      'value_currency': valueCurrency,
      'source': source,
      'owner_user_id': ownerUserId,
    };

    if (lastContactedAt != null) {
      json['last_contacted_at'] = lastContactedAt!.toIso8601String();
    }
    if (nextFollowUpAt != null) {
      json['next_follow_up_at'] = nextFollowUpAt!.toIso8601String();
    }
    if (notes != null) json['notes'] = notes;
    if (city != null) json['city'] = city;
    if (state != null) json['state'] = state;
    if (country != null) json['country'] = country;
    if (postalCode != null) json['postal_code'] = postalCode;

    return json;
  }

  @override
  String toString() {
    return 'LeadModel(id: $id, name: $name, email: $email, company: $company, priority: $priority, valueAmount: $valueAmount)';
  }
}
