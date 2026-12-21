// split_css.dart FROM TO PATTERN: moves every top-level style rule of FROM
// whose selectors all match PATTERN (a regular expression) to the end of TO,
// keeping their order; at-rules stay in FROM. One-off maintenance tool.
import 'dart:io';

void main(List<String> args) {
  final [from, to, pattern] = args;
  final re = RegExp(pattern);
  final css = File(from).readAsStringSync();
  final keep = StringBuffer(), moved = StringBuffer();
  var i = 0, n = 0;
  while (i < css.length) {
    if (css.startsWith('/*', i)) {
      final end = css.indexOf('*/', i) + 2;
      keep.write(css.substring(i, end));
      i = end;
      continue;
    }
    final open = css.indexOf('{', i);
    final comment = css.indexOf('/*', i);
    if (open < 0) {
      keep.write(css.substring(i));
      break;
    }
    if (comment >= 0 && comment < open) {
      keep.write(css.substring(i, comment));
      i = comment;
      continue;
    }
    var depth = 0, close = open;
    for (var j = open; j < css.length; j++) {
      if (css[j] == '{') depth++;
      if (css[j] == '}' && --depth == 0) {
        close = j;
        break;
      }
    }
    final head = css.substring(i, open);
    final prelude = head.trim();
    final sels = prelude.split(',').map((s) => s.trim());
    final rule = css.substring(i, close + 1);
    if (!prelude.startsWith('@') && sels.every(re.hasMatch)) {
      moved.writeln(rule.trim());
      n++;
    } else {
      keep.write(rule);
    }
    i = close + 1;
  }
  File(from).writeAsStringSync(keep.toString().replaceAll(RegExp(r'\n{3,}'), '\n\n'));
  File(to).writeAsStringSync('${File(to).existsSync() ? File(to).readAsStringSync() : ''}$moved');
  stdout.writeln('moved $n rules from $from to $to');
}
