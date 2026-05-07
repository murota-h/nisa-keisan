import 'package:flutter/material.dart';
import '../constants.dart';
import 'sim_screen.dart';
import 'reverse_screen.dart';
import 'progress_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onBack;
  const HomeScreen({super.key, required this.onBack});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  static const _tabs = ['シミュレーター', '逆算モード', '進捗管理'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.8),
            radius: 1.2,
            colors: [Color(0xFF0A1628), AppColors.bg],
          ),
        ),
        child: Column(
          children: [
            // Header
            Container(
              decoration: const BoxDecoration(
                color: Color(0xEB04081A),
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: widget.onBack,
                            icon: const Icon(Icons.arrow_back_ios_new, size: 16, color: AppColors.textMute),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ShaderMask(
                                  shaderCallback: (r) => const LinearGradient(
                                    colors: [AppColors.green, AppColors.blue, AppColors.pink],
                                  ).createShader(r),
                                  child: const Text('新NISA シミュレーター',
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white)),
                                ),
                                const Text('S&P500 複利計算 ｜ 税額控除対応',
                                    style: TextStyle(fontSize: 9, color: AppColors.textDim)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Tab bar
                    Row(
                      children: List.generate(_tabs.length, (i) {
                        final active = _tab == i;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _tab = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: active ? AppColors.blue : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                              ),
                              child: Text(_tabs[i],
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: active ? AppColors.blue : AppColors.textMute,
                                  )),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
            // Content
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: const [
                  SimScreen(),
                  ReverseScreen(),
                  ProgressScreen(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
