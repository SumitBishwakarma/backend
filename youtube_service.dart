import 'dart:convert';
import 'package:http/http.dart' as http;

class VideoDetails {
  final String title;
  final String channelTitle;
  final String duration;
  final String thumbnailUrl;
  final List<Map<String, dynamic>> formats;

  VideoDetails({
    required this.title,
    required this.channelTitle,
    required this.duration,
    required this.thumbnailUrl,
    required this.formats,
  });

  factory VideoDetails.fromJson(Map<String, dynamic> json) {
    return VideoDetails(
      title: json['title'] ?? 'Unknown Title',
      channelTitle: json['channel'] ?? 'Unknown Channel',
      duration: json['duration'] ?? '00:00',
      thumbnailUrl: json['thumbnail'] ?? '',
      formats: List<Map<String, dynamic>>.from(json['formats'] ?? []),
    );
  }
}

class YouTubeService {
  static const String _baseUrl = 'http://localhost:8000';

  Future<dynamic> getVideoDetails(String url) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/info?url=$url'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return VideoDetails.fromJson(data);
      } else {
        final error = json.decode(response.body);
        return error['detail'] ?? 'Unknown error occurred';
      }
    } catch (e) {
      print('Error fetching video details: $e');
      return 'Connection error: Is the backend running?';
    }
  }

  String getDownloadUrl(String url, String? formatId) {
    return '$_baseUrl/download?url=$url${formatId != null ? '&format_id=$formatId' : ''}';
  }
}
