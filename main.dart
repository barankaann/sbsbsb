import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:async';
import 'dart:math';
import 'package:http/http.dart' as http;

// ==========================================
// S&B ARENA - MASTERPIECE EDITION (V-FINAL)
// ==========================================

void main() {
  runApp(const SBArenaRoot());
}

// --- 1. AYARLAR VE SABİTLER ---
class AppConfig {
  // Senin Logo Linkin
  static const String logoUrl = "https://i.postimg.cc/3ks5sBKh/logo.png"; 
  // API Key (API-Football)
  static const String apiKey = "Dd062cfd73mshdb56fdc69c852cfp1663adjsn6fc874159ba4"; 
}

// --- 2. GLOBAL YÖNETİCİ (Singleton) ---
// Tüm verileri, parayı, takımı ve ayarları bu sınıf yönetir.
class GlobalManager {
  static final GlobalManager _instance = GlobalManager._internal();
  factory GlobalManager() => _instance;
  GlobalManager._internal();

  // Tema Rengi (Takım Seçimine Göre Değişir)
  ValueNotifier<Color> currentThemeColor = ValueNotifier(const Color(0xFFD50000));
  
  // EKONOMİ (HARDCORE MODE)
  int coins = 250; // Başlangıç parası düşük
  int xp = 0;      // Tecrübe puanı
  bool isPremium = false; // Premium üyelik durumu

  // ENVANTER & KADRO
  List<Map<String, dynamic>> myCollection = []; // Satın alınan oyuncular
  List<Map<String, dynamic>?> mySquad = List.filled(11, null); // İlk 11

  // GÜNLÜK GÖREVLER
  List<Map<String, dynamic>> missions = [
    {"id": 1, "task": "Giriş Bonusu", "reward": 10, "xp": 5, "done": false},
    {"id": 2, "task": "1 Maç Takip Et", "reward": 25, "xp": 15, "done": false},
    {"id": 3, "task": "Paket Aç", "reward": 50, "xp": 30, "done": false},
    {"id": 4, "task": "Puan Durumuna Bak", "reward": 5, "xp": 5, "done": false},
  ];

  // RÜTBE SİSTEMİ (25 Aşamalı)
  final List<String> ranks = [
    "Sokak Oyuncusu", "Amatör", "Yetenek", "Profesyonel", "Kaptan",
    "Yıldız", "Süperstar", "Dünya Klası", "Efsane", "G.O.A.T",
    "S&B Efsanesi", "S&B İlahı", "S&B İmparatoru" 
  ];

  String getRankTitle() {
    int level = (xp / 500).floor(); // Her 500 XP'de seviye atla
    if (level >= ranks.length) return ranks.last;
    return ranks[level];
  }

  double getXPProgress() {
    return (xp % 500) / 500;
  }

  // OYUNCU VERİTABANI (SİMÜLASYON)
  // Gerçek uygulamada burası binlerce satır olur veya API'den çekilir.
  final List<Map<String, dynamic>> database = [
    {"id": 1, "name": "Kylian Mbappe", "rating": 91, "pos": "ST", "price": 5000, "val": 180.0, "img": "https://media.api-sports.io/football/players/278.png", "rarity": "gold", "trend": "up"},
    {"id": 2, "name": "Erling Haaland", "rating": 91, "pos": "ST", "price": 4800, "val": 180.0, "img": "https://media.api-sports.io/football/players/1100.png", "rarity": "gold", "trend": "stable"},
    {"id": 3, "name": "Mauro Icardi", "rating": 88, "pos": "ST", "price": 3000, "val": 18.0, "img": "https://media.api-sports.io/football/players/352.png", "rarity": "gold", "trend": "up"},
    {"id": 4, "name": "C. Ronaldo", "rating": 99, "pos": "ST", "price": 9000, "val": 15.0, "img": "https://media.api-sports.io/football/players/874.png", "rarity": "goat", "trend": "down"},
    {"id": 5, "name": "Lionel Messi", "rating": 99, "pos": "RW", "price": 9500, "val": 30.0, "img": "https://media.api-sports.io/football/players/154.png", "rarity": "goat", "trend": "stable"},
    {"id": 6, "name": "F. Muslera", "rating": 88, "pos": "GK", "price": 2800, "val": 2.0, "img": "https://media.api-sports.io/football/players/354.png", "rarity": "gold", "trend": "stable"},
    {"id": 7, "name": "Arda Güler", "rating": 82, "pos": "CAM", "price": 2500, "val": 45.0, "img": "https://media.api-sports.io/football/players/152912.png", "rarity": "gold", "trend": "up"},
    {"id": 8, "name": "Kerem A.", "rating": 84, "pos": "LW", "price": 2000, "val": 15.0, "img": "https://media.api-sports.io/football/players/103026.png", "rarity": "silver", "trend": "up"},
  ];

  List<Map<String, dynamic>> searchPlayer(String query) {
    if (query.isEmpty) return database;
    return database.where((p) => p['name'].toString().toLowerCase().contains(query.toLowerCase())).toList();
  }
}

// --- 3. UYGULAMA BAŞLANGICI ---
class SBArenaRoot extends StatelessWidget {
  const SBArenaRoot({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Color>(
      valueListenable: GlobalManager().currentThemeColor,
      builder: (context, color, child) {
        return MaterialApp(
          title: 'S&B ARENA',
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark().copyWith(
            scaffoldBackgroundColor: const Color(0xFF090909),
            primaryColor: color,
            appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0),
            colorScheme: ColorScheme.dark(primary: color, secondary: Colors.amber),
            elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(backgroundColor: color))
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}

// --- 4. AÇILIŞ EKRANI (SPLASH) ---
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}
class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;
  
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.9, end: 1.1).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    // 3 Saniye sonra Takım Seçimine git
    Timer(const Duration(seconds: 3), () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const TeamSelectionScreen())));
  }
  
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ScaleTransition(
          scale: _anim,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Image.network(AppConfig.logoUrl, height: 160, errorBuilder: (c,e,s)=>const Icon(Icons.shield, size: 100)),
            const SizedBox(height: 20),
            const Text("S&B ARENA", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 5)),
            const SizedBox(height: 10),
            const Text("Ultimate Football Platform", style: TextStyle(color: Colors.grey, letterSpacing: 2))
          ]),
        ),
      ),
    );
  }
}

// --- 5. TAKIM & TEMA SEÇİMİ ---
class TeamSelectionScreen extends StatelessWidget {
  const TeamSelectionScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tarafını Seç")),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Uygulama renkleri takımına göre değişecek!", style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 30),
              _teamBtn(context, "GALATASARAY", const Color(0xFFFDB912), Colors.red),
              _teamBtn(context, "FENERBAHÇE", const Color(0xFF002D72), Colors.yellow),
              _teamBtn(context, "BEŞİKTAŞ", Colors.white, Colors.black),
              _teamBtn(context, "TRABZONSPOR", const Color(0xFF800000), Colors.blue),
              _teamBtn(context, "S&B ORIGINAL", const Color(0xFFD50000), Colors.white),
            ],
          ),
        ),
      ),
    );
  }
  Widget _teamBtn(BuildContext context, String t, Color bg, Color fg) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      width: 280, height: 60,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: bg, foregroundColor: fg, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
        onPressed: (){ 
          GlobalManager().currentThemeColor.value = (bg==Colors.white ? Colors.black : bg); 
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=>const MainScreen())); 
        },
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))
      ),
    );
  }
}

// --- 6. ANA EKRAN İSKELETİ ---
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;
  // 5 ANA SEKME
  final List<Widget> _pages = [
    const LiveHub(),       // Canlı Skorlar
    const TransferHub(),   // Borsa, Paket, Scout
    const SquadHub(),      // Kadro Kurma
    const GameHub(),       // Oyunlar & Puan Durumu
    const ProfileHub()     // Profil, Sosyal, Premium
  ];

  @override
  Widget build(BuildContext context) {
    Color themeColor = Theme.of(context).primaryColor;
    return Scaffold(
      appBar: AppBar(
        title: Image.network(AppConfig.logoUrl, height: 35),
        centerTitle: true,
        actions: [Center(child: Text("${GlobalManager().coins} 💰  ", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)))],
      ),
      body: Column(
        children: [
          // KAYAN HABER BANDI
          Container(
            height: 25, color: Colors.black,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: const [
                SizedBox(width: 10), Icon(Icons.circle, size: 8, color: Colors.red),
                SizedBox(width: 5), Center(child: Text("SON DAKİKA: Transfer borsası açıldı! Dev maçın biletleri tükendi...   •   ", style: TextStyle(color: Colors.white, fontSize: 12))),
                Icon(Icons.circle, size: 8, color: Colors.red),
                SizedBox(width: 5), Center(child: Text("GÜNCELLEME: Yeni GOAT kartları paketlere eklendi!   •   ", style: TextStyle(color: Colors.white, fontSize: 12))),
                SizedBox(width: 200),
              ],
            ),
          ),
          Expanded(child: _pages[_index]),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        selectedItemColor: themeColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.live_tv), label: "Canlı"),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: "Transfer"),
          BottomNavigationBarItem(icon: Icon(Icons.shield), label: "Kadro"),
          BottomNavigationBarItem(icon: Icon(Icons.videogame_asset), label: "Oyunlar"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Kariyer"),
        ],
      ),
    );
  }
}

// ==========================================
// MODÜL 1: CANLI SKOR & BAHİS
// ==========================================
class LiveHub extends StatefulWidget {
  const LiveHub({super.key});
  @override
  State<LiveHub> createState() => _LiveHubState();
}
class _LiveHubState extends State<LiveHub> {
  late Stream<List<dynamic>> _stream;
  String commentary = "Maç başlıyor...";
  double momentum = 0.5;

  @override
  void initState() {
    super.initState();
    // 15 Saniyede bir API'yi kontrol et
    _stream = Stream.periodic(const Duration(seconds: 15)).asyncMap((_) => getMatches());
    getMatches();
    // 4 Saniyede bir anlatımı değiştir (Simülasyon)
    Timer.periodic(const Duration(seconds: 4), (t) {
      if(mounted) setState(() { momentum = Random().nextDouble(); commentary = ["Baskı arttı!", "Kaleci çıkardı!", "Direkten döndü!", "GOL POZİSYONU!"][Random().nextInt(4)]; });
    });
  }

  Future<List<dynamic>> getMatches() async {
    try {
      final res = await http.get(Uri.parse("https://v3.football.api-sports.io/fixtures?live=all"), headers: {'x-rapidapi-key': AppConfig.apiKey});
      if(res.statusCode==200) { final d=json.decode(res.body); return (d['response'] as List).isEmpty?[]:d['response']; }
      return [];
    } catch(e){return[];}
  }

  void _bet(String match) {
    showDialog(context: context, builder: (c)=>AlertDialog(
      backgroundColor: const Color(0xFF1E1E1E), title: Text(match), content: const Text("100 Coin Oyna (Oran: 2.10)"),
      actions: [
        ElevatedButton(onPressed: (){
          if(GlobalManager().coins>=100) {
            GlobalManager().coins-=100; Navigator.pop(c);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Kupon Oynandı!")));
          } else { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Yetersiz Bakiye!"))); }
        }, child: const Text("OYNA"))
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // CANLI ANLATIM
        Container(
          color: Colors.black, padding: const EdgeInsets.all(8),
          child: Row(children: [
            const Icon(Icons.mic, color: Colors.green, size: 16), const SizedBox(width: 10),
            Expanded(child: Text(commentary, style: const TextStyle(color: Colors.white, fontStyle: FontStyle.italic))),
            SizedBox(width: 60, height: 6, child: LinearProgressIndicator(value: momentum, color: Colors.blue, backgroundColor: Colors.red))
          ]),
        ),
        Expanded(
          child: StreamBuilder<List<dynamic>>(
            stream: _stream, initialData: const [],
            builder: (c,s) {
              List<dynamic> l = s.data ?? [];
              if(l.isEmpty) return _demoMatches(); // API Boşsa Demo Göster
              return ListView.builder(itemCount:l.length, itemBuilder:(c,i)=>_matchCard(l[i]));
            }
          ),
        ),
      ],
    );
  }

  Widget _matchCard(dynamic m) {
    return Card(color: const Color(0xFF1E1E1E), margin: const EdgeInsets.all(8), child: ListTile(
      leading: Text("${m['fixture']['status']['short']}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
      title: Text("${m['teams']['home']['name']} - ${m['teams']['away']['name']}"),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        Text("${m['goals']['home']}-${m['goals']['away']}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(width: 10),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: EdgeInsets.zero, minimumSize: const Size(50,30)), onPressed: ()=>_bet("Maç Sonucu"), child: const Text("OYNA", style: TextStyle(fontSize: 10)))
      ]),
    ));
  }

  Widget _demoMatches() {
    return ListView(children: [
      const Center(child: Padding(padding: EdgeInsets.all(8.0), child: Text("Simülasyon Modu (Canlı Maç Yok)", style: TextStyle(color: Colors.amber)))),
      _matchCard({"fixture":{"status":{"short":"75'"}}, "teams":{"home":{"name":"Galatasaray"},"away":{"name":"Fenerbahçe"}}, "goals":{"home":2,"away":1}}),
      _matchCard({"fixture":{"status":{"short":"42'"}}, "teams":{"home":{"name":"Real Madrid"},"away":{"name":"Barcelona"}}, "goals":{"home":0,"away":0}}),
    ]);
  }
}

// ==========================================
// MODÜL 2: TRANSFER & SCOUT
// ==========================================
class TransferHub extends StatefulWidget {
  const TransferHub({super.key});
  @override
  State<TransferHub> createState() => _TransferHubState();
}
class _TransferHubState extends State<TransferHub> {
  String search = "";
  @override
  Widget build(BuildContext context) {
    final list = GlobalManager().searchPlayer(search);
    return Column(
      children: [
        // PAKET BUTONU
        GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_)=>const PackOpeningScreen())),
          child: Container(
            margin: const EdgeInsets.all(10), padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Colors.purple, Colors.deepPurple]), borderRadius: BorderRadius.circular(10)),
            child: const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Row(children: [Icon(Icons.style, color: Colors.white), SizedBox(width: 10), Text("PAKET AÇILIMI (500 Coin)", style: TextStyle(fontWeight: FontWeight.bold))]),
              Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16)
            ]),
          ),
        ),
        // ARAMA
        Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: TextField(
          decoration: const InputDecoration(hintText: "Oyuncu Ara (Mbappe, Icardi...)", prefixIcon: Icon(Icons.search), filled: true, fillColor: Color(0xFF1E1E1E)),
          onChanged: (v)=>setState(()=>search=v),
        )),
        // OYUNCU LİSTESİ
        Expanded(child: ListView.builder(itemCount: list.length, itemBuilder: (c,i){
          final p = list[i];
          return ListTile(
            leading: Image.network(p['img'], width: 40, errorBuilder: (c,e,s)=>const Icon(Icons.person)),
            title: Text(p['name']), subtitle: Text("Değer: €${p['val']}M"),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () {
                 if(GlobalManager().coins >= p['price']) {
                   GlobalManager().coins -= (p['price'] as int);
                   GlobalManager().myCollection.add(p);
                   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Transfer Başarılı!")));
                   setState((){});
                 } else { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Yetersiz Bakiye!"))); }
              },
              child: Text("${p['price']} 💰"),
            ),
          );
        }))
      ],
    );
  }
}

// PAKET AÇILIMI EKRANI
class PackOpeningScreen extends StatefulWidget {
  const PackOpeningScreen({super.key});
  @override
  State<PackOpeningScreen> createState() => _PackOpeningScreenState();
}
class _PackOpeningScreenState extends State<PackOpeningScreen> with SingleTickerProviderStateMixin {
  bool opened = false;
  Map<String, dynamic>? card;
  late AnimationController _ctrl;
  @override
  void initState() { super.initState(); _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600)); }
  
  void _open() {
    if(GlobalManager().coins < 500) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Yetersiz Coin!"))); return; }
    setState(() { GlobalManager().coins -= 500; opened = true; card = GlobalManager().database[Random().nextInt(GlobalManager().database.length)]; });
    GlobalManager().myCollection.add(card!);
    _ctrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("PAKET AÇ")),
      body: Center(
        child: !opened 
        ? GestureDetector(onTap: _open, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Image.network("https://cdn-icons-png.flaticon.com/512/6618/6618251.png", height: 200), const SizedBox(height: 20), const Text("DOKUN VE AÇ (500 Coin)", style: TextStyle(fontWeight: FontWeight.bold))]))
        : ScaleTransition(
            scale: CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(card!['rarity'].toString().toUpperCase(), style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 24)),
              Container(
                margin: const EdgeInsets.all(20), padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: const Color(0xFF1E1E1E), border: Border.all(color: Colors.amber, width: 3), borderRadius: BorderRadius.circular(20)),
                child: Column(children: [
                  Image.network(card!['img'], height: 180),
                  Text("${card!['rating']}", style: const TextStyle(fontSize: 50, fontWeight: FontWeight.bold)),
                  Text(card!['name'], style: const TextStyle(fontSize: 22))
                ]),
              ),
              ElevatedButton(onPressed: ()=>Navigator.pop(context), child: const Text("KAPAT"))
            ]),
          ),
      ),
    );
  }
}

// ==========================================
// MODÜL 3: KADRO KURMA (SQUAD)
// ==========================================
class SquadHub extends StatefulWidget {
  const SquadHub({super.key});
  @override
  State<SquadHub> createState() => _SquadHubState();
}
class _SquadHubState extends State<SquadHub> {
  // 4-3-3 Formasyon Koordinatları
  final List<Offset> pos = [
    const Offset(0.5, 0.85), const Offset(0.2, 0.65), const Offset(0.4, 0.7), const Offset(0.6, 0.7), const Offset(0.8, 0.65), // GK & DEF
    const Offset(0.3, 0.45), const Offset(0.5, 0.5), const Offset(0.7, 0.45), // MID
    const Offset(0.2, 0.2), const Offset(0.5, 0.15), const Offset(0.8, 0.2) // ATT
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(color: Colors.green[800], margin: const EdgeInsets.all(10), child: Center(child: Container(width: 100, height: 100, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white30))))),
        ...List.generate(11, (i) {
          final p = GlobalManager().mySquad[i];
          return Align(
            alignment: Alignment((pos[i].dx - 0.5)*2, (pos[i].dy - 0.5)*2),
            child: GestureDetector(
              onTap: () => _pickPlayer(i),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                CircleAvatar(backgroundColor: Colors.black45, backgroundImage: p!=null?NetworkImage(p['img']):null, child: p==null?const Icon(Icons.add):null),
                Container(color: Colors.black54, child: Text(p!=null?p['name']:"Boş", style: const TextStyle(fontSize: 10, color: Colors.white)))
              ]),
            ),
          );
        })
      ],
    );
  }

  void _pickPlayer(int slot) {
    showModalBottomSheet(context: context, builder: (c)=>ListView.builder(
      itemCount: GlobalManager().myCollection.length,
      itemBuilder: (c,i) => ListTile(
        title: Text(GlobalManager().myCollection[i]['name']),
        trailing: Text("${GlobalManager().myCollection[i]['rating']}"),
        onTap: () { setState(() => GlobalManager().mySquad[slot] = GlobalManager().myCollection[i]); Navigator.pop(context); },
      ),
    ));
  }
}

// ==========================================
// MODÜL 4: EĞLENCE & OYUN
// ==========================================
class GameHub extends StatelessWidget {
  const GameHub({super.key});
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(children: [
        const TabBar(tabs: [Tab(text: "PUAN DURUMU"), Tab(text: "OYUN MERKEZİ")]),
        Expanded(child: TabBarView(children: [
          const LeagueTables(),
          ListView(padding: const EdgeInsets.all(20), children: [
            _gameCard(context, "PENALTI DÜELLOSU", Icons.sports_soccer, Colors.green, ()=>Navigator.push(context, MaterialPageRoute(builder: (_)=>const PenaltyGame()))),
            _gameCard(context, "BİLGİ YARIŞMASI", Icons.quiz, Colors.purple, ()=>Navigator.push(context, MaterialPageRoute(builder: (_)=>const TriviaGame()))),
            _gameCard(context, "ŞANS ÇARKI", Icons.casino, Colors.amber, (){}),
          ])
        ]))
      ]),
    );
  }
  Widget _gameCard(BuildContext context, String t, IconData i, Color c, VoidCallback onTap) {
    return Card(color: c.withOpacity(0.2), child: ListTile(leading: Icon(i, color: c, size: 40), title: Text(t, style: const TextStyle(fontWeight: FontWeight.bold)), trailing: const Icon(Icons.play_arrow), onTap: onTap));
  }
}

// DEMO PUAN TABLOSU
class LeagueTables extends StatelessWidget {
  const LeagueTables({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView.builder(itemCount: 10, itemBuilder: (c,i) => Container(
      color: i<4?Colors.green.withOpacity(0.1): (i>7?Colors.red.withOpacity(0.1):null),
      child: ListTile(
        leading: Text("${i+1}"), title: Text(i==0?"Galatasaray":(i==1?"Fenerbahçe":"Takım ${i+1}")),
        trailing: Text("${90 - i*3} P", style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    ));
  }
}

// MİNİ OYUNLAR
class PenaltyGame extends StatefulWidget {
  const PenaltyGame({super.key});
  @override
  State<PenaltyGame> createState() => _PenaltyGameState();
}
class _PenaltyGameState extends State<PenaltyGame> {
  String res = "Yön Seç!";
  void shoot() {
    bool goal = Random().nextBool();
    if(goal) GlobalManager().coins+=15;
    setState(() => res = goal ? "GOL! +15 Coin" : "KALECİ TUTTU!");
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text("Penaltı")), body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(res, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)), const SizedBox(height: 20), Row(mainAxisAlignment: MainAxisAlignment.center, children: [ElevatedButton(onPressed: shoot, child: const Text("SOL")), const SizedBox(width: 10), ElevatedButton(onPressed: shoot, child: const Text("SAĞ"))])])));
}
class TriviaGame extends StatelessWidget {
  const TriviaGame({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text("Trivia")), body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Text("Soru: 2022 Dünya Kupasını Kim Aldı?", style: TextStyle(fontSize: 20)), ElevatedButton(onPressed: (){GlobalManager().coins+=25; Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Doğru! +25 Coin")));}, child: const Text("Arjantin")), ElevatedButton(onPressed: ()=>Navigator.pop(context), child: const Text("Fransa"))])));
}

// ==========================================
// MODÜL 5: PROFİL & KARİYER
// ==========================================
class ProfileHub extends StatefulWidget {
  const ProfileHub({super.key});
  @override
  State<ProfileHub> createState() => _ProfileHubState();
}
class _ProfileHubState extends State<ProfileHub> {
  @override
  Widget build(BuildContext context) {
    final manager = GlobalManager();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // PROFİL BAŞLIĞI
        Row(children: [
          CircleAvatar(radius: 40, backgroundImage: NetworkImage(AppConfig.logoUrl)), 
          const SizedBox(width: 20),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text("MertYildiz", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(manager.getRankTitle(), style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold))
          ])
        ]),
        const SizedBox(height: 20),
        
        // XP BARI
        Text("Rütbe İlerlemesi (${manager.xp} XP)", style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 5),
        LinearProgressIndicator(value: manager.getXPProgress(), color: Theme.of(context).primaryColor, backgroundColor: Colors.white10),
        
        const SizedBox(height: 30),
        
        // GÖREVLER
        const Text("GÜNLÜK GÖREVLER", style: TextStyle(fontWeight: FontWeight.bold)),
        ...manager.missions.map((m) => CheckboxListTile(
          value: m['done'], 
          onChanged: (v) {
            if(!m['done']) {
              setState(() { m['done']=true; manager.coins+=m['reward'] as int; manager.xp+=m['xp'] as int; });
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("+${m['reward']} Coin Kazanıldı!")));
            }
          },
          title: Text(m['task']),
          subtitle: Text("+${m['reward']} Coin"),
          secondary: const Icon(Icons.assignment),
        )),
        
        const SizedBox(height: 20),
        
        // PREMIUM BUTONU
        ListTile(
          tileColor: Colors.amber.withOpacity(0.1),
          leading: const Icon(Icons.diamond, color: Colors.amber),
          title: const Text("PREMIUM ÜYELİK"),
          subtitle: const Text("Reklamsız + 5000 Coin"),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () => _showPayment(context),
        ),
        
        // KUPA ODASI
        const SizedBox(height: 20),
        const Text("KUPA ODASI", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Row(children: [
           _trophy(Icons.login, Colors.amber, "İlk Giriş"),
           const SizedBox(width: 10),
           _trophy(Icons.monetization_on, manager.coins>1000?Colors.amber:Colors.grey, "Zengin"),
           const SizedBox(width: 10),
           _trophy(Icons.shield, manager.mySquad[10]!=null?Colors.amber:Colors.grey, "Kadro"),
        ]),
        
        const SizedBox(height: 30),
        ListTile(leading: const Icon(Icons.logout, color: Colors.red), title: const Text("Çıkış Yap"), onTap: ()=>Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=>const TeamSelectionScreen()))),
      ],
    );
  }

  Widget _trophy(IconData i, Color c, String t) {
    return Container(width: 80, height: 80, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(i, color: c, size: 30), Text(t, style: const TextStyle(fontSize: 10))]));
  }

  void _showPayment(BuildContext context) {
    showModalBottomSheet(context: context, builder: (c)=>Container(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text("Güvenli Ödeme", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 20),
        const TextField(decoration: InputDecoration(hintText: "Kart Numarası", prefixIcon: Icon(Icons.credit_card))),
        const SizedBox(height: 10),
        const Row(children: [Expanded(child: TextField(decoration: InputDecoration(hintText: "MM/YY"))), SizedBox(width: 10), Expanded(child: TextField(decoration: InputDecoration(hintText: "CVC")))]),
        const SizedBox(height: 20),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: const Size(double.infinity, 50)),
          onPressed: (){
            GlobalManager().isPremium = true; GlobalManager().coins += 5000; Navigator.pop(c);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("TEBRİKLER! PREMIUM AKTİF!")));
            setState((){});
          }, 
          child: const Text("ÖDE (₺29.99)")
        )
      ]),
    ));
  }
}
