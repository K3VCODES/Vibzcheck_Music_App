import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../models/spotify_track.dart';

class SpotifyService {
  SpotifyService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  String? _accessToken;
  DateTime? _tokenExpiry;

  String get _clientId => dotenv.env['SPOTIFY_CLIENT_ID'] ?? '';
  String get _clientSecret => dotenv.env['SPOTIFY_CLIENT_SECRET'] ?? '';

  Future<String> _getAccessToken() async {
    if (_accessToken != null &&
        _tokenExpiry != null &&
        DateTime.now().isBefore(_tokenExpiry!)) {
      return _accessToken!;
    }

    if (_clientId.isEmpty || _clientSecret.isEmpty) {
      throw Exception('Missing Spotify credentials in .env');
    }

    final credentials = base64Encode(utf8.encode('$_clientId:$_clientSecret'));
    final response = await _client.post(
      Uri.parse('https://accounts.spotify.com/api/token'),
      headers: {
        'Authorization': 'Basic $credentials',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {'grant_type': 'client_credentials'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch Spotify token: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    _accessToken = data['access_token'] as String;
    final expiresIn = data['expires_in'] as int? ?? 3600;
    _tokenExpiry = DateTime.now().add(Duration(seconds: expiresIn - 60));
    return _accessToken!;
  }

  Future<List<SpotifyTrack>> searchTracks(String query) async {
    if (query.trim().isEmpty) return [];
    final token = await _getAccessToken();
    final uri = Uri.https('api.spotify.com', '/v1/search', {
      'q': query,
      'type': 'track',
      'limit': '20',
    });
    final response = await _client.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to search tracks: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final tracks = data['tracks']?['items'] as List<dynamic>? ?? [];

    return tracks.map((item) {
      final album = item['album'] as Map<String, dynamic>? ?? {};
      final images = album['images'] as List<dynamic>? ?? [];
      return SpotifyTrack(
        id: item['id'] ?? '',
        title: item['name'] ?? '',
        artist:
            (item['artists'] as List<dynamic>?)
                ?.map((a) => a['name'])
                .join(', ') ??
            '',
        album: album['name'] ?? '',
        imageUrl: images.isNotEmpty ? images.first['url'] ?? '' : '',
      );
    }).toList();
  }

  Future<String> fetchMoodTag(String trackId) async {
    final token = await _getAccessToken();
    final uri = Uri.https('api.spotify.com', '/v1/audio-features/$trackId');
    final response = await _client.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200) {
      return 'Unknown';
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final energy = (data['energy'] as num?)?.toDouble();
    final valence = (data['valence'] as num?)?.toDouble();
    return _mapMood(energy: energy, valence: valence);
  }

  String _mapMood({double? energy, double? valence}) {
    if (energy != null && energy > 0.65) return 'Hype';
    if (energy != null && energy < 0.35) return 'Chill';
    if (valence != null && valence > 0.6) return 'Happy';
    if (valence != null && valence < 0.4) return 'Sad';
    return 'Unknown';
  }
}
