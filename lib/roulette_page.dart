import 'dart:math' as math;
import 'package:flutter/material.dart';

class RoulettePage extends StatefulWidget {
  const RoulettePage({super.key});

  @override
  State<RoulettePage> createState() => _RoulettePageState();
}

class _RoulettePageState extends State<RoulettePage>
    with SingleTickerProviderStateMixin {
  final List<String> _items = [];
  final TextEditingController _inputController = TextEditingController();
  late AnimationController _spinController;
  late Animation<double> _spinAnimation;

  double _currentAngle = 0;
  String? _result;
  bool _isSpinning = false;

  final List<Color> _palette = [
    const Color(0xFFFFFFFF),
    const Color(0xFFDDDAD5),
  ];

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(vsync: this);
    _spinController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _onSpinEnd();
      }
    });
  }

  @override
  void dispose() {
    _spinController.dispose();
    _inputController.dispose();
    super.dispose();
  }

  void _addItem() {
    // 포커스 해제 전에 텍스트 먼저 저장 (한글 IME 조합 완료 보장)
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    _inputController.clear();
    FocusScope.of(context).unfocus();
    setState(() {
      _items.add(text);
      _result = null;
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
      _result = null;
    });
  }

  void _spin() {
    if (_items.length < 2 || _isSpinning) return;

    final random = math.Random();
    // 항상 5바퀴 고정 + 랜덤 멈춤 위치
    final fixedSpins = 5 * 2 * math.pi;
    final extraAngle = random.nextDouble() * 2 * math.pi;
    final totalAngle = fixedSpins + extraAngle;

    _spinAnimation = Tween<double>(
      begin: _currentAngle,
      end: _currentAngle + totalAngle,
    ).animate(CurvedAnimation(
      parent: _spinController,
      curve: Curves.easeOut,
    ));

    _spinController.duration = const Duration(milliseconds: 3500);
    _spinController.reset();
    _spinController.forward();

    setState(() {
      _isSpinning = true;
      _result = null;
    });

    _spinAnimation.addListener(() {
      setState(() {
        _currentAngle = _spinAnimation.value;
      });
    });
  }

  void _onSpinEnd() {
    final sliceAngle = 2 * math.pi / _items.length;
    // 포인터는 12시 방향(-π/2), 룰렛은 -π/2 기준으로 시작
    // 현재 각도를 0~2π로 정규화
    final normalizedAngle = _currentAngle % (2 * math.pi);
    // 포인터(12시)가 가리키는 조각 인덱스 계산
    final pointerAngle = ((-normalizedAngle) % (2 * math.pi) + 2 * math.pi) % (2 * math.pi);
    final index = (pointerAngle / sliceAngle).floor() % _items.length;

    setState(() {
      _isSpinning = false;
      _result = _items[index];
    });

    // 결과 팝업
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _showResultDialog(_items[index]);
    });
  }

  void _showResultDialog(String result) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (_) => _ResultDialog(result: result),
    );
  }

  void _reset() {
    _spinController.reset();
    setState(() {
      _items.clear();
      _result = null;
      _isSpinning = false;
      _currentAngle = 0;
    });
    _inputController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F7F4),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text(
          "룰렛",
          style: TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 17,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          if (_items.isNotEmpty)
            GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    backgroundColor: const Color(0xFFF8F7F4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    title: const Text(
                      "초기화",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    content: const Text(
                      "모든 항목을 삭제할까요?",
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF666360),
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          "취소",
                          style: TextStyle(color: Color(0xFF999690)),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _reset();
                        },
                        child: const Text(
                          "초기화",
                          style: TextStyle(
                            color: Color(0xFFFF6B35),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
              child: const Padding(
                padding: EdgeInsets.only(right: 16),
                child: Icon(
                  Icons.refresh_rounded,
                  color: Color(0xFF1A1A1A),
                  size: 22,
                ),
              ),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE8E6E1), height: 1),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),

            // 입력
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      decoration: InputDecoration(
                        hintText: "음식 이름 입력",
                        hintStyle: const TextStyle(
                          color: Color(0xFFBBB8B2),
                          fontSize: 14,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFEDEBE6),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      textInputAction: TextInputAction.done,
                      onEditingComplete: () {},
                      onSubmitted: (_) => _addItem(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _addItem,
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A1A),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.add, color: Colors.white, size: 22),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // 태그
            if (_items.isNotEmpty)
              SizedBox(
                height: 36,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: _items.length,
                  itemBuilder: (context, i) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDEBE6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _items[i],
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1A1A1A),
                              ),
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () => _removeItem(i),
                              child: const Icon(Icons.close,
                                  size: 14, color: Color(0xFF666360)),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 16),

            // 돌림판
            Expanded(
              child: Center(
                child: _items.length < 2
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.add_circle_outline,
                              size: 48, color: Color(0xFFBBB8B2)),
                          SizedBox(height: 12),
                          Text(
                            "음식을 2개 이상 추가해주세요",
                            style: TextStyle(
                                fontSize: 14, color: Color(0xFFBBB8B2)),
                          ),
                        ],
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final size = math.min(
                            constraints.maxWidth,
                            constraints.maxHeight,
                          ).clamp(0.0, 320.0);
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              CustomPaint(
                                size: Size(size, size),
                                painter: _RoulettePainter(
                                  items: _items,
                                  angle: _currentAngle,
                                  palette: _palette,
                                ),
                              ),
                              Positioned(
                                top: 0,
                                child: CustomPaint(
                                  size: Size(size, size),
                                  painter: _PointerPainter(),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
            ),

            const SizedBox(height: 16),

            // 돌리기 버튼
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: (_items.length >= 2 && !_isSpinning) ? _spin : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A1A1A),
                    disabledBackgroundColor:
                        const Color(0xFF1A1A1A).withOpacity(0.3),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    "돌리기",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════
//  결과 팝업 + 폭죽 애니메이션
// ══════════════════════════════════════════════════════════
class _ResultDialog extends StatefulWidget {
  final String result;
  const _ResultDialog({required this.result});

  @override
  State<_ResultDialog> createState() => _ResultDialogState();
}

class _ResultDialogState extends State<_ResultDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _confettiController;
  late Animation<double> _scaleAnim;
  final List<_ConfettiParticle> _particles = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();

    // 파티클 생성
    for (int i = 0; i < 80; i++) {
      _particles.add(_ConfettiParticle(random: _random));
    }

    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _scaleAnim = CurvedAnimation(
      parent: _confettiController,
      curve: const Interval(0.0, 0.3, curve: Curves.elasticOut),
    );

    _confettiController.forward();
    _confettiController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // 폭죽 파티클
          CustomPaint(
            size: const Size(320, 400),
            painter: _ConfettiPainter(
              particles: _particles,
              progress: _confettiController.value,
            ),
          ),

          // 팝업 카드
          ScaleTransition(
            scale: _scaleAnim,
            child: Container(
              width: 280,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F7F4),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "🎉",
                    style: TextStyle(fontSize: 48),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "오늘의 메뉴",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF999690),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.result,
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A1A1A),
                      letterSpacing: -1,
                      height: 1.1,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: double.infinity,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A1A),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        "확인",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 폭죽 파티클 데이터 ─────────────────────────────────────
class _ConfettiParticle {
  final double x;       // 시작 x (-0.5 ~ 0.5)
  final double speed;   // 속도
  final double angle;   // 방향
  final double size;    // 크기
  final Color color;
  final double spin;    // 회전

  static const _colors = [
    Color(0xFFFF6B35),
    Color(0xFF1A1A1A),
    Color(0xFFFFD166),
    Color(0xFF06D6A0),
    Color(0xFF118AB2),
    Color(0xFFEF476F),
    Color(0xFFFFFFFF),
    Color(0xFFCDB4DB),
  ];

  _ConfettiParticle({required math.Random random})
      : x = random.nextDouble() - 0.5,
        speed = 0.3 + random.nextDouble() * 0.7,
        angle = -math.pi / 2 + (random.nextDouble() - 0.5) * math.pi * 1.2,
        size = 4 + random.nextDouble() * 6,
        color = _colors[random.nextInt(_colors.length)],
        spin = (random.nextDouble() - 0.5) * 10;
}

// ── 폭죽 CustomPainter ────────────────────────────────────
class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;

  const _ConfettiPainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.05) return;

    final cx = size.width / 2;
    final cy = size.height / 2;

    for (final p in particles) {
      final t = progress * p.speed;
      if (t > 1.0) continue;

      final fade = t < 0.7 ? 1.0 : (1.0 - t) / 0.3;
      final dist = t * size.height * 0.7;

      final px = cx + p.x * size.width * 0.8 + math.cos(p.angle) * dist * 0.3;
      final py = cy + math.sin(p.angle) * dist - t * t * size.height * 0.3;

      final paint = Paint()
        ..color = p.color.withOpacity(fade.clamp(0.0, 1.0))
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(p.spin * t * math.pi);

      // 직사각형 조각
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.5),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.progress != progress;
}

// ══════════════════════════════════════════════════════════
//  돌림판 Painter
// ══════════════════════════════════════════════════════════
class _RoulettePainter extends CustomPainter {
  final List<String> items;
  final double angle;
  final List<Color> palette;

  const _RoulettePainter({
    required this.items,
    required this.angle,
    required this.palette,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2 - 4;
    final sliceAngle = 2 * math.pi / items.length;

    for (int i = 0; i < items.length; i++) {
      final startAngle = angle + i * sliceAngle - math.pi / 2;
      final color = palette[i % palette.length];

      final fillPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: r),
        startAngle,
        sliceAngle,
        true,
        fillPaint,
      );

      final borderPaint = Paint()
        ..color = const Color(0xFFBBB8B2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: r),
        startAngle,
        sliceAngle,
        true,
        borderPaint,
      );

      final textAngle = startAngle + sliceAngle / 2;
      final textR = r * 0.62;
      final tx = cx + textR * math.cos(textAngle);
      final ty = cy + textR * math.sin(textAngle);

      canvas.save();
      canvas.translate(tx, ty);
      canvas.rotate(textAngle + math.pi / 2);

      final tp = TextPainter(
        text: TextSpan(
          text: items[i],
          style: TextStyle(
            color: _contrastColor(color),
            fontSize: math.min(16, 100 / items.length + 8),
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(maxWidth: r * 0.75);

      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }

    // 바깥 테두리
    canvas.drawCircle(
      Offset(cx, cy),
      r,
      Paint()
        ..color = const Color(0xFF1A1A1A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // 가운데 원
    canvas.drawCircle(Offset(cx, cy), 14,
        Paint()..color = const Color(0xFFF8F7F4));
    canvas.drawCircle(
      Offset(cx, cy),
      14,
      Paint()
        ..color = const Color(0xFF1A1A1A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  Color _contrastColor(Color bg) {
    return bg.computeLuminance() > 0.4
        ? const Color(0xFF1A1A1A)
        : Colors.white;
  }

  @override
  bool shouldRepaint(_RoulettePainter old) =>
      old.angle != angle || old.items != items;
}

// ══════════════════════════════════════════════════════════
//  포인터 Painter
// ══════════════════════════════════════════════════════════
class _PointerPainter extends CustomPainter {
  const _PointerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final r = size.width / 2 - 4;

    final path = Path()
      ..moveTo(cx, r - 24)
      ..lineTo(cx - 10, r + 4)
      ..lineTo(cx + 10, r + 4)
      ..close();

    canvas.drawPath(path, Paint()..color = const Color(0xFFFF6B35));
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_PointerPainter old) => false;
}