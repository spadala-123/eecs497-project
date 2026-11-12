
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../store.dart';
import '../services/subscription_service.dart';
import 'update_barrier_page.dart';

class BarrierDetailsPage extends StatefulWidget {
  const BarrierDetailsPage({
    super.key,
    required this.store,
    required this.barrier,
  });

  final BarrierStore store;
  final Barrier barrier;

  @override
  State<BarrierDetailsPage> createState() =>
      _BarrierDetailsPageState();
}

class _BarrierDetailsPageState
    extends State<BarrierDetailsPage> {
  final SubscriptionService subscriptionService =
      SubscriptionService();

  bool isResolving = false;
  bool isChangingSubscription = false;

  late final Stream<bool> subscriptionStream;

  @override
  void initState() {
    super.initState();

    final id = widget.barrier.id;

    subscriptionStream = id == null
        ? Stream<bool>.value(false)
        : subscriptionService.isSubscribed(id);
  }

  Future<void> changeSubscription(bool subscribed) async {
    final id = widget.barrier.id;

    if (id == null || isChangingSubscription) return;

    setState(() {
      isChangingSubscription = true;
    });

    try {
      if (subscribed) {
        await subscriptionService.unsubscribe(id);
      } else {
        await subscriptionService.subscribe(id);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            subscribed
                ? 'Unsubscribed successfully.'
                : 'Subscribed successfully!',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Subscription failed: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isChangingSubscription = false;
        });
      }
    }
  }

  Future<void> resolveBarrier(Barrier barrier) async {
    if (isResolving || barrier.resolved) return;

    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must be signed in.'),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Mark as resolved?'),
        content: const Text(
          'Are you sure this accessibility barrier '
          'has been resolved?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      isResolving = true;
    });

    try {
      await widget.store.resolve(barrier);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Barrier marked as resolved.'),
        ),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to resolve barrier: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isResolving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final matching = widget.store.barriers.where(
          (barrier) => barrier.id == widget.barrier.id,
        );

        final barrier = matching.isNotEmpty
            ? matching.first
            : widget.barrier;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Barrier Info'),
          ),

          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                barrier.name,
                style: Theme.of(context)
                    .textTheme.headlineSmall,
              ),

              const SizedBox(height: 8),

              Text(
                barrier.category,
                style: Theme.of(context)
                    .textTheme.titleMedium,
              ),

              const SizedBox(height: 16),

              Text(barrier.description),

              const SizedBox(height: 16),

              Text(
                'Location: '
                '${barrier.location.latitude.toStringAsFixed(5)}, '
                '${barrier.location.longitude.toStringAsFixed(5)}',
              ),

              const SizedBox(height: 16),

              Align(
                alignment: Alignment.centerLeft,
                child: Chip(
                  label: Text(
                    barrier.resolved
                        ? 'Resolved'
                        : 'Active',
                  ),
                  backgroundColor: barrier.resolved
                      ? Colors.green.shade100
                      : Colors.orange.shade100,
                ),
              ),

              const SizedBox(height: 24),

              Text(
                'Subscribe to barrier updates',
                style: Theme.of(context)
                    .textTheme.titleMedium,
              ),

              const SizedBox(height: 12),

              StreamBuilder<bool>(
                stream: subscriptionStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Text(
                      'Unable to load subscription: '
                      '${snapshot.error}',
                      style: const TextStyle(
                        color: Colors.red,
                      ),
                    );
                  }

                  if (!snapshot.hasData) {
                    return const LinearProgressIndicator();
                  }

                  final subscribed = snapshot.data!;

                  return FilledButton.icon(
                    onPressed: isChangingSubscription ||
                            barrier.id == null ||
                            (barrier.resolved && !subscribed)
                        ? null
                        : () => changeSubscription(subscribed),
                    icon: Icon(
                      subscribed
                          ? Icons.notifications_off_outlined
                          : Icons.notifications_active_outlined,
                    ),
                    label: Text(
                      isChangingSubscription
                          ? 'Saving...'
                          : subscribed
                              ? 'Unsubscribe'
                              : 'Subscribe to updates',
                    ),
                  );
                },
              ),

              const SizedBox(height: 28),

              Text(
                'Latest Updates',
                style: Theme.of(context)
                    .textTheme.titleLarge,
              ),

              const SizedBox(height: 12),

              if (widget.store.updatesLoading)
                const LinearProgressIndicator(),

              if (widget.store.updatesErrorMessage != null)
                Text(
                  'Unable to load updates: '
                  '${widget.store.updatesErrorMessage}',
                  style: const TextStyle(
                    color: Colors.red,
                  ),
                ),

              if (!widget.store.updatesLoading &&
                  widget.store.updatesErrorMessage == null &&
                  barrier.updates.isEmpty)
                const Text('No updates yet.'),

              for (final update in barrier.updates)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(update),
                  ),
                ),

              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed: barrier.resolved
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => UpdateBarrierPage(
                              store: widget.store,
                              barrier: barrier,
                            ),
                          ),
                        );
                      },
                icon: const Icon(Icons.edit_note),
                label: const Text('Submit Update'),
              ),

              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: barrier.resolved || isResolving
                    ? null
                    : () => resolveBarrier(barrier),
                icon: const Icon(Icons.check_circle_outline),
                label: Text(
                  isResolving
                      ? 'Saving...'
                      : barrier.resolved
                          ? 'Resolved'
                          : 'Mark as Resolved',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
