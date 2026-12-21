// prune_css.dart CSS USED.json FILE-KEY: rewrites CSS in place, keeping
// only the style rules whose selectors match something on the built pages
// (USED.json from css-usage.sh: {file: [selector, ...]}). Comments, custom
// property blocks (:root, html[...]) and at-rules' framing stay; a rule
// with some unused selectors keeps the used ones; an at-rule left empty
// goes. One-off maintenance tool, not part of the build.
import 'dart:convert';
import 'dart:io';

void main(List<String> args) {
  final [path, usedPath, key] = args;
  final used = ((jsonDecode(File(usedPath).readAsStringSync()) as Map)[key]
          as List)
      .cast<String>()
      .map(_norm)
      .toSet();
  final src = File(path).readAsStringSync();
  final (out, removed) = _prune(src, used);
  File(path).writeAsStringSync(out.replaceAll(RegExp(r'\n{3,}'), '\n\n'));
  stdout.writeln('$path: removed $removed selectors');
}

String _norm(String s) =>
    s.replaceAll(RegExp(r'\s+'), ' ').replaceAll('"', '').trim();

bool _keepAlways(String sel) =>
    sel.startsWith(':root') || sel.startsWith('html') || sel.startsWith('*') ||
    sel.startsWith('body') || sel.startsWith('@') ||
    // States a script sets later: a filtered-out row, the open menu.
    sel.contains('[hidden]') || sel.contains('navopen') ||
    RegExp(r'^[a-z0-9, ]+$').hasMatch(sel);

/// Returns the pruned text and how many selectors went.
(String, int) _prune(String css, Set<String> used) {
  final out = StringBuffer();
  var removed = 0, i = 0;
  while (i < css.length) {
    if (css.startsWith('/*', i)) {
      final end = css.indexOf('*/', i) + 2;
      out.write(css.substring(i, end));
      i = end;
      continue;
    }
    final open = css.indexOf('{', i);
    if (open < 0) {
      out.write(css.substring(i));
      break;
    }
    // A comment before the next brace belongs to the output as is.
    final comment = css.indexOf('/*', i);
    if (comment >= 0 && comment < open) {
      out.write(css.substring(i, comment));
      i = comment;
      continue;
    }
    final head = css.substring(i, open);
    final close = _match(css, open);
    final body = css.substring(open + 1, close);
    final prelude = head.trim();
    if (prelude.startsWith('@')) {
      final (inner, n) = _prune(body, used);
      removed += n;
      if (inner.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '').trim().isNotEmpty) {
        out.write('$head{$inner}');
      }
    } else {
      final sels = prelude.split(',').map(_norm).toList();
      final keep = sels.where((s) => _keepAlways(s) || used.contains(s)).toList();
      removed += sels.length - keep.length;
      if (keep.isNotEmpty) {
        final lead = head.substring(0, head.length - head.trimLeft().length);
        out.write('$lead${keep.join(', ')} {$body}');
      }
    }
    i = close + 1;
  }
  return (out.toString(), removed);
}

int _match(String s, int open) {
  var depth = 0;
  for (var j = open; j < s.length; j++) {
    if (s[j] == '{') depth++;
    if (s[j] == '}' && --depth == 0) return j;
  }
  return s.length - 1;
}
