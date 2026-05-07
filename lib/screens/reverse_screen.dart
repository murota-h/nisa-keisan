import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../constants.dart';
import '../logic/calc.dart';
import '../logic/formatter.dart';
import '../models/sim_result.dart';
import '../widgets/stat_card.dart';
import '../widgets/slider_row.dart';
import '../widgets/toggle_row.dart';
import '../widgets/section_head.dart';
import '../widgets/common.dart';

class ReverseScreen extends StatefulWidget {
  const ReverseScreen({super.key});

  @override
  State<ReverseScreen> createState() => _ReverseScreenState();
}

class _ReverseScreenState extends State<ReverseScreen> {
  int _target = 30000000;
  int _years = 30;
  double _rate = 7.0;
  int _startAsset = 0;
  bool _showTax = true;

  static const _presets = [
    _Preset('老後2000万', 20000000),
    _Preset('3000万', 30000000),
    _Preset('5000万', 50000000),
    _Preset('1億円', 100000000),
  ];

  late int _needed;
  late SimResult _sim;
  late SimRow? _last;

  void _recalc() {
    _needed = calcReverse(targetYen: _target, years: _years, rate: _rate, startAsset: _startAsset);
    _sim = calcSim(monthly: _needed, years: _years, rate: _rate, stopAtLimit: false, startAsset: _startAsset);
    _last = _sim.rows.isNotEmpty ? _sim.rows.last : null;
  }

  @override
  Widget build(BuildContext context) {
    _recalc();
    final overLimit = _needed > nisaMonthlyMax;
    final nisaMonths = _needed > 0 ? (nisaLimit / _needed).ceil() : 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 60),
      child: Column(children: [
        // Target panel
        buildPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHead('🎯 目標金額'),
          Wrap(spacing: 6, runSpacing: 6, children: _presets.map((p) => buildChipBtn(
            label: p.label, active: _target == p.value, color: AppColors.pink,
            onTap: () => setState(() => _target = p.value),
          )).toList()),
          const SizedBox(height: 12),
          SliderRow(
            label: '目標額',
            value: _target.toDouble(),
            min: 5000000, max: 200000000, step: 1000000,
            color: AppColors.pink,
            onChanged: (v) => setState(() => _target = v.round()),
            formatter: (v) => fmtYen(v.round()),
          ),
        ])),

        // Settings panel
        buildPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('積立期間', style: TextStyle(fontSize: 13, color: AppColors.textSub, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(children: yearOptions.map((y) => Expanded(child: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: buildChipBtn(label: '$y年', active: _years == y, color: AppColors.purple,
                onTap: () => setState(() => _years = y)),
          ))).toList()),
          const SizedBox(height: 14),
          SliderRow(label: '📈 想定利回り', value: _rate, min: 1, max: 15, step: 0.5,
              color: AppColors.blue, onChanged: (v) => setState(() => _rate = v),
              formatter: (v) => '${v.toStringAsFixed(1)}%'),
          Row(children: [
            const Text('🏦 現在の保有資産 ', style: TextStyle(fontSize: 13, color: AppColors.textSub, fontWeight: FontWeight.w600)),
            SizedBox(width: 130, child: buildNumField(hint: '0', value: _startAsset == 0 ? '' : '$_startAsset',
                onChanged: (v) => setState(() => _startAsset = int.tryParse(v) ?? 0))),
            const SizedBox(width: 6),
            const Text('円', style: TextStyle(fontSize: 12, color: AppColors.textSub)),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            AppToggle(value: _showTax, color: AppColors.gold, onChanged: (v) => setState(() => _showTax = v)),
            const SizedBox(width: 8),
            const Text('税引後で表示', style: TextStyle(fontSize: 13, color: AppColors.textPrim, fontWeight: FontWeight.w600)),
          ]),
        ])),

        // Result panel
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.pink.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.pink.withValues(alpha: 0.3)),
            boxShadow: [BoxShadow(color: AppColors.pink.withValues(alpha: 0.08), blurRadius: 40)],
          ),
          child: Column(children: [
            Text('${fmtYen(_target)} を $_years年で達成するには',
                style: const TextStyle(fontSize: 12, color: AppColors.textMute)),
            const SizedBox(height: 8),
            Text(fmtYen(_needed),
                style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: AppColors.pink, height: 1)),
            const Text('/ 月 が必要', style: TextStyle(fontSize: 14, color: AppColors.textSub)),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: StatCard(label: '総投資額', value: _last != null ? fmtYen(_last!.invested) : '—', color: AppColors.textSub)),
              const SizedBox(width: 8),
              Expanded(child: StatCard(label: _showTax ? '税引後資産' : '最終資産',
                  value: _last != null ? fmtYen(_showTax ? _last!.afterTax : _last!.total) : '—',
                  color: AppColors.green, glow: true)),
              const SizedBox(width: 8),
              Expanded(child: StatCard(label: '推定税額', value: _last != null ? fmtYen(_last!.tax) : '—',
                  color: AppColors.red, sub: '課税口座分')),
            ]),
            if (overLimit) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: AppColors.gold.withValues(alpha: 0.2)),
                ),
                child: Text('⚠ 月${fmtYen(_needed)}はNISA月上限(10万円)超。課税口座との併用が必要です',
                    style: const TextStyle(fontSize: 11, color: AppColors.gold)),
              ),
            ] else if (nisaMonths > 0) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.blue.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: AppColors.blue.withValues(alpha: 0.2)),
                ),
                child: Text('ℹ NISA600万枠は約${nisaMonths ~/ 12}年${nisaMonths % 12}ヶ月で使い切り見込み',
                    style: const TextStyle(fontSize: 11, color: AppColors.blue)),
              ),
            ],
          ]),
        ),

        // Area chart
        buildPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('📈 達成シミュレーション', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSub)),
          const SizedBox(height: 10),
          SizedBox(height: 220, child: _buildAreaChart()),
        ])),

        // Sensitivity table
        buildPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHead('📋 期間×利回り 必要積立額（月）'),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: _buildTable()),
        ])),
      ]),
    );
  }

  Widget _buildAreaChart() {
    final chartData = _sim.rows.map((r) => FlSpot(r.year.toDouble(), (_showTax ? r.afterTax : r.total).toDouble())).toList();
    final principalData = _sim.rows.map((r) => FlSpot(r.year.toDouble(), r.invested.toDouble())).toList();
    final maxY = chartData.isEmpty ? _target.toDouble() * 1.1 : chartData.map((s) => s.y).reduce((a, b) => a > b ? a : b) * 1.1;

    return LineChart(LineChartData(
      minX: 1, maxX: _years.toDouble(), minY: 0, maxY: maxY,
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
      extraLinesData: ExtraLinesData(horizontalLines: [
        HorizontalLine(y: _target.toDouble(), color: AppColors.pink.withValues(alpha: 0.8),
            strokeWidth: 1.5, dashArray: [5, 3],
            label: HorizontalLineLabel(show: true, alignment: Alignment.topRight,
                labelResolver: (_) => '目標',
                style: const TextStyle(color: AppColors.pink, fontSize: 11))),
      ]),
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (_) => const Color(0xF704081A),
          getTooltipItems: (spots) => spots.map((s) => LineTooltipItem(
            fmtYen(s.y.round()), TextStyle(color: s.bar.color ?? AppColors.pink, fontWeight: FontWeight.w800, fontSize: 12),
          )).toList(),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: chartData,
          color: AppColors.pink,
          barWidth: 2.5,
          isCurved: true,
          curveSmoothness: 0.3,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [AppColors.pink.withValues(alpha: 0.25), AppColors.pink.withValues(alpha: 0.02)],
            ),
          ),
        ),
        LineChartBarData(
          spots: principalData,
          color: AppColors.textDim,
          barWidth: 1.5,
          isCurved: false,
          dotData: const FlDotData(show: false),
          dashArray: [3, 3],
        ),
      ],
    ));
  }

  Widget _buildTable() {
    const rates = [3, 5, 7, 10];
    const tableYears = [10, 20, 30, 40];
    return Table(
      border: TableBorder.all(color: Colors.white.withValues(alpha: 0.07)),
      defaultColumnWidth: const IntrinsicColumnWidth(),
      children: [
        TableRow(children: [
          _th('年＼利回り'),
          ...rates.map((r) => _th('$r%', highlight: r == _rate.toInt())),
        ]),
        ...tableYears.map((y) => TableRow(children: [
          _td('$y年', rowActive: y == _years),
          ...rates.map((r) {
            final v = calcReverse(targetYen: _target, years: y, rate: r.toDouble(), startAsset: _startAsset);
            final active = y == _years && r == _rate.toInt();
            return _tdVal(fmtShort(v), active: active);
          }),
        ])),
      ],
    );
  }

  Widget _th(String t, {bool highlight = false}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    child: Text(t, textAlign: TextAlign.center,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
            color: highlight ? AppColors.blue : AppColors.textMute)),
  );

  Widget _td(String t, {bool rowActive = false}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    child: Text(t, textAlign: TextAlign.center,
        style: TextStyle(fontSize: 12, fontWeight: rowActive ? FontWeight.w700 : FontWeight.w400,
            color: rowActive ? AppColors.pink : AppColors.textSub)),
  );

  Widget _tdVal(String t, {bool active = false}) => Container(
    color: active ? AppColors.pink.withValues(alpha: 0.15) : Colors.transparent,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    child: Text(t, textAlign: TextAlign.center,
        style: TextStyle(fontSize: 12, fontWeight: active ? FontWeight.w800 : FontWeight.w500,
            color: active ? AppColors.textPrim : AppColors.textSub)),
  );
}

class _Preset {
  final String label;
  final int value;
  const _Preset(this.label, this.value);
}
