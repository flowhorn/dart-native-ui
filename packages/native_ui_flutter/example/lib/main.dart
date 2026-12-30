// Keep this example usable with Flutter SDKs that bundle the widgets.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:native_ui_flutter/native_ui_flutter.dart' as ui;
import 'package:native_ui_zero/gallery.dart';

import 'renderer.dart';

void main() => runApp(const GalleryApp());

class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key});
  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  final gallery = Gallery();
  int selected = 0;
  static const icons = [
    Icons.tune,
    Icons.text_fields,
    Icons.layers_outlined,
    Icons.touch_app_outlined,
    Icons.calendar_today_outlined,
    Icons.contact_mail_outlined,
    Icons.code,
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1080;
    final rail = Material(
      color: Colors.white,
      child: Flex(
        direction: wide ? Axis.vertical : Axis.horizontal,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (wide)
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 30, 0, 24),
              child: Row(
                children: [
                  FlutterLogo(size: 28),
                  SizedBox(width: 10),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Native UI',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: wide ? Axis.vertical : Axis.horizontal,
              padding: const EdgeInsets.all(10),
              child: Flex(
                direction: wide ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, label) in gallery.sidebar.items.indexed)
                    Padding(
                      padding: const EdgeInsets.all(2),
                      child: TextButton.icon(
                        key: ValueKey('page-$i'),
                        style: TextButton.styleFrom(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          backgroundColor: selected == i ? const Color(0xffe6efff) : null,
                          foregroundColor: selected == i ? accent : const Color(0xff52617c),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: Icon(icons[i], size: 19),
                        label: Text(label),
                        onPressed: () {
                          setState(() => selected = i);
                          gallery.sidebar.onChanged!(i);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (wide)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('Flutter  ·  Yoga', style: TextStyle(color: Color(0xff687994))),
            ),
        ],
      ),
    );
    return MaterialApp(
      title: 'Native UI · Flutter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: accent, primary: accent),
        scaffoldBackgroundColor: const Color(0xfff6f8fc),
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      home: Scaffold(
        body: SafeArea(
          child: Flex(
            direction: wide ? Axis.horizontal : Axis.vertical,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: wide ? 224 : null, height: wide ? null : 64, child: rail),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1320, maxHeight: 970),
                    child: ui.NativeUiHost(
                      renderer: const GalleryRenderer(),
                      build: gallery.build,
                      layout: gallery.layout,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
