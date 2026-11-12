
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/subscription_service.dart';
import 'updates_page.dart';

class SubscribedBarriersPage extends StatefulWidget {
  const SubscribedBarriersPage({super.key});

  @override
  State<SubscribedBarriersPage> createState() =>
      _SubscribedBarriersPageState();
}

class _SubscribedBarriersPageState
    extends State<SubscribedBarriersPage> {
  final SubscriptionService service = SubscriptionService();

  late final Stream<List<String>> subscriptionsStream;

  @override
  void initState() {
    super.initState();
    subscriptionsStream = service.getMySubscriptions();
  }

  void openUpdates() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => const UpdatesPage(),
      ),
    );
  }

  Future<void> unfollow(String barrierId) async {
    try {
      await service.unsubscribe(barrierId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Barrier unfollowed.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to unfollow: $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subscribed Barriers'),
        actions: [
          IconButton(
            tooltip: 'My Updates',
            icon: const Icon(Icons.notifications_outlined),
            onPressed: openUpdates,
          ),
        ],
      ),
      body: StreamBuilder<List<String>>(
        stream: subscriptionsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading subscriptions: ${snapshot.error}',
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final barrierIds = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              FilledButton.icon(
                onPressed: openUpdates,
                icon: const Icon(Icons.notifications_outlined),
                label: const Text('View My Updates'),
              ),

              const SizedBox(height: 20),

              Text(
                'Following ${barrierIds.length} barriers',
                style: Theme.of(context).textTheme.titleLarge,
              ),

              const SizedBox(height: 12),

              if (barrierIds.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    'You are not following any barriers yet.\n\n'
                    'Go to Map, select an active barrier, '
                    'and click Subscribe to updates.',
                    textAlign: TextAlign.center,
                  ),
                ),

              for (final barrierId in barrierIds)
                StreamBuilder<
                    DocumentSnapshot<Map<String, dynamic>>>(
                  key: ValueKey(barrierId),
                  stream: FirebaseFirestore.instance
                      .collection('barriers')
                      .doc(barrierId)
                      .snapshots(),
                  builder: (context, barrierSnapshot) {
                    if (barrierSnapshot.hasError) {
                      return Card(
                        child: ListTile(
                          title: const Text('Error loading barrier'),
                          subtitle: Text(
                            '${barrierSnapshot.error}',
                          ),
                        ),
                      );
                    }

                    if (!barrierSnapshot.hasData) {
                      return const Card(
                        child: ListTile(
                          title: Text('Loading...'),
                        ),
                      );
                    }

                    final data = barrierSnapshot.data!.data();

                    if (data == null) {
                      return Card(
                        child: ListTile(
                          title: const Text('Barrier unavailable'),
                          trailing: TextButton(
                            onPressed: () => unfollow(barrierId),
                            child: const Text('Unfollow'),
                          ),
                        ),
                      );
                    }

                    final name =
                        data['building'] as String? ?? 'Unnamed barrier';

                    final category =
                        data['type'] as String? ?? 'Other';

                    final status =
                        data['status'] as String? ?? 'Unknown';

                    final resolved = status == 'resolved';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            ListTile(
                              leading: Icon(
                                resolved
                                    ? Icons.check_circle_outline
                                    : Icons.bookmark,
                                color: resolved
                                    ? Colors.green
                                    : Colors.blueGrey,
                              ),
                              title: Text(name),
                              subtitle: Text(
                                '$category • '
                                '${resolved ? "Resolved" : "Active"}',
                              ),
                            ),

                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: openUpdates,
                                  icon: const Icon(
                                    Icons.notifications_outlined,
                                  ),
                                  label: const Text('Updates'),
                                ),
                                TextButton.icon(
                                  onPressed: () => unfollow(barrierId),
                                  icon: const Icon(
                                    Icons.bookmark_remove_outlined,
                                  ),
                                  label: const Text('Unfollow'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}
