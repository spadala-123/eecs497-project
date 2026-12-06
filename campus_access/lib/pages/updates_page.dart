import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UpdatesPage extends StatefulWidget {
  const UpdatesPage({super.key, this.barrierId});

  final String? barrierId;

  @override
  State<UpdatesPage> createState() => _UpdatesPageState();
}

class _UpdatesPageState extends State<UpdatesPage> {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  bool saving = false;

  DateTime? asDate(dynamic value) {
    return value is Timestamp ? value.toDate() : null;
  }

  Future<void> markRead(
    List<String> subscriptionIds, {
    Set<String> resolvedSubscriptionIds = const {},
  }) async {
    if (saving || subscriptionIds.isEmpty) return;

    setState(() => saving = true);

    try {
      for (var start = 0; start < subscriptionIds.length; start += 400) {
        final batch = db.batch();

        for (final id in subscriptionIds.skip(start).take(400)) {
          final updates = <String, dynamic>{
            'lastSeenAt': FieldValue.serverTimestamp(),
            if (resolvedSubscriptionIds.contains(id)) 'isActive': false,
          };

          batch.update(
            db.collection('barrier_subscriptions').doc(id),
            updates,
          );
        }

        await batch.commit();
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Updates marked as read.')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    final barrierId = widget.barrierId;
    final title = barrierId == null ? 'All Updates' : 'Barrier Updates';

    if (userId == null) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const Center(child: Text('You must be signed in.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db
            .collection('barrier_subscriptions')
            .where('userId', isEqualTo: userId)
            .snapshots(),
        builder: (context, subsSnapshot) {
          if (subsSnapshot.hasError) {
            return Center(
              child: Text('Subscription error: ${subsSnapshot.error}'),
            );
          }

          if (!subsSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final subscriptions = subsSnapshot.data!.docs.where((doc) {
            final data = doc.data();
            return data['isActive'] == true &&
                (barrierId == null || data['barrierId'] == barrierId);
          }).toList();

          if (subscriptions.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  barrierId == null
                      ? 'No subscribed barriers.\n'
                          'Follow barriers from the Map tab first.'
                      : 'You are no longer following this barrier.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final updates = db.collection('barrier_updates');

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: barrierId == null
                ? updates.snapshots()
                : updates.where('barrierId', isEqualTo: barrierId).snapshots(),
            builder: (context, updatesSnapshot) {
              if (updatesSnapshot.hasError) {
                return Center(
                  child: Text('Update history error: ${updatesSnapshot.error}'),
                );
              }

              if (!updatesSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: db.collection('barriers').snapshots(),
                builder: (context, barriersSnapshot) {
                  if (barriersSnapshot.hasError) {
                    return Center(
                      child: Text('Barrier error: ${barriersSnapshot.error}'),
                    );
                  }

                  if (!barriersSnapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final barriers = {
                    for (final doc in barriersSnapshot.data!.docs)
                      doc.id: doc.data(),
                  };
                  final allUpdates = updatesSnapshot.data!.docs;

                  var unreadCount = 0;
                  final unreadSubscriptionIds = <String>[];
                  final resolvedSubscriptionIds = <String>{};
                  final cards = <Widget>[];

                  for (final subscription in subscriptions) {
                    final subscriptionData = subscription.data();
                    final id = subscriptionData['barrierId'];

                    if (id is! String) continue;

                    final barrier = barriers[id];
                    final name =
                        barrier?['building'] as String? ?? 'Unknown barrier';
                    final category = barrier?['type'] as String? ?? 'Other';
                    final status = barrier?['status'] as String? ?? 'Unknown';
                    final subscribedAt = asDate(subscriptionData['createdAt']);
                    final lastSeenAt =
                        asDate(subscriptionData['lastSeenAt']) ?? subscribedAt;

                    final matching = allUpdates.where((doc) {
                      final data = doc.data();
                      if (data['barrierId'] != id) return false;

                      final eventDate = asDate(data['updatedAt']);
                      return subscribedAt != null &&
                          eventDate != null &&
                          eventDate.isAfter(subscribedAt);
                    }).toList();

                    matching.sort((a, b) {
                      final aDate = asDate(a.data()['updatedAt'])!;
                      final bDate = asDate(b.data()['updatedAt'])!;
                      return bDate.compareTo(aDate);
                    });

                    final unread = matching.where((doc) {
                      final eventDate = asDate(doc.data()['updatedAt']);
                      return eventDate != null &&
                          (lastSeenAt == null ||
                              eventDate.isAfter(lastSeenAt));
                    }).toSet();

                    unreadCount += unread.length;

                    if (unread.isNotEmpty) {
                      unreadSubscriptionIds.add(subscription.id);

                      if (status == 'resolved') {
                        resolvedSubscriptionIds.add(subscription.id);
                      }
                    }

                    cards.add(
                      Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                  ),
                                  if (unread.isNotEmpty)
                                    Chip(label: Text('${unread.length} new')),
                                ],
                              ),
                              Text('$category • $status'),
                              const SizedBox(height: 12),
                              if (matching.isEmpty)
                                const Text('No updates since subscribing.'),
                              if (matching.isNotEmpty && unread.isEmpty)
                                const Text('All updates have been read.'),
                              for (final update in matching.take(10))
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        unread.contains(update)
                                            ? Icons.circle
                                            : Icons.check_circle_outline,
                                        size: 15,
                                        color: unread.contains(update)
                                            ? Colors.blue
                                            : Colors.grey,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              update.data()['text']
                                                      as String? ??
                                                  'Barrier updated',
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              asDate(
                                                update.data()['updatedAt'],
                                              )?.toLocal().toString() ?? '',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (unread.isNotEmpty)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton.icon(
                                    onPressed: saving
                                        ? null
                                        : () => markRead(
                                              [subscription.id],
                                              resolvedSubscriptionIds: {
                                                if (status == 'resolved')
                                                  subscription.id,
                                              },
                                            ),
                                    icon: const Icon(Icons.done_all),
                                    label: const Text('Mark as read'),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        '$unreadCount new updates',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      if (barrierId == null) ...[
                        const SizedBox(height: 4),
                        Text('Following ${subscriptions.length} barriers'),
                      ],
                      const SizedBox(height: 12),
                      if (barrierId == null &&
                          unreadSubscriptionIds.isNotEmpty)
                        Align(
                          alignment: Alignment.centerRight,
                          child: OutlinedButton.icon(
                            onPressed: saving
                                ? null
                                : () => markRead(
                                      unreadSubscriptionIds,
                                      resolvedSubscriptionIds:
                                          resolvedSubscriptionIds,
                                    ),
                            icon: const Icon(Icons.done_all),
                            label: Text(
                              saving ? 'Saving...' : 'Mark all as read',
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      ...cards,
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}