import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://127.0.0.1:8443',
);

Future<http.Client> createApiClient() async {
  if (kIsWeb) {
    // SUR LE WEB (Chrome) : on utilise le client standard.
    // C'est le navigateur qui va gérer le certificat.
    return http.Client();
  } else {
    // SUR MOBILE / DESKTOP : on utilise le certificat embarqué
    final data = await rootBundle.load('assets/cert.pem');
    final context = SecurityContext(withTrustedRoots: true);
    context.setTrustedCertificatesBytes(data.buffer.asUint8List());
    return IOClient(HttpClient(context: context));
  }
}
