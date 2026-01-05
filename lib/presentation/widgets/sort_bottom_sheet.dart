import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/crypto_provider.dart';

class SortBottomSheet extends ConsumerWidget {
  const SortBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sortOption = ref.watch(sortOptionProvider);
    final sortDirection = ref.watch(sortDirectionProvider);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF252640),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sort By',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            ...SortOption.values.map((option) {
              final isSelected = sortOption == option;
              return RadioListTile<SortOption>(
                title: Text(
                  option.value,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                value: option,
                groupValue: sortOption,
                onChanged: (value) {
                  if (value != null) {
                    ref.read(sortOptionProvider.notifier).state = value;
                  }
                },
                selected: isSelected,
              );
            }),
            const SizedBox(height: 8),
            Divider(color: Colors.grey[800]),
            const SizedBox(height: 8),
            const Text(
              'Order',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            RadioListTile<SortDirection>(
              title: const Text(
                'Ascending',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              value: SortDirection.asc,
              groupValue: sortDirection,
              onChanged: (value) {
                if (value != null) {
                  ref.read(sortDirectionProvider.notifier).state = value;
                }
              },
            ),
            RadioListTile<SortDirection>(
              title: const Text(
                'Descending',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              value: SortDirection.desc,
              groupValue: sortDirection,
              onChanged: (value) {
                if (value != null) {
                  ref.read(sortDirectionProvider.notifier).state = value;
                }
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await ref.read(cryptoListProvider.notifier).sortBy(
                        sortOption,
                        sortDirection,
                      );
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                },
                child: const Text('Apply', style: TextStyle(fontSize: 14)),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
