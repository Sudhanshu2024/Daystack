import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../providers/providers.dart';
import '../../core/utils/stats_engine.dart';
import 'package:fl_chart/fl_chart.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;
  bool _isBannerAdLoaded = false;
  final String _bannerAdUnitId = "ca-app-pub-3940256099942544/6300978111"; // Test ID
  final String _interstitialAdUnitId = "ca-app-pub-3940256099942544/1033173712"; // Test ID

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
    _loadInterstitialAd();
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: _bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => setState(() => _isBannerAdLoaded = true),
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
        },
      ),
    )..load();
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _interstitialAd!.show(); // Show max once per day logic would wrap this
        },
        onAdFailedToLoad: (error) {},
      ),
    );
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final habits = ref.watch(habitsProvider);
    final completions = ref.watch(completionsProvider);
    final today = DateTime.now();

    final currentStreak = StatsEngine.calculateCurrentStreak(habits, completions, today);
    final bestStreak = StatsEngine.calculateBestStreak(habits, completions);

    return Scaffold(
      appBar: AppBar(title: const Text('Your Stats')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: _StatCard(title: 'Current Streak', value: '$currentStreak', icon: Icons.local_fire_department, color: Colors.orange)),
                const SizedBox(width: 16),
                Expanded(child: _StatCard(title: 'Best Streak', value: '$bestStreak', icon: Icons.star, color: Colors.amber)),
              ],
            ),
            const SizedBox(height: 32),
            Text('30-Day Heatmap', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildHeatmap(habits, completions, today, theme),
            const SizedBox(height: 32),
            Text('Life Score History', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: _bottomTitles)),
                  ),
                  barGroups: _buildMockChartData(theme),
                )
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _isBannerAdLoaded
          ? SizedBox(
              height: _bannerAd!.size.height.toDouble(),
              width: _bannerAd!.size.width.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _buildHeatmap(habits, completions, DateTime today, ThemeData theme) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(30, (index) {
        final date = today.subtract(Duration(days: 29 - index));
        final comp = StatsEngine.calculateDailyCompletion(date, habits, completions);
        final color = comp == 1.0 ? theme.colorScheme.primary :
                      comp > 0.0 ? theme.colorScheme.primary.withOpacity(0.5) :
                      theme.colorScheme.surfaceContainerHighest;
        return Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
        );
      }),
    );
  }

  static Widget _bottomTitles(double value, TitleMeta meta) {
    const style = TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12);
    String text = 'Week ${value.toInt() + 1}';
    return SideTitleWidget(axisSide: meta.axisSide, child: Text(text, style: style));
  }

  List<BarChartGroupData> _buildMockChartData(ThemeData theme) {
    return List.generate(4, (i) {
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(toY: 0.8, color: Colors.blue, width: 8),
          BarChartRodData(toY: 0.6, color: Colors.green, width: 8),
          BarChartRodData(toY: 0.9, color: Colors.orange, width: 8),
        ],
      );
    });
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 16),
          Text(value, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          Text(title, style: TextStyle(color: Colors.grey[600])),
        ],
      ),
    );
  }
}
