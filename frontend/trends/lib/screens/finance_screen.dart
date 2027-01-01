import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/api_service.dart';

class _Quote {
  final String symbol;
  final double? price;
  final double? change;
  final double? changePercent;
  final bool isCrypto;
  const _Quote(this.symbol, this.price, this.change, this.changePercent, this.isCrypto);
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
    final stocks = _stockCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty);
    final cryptos = _cryptoCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty);

    final results = await Future.wait([
      ...stocks.map((s) => ApiService.fetchStock(s)),
      ...cryptos.map((s) => ApiService.fetchCrypto(s)),
    ]);

    if (!mounted) return;
    setState(() {
      _quotes = [
        for (var i = 0; i < stocks.length; i++)
          if (results[i] != null)
            _Quote(stocks.elementAt(i), results[i]!['price']?.toDouble(),
                results[i]!['change']?.toDouble(), results[i]!['changePercent']?.toDouble(), false),
        for (var i = 0; i < cryptos.length; i++)
          if (results[stocks.length + i] != null)
            _Quote(cryptos.elementAt(i).toUpperCase(), results[stocks.length + i]!['price']?.toDouble(),
                results[stocks.length + i]!['change']?.toDouble(),
                results[stocks.length + i]!['changePercent']?.toDouble(), true),
      ];
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Markets')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          TextField(
            controller: _stockCtrl,
            decoration: const InputDecoration(
              labelText: 'Stocks (comma-separated)',
              border: OutlineInputBorder(),
              isDense: true,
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
            ),
            textCapitalization: TextCapitalization.characters,
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh, size: 18),
            label: Text(_loading ? 'Loading…' : 'Refresh'),
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_quotes.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No data — check symbols and API keys.')),
            )
          else
            ..._quotes.map(_buildQuoteCard),
        ],
      ),
    );
  }

  Widget _buildQuoteCard(_Quote q) {
    final pct = q.changePercent;
    final up = (pct ?? 0) >= 0;
    final color = up ? Colors.green.shade700 : Colors.red.shade700;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(q.isCrypto ? '₿' : q.symbol[0], style: const TextStyle(fontSize: 14)),
        ),
        title: Text('${q.symbol}  ·  ${q.isCrypto ? 'Crypto' : 'Stock'}'),
        subtitle: Text('24h ${up ? '+' : ''}${(pct ?? 0).toStringAsFixed(2)}%'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('\$${q.price?.toStringAsFixed(q.price! < 1 ? 4 : 2) ?? '—'}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('${up ? '+' : ''}${q.change?.toStringAsFixed(2) ?? '—'}',
                style: TextStyle(color: color, fontSize: 12)),
          ],
        ),
        onLongPress: () => Clipboard.setData(ClipboardData(text: q.symbol)),
      ),
    );
  }
}
