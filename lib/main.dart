import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const UniAdmissionApp());
}

const navy = Color(0xFF101D3A);
const gold = Color(0xFFE3C46D);
const pageBg = Color(0xFFF6F7FB);

class UniAdmissionApp extends StatelessWidget {
  const UniAdmissionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'UniAdmission',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: pageBg,
        colorScheme: ColorScheme.fromSeed(seedColor: gold),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class University {
  final String name;
  final String shortName;
  final String location;
  final String portal;
  final String rules;
  final List<AdmissionUnit> units;

  const University({
    required this.name,
    required this.shortName,
    required this.location,
    this.portal = '',
    this.rules =
        'ভর্তি বিজ্ঞপ্তি প্রকাশ হলে এখানে আবেদন যোগ্যতা, প্রয়োজনীয় কাগজপত্র ও আবেদনের নিয়ম যুক্ত করা হবে।',
    this.units = const [],
  });
}

class AdmissionUnit {
  final String groupName;
  final String unitName;
  final String examDate;

  const AdmissionUnit({
    required this.groupName,
    required this.unitName,
    required this.examDate,
  });
}

const universities = <University>[
  University(
    name: 'ঢাকা বিশ্ববিদ্যালয়',
    shortName: 'DU',
    location: 'ঢাকা',
  ),
  University(
    name: 'জাহাঙ্গীরনগর বিশ্ববিদ্যালয়',
    shortName: 'JU',
    location: 'সাভার, ঢাকা',
  ),
  University(
    name: 'রাজশাহী বিশ্ববিদ্যালয়',
    shortName: 'RU',
    location: 'রাজশাহী',
  ),
  University(
    name: 'চট্টগ্রাম বিশ্ববিদ্যালয়',
    shortName: 'CU',
    location: 'চট্টগ্রাম',
  ),
  University(
    name: 'বাংলাদেশ প্রকৌশল বিশ্ববিদ্যালয়',
    shortName: 'BUET',
    location: 'ঢাকা',
  ),
  University(
    name: 'খুলনা বিশ্ববিদ্যালয়',
    shortName: 'KU',
    location: 'খুলনা',
  ),
  University(
    name: 'শাহজালাল বিজ্ঞান ও প্রযুক্তি বিশ্ববিদ্যালয়',
    shortName: 'SUST',
    location: 'সিলেট',
  ),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String search = '';

  @override
  Widget build(BuildContext context) {
    final shown = universities.where((u) {
      return '${u.name} ${u.shortName} ${u.location}'
          .toLowerCase()
          .contains(search.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'UniAdmission',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 23),
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'guide') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const GuidePage()),
                );
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'guide',
                child: Text('আবেদন করার নির্দেশিকা'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
            decoration: const BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'বিশ্ববিদ্যালয় ভর্তি তথ্য',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'বাংলাদেশের পাবলিক বিশ্ববিদ্যালয়ের ভর্তি সহায়িকা',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 16),
                TextField(
                  onChanged: (value) => setState(() => search = value),
                  decoration: InputDecoration(
                    hintText: 'বিশ্ববিদ্যালয়ের নাম খুঁজুন',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: shown.length,
              itemBuilder: (context, index) {
                final university = shown[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: navy,
                      child: FittedBox(
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: Text(
                            university.shortName,
                            style: const TextStyle(
                              color: gold,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    title: Text(
                      university.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(university.location),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              DetailPage(university: university),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  final University university;

  const DetailPage({super.key, required this.university});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(university.shortName)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            university.name,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            university.location,
            style: const TextStyle(color: Colors.black54, fontSize: 16),
          ),
          const SizedBox(height: 22),
          _sectionTitle('ইউনিটভিত্তিক ভর্তি পরীক্ষার সময়সূচি'),
          const SizedBox(height: 10),
          if (university.units.isEmpty)
            _emptySchedule()
          else
            ...university.units.map((unit) => _unitCard(unit)),
          const SizedBox(height: 24),
          _sectionTitle('আবেদনের নিয়ম ও প্রয়োজনীয় কাগজপত্র'),
          const SizedBox(height: 8),
          Text(
            university.rules,
            style: const TextStyle(fontSize: 16, height: 1.65),
          ),
          const SizedBox(height: 22),
          _sectionTitle('অফিসিয়াল আবেদন পোর্টাল'),
          const SizedBox(height: 8),
          const Text(
            'বিশ্ববিদ্যালয়ের যাচাইকৃত অফিসিয়াল আবেদন পোর্টালের লিংক এখানে যুক্ত করা হবে।',
            style: TextStyle(fontSize: 16, height: 1.6),
          ),
          const SizedBox(height: 22),
          _sectionTitle('ভর্তি বিজ্ঞপ্তি ও সার্কুলার'),
          const SizedBox(height: 8),
          const Text(
            'প্রকাশিত অফিসিয়াল ভর্তি বিজ্ঞপ্তি ও PDF এখানে যুক্ত করা হবে।',
            style: TextStyle(fontSize: 16, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.bold,
        color: navy,
      ),
    );
  }

  Widget _emptySchedule() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Icon(Icons.event_note, color: navy, size: 27),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'এই বিশ্ববিদ্যালয়ের ইউনিটভিত্তিক পরীক্ষার তারিখ এখনো এখানে যুক্ত করা হয়নি। অফিসিয়াল ভর্তি বিজ্ঞপ্তি যাচাই করে তথ্য প্রকাশ করা হবে।',
                style: TextStyle(fontSize: 15, height: 1.55),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _unitCard(AdmissionUnit unit) {
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    unit.groupName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    unit.unitName,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              constraints: const BoxConstraints(maxWidth: 125),
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5D8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                unit.examDate,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GuidePage extends StatelessWidget {
  const GuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('আবেদন নির্দেশিকা')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: const [
          Text(
            'বিশ্ববিদ্যালয়ে অনলাইনে আবেদন করার সাধারণ ধাপ',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 14),
          Text(
            '১. বিশ্ববিদ্যালয়ের সর্বশেষ অফিসিয়াল ভর্তি বিজ্ঞপ্তি পড়ুন।\n\n'
            '২. নিজের শিক্ষাগত যোগ্যতা ও আবেদনের শর্ত মিলিয়ে নিন।\n\n'
            '৩. প্রয়োজনীয় ছবি, স্বাক্ষর, নম্বরপত্র ও ব্যক্তিগত তথ্য প্রস্তুত রাখুন।\n\n'
            '৪. বিজ্ঞপ্তিতে দেওয়া অফিসিয়াল আবেদন পোর্টালে প্রবেশ করুন।\n\n'
            '৫. ফরম পূরণ করে তথ্য ভালোভাবে যাচাই করুন।\n\n'
            '৬. নির্ধারিত পদ্ধতিতে আবেদন ফি পরিশোধ করুন।\n\n'
            '৭. আবেদন কপি ও পেমেন্টের প্রমাণ সংরক্ষণ করুন।\n\n'
            'গুরুত্বপূর্ণ: বিশ্ববিদ্যালয়ের নিজস্ব বিজ্ঞপ্তিই চূড়ান্ত।',
            style: TextStyle(fontSize: 16, height: 1.65),
          ),
        ],
      ),
    );
  }
}
