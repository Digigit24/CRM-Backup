import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../models/contact_model.dart';

class ContactsRepository {
  Future<List<ContactModel>> fetchContacts({String? contactUid, String? userToken}) async {
    // Use Mobile App API route which requires app_api.vendor.authenticate (user token)
    // Ensure a user token is provided; otherwise, return a helpful error.
    final token = (userToken != null && userToken.isNotEmpty)
        ? userToken
        : LaravelApiConstants.mobileUserToken;
    if (token.isEmpty) {
      throw Exception(
          'Mobile API token is missing. Set LaravelApiConstants.mobileUserToken from your user login, or pass a token to the repository.');
    }

    final baseUris = <Uri>[
      LaravelApiConstants.contactsDataUri(contactUid: contactUid),
    ];

    // Also try trailing slash variants (some Laravel setups require it)
    final uris = <Uri>[];
    for (final u in baseUris) {
      uris.add(u);
      final withSlash = Uri.parse(u.toString().endsWith('/') ? u.toString() : '${u.toString()}/');
      uris.add(withSlash);
    }

    http.Response? lastResponse;
    Uri? lastTried;
    for (final uri in uris) {
      try {
        lastTried = uri;
        print('[ContactsRepository] GET ' + uri.toString());
        final res = await http.get(
          uri,
          headers: LaravelApiConstants.mobileApiHeaders(token),
        );
        print('[ContactsRepository] <- ' + res.statusCode.toString());
        lastResponse = res;
        if (res.statusCode >= 200 && res.statusCode < 300) {
          // Some endpoints may return array or wrapped object
          return ContactModel.fromAnyResponseBody(res.body);
        }
      } catch (_) {
        // continue to next uri
      }
    }

    final code = lastResponse?.statusCode;
    final body = lastResponse?.body;
    throw Exception('Failed to fetch contacts' +
        (code != null ? ' (HTTP $code)' : '') +
        (lastTried != null ? ' URL: ' + lastTried.toString() : '') +
        (body != null ? ' Body: ' + body : ''));
  }
}
