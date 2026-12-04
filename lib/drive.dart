import 'dart:convert';

import 'package:http/http.dart' as http;

/// 확장이 저장한 PDF 한 개. DOI·주제는 appProperties에서 읽는다.
class PaperFile {
  const PaperFile({
    required this.id,
    required this.name,
    this.doi,
    this.topic,
  });

  final String id;
  final String name;
  final String? doi;
  final String? topic;
}

/// drive.file 범위에서는 같은 OAuth 클라이언트(확장과 동일)가 만든 파일만 보인다.
Future<List<PaperFile>> listPapers(String token) async {
  final papers = <PaperFile>[];
  String? pageToken;

  do {
    final params = <String, String>{
      'q': "mimeType='application/pdf' and trashed=false",
      'fields': 'nextPageToken,files(id,name,appProperties)',
      'pageSize': '100',
      if (pageToken != null) 'pageToken': pageToken,
    };
    final uri = Uri.https('www.googleapis.com', '/drive/v3/files', params);
    final res = await http.get(uri, headers: {'Authorization': 'Bearer $token'});
    if (res.statusCode == 401) {
      throw Exception('Google 로그인이 만료됐습니다. 다시 로그인해 주세요.');
    }
    if (res.statusCode != 200) {
      throw Exception('Drive 오류 ${res.statusCode}');
    }

    // 응답은 UTF-8이므로 bodyBytes를 직접 디코드한다 (res.body는 한글이 깨질 수 있다).
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final files = (body['files'] as List?) ?? const [];
    for (final item in files) {
      final file = item as Map<String, dynamic>;
      final props = (file['appProperties'] as Map?)?.cast<String, dynamic>() ?? const {};
      papers.add(PaperFile(
        id: file['id'] as String,
        name: file['name'] as String,
        doi: props['doi'] as String?,
        topic: props['topic'] as String?,
      ));
    }
    pageToken = body['nextPageToken'] as String?;
  } while (pageToken != null);

  papers.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  return papers;
}
