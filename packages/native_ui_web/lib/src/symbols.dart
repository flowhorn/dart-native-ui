part of '../native_ui_web.dart';

// Local line icons for common gallery symbols. No icon fonts or network assets.
const _paths = {
  'slider.horizontal.3':
      'M3 5h4m4 0h10M3 12h10m4 0h4M3 19h5m4 0h9M7 3v4h4V3zM13 10v4h4v-4zM8 17v4h4v-4z',
  'square.grid.2x2.fill': 'M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z',
  'text.cursor': 'M8 3q4 0 4 3v12q0 3-4 3M16 3q-4 0-4 3M16 21q-4 0-4-3M4 8H2v8h2M20 8h2v8h-2',
  'square.stack.3d.up': 'M2 7l10-5 10 5-10 5zM2 12l10 5 10-5M2 17l10 5 10-5',
  'hand.tap':
      'M9 12V5a1.6 1.6 0 0 1 3.2 0v5l5 1q3 .6 2 5l-1 5h-9l-5-7q-1-3 2-2l3 2zM5 8a6 6 0 1 1 11-2',
  'calendar': 'M4 5h16v16H4zM4 10h16M8 3v4M16 3v4M8 14h1m3 0h1m3 0h1M8 17h1m3 0h1',
  'person.text.rectangle':
      'M2 5h20v14H2zM14 10h5m-5 4h4M5 16q3-5 6 0M6 10a2 2 0 1 0 4 0 2 2 0 1 0-4 0',
  'chevron.left.forwardslash.chevron.right': 'M7 7l-5 5 5 5M17 7l5 5-5 5M14 4l-4 16',
  'checklist': 'M3 6l2 2 4-5M3 13l2 2 4-5M4 20h3M12 6h9M12 13h9M12 20h9',
  'paperplane.fill': 'M2 10L22 2l-7 20-4-9zM11 13L22 2',
  'moon.stars.fill': 'M10 3a9 9 0 1 0 11 11A9 9 0 0 1 10 3zM17 2v6m-3-3h6',
  'heart': 'M12 21L3 12Q-1 5 6 4Q10 3 12 7Q14 3 18 4Q25 5 21 12z',
  'leaf.fill': 'M21 3C18 6 4 2 4 13c0 12 18 9 17-10zM3 22L15 10',
  'mountain.2.fill': 'M1 20L10 4l4 7 3-4 6 13zM7 10l3 2 3-2',
  'sun.max.fill': 'M7 12a5 5 0 1 0 10 0 5 5 0 1 0-10 0M12 1v3m0 16v3M1 12h3m16 0h3M4 4l2 2m12 12 2 2M4 20l2-2M18 6l2-2',
  'waveform.path.ecg': 'M1 12h5l3-9 5 18 3-12 2 3h4',
  'rectangle.3.group': 'M2 5h20v14H2zM8 5v14M16 5v14',
  'books.vertical.fill': 'M3 4h4v16H3zM10 4h3v16h-3zM16 5l3-1 3 15-3 1z',
  'folder.fill': 'M2 5h8l2 3h10v12H2zM2 11h20',
  'doc.text.fill': 'M5 2h10l4 4v16H5zM9 10h6M9 14h6M9 18h4',
  'tray.fill': 'M2 14l3-9h14l3 9v6H2zM2 14h6l2 2h4l2-2h6',
  'bookmark.fill': 'M6 3h12v18l-6-4-6 4z',
  'pencil.and.outline': 'M4 16L17 3l4 4L8 20l-5 1zM14 6l4 4M12 21h9',
  'arrow.up.right': 'M5 19L19 5M6 5h13v13',
  'arrow.right': 'M3 12h18m-8-8 8 8-8 8',
  'chevron.right': 'M9 5l7 7-7 7',
  'doc.on.doc': 'M8 8h13v13H8zM4 16H3V3h13v1',
  'list.bullet': 'M3 6h1m-1 6h1m-1 6h1M8 6h13M8 12h13M8 18h13',
  'dial.medium': 'M3 17a10 10 0 1 1 18 0H3zM12 14l5-6M6 12h1m5-6v1',
  'mappin.and.ellipse':
      'M12 22S4 14 4 10a8 8 0 1 1 16 0c0 4-8 12-8 12zM9 10a3 3 0 1 0 6 0 3 3 0 1 0-6 0',
  'person.crop.circle':
      'M2 12a10 10 0 1 0 20 0 10 10 0 1 0-20 0M9 9a3 3 0 1 0 6 0 3 3 0 1 0-6 0M5 19q7-10 14 0',
  'star': 'M12 2l3 6.4 7 1-5.1 4.9 1.2 7-6.1-3.4-6.1 3.4 1.2-7L2 9.4l7-1z',
};

dom.Element _symbol(String name) {
  const ns = 'http://www.w3.org/2000/svg';
  final icon = dom.document.createElementNS(ns, 'svg')
    ..setAttribute('aria-hidden', 'true')
    ..setAttribute('viewBox', '0 0 24 24')
    ..setAttribute(
      'fill',
      name == 'star' || name == 'square.grid.2x2.fill' ? 'currentColor' : 'none',
    )
    ..setAttribute('stroke', 'currentColor')
    ..setAttribute('stroke-width', '1.8')
    ..setAttribute('stroke-linecap', 'round')
    ..setAttribute('stroke-linejoin', 'round');
  final path = _paths[name] ?? _paths[name.replaceFirst('.fill', '')] ?? 'M3 3h18v18H3zM7 12h10';
  icon.appendChild(dom.document.createElementNS(ns, 'path')..setAttribute('d', path));
  return icon;
}
