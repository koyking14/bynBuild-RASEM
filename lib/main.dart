import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

void main() { runApp(const MyApp()); }

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF000000),
        colorScheme: const ColorScheme.dark(primary: Color(0xFF7C5CFF)),
      ),
      home: const Home(),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final ctrl = TextEditingController();
  String style = 'واقعي';
  String ratio = '1:1';
  bool loading = false;
  String? error;
  String? currentUrl;
  final List<String> history = [];

  String urlFor(String p) {
    final w = ratio == '1:1' ? '1024' : ratio == '16:9' ? '1280' : '768';
    final h = ratio == '1:1' ? '1024' : ratio == '16:9' ? '720' : '1024';
    final full = Uri.encodeComponent('$p, $style style, high quality, detailed');
    return 'https://image.pollinations.ai/prompt/$full?width=$w&height=$h&nologo=true&seed=${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<void> generate() async {
    final p = ctrl.text.trim();
    if (p.isEmpty) {
      setState(() => error = 'اكتب وصف الصورة أولاً');
      return;
    }
    setState(() { loading = true; error = null; });
    try {
      final url = urlFor(p);
      final r = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 60));
      if (r.statusCode != 200) throw Exception('فشل المزود: ${r.statusCode}');
      if (!mounted) return;
      setState(() { currentUrl = url; history.insert(0, url); loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { error = 'لا يوجد إنترنت أو المزود مشغول، حاول مرة أخرى.'; loading = false; });
    }
  }

  Future<void> saveAndShare() async {
    if (currentUrl == null) return;
    try {
      final r = await http.get(Uri.parse(currentUrl!)).timeout(const Duration(seconds: 60));
      if (r.statusCode != 200) throw Exception('فشل تنزيل الصورة: ${r.statusCode}');
      final dir = await getTemporaryDirectory();
      final f = File('${dir.path}/image_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await f.writeAsBytes(r.bodyBytes);
      if (!mounted) return;
      await Share.shareXFiles([XFile(f.path)], text: 'صورة من تطبيق توليد الصور');
    } catch (e) {
      if (!mounted) return;
      setState(() => error = 'تعذر المشاركة: $e');
    }
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('مولد صور', style: TextStyle(fontWeight: FontWeight.bold)), centerTitle: true),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: ctrl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'اوصف الصورة... مثال: قطة فوق سطح في القاهرة وقت الغروب',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: style,
                    items: const ['واقعي', 'سينمائي', 'أنمي', 'ثلاثي الأبعاد', 'رسم زيتي'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (v) { if (v != null) setState(() => style = v); },
                    decoration: const InputDecoration(labelText: 'الستايل', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: ratio,
                    items: const ['1:1', '16:9', '9:16'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (v) { if (v != null) setState(() => ratio = v); },
                    decoration: const InputDecoration(labelText: 'الأبعاد', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: loading ? null : generate,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7C5CFF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                child: Text(loading ? 'جارٍ التوليد...' : 'توليد صورة', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              ),
            ),
            if (error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error!, style: const TextStyle(color: Colors.redAccent))),
            const SizedBox(height: 16),
            if (currentUrl != null)
              Column(
                children: [
                  ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.network(currentUrl!, fit: BoxFit.cover)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: OutlinedButton(onPressed: saveAndShare, child: const Text('مشاركة / حفظ'))),
                      const SizedBox(width: 12),
                      Expanded(child: OutlinedButton(onPressed: generate, child: const Text('توليد نسخة أخرى'))),
                    ],
                  ),
                ],
              ),
            const SizedBox(height: 20),
            const Text('السجل', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (history.isEmpty) const Text('لسه مفيش صور، ولّد أول صورة.', style: TextStyle(color: Colors.grey)),
            for (final h in history)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GestureDetector(
                  onTap: () => setState(() => currentUrl = h),
                  child: ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.network(h, height: 140, width: double.infinity, fit: BoxFit.cover)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
