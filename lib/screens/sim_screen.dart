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

class SimScreen extends StatefulWidget {
  const SimScreen({super.key});

  @override
  State<SimScreen> createState() => _SimScreenState();
}

class _SimScreenState extends State<SimScreen> {
  int _monthly = 10000;
  String _custom = '';
  int _years = 30;
  double _rate = 7.0;
  bool _stopAtLimit = true;
  int _startAsset = 0;
  bool _showTax = true;

  int get _eff => _custom.isNotEmpty ? (int.tryParse(_custom) ?? _monthly) : _monthly;

  List<_ScenData> get _scenes => [
    _ScenData(label: '悲観 ${(_rate - 3).clamp(1, 15).toStringAsFixed(1)}%', rate: (_rate - 3).clamp(1, 15), color: AppColors.red),
    _ScenData(label: '標準 ${_rate.toStringAsFixed(1)}%', rate: _rate, color: AppColors.blue),
    _ScenData(label: '楽観 ${(_rate + 3).toStringAsFixed(1)}%', rate: _rate + 3, color: AppColors.green),
  ];

  SimResult _sim(double r) => calcSim(monthly: _eff, years: _years, rate: r, stopAtLimit: _stopAtLimit, startAsset: _startAsset);

  @override
  Widget build(BuildContext context) {
    final scenes = _scenes;
    final sims = scenes.map((s) => _sim(s.rate)).toList();
    final main = sims[1];
    final last = main.rows.isNotEmpty ? main.rows.last : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 60),
      child: Column(
        children: [
          // Monthly panel
          buildPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionHead('💰 毎月の積立額'),
            Wrap(spacing: 6, runSpacing: 6, children: monthlyPresets.map((m) => buildChipBtn(
              label: fmtShort(m),
              active: _monthly == m && _custom.isEmpty,
              color: AppColors.green,
              onTap: () => setState(() { _monthly = m; _custom = ''; }),
            )).toList()),
            const SizedBox(height: 10),
            Row(children: [
              const Text('カスタム ', style: TextStyle(fontSize: 13, color: AppColors.textSub, fontWeight: FontWeight.w600)),
              SizedBox(width: 140, child: buildNumField(hint: '例: 25000', value: _custom, onChanged: (v) => setState(() => _custom = v))),
              const SizedBox(width: 6),
              const Text('円/月', style: TextStyle(fontSize: 12, color: AppColors.textSub)),
            ]),
          ])),

          // Settings panel
          buildPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionHead('⚙️ 設定'),
            const Text('積立期間', style: TextStyle(fontSize: 13, color: AppColors.textSub, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Row(children: yearOptions.map((y) => Expanded(child: Padding(
              padding: const EdgeInsets.only(right: 6),
              child: buildChipBtn(label: '$y年', active: _years == y, color: AppColors.purple,
                  onTap: () => setState(() => _years = y)),
            ))).toList()),
            const SizedBox(height: 14),
            SliderRow(label: '📈 想定利回り（年利）', value: _rate, min: 1, max: 15, step: 0.5,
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
            Wrap(runSpacing: 10, spacing: 16, children: [
              ToggleRow(
                value: _stopAtLimit,
                label: '600万で積立終了',
                statusText: _stopAtLimit ? '✓ 全額非課税' : '✗ 超過分に課税',
                statusColor: _stopAtLimit ? AppColors.green : AppColors.red,
                onChanged: (v) => setState(() => _stopAtLimit = v),
              ),
              Row(children: [
                AppToggle(value: _showTax, color: AppColors.gold, onChanged: (v) => setState(() => _showTax = v)),
                const SizedBox(width: 8),
                const Text('税引後表示', style: TextStyle(fontSize: 13, color: AppColors.textPrim, fontWeight: FontWeight.w600)),
              ]),
            ]),
          ])),

          // Results summary
          _resultPanel(last, main),

          // Tax info
          _taxPanel(),

          // Scenario chart
          _scenarioChart(scenes, sims, last),
        ],
      ),
    );
  }

  Widget _resultPanel(SimRow? last, SimResult main) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.blue.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.blue.withValues(alpha: 0.3)),
        boxShadow: [BoxShadow(color: AppColors.blue.withValues(alpha: 0.08), blurRadius: 30)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('月${fmtYen(_eff)} × $_years年 ｜ 年利${_rate.toStringAsFixed(1)}% ${_showTax ? "（税引後）" : "（税引前）"}',
            style: const TextStyle(fontSize: 12, color: AppColors.textSub, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: StatCard(label: '資産総額（税前）', value: last != null ? fmtYen(last.total) : '—', color: AppColors.textPrim, glow: true)),
          const SizedBox(width: 8),
          Expanded(child: StatCard(label: _showTax ? '税引後資産' : '税引前資産',
              value: last != null ? fmtYen(_showTax ? last.afterTax : last.total) : '—', color: AppColors.green, glow: true)),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: StatCard(label: '投資元本', value: last != null ? fmtYen(last.invested) : '—', color: AppColors.textSub)),
          const SizedBox(width: 8),
          Expanded(child: StatCard(
            label: '運用益（税前）',
            value: last != null ? fmtYen(last.gain) : '—',
            color: AppColors.blue,
            sub: last != null && last.invested > 0 ? '+${((last.total / last.invested - 1) * 100).toStringAsFixed(1)}%' : null,
          )),
          const SizedBox(width: 8),
          Expanded(child: StatCard(
            label: '推定税額',
            value: last != null ? fmtYen(last.tax) : '—',
            color: last != null && last.tax > 0 ? AppColors.red : AppColors.green,
            sub: last != null && last.tax > 0 ? '課税口座分' : '全額非課税',
          )),
        ]),
        if (_stopAtLimit && main.limitMonth != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.25)),
            ),
            child: Text(
              '✦ ${main.limitMonth! ~/ 12}年${main.limitMonth! % 12}ヶ月目に600万達成 → 以降は非課税で運用継続',
              style: const TextStyle(fontSize: 12, color: AppColors.gold),
            ),
          ),
        ],
        if (!_stopAtLimit && last != null && last.tax > 0) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.red.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.red.withValues(alpha: 0.2)),
            ),
            child: const Text('⚠ 600万超過分は特定口座（課税口座）で運用。売却時に約20.315%課税されます',
                style: TextStyle(fontSize: 12, color: AppColors.red)),
          ),
        ],
      ]),
    );
  }

  Widget _taxPanel() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.red.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.red.withValues(alpha: 0.25)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('💸 課税のしくみ', style: TextStyle(fontSize: 13, color: AppColors.red, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        RichText(text: const TextSpan(style: TextStyle(fontSize: 12, color: AppColors.textSub, height: 1.8), children: [
          TextSpan(text: 'NISA枠（600万まで）', style: TextStyle(color: AppColors.green, fontWeight: FontWeight.w700)),
          TextSpan(text: '：売却益・配当すべて'),
          TextSpan(text: '非課税', style: TextStyle(color: AppColors.green, fontWeight: FontWeight.w700)),
          TextSpan(text: '\nNISA枠超過分'),
          TextSpan(text: '：特定口座で運用。売却時に'),
          TextSpan(text: '約20.315%', style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w700)),
          TextSpan(text: '課税\n'),
          TextSpan(text: '※ 本シミュレーターでは超過分の運用益にのみ課税計算しています', style: TextStyle(color: AppColors.textMute)),
        ])),
      ]),
    );
  }

  Widget _scenarioChart(List<_ScenData> scenes, List<SimResult> sims, SimRow? last) {
    final spots = List.generate(scenes.length, (si) {
      return sims[si].rows.map((r) => FlSpot(r.year.toDouble(), (_showTax ? r.afterTax : r.total).toDouble())).toList();
    });
    final principalSpots = sims[1].rows.map((r) => FlSpot(r.year.toDouble(), r.invested.toDouble())).toList();
    final allVals = sims.expand((s) => s.rows.map((r) => (_showTax ? r.afterTax : r.total).toDouble())).toList();
    final maxY = allVals.isEmpty ? 10000000.0 : allVals.reduce((a, b) => a > b ? a : b) * 1.05;

    return buildPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHead('📊 シナリオ比較'),
      Wrap(spacing: 12, runSpacing: 6, children: [
        ...scenes.asMap().entries.map((e) {
          final sr = sims[e.key].rows.isNotEmpty ? sims[e.key].rows.last : null;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: e.value.color.withValues(alpha: 0.25)),
            ),
            child: Column(children: [
              Text(e.value.label, style: TextStyle(fontSize: 11, color: e.value.color, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(sr != null ? fmtYen(_showTax ? sr.afterTax : sr.total) : '—',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppColors.textPrim)),
            ]),
          );
        }),
      ]),
      const SizedBox(height: 12),
      // Legend
      Wrap(spacing: 16, runSpacing: 4, children: [
        ...scenes.map((s) => Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 18, height: 3, color: s.color),
          const SizedBox(width: 4),
          Text(s.label, style: TextStyle(fontSize: 12, color: s.color, fontWeight: FontWeight.w600)),
        ])),
        Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 18, height: 2, color: AppColors.textMute),
          const SizedBox(width: 4),
          const Text('元本', style: TextStyle(fontSize: 12, color: AppColors.textMute, fontWeight: FontWeight.w600)),
        ]),
      ]),
      const SizedBox(height: 12),
      SizedBox(
        height: 240,
        child: LineChart(LineChartData(
          minX: 1, maxX: _years.toDouble(), minY: 0, maxY: maxY,
          gridData: FlGridData(
            show: true,
            getDrawingHorizontalLine: (_) => FlLine(color: Colors.white.withValues(alpha: 0.07), strokeWidth: 1),
            getDrawingVerticalLine: (_) => FlLine(color: Colors.white.withValues(alpha: 0.07), strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true, reservedSize: 28,
              getTitlesWidget: (v, _) => Text('${v.toInt()}年', style: const TextStyle(color: AppColors.textMute, fontSize: 11)),
            )),
            leftTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true, reservedSize: 56,
              getTitlesWidget: (v, _) => Text(fmtMan(v), style: const TextStyle(color: AppColors.textMute, fontSize: 10)),
            )),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          extraLinesData: _stopAtLimit ? ExtraLinesData(horizontalLines: [
            HorizontalLine(y: nisaLimit.toDouble(), color: AppColors.red.withValues(alpha: 0.6),
                strokeWidth: 1, dashArray: [5, 3],
                label: HorizontalLineLabel(show: true, alignment: Alignment.topRight,
                    labelResolver: (_) => '600万',
                    style: const TextStyle(color: AppColors.red, fontSize: 10))),
          ]) : null,
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => const Color(0xF704081A),
              getTooltipItems: (spots) => spots.map((s) => LineTooltipItem(
                fmtYen(s.y.round()),
                TextStyle(color: s.bar.color ?? AppColors.blue, fontWeight: FontWeight.w800, fontSize: 12),
              )).toList(),
            ),
          ),
          lineBarsData: [
            ...List.generate(scenes.length, (i) => LineChartBarData(
              spots: spots[i],
              color: scenes[i].color,
              barWidth: 2.5,
              dotData: const FlDotData(show: false),
              isCurved: true,
              curveSmoothness: 0.3,
            )),
            LineChartBarData(
              spots: principalSpots,
              color: AppColors.textDim,
              barWidth: 1.5,
              dotData: const FlDotData(show: false),
              dashArray: [4, 3],
              isCurved: false,
            ),
          ],
        )),
      ),
    ]));
  }
}

class _ScenData {
  final String label;
  final double rate;
  final Color color;
  const _ScenData({required this.label, required this.rate, required this.color});
}

