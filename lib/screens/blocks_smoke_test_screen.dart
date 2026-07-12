import 'package:flutter/material.dart';
import 'package:mymo/services/mymo_blocks_service.dart';

class BlocksSmokeTestScreen extends StatefulWidget {
  const BlocksSmokeTestScreen({super.key});

  @override
  State<BlocksSmokeTestScreen> createState() => _BlocksSmokeTestScreenState();
}

class _BlocksSmokeTestScreenState extends State<BlocksSmokeTestScreen> {
  final _service = MymoBlocksService();

  String _status = 'Not tested yet';
  bool _busy = false;

  Future<void> _runTest() async {
    setState(() {
      _busy = true;
      _status = 'Running Blocks test...';
    });

    try {
      const username = 'codie-local-test';
      const password = 'password123';

      try {
        await _service.signUpForLocalTest(
          username: username,
          password: password,
        );
      } catch (_) {
        // User may already exist locally. That is fine for this smoke test.
      }

      await _service.signInForLocalTest(
        username: username,
        password: password,
      );

      final created = await _service.createTestTextMoment(
        prompt: 'What made you pause today?',
        text: 'Flutter talked to local AWS Blocks.',
      );

      final moments = await _service.listMoments();

      setState(() {
        _status = '''
Signed in locally.
Created moment: ${created.momentId}
Loaded ${moments.length} moment(s).

Latest:
${moments.isEmpty ? 'No moments returned.' : moments.first.toString()}
''';
      });
    } catch (error, stackTrace) {
      debugPrintStack(
        label: error.toString(),
        stackTrace: stackTrace,
      );

      setState(() {
        _status = 'Blocks test failed:\n$error';
      });
    } finally {
      setState(() {
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Blocks smoke test'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              onPressed: _busy ? null : _runTest,
              child: Text(_busy ? 'Testing...' : 'Run Blocks test'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: SelectableText(_status),
              ),
            ),
          ],
        ),
      ),
    );
  }
}