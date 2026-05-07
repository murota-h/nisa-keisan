import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../logic/calc.dart';
import '../logic/formatter.dart';
import '../models/sim_result.dart';
import '../widgets/stat_card.dart';
import '../widgets/slider_row.dart';
import '../widgets/toggle_row.dart';
import '../widgets/section_head.dart';
import '../widgets/common.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final now = DateTime.now();

  int _startYear = DateTime.now().year;
  int _startMonth = DateTime.now().month;
  int _monthly = 10000;
  int _currentAsset = 0;
  double _rate = 7.0;
  int _targetYears = 30;
  bool _stopAtLimit = true;
  bool _showTax = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      _startYear   = p.getInt('startYear')   ?? now.year;
      _startMonth  = p.getInt('startMonth')  ?? now.month;
      _monthly     = p.getInt('monthly')     ?? 10000;
      _currentAsset= p.getInt('currentAsset')?? 0;
      _rate        = p.getDouble('rate')     ?? 7.0;
      _targetYears = p.getInt('targetYears') ?? 30;
      _stopAtLimit = p.getBool('stopAtLimit')?? true;
    });
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('startYear', _startYear);
    await p.setInt('startMonth', _startMonth);
    await p.setInt('monthly', _monthly);
    await p.setInt('currentAsset', _currentAsset);
    await p.setDouble('rate', _rate);
    await p.setInt('targetYears', _targetYears);
    await p.setBool('stopAtLimit', _stopAtLimit);
  }

  void _update(VoidCallback fn) {
    setState(fn);
    _save();
  }

  int get _elapsed => (now.year - _startYear) * 12 + (now.month - _startMonth);
  int get _elY => _elapsed.clamp(0, 9999) ~/ 12;
  int get _elM => _elapsed.clamp(0, 9999) % 12;
  double get _progress => (_elapsed / (_targetYears * 12)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final idealSim = calcSim(monthly: _monthly, years: _targetYears, rate: _rate, stopAtLimit: _stopAtLimit);
    final realSim  = calcSim(monthly: _monthly, years: _targetYears, rate: _rate, stopAtLimit: _stopAtLimit, startAsset: _currentAsset);

    final elY = _elY;
    final idealNow = elY > 0
        ? (idealSim.rows.firstWhere((r) => r.year == elY, orElse: () => idealSim.rows.first).total)
        : 0;

    final diff = _currentAsset - idealNow;
    final isAhead = diff >= 0;
    final diffPct = idealNow > 0 ? ((_currentAsset / idealNow - 1) * 100) : null;

    final finalIdeal = idealSim.rows.isNotEmpty ? idealSim.rows.last : null;
    final finalReal  = realSim.rows.isNotEmpty  ? realSim.rows.last  : null;

    final years = List.generate(
      (now.year + 5) - 2010 + 1, (i) => 2010 + i,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 60),
      child: Column(children: [
        // Start date panel
        buildPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHead('📅 積立スタート月'),
          Row(children: [
            SizedBox(
              width: 110,
              child: DropdownButtonFormField<int>(
                initialValue: _startYear,
                dropdownColor: const Color(0xFF0D1526),
                style: const TextStyle(fontSize: 13, color: AppColors.textPrim),
                decoration: _dropDeco(),
                items: years.map((y) => DropdownMenuItem(value: y, child: Text('$y年'))).toList(),
                onChanged: (v) => _update(() => _startYear = v!),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 90,
              child: DropdownButtonFormField<int>(
                initialValue: _startMonth,
                dropdownColor: const Color(0xFF0D1526),
                style: const TextStyle(fontSize: 13, color: AppColors.textPrim),
                decoration: _dropDeco(),
                items: List.generate(12, (i) => i + 1)
                    .map((m) => DropdownMenuItem(value: m, child: Text('$mヶ月')))
                    .toList(),
                onChanged: (v) => _update(() => _startMonth = v!),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '→ ${elY > 0 ? "$elY年" : ""}$_elMヶ月経過',
              style: const TextStyle(fontSize: 12, color: AppColors.green, fontWeight: FontWeight.w700),
            ),
          ]),
        ])),

        // Settings panel
        buildPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHead('⚙️ 設定'),
          Row(children: [
            const Text('💰 月積立額 ', style: TextStyle(fontSize: 13, color: AppColors.textSub, fontWeight: FontWeight.w600)),
            SizedBox(width: 130, child: buildNumField(
              hint: '10000', value: '$_monthly',
              onChanged: (v) => _update(() => _monthly = int.tryParse(v) ?? _monthly),
            )),
            const SizedBox(width: 6),
            const Text('円', style: TextStyle(fontSize: 12, color: AppColors.textSub)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            const Text('🏦 現在の資産額 ', style: TextStyle(fontSize: 13, color: AppColors.textSub, fontWeight: FontWeight.w600)),
            SizedBox(width: 130, child: buildNumField(
              hint: '0', value: _currentAsset == 0 ? '' : '$_currentAsset',
              onChanged: (v) => _update(() => _currentAsset = int.tryParse(v) ?? 0),
            )),
            const SizedBox(width: 6),
            const Text('円', style: TextStyle(fontSize: 12, color: AppColors.textSub)),
          ]),
          const SizedBox(height: 14),
          SliderRow(label: '📈 想定利回り', value: _rate, min: 1, max: 15, step: 0.5,
              color: AppColors.blue, onChanged: (v) => _update(() => _rate = v),
              formatter: (v) => '${v.toStringAsFixed(1)}%'),
          const Text('目標期間', style: TextStyle(fontSize: 13, color: AppColors.textSub, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(children: yearOptions.map((y) => Expanded(child: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: buildChipBtn(label: '$y年', active: _targetYears == y, color: AppColors.purple,
                onTap: () => _update(() => _targetYears = y)),
          ))).toList()),
          const SizedBox(height: 14),
          ToggleRow(
            value: _stopAtLimit, label: '600万で積立終了',
            statusText: _stopAtLimit ? '✓ 全額非課税' : '✗ 超過分に課税',
            statusColor: _stopAtLimit ? AppColors.green : AppColors.red,
            onChanged: (v) => _update(() => _stopAtLimit = v),
          ),
          const SizedBox(height: 10),
          Row(children: [
            AppToggle(value: _showTax, color: AppColors.gold, onChanged: (v) => setState(() => _showTax = v)),
            const SizedBox(width: 8),
            const Text('税引後表示', style: TextStyle(fontSize: 13, color: AppColors.textPrim, fontWeight: FontWeight.w600)),
          ]),
        ])),

        // Progress status panel
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isAhead ? AppColors.green.withValues(alpha: 0.05) : AppColors.red.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isAhead ? AppColors.green.withValues(alpha: 0.25) : AppColors.red.withValues(alpha: 0.25)),
            boxShadow: [BoxShadow(color: isAhead ? AppColors.green.withValues(alpha: 0.06) : AppColors.red.withValues(alpha: 0.06), blurRadius: 30)],
          ),
          child: Column(children: [
            Text(isAhead ? '✓ 順調に推移中' : '⚠️ 理想を下回り中',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900,
                    color: isAhead ? AppColors.green : AppColors.red)),
            if (diffPct != null) ...[
              const SizedBox(height: 4),
              Text('理想比 ${isAhead ? "+" : ""}${diffPct.toStringAsFixed(1)}%（${isAhead ? "+" : ""}${fmtYen(diff)}）',
                  style: TextStyle(fontSize: 14, color: isAhead ? AppColors.green : AppColors.red)),
            ],
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: StatCard(label: '現在の資産', value: fmtYen(_currentAsset), color: AppColors.textPrim)),
              const SizedBox(width: 8),
              Expanded(child: StatCard(label: '理想値 ($elY年$_elMヶ月時点)', value: fmtYen(idealNow), color: AppColors.blue)),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: StatCard(
                label: '$_targetYears年後（理想）',
                value: finalIdeal != null ? fmtYen(_showTax ? finalIdeal.afterTax : finalIdeal.total) : '—',
                color: AppColors.blue,
              )),
              const SizedBox(width: 8),
              Expanded(child: StatCard(
                label: '$_targetYears年後（現実）',
                value: finalReal != null ? fmtYen(_showTax ? finalReal.afterTax : finalReal.total) : '—',
                color: finalReal != null && finalIdeal != null && finalReal.total >= finalIdeal.total ? AppColors.green : AppColors.gold,
                glow: true,
              )),
            ]),
            const SizedBox(height: 14),
            // Progress bar
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('積立進捗', style: TextStyle(fontSize: 11, color: AppColors.textMute)),
              Text('${_elapsed.clamp(0, 99999)}ヶ月 / ${_targetYears * 12}ヶ月 (${(_progress * 100).toStringAsFixed(1)}%)',
                  style: const TextStyle(fontSize: 11, color: AppColors.textMute)),
            ]),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _progress,
                minHeight: 10,
                backgroundColor: Colors.white.withValues(alpha: 0.06),
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.blue),
              ),
            ),
          ]),
        ),

        // Chart
        buildPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('📈 理想 vs 現実', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFFE2E8F0))),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _legend('理想', AppColors.blue),
            const SizedBox(width: 16),
            _legend('現実', AppColors.green),
          ]),
          const SizedBox(height: 12),
          SizedBox(height: 230, child: _buildChart(idealSim, realSim, elY)),
        ])),
      ]),
    );
  }

  Widget _buildChart(SimResult idealSim, SimResult realSim, int elY) {
    final idealSpots = idealSim.rows.map((r) => FlSpot(r.year.toDouble(), (_showTax ? r.afterTax : r.total).toDouble())).toList();
    final realSpots  = realSim.rows.map((r) => FlSpot(r.year.toDouble(), (_showTax ? r.afterTax : r.total).toDouble())).toList();
    final allVals = [...idealSpots, ...realSpots].map((s) => s.y).toList();
    final maxY = allVals.isEmpty ? 10000000.0 : allVals.reduce((a, b) => a > b ? a : b) * 1.1;

    return LineChart(LineChartData(
      minX: 1, maxX: _targetYears.toDouble(), minY: 0, maxY: maxY,
      gridData: FlGridData(
        show: true,
        getDrawingHorizontalLine: (_) => FlLine(color: Colors.white.withValues(alpha: 0.07), strokeWidth: 1),
        getDrawingVerticalLine: (_) => FlLine(color: Colors.white.withValues(alpha: 0.07), strokeWidth: 1),
      ),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28,
            getTitlesWidget: (v, _) => Text('${v.toInt()}年', style: const TextStyle(color: AppColors.textMute, fontSize: 11)))),
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 56,
            getTitlesWidget: (v, _) => Text(fmtMan(v), style: const TextStyle(color: AppColors.textMute, fontSize: 10)))),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      extraLinesData: elY > 0 ? ExtraLinesData(verticalLines: [
        VerticalLine(x: elY.toDouble(), color: AppColors.gold.withValues(alpha: 0.8),
            strokeWidth: 1.5, dashArray: [4, 3],
            label: VerticalLineLabel(show: true, alignment: Alignment.topRight,
                labelResolver: (_) => '現在',
                style: const TextStyle(color: AppColors.gold, fontSize: 11))),
      ]) : null,
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (_) => const Color(0xF704081A),
          getTooltipItems: (spots) => spots.map((s) => LineTooltipItem(
            fmtYen(s.y.round()), TextStyle(color: s.bar.color ?? AppColors.blue, fontWeight: FontWeight.w800, fontSize: 12),
          )).toList(),
        ),
      ),
      lineBarsData: [
        LineChartBarData(spots: idealSpots, color: AppColors.blue, barWidth: 2, isCurved: true, curveSmoothness: 0.3, dotData: const FlDotData(show: false)),
        LineChartBarData(spots: realSpots,  color: AppColors.green, barWidth: 2.5, isCurved: true, curveSmoothness: 0.3, dotData: const FlDotData(show: false)),
      ],
    ));
  }

  Widget _legend(String label, Color color) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 18, height: 3, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 5),
      Text(label, style: TextStyle(fontSize: 13, color: color, fontWeight: FontWeight.w700)),
    ]);
  }

  InputDecoration _dropDeco() => InputDecoration(
    filled: true,
    fillColor: Colors.white.withValues(alpha: 0.1),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: const BorderSide(color: AppColors.blue)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    isDense: true,
  );
}
