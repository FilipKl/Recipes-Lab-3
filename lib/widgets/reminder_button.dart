import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/notification_service.dart';

class ReminderButton extends StatelessWidget {
  const ReminderButton({super.key});

  @override
  Widget build(BuildContext context) {
    final enabled = context.watch<NotificationService>().enabled;
    return IconButton(
      tooltip: 'Дневен потсетник',
      icon: Icon(
        enabled
            ? Icons.notifications_active_rounded
            : Icons.notifications_none_rounded,
      ),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        useSafeArea: true,
        backgroundColor: const Color(0xfffaf8f2),
        builder: (_) => const _ReminderSheet(),
      ),
    );
  }
}

class _ReminderSheet extends StatefulWidget {
  const _ReminderSheet();

  @override
  State<_ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<_ReminderSheet> {
  bool busy = false;
  String? feedback;
  late final AppLifecycleListener listener;

  @override
  void initState() {
    super.initState();
    final service = context.read<NotificationService>();
    listener = AppLifecycleListener(onResume: service.refresh);
    service.refresh();
  }

  @override
  void dispose() {
    listener.dispose();
    super.dispose();
  }

  Future<void> run(Future<void> Function() action, [String? success]) async {
    setState(() {
      busy = true;
      feedback = null;
    });
    try {
      await action();
      feedback = success;
    } catch (_) {
      feedback = 'Не успеа. Проверете ги дозволите и обидете се повторно.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<NotificationService>();
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Дневен потсетник',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              'Откријте нов рецепт секој ден. Допрете го известувањето за да ги видите состојките и подготовката.',
              style: TextStyle(fontSize: 16, height: 1.4),
            ),
            const SizedBox(height: 18),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile(
                secondary: const Icon(Icons.schedule_rounded),
                title: const Text(
                  'Секој ден во 12:00',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                value: service.enabled,
                onChanged: busy
                    ? null
                    : (value) => run(() => service.setEnabled(value)),
              ),
            ),
            if (service.denied) ...[
              const SizedBox(height: 12),
              const Text('Дозволете известувања во поставките на телефонот.'),
              TextButton(
                onPressed: service.openSettings,
                child: const Text('Отвори поставки'),
              ),
            ],
            if (service.enabled) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: busy
                    ? null
                    : () => run(
                        service.preview,
                        'Пробното известување е испратено.',
                      ),
                icon: const Icon(Icons.notifications_outlined),
                label: const Text('Пробно известување'),
              ),
            ],
            if (feedback != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(feedback!),
              ),
          ],
        ),
      ),
    );
  }
}
