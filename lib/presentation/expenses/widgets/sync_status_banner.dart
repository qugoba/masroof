import 'package:flutter/material.dart';

/// Tells the user that some changes exist only on this device.
class SyncStatusBanner extends StatelessWidget {
  const SyncStatusBanner({
    super.key,
    required this.pendingSync,
    required this.isOffline,
  });

  final int pendingSync;
  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final changes =
        '$pendingSync ${pendingSync == 1 ? 'change' : 'changes'} waiting to sync';
    final text = isOffline ? 'Offline · $changes' : changes;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isOffline ? scheme.errorContainer : scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(isOffline ? Icons.cloud_off : Icons.cloud_upload),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
