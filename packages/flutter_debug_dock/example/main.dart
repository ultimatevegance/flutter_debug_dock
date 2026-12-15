import 'package:flutter_debug_dock/flutter_debug_dock.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(
    const DebugKit(
      child: MaterialApp(
        home: Scaffold(body: Center(child: DemoButton())),
      ),
    ),
  );
}

class DemoButton extends StatelessWidget {
  const DemoButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: () {
        DebugKit.log('Order submitted', tag: 'Checkout');
        DebugKit.I.openDock();
      },
      child: const Text('Log an event and open the dock'),
    );
  }
}
