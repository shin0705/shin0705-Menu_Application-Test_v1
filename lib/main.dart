import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'roulette_page.dart';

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

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> foods = [];
  Map<String, dynamic>? selectedFood;
  Map<String, dynamic>? displayFood;
  bool isSpinning = false;
  int _cardKey = 0;

  // 슬롯머신용
  Timer? _slotTimer;
  int _spinCount = 0;
  int _maxSpins = 10;
  Map<String, dynamic>? _targetFood;

  // 최종 결과 애니메이션용
  late AnimationController _resultController;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  // 다중 선택 - 비어있으면 전체
  Set<String> selectedCategories = {};

  // 카운트 기능
  int _count = 1;
  int _currentRound = 0;
  bool _isMultiRound = false;
  final TextEditingController _countController = TextEditingController(text: "1");

  // 홈 상태 (제목 눌렀을 때 카테고리 숨김)
  bool _showCategory = true;

  // 탭 인덱스 (0: 홈, 1: 룰렛)
  int _tabIndex = 0;

  final List<String> categories = [
    "한식", "중식", "일식", "양식", "디저트", "패스트푸드"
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

    _resultController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _resultController, curve: Curves.elasticOut),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _resultController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _slotTimer?.cancel();
    _resultController.dispose();
    _countController.dispose();
    super.dispose();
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

  List<Map<String, dynamic>> get filteredFoods {
    if (selectedCategories.isEmpty) return foods;
    final selected = selectedCategories.map((c) => categoryMap[c]!).toSet();
    return foods.where((f) => selected.contains(f["category"])).toList();
  }

  void pickRandomFood() {
    if (filteredFoods.isEmpty) return;
    _slotTimer?.cancel();
    _currentRound = 0;
    _isMultiRound = _count > 1;
    _startNextRound();
  }

  void _startNextRound() {
    if (filteredFoods.isEmpty) return;

    final random = math.Random();
    _targetFood = filteredFoods[random.nextInt(filteredFoods.length)];
    _spinCount = 0;
    _maxSpins = 8 + random.nextInt(5);

    setState(() {
      isSpinning = true;
      selectedFood = _targetFood;
      _cardKey++;
    });

    _resultController.reset();
    _runSlot();
  }

  void _runSlot() {
    final interval = _getInterval(_spinCount, _maxSpins);

    _slotTimer = Timer(Duration(milliseconds: interval), () {
      if (!mounted) return;

      _spinCount++;

      if (_spinCount >= _maxSpins) {
        _currentRound++;
        setState(() {
          displayFood = _targetFood;
          isSpinning = false;
        });
        _resultController.forward();

        if (_isMultiRound && _currentRound < _count) {
          Future.delayed(const Duration(milliseconds: 800), () {
            if (mounted) _startNextRound();
          });
        }
      } else {
        final random = math.Random();
        setState(() {
          displayFood = filteredFoods[random.nextInt(filteredFoods.length)];
        });
        _runSlot();
      }
    });
  }

  int _getInterval(int current, int max) {
    final progress = current / max;
    if (progress < 0.4) return 50;
    if (progress < 0.65) return 80;
    if (progress < 0.85) return 130;
    return 220;
  }

  void goHome() {
    _slotTimer?.cancel();
    setState(() {
      selectedFood = null;
      displayFood = null;
      isSpinning = false;
      selectedCategories = {};
      _count = 1;
      _currentRound = 0;
      _isMultiRound = false;
      _countController.text = "1";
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
        actions: [
          // 카테고리 토글 버튼
          GestureDetector(
            onTap: () => setState(() => _showCategory = !_showCategory),
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Icon(
                _showCategory ? Icons.tune : Icons.tune_outlined,
                size: 20,
                color: _showCategory
                    ? const Color(0xFF1A1A1A)
                    : const Color(0xFFBBB8B2),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE8E6E1), height: 1),
        ),
      ),
      bottomNavigationBar: _buildTabBar(),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          // 홈 탭
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          children: [
                            AnimatedSize(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeInOut,
                              child: _showCategory
                                  ? Column(
                                      children: [
                                        const SizedBox(height: 16),
                                        _buildCategoryBar(),
                                      ],
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child: selectedFood == null
                                  ? _buildEmptyState()
                                  : _buildFoodCard(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          // 룰렛 탭
          const RoulettePage(),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      height: 90,
      decoration: const BoxDecoration(
        color: Color(0xFFF8F7F4),
        border: Border(
          top: BorderSide(color: Color(0xFFE8E6E1), width: 1),
        ),
      ),
      child: Row(
        children: [
          // 룰렛 - 왼쪽
          _buildTabItem(index: 1, icon: null, label: "룰렛", isRoulette: true),
          // 홈 - 가운데
          _buildTabItem(index: 0, icon: Icons.home_rounded, label: "홈"),
          // 오른쪽 빈칸
          const Expanded(child: SizedBox()),
        ],
      ),
    );
  }

    Widget _buildTabItem({
    required int index,
    required IconData? icon,
    required String label,
    bool isRoulette = false,
  }) {
    final isSelected = _tabIndex == index;
    final color = isSelected ? const Color(0xFF1A1A1A) : const Color(0xFFBBB8B2);
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _tabIndex = index;
            if (index == 0) goHome();
          });
        },
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF1A1A1A).withOpacity(0.08)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: isRoulette
                  ? CustomPaint(
                      size: const Size(30, 30),
                      painter: _RouletteIconPainter(color: color),
                    )
                  : Icon(icon, size: 30, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBar() {
    return SizedBox(
      height: 36,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedCategories.contains(category);

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  if (selectedCategories.contains(category)) {
                    selectedCategories.remove(category);
                  } else {
                    selectedCategories.add(category);
                  }
                  selectedFood = null;
                  displayFood = null;
                  _slotTimer?.cancel();
                  isSpinning = false;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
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
                      color: isSelected ? Colors.white : const Color(0xFF1A1A1A),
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

  Widget _buildCountBar() {
    return Column(
      children: [
        const Text(
          "추천 횟수",
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Color(0xFF999690),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // - 버튼
            GestureDetector(
              onTap: () {
                if (_count > 1) {
                  setState(() {
                    _count--;
                    _countController.text = _count.toString();
                  });
                }
              },
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: _count > 1
                      ? const Color(0xFFEDEBE6)
                      : const Color(0xFFEDEBE6).withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.remove,
                  size: 13,
                  color: _count > 1
                      ? const Color(0xFF666360)
                      : const Color(0xFFBBB8B2),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // 숫자 입력
            SizedBox(
              width: 36,
              height: 28,
              child: TextField(
                controller: _countController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.zero,
                  filled: true,
                  fillColor: const Color(0xFFEDEBE6),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
                onChanged: (val) {
                  final n = int.tryParse(val);
                  if (n != null && n >= 1 && n <= 20) {
                    setState(() => _count = n);
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            // + 버튼
            GestureDetector(
              onTap: () {
                if (_count < 20) {
                  setState(() {
                    _count++;
                    _countController.text = _count.toString();
                  });
                }
              },
              child: Container(
                width: 26,
                height: 26,
                decoration: const BoxDecoration(
                  color: Color(0xFFEDEBE6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add, size: 13, color: Color(0xFF666360)),
              ),
            ),
          ],
        ),
        // 실행 횟수 - 아래 줄
        if (_currentRound > 0 || isSpinning) ...[
          const SizedBox(height: 6),
          Text(
            "$_currentRound / $_count",
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFFFF6B35),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEmptyState() {
    return Column(
      key: const ValueKey("emptyState"),
      children: [
        const Spacer(flex: 4),
        Center(
          child: Image.asset(
            'assets/images/MenuLogo.png',
            width: 160,
            height: 160,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 48),
        if (!(_isMultiRound && isSpinning))
          _buildButton(),
        const SizedBox(height: 12),
        _buildCountBar(),
        const Spacer(flex: 3),
      ],
    );
  }

  Widget _buildFoodCard() {
    final food = displayFood ?? selectedFood!;

    return Column(
      key: ValueKey(_cardKey),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
          AnimatedSwitcher(
            duration: Duration(milliseconds: isSpinning ? 50 : 300),
            transitionBuilder: (child, animation) {
              return FadeTransition(opacity: animation, child: child);
            },
            child: Container(
              key: ValueKey(food["image"]),
              width: 360,
              height: 360,
              constraints: const BoxConstraints(maxWidth: 420, maxHeight: 420),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: const Color(0xFFEDEBE6),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                "assets/images/${food["category"]}/${food["image"]}",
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
          ),
          const SizedBox(height: 24),
          isSpinning
              ? _buildFoodText(food, animated: false)
              : ScaleTransition(
                  scale: _scaleAnim,
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: _buildFoodText(food, animated: true),
                  ),
                ),
          const SizedBox(height: 24),
          if (!(_isMultiRound && isSpinning))
            _buildButton(),
          const SizedBox(height: 12),
          _buildCountBar(),
        ],
          ),
        ),
      ],
    );
  }

  Widget _buildFoodText(Map<String, dynamic> food, {required bool animated}) {
    return Column(
      children: [
        AnimatedSwitcher(
          duration: Duration(milliseconds: animated ? 200 : 60),
          child: Container(
            key: ValueKey(food["category"]),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B35).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              food["category"],
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFFFF6B35),
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: Duration(milliseconds: animated ? 200 : 60),
          child: Text(
            food["name"],
            key: ValueKey(food["name"]),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1A1A),
              letterSpacing: -1,
              height: 1.1,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildButton() {
    return _PressableButton(onPressed: pickRandomFood);
  }
}

// ══════════════════════════════════════════════════════════
//  꾹 눌리는 버튼
// ══════════════════════════════════════════════════════════
class _PressableButton extends StatefulWidget {
  final VoidCallback? onPressed;
  const _PressableButton({required this.onPressed});

  @override
  State<_PressableButton> createState() => _PressableButtonState();
}

class _PressableButtonState extends State<_PressableButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 100),
      reverseDuration: const Duration(milliseconds: 180),
      vsync: this,
    );
    _scale = Tween<double>(begin: 1.0, end: 0.94).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    if (widget.onPressed == null) return;
    _controller.forward();
  }

  void _onTapUp(TapUpDetails _) {
    _controller.reverse().then((_) {
      widget.onPressed?.call();
    });
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null;

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width: double.infinity,
          height: 54,
          decoration: BoxDecoration(
            color: isDisabled
                ? const Color(0xFF1A1A1A).withOpacity(0.4)
                : const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.shuffle_rounded, size: 18, color: Colors.white),
              SizedBox(width: 8),
              Text(
                "메뉴 추천 받기",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════
//  룰렛 아이콘 CustomPainter
// ══════════════════════════════════════════════════════════
class _RouletteIconPainter extends CustomPainter {
  final Color color;
  const _RouletteIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 비율 기준
    final cx = w * 0.5;
    final wheelR = w * 0.38;   // 바퀴 반지름
    final wheelCy = h * 0.42;  // 바퀴 중심 y

    final paintFill = Paint()..color = color..style = PaintingStyle.fill;
    final paintStroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.07
      ..strokeCap = StrokeCap.butt;
    final paintWhite = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055
      ..strokeCap = StrokeCap.butt;

    // ── 1. 바퀴 조각 (교대로 채우기) ──────────────────────
    const slices = 8;
    final sliceAngle = (2 * 3.141592653589793) / slices;
    final startAngle = -3.141592653589793 / 2; // 12시 방향 시작

    for (int i = 0; i < slices; i++) {
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = i.isEven ? color : color.withOpacity(0.25);
      final start = startAngle + i * sliceAngle;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, wheelCy), radius: wheelR),
        start,
        sliceAngle,
        true,
        paint,
      );
    }

    // ── 2. 바퀴 테두리 ────────────────────────────────────
    final borderPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.07;
    canvas.drawCircle(Offset(cx, wheelCy), wheelR, borderPaint);

    // ── 3. 살 (흰색) ──────────────────────────────────────
    for (int i = 0; i < slices; i++) {
      final angle = startAngle + i * sliceAngle;
      canvas.drawLine(
        Offset(cx, wheelCy),
        Offset(cx + wheelR * math.cos(angle), wheelCy + wheelR * math.sin(angle)),
        paintWhite,
      );
    }

    // ── 4. 가운데 원 ──────────────────────────────────────
    canvas.drawCircle(Offset(cx, wheelCy), w * 0.09, paintFill);
    canvas.drawCircle(Offset(cx, wheelCy), w * 0.09,
        Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = w * 0.04);

    // ── 5. 상단 포인터 삼각형 ─────────────────────────────
    final pointer = Path()
      ..moveTo(cx, wheelCy - wheelR - w * 0.14)
      ..lineTo(cx - w * 0.09, wheelCy - wheelR + w * 0.02)
      ..lineTo(cx + w * 0.09, wheelCy - wheelR + w * 0.02)
      ..close();
    canvas.drawPath(pointer, paintFill);

    // ── 6. 받침대 기둥 ────────────────────────────────────
    final stemRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - w * 0.08, wheelCy + wheelR, w * 0.16, h * 0.14),
      const Radius.circular(1),
    );
    canvas.drawRRect(stemRect, paintFill);

    // ── 7. 받침대 베이스 ──────────────────────────────────
    final baseRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - w * 0.32, wheelCy + wheelR + h * 0.13, w * 0.64, h * 0.1),
      Radius.circular(w * 0.05),
    );
    canvas.drawRRect(baseRect, paintFill);
  }



  @override
  bool shouldRepaint(_RouletteIconPainter old) => old.color != color;
}