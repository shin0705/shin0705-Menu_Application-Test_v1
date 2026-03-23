import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const FoodApp());
}

class FoodApp extends StatelessWidget {
  const FoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF6B35),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F7F4),
        fontFamily: 'Pretendard',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8F7F4),
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 17,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
          ),
          iconTheme: IconThemeData(color: Color(0xFF1A1A1A)),
        ),
      ),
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

  List<Map<String, dynamic>> foods = [];
  Map<String, dynamic>? selectedFood;

  bool isLoading = false; // 버튼 연타 방지용

  String selectedCategory = "전체";

  final List<String> categories = [
    "전체",
    "한식",
    "중식",
    "일식",
    "양식",
    "디저트",
    "패스트푸드"
  ];

  final Map<String, String> categoryMap = {
    "한식": "korean",
    "중식": "chinese",
    "일식": "japanese",
    "양식": "western",
    "디저트": "dessert",
    "패스트푸드": "fastfood",
  };

  @override
  void initState() {
    super.initState();
    loadFoods();
  }

  Future<void> loadFoods() async {
    final String jsonString =
        await rootBundle.loadString('assets/data/foods.json');

    final List<Map<String, dynamic>> data =
        List<Map<String, dynamic>>.from(json.decode(jsonString));

    setState(() {
      foods = data;
    });
  }

  void pickRandomFood() {
    if (isLoading) return; // 연타 방지

    setState(() {
      isLoading = true;
    });

    List<Map<String, dynamic>> filteredFoods;

    if (selectedCategory == "전체") {
      filteredFoods = foods;
    } else {
      filteredFoods = foods.where((food) {
        return food["category"] == categoryMap[selectedCategory];
      }).toList();
    }

    if (filteredFoods.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 200), () {
        setState(() {
          selectedFood =
              filteredFoods[Random().nextInt(filteredFoods.length)];
          isLoading = false;
        });
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  void goHome() {
    setState(() {
      selectedFood = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: goHome,
          child: const Text("오늘 뭐 먹지"),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE8E6E1), height: 1),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [

              const SizedBox(height: 16),

              _buildCategoryBar(),

              const SizedBox(height: 16),

              Expanded(
                child: selectedFood == null
                    ? _buildEmptyState()
                    : _buildFoodCard(),
              ),

              if (selectedFood != null) ...[
                _buildButton(),
                const SizedBox(height: 32),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryBar() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {

          final category = categories[index];
          final isSelected = category == selectedCategory;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedCategory = category;
                  selectedFood = null;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF1A1A1A)
                      : const Color(0xFFEDEBE6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Text(
                    category,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF1A1A1A),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      children: [
        const Spacer(flex: 4),
        Center(
          child: Image.asset(
            'assets/images/MenuLogo.png', // 로딩/홈 화면 로고 변경
            width: 160,
            height: 160,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 32),
        _buildButton(),
        const Spacer(flex: 5),
      ],
    );
  }

  Widget _buildFoodCard() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          Container(
            width: double.infinity,
            height: 280,
            constraints: const BoxConstraints(maxWidth: 420), // PC 화면 비율 유지
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: const Color(0xFFEDEBE6),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              "assets/images/${selectedFood!["image"]}",
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Center(
                child: Icon(
                  Icons.image_not_supported_outlined,
                  size: 48,
                  color: Color(0xFFBBB8B2),
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B35).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              selectedFood!["category"],
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFFFF6B35),
                letterSpacing: 0.2,
              ),
            ),
          ),

          const SizedBox(height: 10),

          Text(
            selectedFood!["name"],
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1A1A),
              letterSpacing: -1,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: isLoading ? null : pickRandomFood, // 버튼 연타 방지
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1A1A1A),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.shuffle_rounded, size: 18),
            SizedBox(width: 8),
            Text(
              "메뉴 추천 받기",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}