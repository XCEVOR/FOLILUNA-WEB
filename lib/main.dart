import 'package:flutter/material.dart';

import 'auth.dart';
import 'drive.dart';

const String appVersion = '0.2.0';

void main() {
  runApp(const FolilunaApp());
}

class FolilunaApp extends StatelessWidget {
  const FolilunaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FOLILUNA',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF3D5A80), useMaterial3: true),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _token;
  List<PaperFile> _papers = const [];
  String _query = '';
  String? _message;
  bool _busy = false;

  Future<void> _login() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final token = await requestAccessToken();
      final papers = await listPapers(token);
      if (!mounted) return;
      setState(() {
        _token = token;
        _papers = papers;
        _message = 'PDF ${papers.length}개를 불러왔습니다.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _message = '$e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  List<PaperFile> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _papers;
    return _papers
        .where((p) =>
            p.name.toLowerCase().contains(q) ||
            (p.doi ?? '').toLowerCase().contains(q) ||
            (p.topic ?? '').toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('FOLILUNA $appVersion')),
      body: _token == null ? _buildLogin() : _buildList(),
    );
  }

  Widget _buildLogin() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '확장이 저장한 논문 PDF를 Google 드라이브에서 불러옵니다.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _login,
              child: Text(_busy ? '확인 중...' : 'Google 로그인'),
            ),
            if (_message != null) ...[
              const SizedBox(height: 16),
              Text(_message!, textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    final items = _filtered;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: '제목, DOI, 주제로 검색',
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        if (_message != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Align(alignment: Alignment.centerLeft, child: Text(_message!)),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, i) {
              final p = items[i];
              return ListTile(
                title: Text(p.name),
                subtitle: Text('DOI ${p.doi ?? '-'} · 주제 ${p.topic ?? '-'}'),
              );
            },
          ),
        ),
      ],
    );
  }
}
