// - Displays either Share feedback or Report a bug based on the supplied option.
// - Provides a text field for trying out the proposed feedback interface.
// - Explains that messages are not saved or sent and provides a Back button.
import 'package:flutter/material.dart';
class FeedbackPage extends StatelessWidget {
  const FeedbackPage({super.key, this.isBug = false});
  final bool isBug;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(isBug ? 'Report a bug' : 'Share feedback')), body: Padding(padding: const EdgeInsets.all(20), child: Column(children: [
    const Text('Prototype only: feedback is not sent or saved yet.'), const SizedBox(height: 16),
    const TextField(maxLines: 5, decoration: InputDecoration(labelText: 'Your message')),
    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Back')),
  ])));
}
