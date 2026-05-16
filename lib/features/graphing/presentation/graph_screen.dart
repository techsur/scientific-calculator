import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'graph_controller.dart';
import 'graph_painter.dart';

class GraphScreen extends ConsumerStatefulWidget {
  const GraphScreen({super.key});

  static const routePath = '/graph';

  @override
  ConsumerState<GraphScreen> createState() => _GraphScreenState();
}

class _GraphScreenState extends ConsumerState<GraphScreen> {
  late final TextEditingController _expressionController;
  Size _lastGraphSize = Size.zero;

  @override
  void initState() {
    super.initState();
    _expressionController = TextEditingController(
      text: ref.read(graphControllerProvider).expressionText,
    );
  }

  @override
  void dispose() {
    _expressionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(graphControllerProvider);
    final controller = ref.read(graphControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Graph'),
        actions: [
          IconButton(
            tooltip: 'Reset viewport',
            onPressed: controller.resetViewport,
            icon: const Icon(Icons.center_focus_strong_outlined),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          children: [
            TextField(
              controller: _expressionController,
              onChanged: controller.setExpression,
              decoration: InputDecoration(
                prefixText: 'y = ',
                hintText: 'sin(x)',
                suffixIcon: IconButton(
                  tooltip: 'Add function',
                  onPressed: () {
                    controller.setExpression(_expressionController.text);
                    controller.addExpression();
                    _expressionController.clear();
                  },
                  icon: const Icon(Icons.add),
                ),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: state.functions.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final function = state.functions[index];
                  return InputChip(
                    selected: function.enabled,
                    avatar: CircleAvatar(
                      backgroundColor: Color(function.colorValue),
                      radius: 7,
                    ),
                    label: Text('y = ${function.expression}'),
                    onSelected: (_) => controller.toggleFunction(function.id),
                    onDeleted: () => controller.deleteFunction(function.id),
                  );
                },
              ),
            ),
            const SizedBox(height: 6),
            if (state.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  state.errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    _lastGraphSize = Size(
                      constraints.maxWidth,
                      constraints.maxHeight,
                    );
                    return GestureDetector(
                      onScaleUpdate: (details) {
                        if (_lastGraphSize == Size.zero) {
                          return;
                        }
                        if (details.scale != 1) {
                          controller.zoom(details.scale);
                        } else {
                          controller.pan(
                            dxPixels: details.focalPointDelta.dx,
                            dyPixels: details.focalPointDelta.dy,
                            canvasWidth: _lastGraphSize.width,
                            canvasHeight: _lastGraphSize.height,
                          );
                        }
                      },
                      child: CustomPaint(
                        painter: GraphPainter(
                          viewport: state.viewport,
                          series: [
                            for (final function in state.functions)
                              if (function.enabled)
                                GraphSeries(
                                  samples:
                                      state.samplesById[function.id] ??
                                      const [],
                                  color: Color(function.colorValue),
                                ),
                          ],
                        ),
                        child: const SizedBox.expand(),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
