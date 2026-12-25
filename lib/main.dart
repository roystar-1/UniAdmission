import 'package:firebase_core/firebase_core.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const feedUrl = String.fromEnvironment('UNIVERSITY_FEED_URL');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const UniAdmissionApp());
}

class UniAdmissionApp extends StatelessWidget {
  const UniAdmissionApp({super.key});

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF101D3A);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'UniAdmission',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFC9A64B)),
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
        appBarTheme: const AppBarTheme(backgroundColor: navy, foregroundColor: Colors.white),
        cardTheme: CardThemeData(elevation: 1, color: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
      ),
      home: const HomePage(),
    );
  }
}

class University {
  final String name;
  final String shortName;
  final String location;
  final String website;
  final String portal;
  final String rules;
  const University({required this.name, required this.shortName, required this.location, this.website = '', this.portal = '', this.rules = 'ভর্তি বিজ্ঞপ্তি প্রকাশ হলে এখানে আবেদন যোগ্যতা, প্রয়োজনীয় কাগজপত্র ও আবেদনের নিয়ম যুক্ত করা হবে।'});
  factory University.fromJson(Map<String, dynamic> j) => University(
    name: j['name'] ?? '', shortName: j['shortName'] ?? '',
    location: j['location'] ?? '', website: j['website'] ?? '',
    portal: j['portal'] ?? '', rules: j['rules'] ?? '',
  );
}

const samples = <University>[
  University(name: 'ঢাকা বিশ্ববিদ্যালয়', shortName: 'DU', location: 'ঢাকা'),
  University(name: 'জাহাঙ্গীরনগর বিশ্ববিদ্যালয়', shortName: 'JU', location: 'সাভার, ঢাকা'),
  University(name: 'রাজশাহী বিশ্ববিদ্যালয়', shortName: 'RU', location: 'রাজশাহী'),
  University(name: 'চট্টগ্রাম বিশ্ববিদ্যালয়', shortName: 'CU', location: 'চট্টগ্রাম'),
  University(name: 'বাংলাদেশ প্রকৌশল বিশ্ববিদ্যালয়', shortName: 'BUET', location: 'ঢাকা'),
  University(name: 'খুলনা বিশ্ববিদ্যালয়', shortName: 'KU', location: 'খুলনা'),
  University(name: 'শাহজালাল বিজ্ঞান ও প্রযুক্তি বিশ্ববিদ্যালয়', shortName: 'SUST', location: 'সিলেট'),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  List<University> universities = samples;
  bool loading = false;
  String search = '';

  Future<void> refreshFeed() async {
    if (feedUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('অনলাইন তথ্য চালু করতে UNIVERSITY_FEED_URL সেট করতে হবে।')));
      return;
    }
    setState(() => loading = true);
    try {
      final res = await http.get(Uri.parse(feedUrl)).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      final data = jsonDecode(utf8.decode(res.bodyBytes)) as List;
      setState(() => universities = data.map((e) => University.fromJson(e)).toList());
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('অনলাইন তথ্য আনা যায়নি। পরে আবার চেষ্টা করুন।')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shown = universities.where((u) => ('${u.name} ${u.shortName} ${u.location}').toLowerCase().contains(search.toLowerCase())).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('UniAdmission', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [PopupMenuButton<String>(
          onSelected: (v) {
            if (v == 'guide') Navigator.push(context, MaterialPageRoute(builder: (_) => const GuidePage()));
            if (v == 'refresh') refreshFeed();
          },
          itemBuilder: (_) => const [PopupMenuItem(value: 'guide', child: Text('আবেদন করার নির্দেশিকা')), PopupMenuItem(value: 'refresh', child: Text('তথ্য আপডেট করুন'))],
        )],
      ),
      body: Column(children: [
        Container(
          width: double.infinity, padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
          decoration: const BoxDecoration(color: Color(0xFF101D3A), borderRadius: BorderRadius.vertical(bottom: Radius.circular(24))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('বিশ্ববিদ্যালয় ভর্তি তথ্য', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('বাংলাদেশের পাবলিক বিশ্ববিদ্যালয়ের ভর্তি সহায়িকা', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 16),
            TextField(
              onChanged: (v) => setState(() => search = v),
              decoration: InputDecoration(
                hintText: 'বিশ্ববিদ্যালয়ের নাম খুঁজুন',
                prefixIcon: const Icon(Icons.search),
                filled: true, fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
          ]),
        ),
        if (loading) const LinearProgressIndicator(),
        Expanded(child: ListView.builder(
          padding: const EdgeInsets.all(14),
          itemCount: shown.length,
          itemBuilder: (context, i) {
            final u = shown[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                leading: CircleAvatar(backgroundColor: const Color(0xFF101D3A), child: Text(u.shortName, style: const TextStyle(color: Color(0xFFE3C46D), fontWeight: FontWeight.bold, fontSize: 11))),
                title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(u.location),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailPage(university: u))),
              ),
            );
          },
        )),
      ]),
    );
  }
}

class DetailPage extends StatelessWidget {
  final University university;
  const DetailPage({super.key, required this.university});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(university.shortName)),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      Text(university.name, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8), Text(university.location, style: const TextStyle(color: Colors.black54)),
      const SizedBox(height: 18),
      const Text('আবেদনের নিয়ম ও প্রয়োজনীয় কাগজপত্র', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8), Text(university.rules),
      const SizedBox(height: 18),
      const Text('অফিসিয়াল লিংক', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      SelectableText(university.portal.isEmpty ? 'অফিসিয়াল আবেদন পোর্টালের লিংক যাচাই করে যুক্ত করা হবে।' : university.portal),
      const SizedBox(height: 18),
      const Text('ভর্তি বিজ্ঞপ্তি', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const Text('প্রতি শিক্ষাবর্ষের অফিসিয়াল সার্কুলার এখানে যুক্ত করা হবে।'),
    ]),
  );
}

class GuidePage extends StatelessWidget {
  const GuidePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('আবেদন নির্দেশিকা')),
    body: ListView(padding: const EdgeInsets.all(18), children: const [
      Text('বিশ্ববিদ্যালয়ে অনলাইনে আবেদন করার সাধারণ ধাপ', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
      SizedBox(height: 14),
      Text('১. বিশ্ববিদ্যালয়ের সর্বশেষ অফিসিয়াল ভর্তি বিজ্ঞপ্তি পড়ুন।\n\n২. নিজের শিক্ষাগত যোগ্যতা ও আবেদনের শর্ত মিলিয়ে নিন।\n\n৩. প্রয়োজনীয় ছবি, স্বাক্ষর, নম্বরপত্র ও ব্যক্তিগত তথ্য প্রস্তুত রাখুন।\n\n৪. বিজ্ঞপ্তিতে দেওয়া অফিসিয়াল আবেদন পোর্টালে প্রবেশ করুন।\n\n৫. ফরম পূরণ করে তথ্য ভালোভাবে যাচাই করুন।\n\n৬. নির্ধারিত পদ্ধতিতে আবেদন ফি পরিশোধ করুন।\n\n৭. আবেদন কপি ও পেমেন্টের প্রমাণ সংরক্ষণ করুন।\n\nগুরুত্বপূর্ণ: বিশ্ববিদ্যালয়ের নিজস্ব বিজ্ঞপ্তিই চূড়ান্ত।'),
    ]),
  );
}
