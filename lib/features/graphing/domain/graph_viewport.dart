class GraphViewport {
  const GraphViewport({
    required this.xMin,
    required this.xMax,
    required this.yMin,
    required this.yMax,
  });

  factory GraphViewport.standard() {
    return const GraphViewport(xMin: -10, xMax: 10, yMin: -10, yMax: 10);
  }

  final double xMin;
  final double xMax;
  final double yMin;
  final double yMax;

  double get width => xMax - xMin;
  double get height => yMax - yMin;

  GraphViewport pan({
    required double dxPixels,
    required double dyPixels,
    required double canvasWidth,
    required double canvasHeight,
  }) {
    final dx = -dxPixels / canvasWidth * width;
    final dy = dyPixels / canvasHeight * height;
    return GraphViewport(
      xMin: xMin + dx,
      xMax: xMax + dx,
      yMin: yMin + dy,
      yMax: yMax + dy,
    );
  }

  GraphViewport zoom(double factor) {
    final safeFactor = factor.clamp(0.2, 5.0);
    final centerX = (xMin + xMax) / 2;
    final centerY = (yMin + yMax) / 2;
    final nextHalfWidth = width / safeFactor / 2;
    final nextHalfHeight = height / safeFactor / 2;

    return GraphViewport(
      xMin: centerX - nextHalfWidth,
      xMax: centerX + nextHalfWidth,
      yMin: centerY - nextHalfHeight,
      yMax: centerY + nextHalfHeight,
    );
  }
}
