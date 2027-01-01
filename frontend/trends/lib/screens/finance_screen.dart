import 'package:flutter/material.dart';

import '../services/api_service.dart';

class _Quote {
  final String symbol;
  final String kind;
  final double? price;
  final double? change;
  final double? changePercent;
  const _Quote(this.symbol, this.kind, this.price, this.change, this.changePercent);
}

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  final _stockCtrl = TextEditingController(text: 'AAPL,GOOGL,MSFT');
  final _cryptoCtrl = TextEditingController(text: 'BTC,ETH,ADA');
  List<_Quote> _quotes = [];
  bool _loading = false;
  DateTime? _updatedAt;

  static const _presets = {
    'Tech': ('AAPL,MSFT,NVDA,GOOGL,TSLA', 'BTC,ETH,SOL'),
    'Crypto': ('', 'BTC,ETH,BNB,SOL,XRP,DOGE'),
    'Indices': ('SPY,QQQ,DIA', ''),
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _stockCtrl.dispose();
    _cryptoCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final stocks = _stockCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    final cryptos = _cryptoCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

    final stockResults = await Future.wait(stocks.map(ApiService.fetchStock));
    final cryptoResults = await Future.wait(cryptos.map(ApiService.fetchCrypto));

    if (!mounted) return;
    setState(() {
      _quotes = [
        for (var i = 0; i < stocks.length; i++)
          if (stockResults[i] != null)
            _Quote(stocks[i], 'Stock', stockResults[i]!['price']?.toDouble(),
                stockResults[i]!['change']?.toDouble(), stockResults[i]!['changePercent']?.toDouble()),
        for (var i = 0; i < cryptos.length; i++)
          if (cryptoResults[i] != null)
            _Quote(cryptoResults[i]!['symbol'] as String? ?? cryptos[i].toUpperCase(), 'Crypto',
                cryptoResults[i]!['price']?.toDouble(), cryptoResults[i]!['change']?.toDouble(),
                cryptoResults[i]!['changePercent']?.toDouble()),
      ];
      _updatedAt = DateTime.now();
      _loading = false;
    });
  }

  void _applyPreset(String name) {
    final p = _presets[name]!;
    _stockCtrl.text = p.$1;
    _cryptoCtrl.text = p.$2;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Markets')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Wrap(
              spacing: 8,
              children: _presets.keys
                  .map((k) => ActionChip(label: Text(k), onPressed: () => _applyPreset(k)))
                  .toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _stockCtrl,
              decoration: const InputDecoration(
                labelText: 'Stocks (comma-separated)',
                border: OutlineInputBorder(),
                isDense: true,
                prefixIcon: Icon(Icons.show_chart),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _cryptoCtrl,
              decoration: const InputDecoration(
                labelText: 'Crypto (comma-separated)',
                border: OutlineInputBorder(),
                isDense: true,
                prefixIcon: Icon(Icons.currency_bitcoin),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _loading ? null : _load,
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(_loading ? 'Loading…' : 'Refresh'),
            ),
            if (_updatedAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(
                  'Updated ${_updatedAt!.hour.toString().padLeft(2, '0')}:${_updatedAt!.minute.toString().padLeft(2, '0')}:${_updatedAt!.second.toString().padLeft(2, '0')}',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ),
            const SizedBox(height: 12),
            if (_loading && _quotes.isEmpty)
              const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_quotes.isEmpty && !_loading)
              const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: Text('No data — check symbols and API keys.')),
              )
            else
              ..._quotes.map(_buildQuoteCard),
          ],
        ),
      ),
    );
  }

  Widget _buildQuoteCard(_Quote q) {
    final pct = q.changePercent;
    final up = (pct ?? 0) >= 0;
    final color = up ? Colors.green.shade700 : Colors.red.shade700;
    final priceText = q.price == null
        ? '—'
        : '\$${q.price!.toStringAsFixed(q.price! < 1 ? 4 : 2)}';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.12),
              child: Text(
                q.symbol.isNotEmpty ? q.symbol[0] : '?',
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(q.symbol, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(q.kind, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(priceText, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(up ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                          size: 16, color: color),
                      Text(
                        '${up ? '+' : ''}${(pct ?? 0).toStringAsFixed(2)}%',
                        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
