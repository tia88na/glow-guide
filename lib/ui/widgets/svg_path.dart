import 'dart:ui';

/// Turns SVG path data into a [Path], so a drawing can be copied from the
/// design canvas without retyping its curves.
///
/// Only the absolute commands the canvas drawings use are supported: M, L,
/// H, V, C and Z. Anything else throws a [FormatException], so an unsupported
/// path fails loudly instead of drawing the wrong shape.
Path svgPath(String data) {
  final tokens = _token.allMatches(data).map((match) => match[0]!).toList();
  final path = Path();
  var index = 0;
  var command = '';
  var current = Offset.zero;
  var start = Offset.zero;

  double number() {
    if (index >= tokens.length) {
      throw FormatException('Path data ends too early', data);
    }
    final value = double.tryParse(tokens[index]);
    if (value == null) {
      throw FormatException('Expected a number, found "${tokens[index]}"', data);
    }
    index++;
    return value;
  }

  Offset point() => Offset(number(), number());

  while (index < tokens.length) {
    final token = tokens[index];
    if (_letter.hasMatch(token)) {
      if (!_supported.contains(token)) {
        throw FormatException('Unsupported path command "$token"', data);
      }
      command = token;
      index++;
      if (command == 'Z') {
        path.close();
        current = start;
      }
      continue;
    }
    switch (command) {
      case 'M':
        current = start = point();
        path.moveTo(current.dx, current.dy);
        // More coordinates after a move are lines, as in SVG.
        command = 'L';
      case 'L':
        current = point();
        path.lineTo(current.dx, current.dy);
      case 'H':
        current = Offset(number(), current.dy);
        path.lineTo(current.dx, current.dy);
      case 'V':
        current = Offset(current.dx, number());
        path.lineTo(current.dx, current.dy);
      case 'C':
        final control1 = point();
        final control2 = point();
        current = point();
        path.cubicTo(
          control1.dx,
          control1.dy,
          control2.dx,
          control2.dy,
          current.dx,
          current.dy,
        );
      default:
        throw FormatException('A number needs a command before it', data);
    }
  }
  return path;
}

final _token = RegExp(r'[A-Za-z]|-?(?:\d+\.?\d*|\.\d+)');
final _letter = RegExp('[A-Za-z]');
const _supported = {'M', 'L', 'H', 'V', 'C', 'Z'};
