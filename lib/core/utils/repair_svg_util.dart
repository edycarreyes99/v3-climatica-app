import 'package:xml/xml.dart';

String repairSvgString(String rawSvg) {
  try {
    final doc = XmlDocument.parse(rawSvg);

    doc.findAllElements('metadata').toList().forEach((m) {
      m.parent?.children.remove(m);
    });
    final Map<String, Map<String, String>> classStyles = {};

    for (final styleElement in doc.findAllElements('style')) {
      final css = styleElement.innerText;

      final regex = RegExp(r'\.(\w+)\s*\{([^}]+)\}');
      for (final match in regex.allMatches(css)) {
        final className = match.group(1)!;
        final rules = match.group(2)!;
        final Map<String, String> props = {};

        for (final rule in rules.split(';')) {
          final trimmed = rule.trim();
          if (trimmed.isEmpty) continue;
          final parts = trimmed.split(':');
          if (parts.length != 2) continue;
          final prop = parts[0].trim();
          final value = parts[1].trim();

          if (prop == 'fill' ||
              prop == 'stroke' ||
              prop == 'opacity' ||
              prop == 'stroke-width' ||
              prop == 'stop-color') {
            props[prop] = value;
          }
        }

        if (props.isNotEmpty) {
          classStyles[className] = props;
        }
      }

      styleElement.parent?.children.remove(styleElement);
    }

    for (final element in doc.descendants.whereType<XmlElement>()) {
      final classAttr = element.getAttribute('class');
      if (classAttr == null || classAttr.isEmpty) continue;

      final classes = classAttr
          .split(' ')
          .map((c) => c.trim())
          .where((c) => c.isNotEmpty);

      for (final cls in classes) {
        final style = classStyles[cls];
        if (style == null) continue;

        style.forEach((prop, value) {
          if (element.getAttribute(prop) == null) {
            element.setAttribute(prop, value);
          }
        });
      }
      element.removeAttribute('class');
    }

    return doc.toXmlString(pretty: false);
  } catch (e) {
    return rawSvg;
  }
}
