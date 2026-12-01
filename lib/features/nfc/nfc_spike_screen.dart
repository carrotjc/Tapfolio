import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nfc_manager/nfc_manager.dart';

import 'nfc_service.dart';

/// Temporary debugging screen for Step 1.
///
/// It proves that the phone can detect a tag and read its NDEF message.
/// This screen will be replaced by the real scan flow in Step 3.
class NfcSpikeScreen extends StatefulWidget {
  const NfcSpikeScreen({super.key});

  @override
  State<NfcSpikeScreen> createState() => _NfcSpikeScreenState();
}

class _NfcSpikeScreenState extends State<NfcSpikeScreen> {
  final NfcService _nfc = NfcService();

  NfcAvailability? _availability;
  TagSummary? _summary;
  String _status = 'Checking NFC...';
  String? _error;
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void dispose() {
    unawaited(_stopQuietly());
    super.dispose();
  }

  Future<void> _prepare() async {
    setState(() {
      _status = 'Checking NFC...';
      _error = null;
      _summary = null;
    });

    try {
      final availability = await _nfc.checkAvailability();
      if (!mounted) return;

      setState(() => _availability = availability);

      if (availability == NfcAvailability.enabled) {
        await _startScanning();
      } else if (availability == NfcAvailability.disabled) {
        setState(() {
          _status =
              'NFC is turned off. Turn it on in Android Settings, '
              'then tap Check again.';
        });
      } else {
        setState(() => _status = 'This phone does not support NFC.');
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status = 'Could not check NFC.';
        _error = error.toString();
      });
    }
  }

  Future<void> _startScanning() async {
    if (_isScanning) return;

    setState(() {
      _isScanning = true;
      _error = null;
      _summary = null;
      _status = 'Hold the top of your phone against a tag.';
    });

    try {
      await _nfc.startSession(
        onTag: (tag) async {
          if (!mounted) return;
          setState(() => _status = 'Tag detected. Reading...');

          final summary = await NfcService.describe(tag);
          if (!mounted) return;

          setState(() {
            _summary = summary;
            _status = 'Tag read. You can tap another tag.';
          });
        },
        onError: (error) {
          if (!mounted) return;
          setState(() {
            _error = error.toString();
            _status = 'Could not read the tag.';
          });
        },
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isScanning = false;
        _error = error.toString();
        _status = 'Could not start the NFC session.';
      });
    }
  }

  Future<void> _stopScanning() async {
    await _stopQuietly();
    if (!mounted) return;
    setState(() {
      _isScanning = false;
      _status = 'Scanning stopped.';
    });
  }

  Future<void> _stopQuietly() async {
    try {
      await _nfc.stopSession();
    } catch (_) {
      // No session was running; nothing to stop.
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('NFC spike'),
        actions: [
          IconButton(
            tooltip: 'Check again',
            onPressed: _prepare,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: Icon(
                _isScanning ? Icons.nfc : Icons.nfc_outlined,
                color: theme.colorScheme.primary,
              ),
              title: Text(_status),
              subtitle: Text(_availabilityLabel(_availability)),
              trailing: _isScanning
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _isScanning ? null : _startScanning,
                  icon: const Icon(Icons.play_arrow),
                  label: Text(_isScanning ? 'Scanning...' : 'Start scanning'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isScanning ? _stopScanning : null,
                  icon: const Icon(Icons.stop),
                  label: const Text('Stop'),
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            _ErrorCard(message: _error!),
          ],
          if (_summary != null) ...[
            const SizedBox(height: 16),
            _SummaryCard(summary: _summary!),
          ],
        ],
      ),
    );
  }

  String _availabilityLabel(NfcAvailability? availability) {
    return switch (availability) {
      NfcAvailability.enabled => 'NFC is available and enabled.',
      NfcAvailability.disabled => 'NFC is supported but turned off.',
      NfcAvailability.unsupported => 'NFC is not supported on this phone.',
      null => 'Checking...',
    };
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});

  final TagSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tag details', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            _DetailRow(label: 'UID', value: summary.uid),
            _DetailRow(
              label: 'NDEF',
              value: summary.isNdef
                  ? 'Yes'
                  : summary.isNdefFormatable
                  ? 'Blank (formatable)'
                  : 'No',
            ),
            if (summary.isNdef) ...[
              _DetailRow(
                label: 'Writable',
                value: summary.isWritable ? 'Yes' : 'No (read-only)',
              ),
              _DetailRow(
                label: 'Max message',
                value: '${summary.maxSize ?? '?'} bytes',
              ),
            ],
            if (summary.technologies.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Technologies', style: theme.textTheme.labelLarge),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final technology in summary.technologies)
                    Chip(
                      label: Text(technology.split('.').last),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
            if (summary.note != null) ...[
              const SizedBox(height: 12),
              Text(summary.note!, style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: 16),
            Text(
              summary.records.isEmpty
                  ? 'No NDEF records'
                  : 'NDEF records (${summary.records.length})',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < summary.records.length; i++)
              _RecordCard(index: i, record: summary.records[i]),
          ],
        ),
      ),
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.index, required this.record});

  final int index;
  final RecordSummary record;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Record ${index + 1}: ${record.type}',
            style: theme.textTheme.labelLarge,
          ),
          const SizedBox(height: 6),
          _DetailRow(label: 'Format', value: record.typeNameFormat),
          _DetailRow(label: 'Payload', value: '${record.payloadLength} bytes'),
          if (record.decoded != null)
            _DetailRow(label: 'Decoded', value: record.decoded!),
          const SizedBox(height: 4),
          Text('Hex', style: theme.textTheme.labelSmall),
          SelectableText(
            record.hexPreview.isEmpty ? '(empty)' : record.hexPreview,
            style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(label, style: Theme.of(context).textTheme.labelMedium),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline,
              color: theme.colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SelectableText(
                message,
                style: TextStyle(color: theme.colorScheme.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
