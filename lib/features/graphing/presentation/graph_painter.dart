import 'package:flutter/material.dart';

import '../domain/graph_sample.dart';
import '../domain/graph_viewport.dart';

class GraphSeries {
  const GraphSeries({required this.samples, required this.color});

  final List<GraphSample> samples;
  final Color color;
}

class GraphPainter extends CustomPainter {
  const GraphPainter({required this.viewport, required this.series});

  final GraphViewport viewport;
  final List<GraphSeries> series;

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPaint = Paint()..color = const Color(0xFF080D14);
    canvas.drawRect(Offset.zero & size, backgroundPaint);

    _drawGrid(canvas, size);
    _drawAxes(canvas, size);
    for (final graphSeries in series) {
      _drawCurve(canvas, size, graphSeries);
    }
  }

  void _drawGrid(Canvas canvas, Size size) {
    final majorPaint = Paint()
      ..color = const Color(0xFF243244)
      ..strokeWidth = 1;
    final minorPaint = Paint()
      ..color = const Color(0xFF172231)
      ..strokeWidth = 1;

    final xStep = _niceStep(viewport.width / 8);
    final yStep = _niceStep(viewport.height / 8);

    for (
      var x = (viewport.xMin / xStep).floor() * xStep;
      x <= viewport.xMax;
      x += xStep / 2
    ) {
      final screenX = _screenX(x, size);
      final isMajor = ((x / xStep).roundToDouble() - x / xStep).abs() < 0.001;
      canvas.drawLine(
        Offset(screenX, 0),
        Offset(screenX, size.height),
        isMajor ? majorPaint : minorPaint,
      );
    }

    for (
      var y = (viewport.yMin / yStep).floor() * yStep;
      y <= viewport.yMax;
      y += yStep / 2
    ) {
      final screenY = _screenY(y, size);
      final isMajor = ((y / yStep).roundToDouble() - y / yStep).abs() < 0.001;
      canvas.drawLine(
        Offset(0, screenY),
        Offset(size.width, screenY),
        isMajor ? majorPaint : minorPaint,
      );
    }
  }

  void _drawAxes(Canvas canvas, Size size) {
    final axisPaint = Paint()
      ..color = const Color(0xFFB7C7DA)
      ..strokeWidth = 1.6;

    if (viewport.yMin <= 0 && viewport.yMax >= 0) {
      final y = _screenY(0, size);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), axisPaint);
    }

    if (viewport.xMin <= 0 && viewport.xMax >= 0) {
      final x = _screenX(0, size);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), axisPaint);
    }

    _drawAxisLabels(canvas, size);
  }

  void _drawAxisLabels(Canvas canvas, Size size) {
    final style = const TextStyle(
      color: Color(0xFF9FB3C8),
      fontSize: 11,
      fontWeight: FontWeight.w600,
    );
    final labels = [
      '${viewport.xMin.toStringAsFixed(1)} x',
      viewport.xMax.toStringAsFixed(1),
      '${viewport.yMax.toStringAsFixed(1)} y',
      viewport.yMin.toStringAsFixed(1),
    ];
    final offsets = [
      Offset(8, size.height - 22),
      Offset(size.width - 54, size.height - 22),
      const Offset(8, 8),
      Offset(8, size.height - 42),
    ];

    for (var i = 0; i < labels.length; i++) {
      final painter = TextPainter(
        text: TextSpan(text: labels[i], style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, offsets[i]);
    }
  }

  void _drawCurve(Canvas canvas, Size size, GraphSeries graphSeries) {
    if (graphSeries.samples.isEmpty) {
      return;
    }

    final path = Path();
    var hasActiveContour = false;

    for (final sample in graphSeries.samples) {
      final point = Offset(_screenX(sample.x, size), _screenY(sample.y, size));
      if (!sample.connectToPrevious || !hasActiveContour) {
        path.moveTo(point.dx, point.dy);
        hasActiveContour = true;
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }

    final paint = Paint()
      ..color = graphSeries.color
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);
  }

  double _screenX(double x, Size size) {
    return (x - viewport.xMin) / viewport.width * size.width;
  }

  double _screenY(double y, Size size) {
    return size.height - (y - viewport.yMin) / viewport.height * size.height;
  }

  double _niceStep(double value) {
    final exponent = value == 0 ? 0 : value.abs().log10().floor();
    final magnitude = pow10(exponent);
    final normalized = value / magnitude;
    final nice = normalized < 1.5
        ? 1
        : normalized < 3
        ? 2
        : normalized < 7
        ? 5
        : 10;
    return nice * magnitude;
  }

  @override
  bool shouldRepaint(covariant GraphPainter oldDelegate) {
    return oldDelegate.viewport != viewport || oldDelegate.series != series;
  }
}

double pow10(int exponent) {
  var value = 1.0;
  if (exponent >= 0) {
    for (var i = 0; i < exponent; i++) {
      value *= 10;
    }
  } else {
    for (var i = 0; i < -exponent; i++) {
      value /= 10;
    }
  }
  return value;
}

extension on double {
  double log10() {
    var exponent = 0.0;
    var value = abs();
    if (value == 0) {
      return 0;
    }
    while (value >= 10) {
      value /= 10;
      exponent++;
    }
    while (value < 1) {
      value *= 10;
      exponent--;
    }
    return exponent;
  }
}
