import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api.dart';
import '../currency_repository.dart';
import '../state.dart';

class ConverterPage extends StatefulWidget {
  final SharedPreferences prefs;

  const ConverterPage({super.key, required this.prefs});

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  late final ConverterState _state;
  final _amountController = TextEditingController(text: '100');

  @override
  void initState() {
    super.initState();
    _state = ConverterState(
      CurrencyRepository(
        apiClient: ApiClient(),
        prefs: widget.prefs,
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Конвертер валют'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _state,
          builder: (context, _) {
            final isLoading = _state.status == ConverterStatus.loading;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    enabled: !isLoading,
                    decoration: const InputDecoration(
                      labelText: 'Сумма',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _state.fromCurrency,
                    decoration: const InputDecoration(
                      labelText: 'Из',
                      border: OutlineInputBorder(),
                    ),
                    items: ConverterState.currencies
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: isLoading
                        ? null
                        : (v) {
                            if (v != null) _state.setFromCurrency(v);
                          },
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: IconButton.filledTonal(
                      onPressed: isLoading ? null : _state.swapCurrencies,
                      icon: const Icon(Icons.swap_vert),
                      tooltip: 'Поменять валюты местами',
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _state.toCurrency,
                    decoration: const InputDecoration(
                      labelText: 'В',
                      border: OutlineInputBorder(),
                    ),
                    items: ConverterState.currencies
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: isLoading
                        ? null
                        : (v) {
                            if (v != null) _state.setToCurrency(v);
                          },
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: isLoading
                        ? null
                        : () => _state.convert(_amountController.text),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Конвертировать'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (isLoading)
                    const Center(child: CircularProgressIndicator()),
                  if (_state.status == ConverterStatus.error &&
                      _state.error != null)
                    _ErrorBox(message: _state.error!),
                  if (_state.status == ConverterStatus.success &&
                      _state.result != null)
                    _ResultCard(state: _state),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final String message;

  const _ErrorBox({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Text(
        message,
        style: TextStyle(color: Colors.red.shade900),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final ConverterState state;

  const _ResultCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final rate = state.targetRate;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Результат',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                if (state.isCached) const Chip(label: Text('кэш')),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${_formatMoney(state.result!)} ${state.toCurrency}',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            if (rate != null)
              Text(
                '1 ${state.fromCurrency} = '
                '${rate.toStringAsFixed(4)} ${state.toCurrency}',
              ),
            if (state.updatedAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Курс обновлён: ${_formatDate(state.updatedAt!)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatMoney(double value) {
    final fixed = value.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final buffer = StringBuffer();

    for (var i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(intPart[i]);
    }

    return '${buffer.toString()},${parts[1]}';
  }

  String _formatDate(DateTime date) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}.${two(date.month)}.${date.year} '
        '${two(date.hour)}:${two(date.minute)}';
  }
}