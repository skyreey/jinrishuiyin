import 'package:flutter/material.dart';
import '../services/period_service.dart';

class PeriodScreen extends StatefulWidget {
  const PeriodScreen({super.key});

  @override
  State<PeriodScreen> createState() => _PeriodScreenState();
}

class _PeriodScreenState extends State<PeriodScreen> {
  PeriodPrediction? _prediction;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prediction = await PeriodService.getPrediction();
    final isInPeriod = await PeriodService.isInPeriod();
    final remainingDays = await PeriodService.getRemainingPeriodDays();

    if (mounted) {
      setState(() {
        _prediction = prediction;
        _isLoading = false;
      });
    }
  }

  Future<void> _recordPeriodStart() async {
    await PeriodService.recordPeriodStart(DateTime.now());
    await _loadData();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('已记录经期开始'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('经期记录'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildPredictionCard(),
                  const SizedBox(height: 16),
                  _buildRecordButton(),
                  const SizedBox(height: 16),
                  _buildHistoryCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildPredictionCard() {
    if (_prediction == null) {
      return Card(
        color: Colors.grey[850],
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.calendar_today, color: Colors.pink, size: 48),
              const SizedBox(height: 16),
              const Text(
                '暂无预测数据',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                '记录经期开始后即可预测',
                style: TextStyle(color: Colors.grey[400]),
              ),
            ],
          ),
        ),
      );
    }

    final pred = _prediction!;
    return Card(
      color: Colors.grey[850],
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.favorite, color: Colors.pink, size: 48),
            const SizedBox(height: 16),
            Text(
              '下次经期',
              style: TextStyle(color: Colors.grey[400], fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              pred.nextPeriodStr,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${pred.daysUntilNext}天后',
              style: TextStyle(color: Colors.pink[300], fontSize: 16),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildInfoItem('周期', '${pred.cycleDays}天'),
                _buildInfoItem('排卵日', '${pred.ovulationDate.month}/${pred.ovulationDate.day}'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey[400], fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildRecordButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.pink,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: _recordPeriodStart,
        icon: const Icon(Icons.add),
        label: const Text(
          '记录经期开始',
          style: TextStyle(fontSize: 16, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildHistoryCard() {
    return FutureBuilder<List<DateTime>>(
      future: PeriodService.getPeriodHistory(),
      builder: (context, snapshot) {
        final history = snapshot.data ?? [];
        return Card(
          color: Colors.grey[850],
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '历史记录',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (history.isEmpty)
                  Text(
                    '暂无记录',
                    style: TextStyle(color: Colors.grey[400]),
                  )
                else
                  ...history.reversed.take(5).map((date) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.circle, color: Colors.pink, size: 8),
                            const SizedBox(width: 8),
                            Text(
                              '${date.year}/${date.month}/${date.day}',
                              style: TextStyle(color: Colors.grey[300]),
                            ),
                          ],
                        ),
                      )),
              ],
            ),
          ),
        );
      },
    );
  }
}
