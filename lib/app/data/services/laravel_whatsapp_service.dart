import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';

class LaravelWhatsAppService {
  // External API - uses vendor bearer token (api.vendor.authenticate)
  Future<Map<String, dynamic>> sendMessage({
    required String phone,
    required String message,
    int? supabaseLeadId,
  }) async {
    final uri = LaravelApiConstants.sendMessageUri();
    final headers = LaravelApiConstants.externalApiHeaders();
    final body = <String, dynamic>{
      'phone_number': phone,
      'message': message,
      if (supabaseLeadId != null) 'supabase_lead_id': supabaseLeadId,
    };

    final res = await http.post(
      uri,
      headers: headers,
      body: json.encode(body),
    );

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return json.decode(res.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to send message (${res.statusCode}): ${res.body}');
  }

  // External API - create new contact
  Future<Map<String, dynamic>> createContact({
    required String name,
    required String phone,
    String? email,
    String? company,
    int? supabaseLeadId,
  }) async {
    final uri = LaravelApiConstants.createContactUri();
    final headers = LaravelApiConstants.externalApiHeaders();
    final body = <String, dynamic>{
      'wa_contact_name': name,
      'wa_contact_phone': phone,
      if (email != null) 'wa_contact_email': email,
      if (company != null) 'company': company,
      if (supabaseLeadId != null) 'supabase_lead_id': supabaseLeadId,
    };

    final res = await http.post(
      uri,
      headers: headers,
      body: json.encode(body),
    );

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return json.decode(res.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to create contact (${res.statusCode}): ${res.body}');
  }

  // External API - update contact by phone
  Future<Map<String, dynamic>> updateContact({
    required String phoneNumber,
    Map<String, dynamic>? updates,
  }) async {
    final uri = LaravelApiConstants.updateContactUri(phoneNumber);
    final headers = LaravelApiConstants.externalApiHeaders();

    final res = await http.post(
      uri,
      headers: headers,
      body: json.encode(updates ?? <String, dynamic>{}),
    );

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return json.decode(res.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to update contact (${res.statusCode}): ${res.body}');
  }

  // Mobile API - get contacts data (requires app_api.vendor.authenticate user token)
  Future<Map<String, dynamic>> getContactsData({
    String? contactUid,
    required String userToken,
  }) async {
    if (userToken.isEmpty) {
      throw Exception('User token missing for mobile API.');
    }
    final uri = LaravelApiConstants.contactsDataUri(contactUid: contactUid);
    final headers = LaravelApiConstants.mobileApiHeaders(userToken);
    final res = await http.get(uri, headers: headers);

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return json.decode(res.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to get contacts (${res.statusCode}): ${res.body}');
  }
}
