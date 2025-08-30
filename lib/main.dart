import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // hasil dari flutterfire configure

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const JunaRecipeApp());
}
class JunaRecipeApp extends StatelessWidget {
  const JunaRecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Juna Recipe',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF2994A)),
        fontFamily: 'Roboto',
      ),
      home: const SplashScreenOne(),
    );
  }
}

// COLORS
const kOrange = Color(0xFFF2994A); // oranye
const kCream = Color(0xFFFFF2E7); // krem
const kBeige = Color(0xFFF3D9B1);
const kDarkText = Color(0xFF2D2A26);

// =====================
// SPLASH 1 (ORANGE)
// =====================
class SplashScreenOne extends StatefulWidget {
  const SplashScreenOne({super.key});

  @override
  State<SplashScreenOne> createState() => _SplashScreenOneState();
}

class _SplashScreenOneState extends State<SplashScreenOne> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return; 
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LandingPage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kOrange,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              PizzaLogo(size: 160, withHalo: true),
              SizedBox(height: 16),
              Text('Juna Recipe',
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

class PizzaLogo extends StatelessWidget {
  final double size;
  final bool withHalo;
  const PizzaLogo({super.key, this.size = 120, this.withHalo = false});

  @override
  Widget build(BuildContext context) {
    final logo = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: withHalo ? const Color(0xFFFFE3BF) : Colors.transparent,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(Icons.local_pizza, size: size * 0.6, color: kDarkText),
      ),
    );
    return logo;
  }
}

// =====================
// LANDING (Masuk/Daftar)
// =====================
class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 32),
              const PizzaLogo(size: 140, withHalo: true),
              const Spacer(),
              const Text(
                'Sehat itu pilihan!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Temukan inspirasi resep sehat yang bikin kamu jatuh cinta sama masakan rumahan.',
                style: TextStyle(height: 1.3),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: kBeige,
                  foregroundColor: kDarkText,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                ),
                child: const Text('Masuk'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    side: const BorderSide(color: kDarkText)),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterPage()),
                ),
                child: const Text('Mendaftar'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================
// LOGIN
// =====================
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailC = TextEditingController();
  final passC = TextEditingController();
  bool obscure = true;

Future<void> login() async {
  try {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: emailC.text.trim(),
      password: passC.text.trim(),
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
    );
  } on FirebaseAuthException catch (e) {
    String msg;
    if (e.code == 'user-not-found') {
      msg = 'Email tidak ditemukan';
    } else if (e.code == 'wrong-password') {
      msg = 'Password salah';
    } else {
      msg = 'Login gagal: ${e.message}';
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error umum: $e')));
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCream,
      appBar: AppBar(backgroundColor: kCream, elevation: 0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 4),
              const PizzaLogo(size: 120, withHalo: true),
              const SizedBox(height: 16),
              TextField(
                controller: emailC,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: passC,
                obscureText: obscure,
                decoration: InputDecoration(
                  labelText: 'Password',
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => obscure = !obscure),
                    icon: Icon(obscure ? Icons.visibility : Icons.visibility_off),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: kOrange,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: login, // ⬅️ panggil fungsi login di sini
                child: const Text('Masuk'),
              ),
              const SizedBox(height: 16),
              const Center(child: Text('Atau daftar menggunakan')),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Google Sign-In (dummy)')),
                  );
                },
                icon: const Icon(Icons.g_mobiledata, size: 28),
                label: const Text('Google'),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Belum punya akun? '),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RegisterPage()),
                    ),
                    child: const Text('Daftar sekarang!',
                        style: TextStyle(
                            color: kOrange, fontWeight: FontWeight.w700)),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}

// =====================
// REGISTER
// =====================
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final passC = TextEditingController();
  final confirmC = TextEditingController();
  bool obscure1 = true;
  bool obscure2 = true;

Future<void> register() async {
  try {
    await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: emailC.text.trim(),
      password: passC.text.trim(),
    );
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
    );
  } on FirebaseAuthException catch (e) {
    String msg;
    if (e.code == 'weak-password') {
      msg = 'Password terlalu lemah';
    } else if (e.code == 'email-already-in-use') {
      msg = 'Email sudah digunakan';
    } else {
      msg = 'Registrasi gagal: ${e.message}';
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error umum: $e')));
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCream,
      appBar: AppBar(backgroundColor: kCream, elevation: 0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PizzaLogo(size: 120, withHalo: true),
              const SizedBox(height: 16),
              TextField(
                controller: nameC,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailC,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: passC,
                obscureText: obscure1,
                decoration: InputDecoration(
                  labelText: 'Password',
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => obscure1 = !obscure1),
                    icon: Icon(obscure1 ? Icons.visibility : Icons.visibility_off),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: confirmC,
                obscureText: obscure2,
                decoration: InputDecoration(
                  labelText: 'Konfirmasi Password',
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => obscure2 = !obscure2),
                    icon: Icon(obscure2 ? Icons.visibility : Icons.visibility_off),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
  style: FilledButton.styleFrom(
    backgroundColor: kOrange,
    minimumSize: const Size.fromHeight(48),
  ),
  onPressed: () async {
    // Validasi sederhana dulu
    if (passC.text != confirmC.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password tidak sama')),
      );
      return;
    }

    // Panggil fungsi register Firebase
    await register();
  },
  child: const Text('Daftar'),
),

              const SizedBox(height: 12),
              const Center(child: Text('Atau daftar menggunakan')),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Google Sign-Up (dummy)')),
                  );
                },
                icon: const Icon(Icons.g_mobiledata, size: 28),
                label: const Text('Google'),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Sudah punya akun? '),
                  GestureDetector(
                    onTap: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginPage()),
                    ),
                    child: const Text('masuk',
                        style: TextStyle(
                            color: kOrange, fontWeight: FontWeight.w700)),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}

// =====================
// SPLASH 2 (CREAM)
// =====================
class SplashScreenTwo extends StatefulWidget {
  const SplashScreenTwo({super.key});

  @override
  State<SplashScreenTwo> createState() => _SplashScreenTwoState();
}

class _SplashScreenTwoState extends State<SplashScreenTwo> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainShell()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: kCream,
      body: Center(child: PizzaLogo(size: 160, withHalo: true)),
    );
  }
}

// =====================
// MAIN SHELL (Bottom Nav)
// =====================
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int idx = 0;

  final tabs = const [HomeTab(), InspirasiTab(), ProfileTab()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: tabs[idx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) => setState(() => idx = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.star_border), label: 'Inspirasi'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Simpan Resep'),
        ],
      ),
    );
  }
}

// =====================
// HOME TAB (TheMealDB API)
// =====================
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  late Future<List<Meal>> randomMealsFuture;
  late Future<List<Meal>> categoryMealsFuture;

  @override
  void initState() {
    super.initState();
    randomMealsFuture = fetchRandomMeals(3);
    categoryMealsFuture = fetchMealsByCategory("Breakfast"); // bisa ganti "Seafood", "Beef", dll
  }

  Future<List<Meal>> fetchRandomMeals(int count) async {
    List<Meal> meals = [];
    for (int i = 0; i < count; i++) {
      final res = await http.get(Uri.parse("https://www.themealdb.com/api/json/v1/1/random.php"));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final meal = Meal.fromJson(data['meals'][0]);
        meals.add(meal);
      }
    }
    return meals;
  }

  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final res = await http.get(
      Uri.parse("https://www.themealdb.com/api/json/v1/1/filter.php?c=$category"),
    );
    if (res.statusCode != 200) throw Exception("Gagal load data kategori");
    final data = jsonDecode(res.body);
    final list = (data['meals'] as List?) ?? [];
    return list.map((e) => Meal.fromJson(e)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCream,
      appBar: AppBar(
        backgroundColor: kBeige,
        title: const Text('GALAU mau masak apa?'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(32),
          child: Padding(
            padding: EdgeInsets.only(bottom: 12.0, left: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Mungkin menu Juna Recipe bisa membantu',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ================= Resep Favorit =================
          const Text('Resep Favorit',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SizedBox(
            height: 140,
            child: FutureBuilder<List<Meal>>(
              future: randomMealsFuture,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return const Center(child: Text("Gagal load random meals"));
                }
                final meals = snap.data ?? [];
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: meals.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, i) => ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(meals[i].thumb,
                        width: 220, fit: BoxFit.cover),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // ================= Rekomendasi =================
          const Text('Rekomendasi',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          FutureBuilder<List<Meal>>(
            future: categoryMealsFuture,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return const Center(child: Text("Gagal load rekomendasi"));
              }
              final meals = snap.data ?? [];
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: meals
                    .map((m) => _MenuCard(title: m.name, img: m.thumb))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final String title;
  final String img;
  const _MenuCard({required this.title, required this.img});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 16 * 2 - 12) / 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 1,
              child: Image.network(img, fit: BoxFit.cover),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: kBeige,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          )
        ],
      ),
    );
  }
}

// =====================
// INSPIRASI TAB (TheMealDB API)
// =====================
class InspirasiTab extends StatefulWidget {
  const InspirasiTab({super.key});

  @override
  State<InspirasiTab> createState() => _InspirasiTabState();
}

class _InspirasiTabState extends State<InspirasiTab> {
  late Future<List<Meal>> mealsFuture;

  @override
  void initState() {
    super.initState();
    mealsFuture = fetchMeals();
  }

  Future<List<Meal>> fetchMeals() async {
    // Ambil sebagian data umum (semua meals yang mengandung huruf a)
    final url = Uri.parse('https://www.themealdb.com/api/json/v1/1/search.php?s=');
    final res = await http.get(url);
    if (res.statusCode != 200) throw Exception('Gagal memuat data');
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final list = (data['meals'] as List?) ?? [];
    return list.map((e) => Meal.fromJson(e)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCream,
      appBar: AppBar(
        backgroundColor: kBeige,
        title: const Text('Inspirasi Masakan'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(24),
          child: Padding(
            padding: EdgeInsets.only(bottom: 8.0, left: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Juna Recipe', style: TextStyle(fontSize: 12)),
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<Meal>>(
        future: mealsFuture,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          final meals = snap.data ?? [];
          if (meals.isEmpty) {
            return const Center(child: Text('Tidak ada data.'));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.86,
            ),
            itemCount: meals.length,
            itemBuilder: (context, i) {
              final m = meals[i];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Image.network(m.thumb, fit: BoxFit.cover),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: kBeige,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        m.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  )
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class Meal {
  final String id;
  final String name;
  final String thumb;
  Meal({required this.id, required this.name, required this.thumb});

  factory Meal.fromJson(Map<String, dynamic> json) => Meal(
        id: json['idMeal']?.toString() ?? '-',
        name: json['strMeal'] ?? '-',
        thumb: json['strMealThumb'] ?? '',
      );
}

// =====================
// PROFILE / SIMPAN RESEP (dummy)
// =====================
class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final nameC = TextEditingController(text: 'Hafidz Alauddin Shidiq');
  final emailC = TextEditingController(text: 'youremail@domain.com');
  final phoneC = TextEditingController(text: '081231456789');
  final passC = TextEditingController();
  final confC = TextEditingController();
  bool showPass1 = false;
  bool showPass2 = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCream,
      appBar: AppBar(
        backgroundColor: kCream,
        elevation: 0,
        leading: const SizedBox.shrink(),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: kBeige,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: Colors.white,
                      child: const Icon(Icons.person, size: 56),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: kOrange),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Ganti foto (dummy)')),
                        );
                      },
                      icon: const Icon(Icons.photo_camera),
                      label: const Text('Ganti foto'),
                    ),
                    const SizedBox(height: 16),
                    _textField('Full name', nameC),
                    const SizedBox(height: 12),
                    _textField('Email', emailC),
                    const SizedBox(height: 12),
                    _textField('Phone Number', phoneC),
                    const SizedBox(height: 12),
                    _passwordField('Ganti Password', passC, () => setState(() => showPass1 = !showPass1), showPass1),
                    const SizedBox(height: 12),
                    _passwordField('Konfirmasi Password', confC, () => setState(() => showPass2 = !showPass2), showPass2),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: kOrange,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Simpan (dummy)')),
                  );
                },
                child: const Text('Simpan Data'),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _textField(String label, TextEditingController c) {
    return TextField(
      controller: c,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _passwordField(String label, TextEditingController c, VoidCallback toggle, bool shown) {
    return TextField(
      controller: c,
      obscureText: !shown,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        suffixIcon: IconButton(
          onPressed: toggle,
          icon: Icon(shown ? Icons.visibility_off : Icons.visibility),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
