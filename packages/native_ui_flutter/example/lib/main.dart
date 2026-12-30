import 'package:material_ui/material_ui.dart';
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
  ControlStyle style = ControlStyle.material;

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
    final styleSelector = TextFieldTapRegion(
      child: Semantics(
        label: 'Control style',
        container: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xffedf1f7),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Row(
              children: [
                for (final option in ControlStyle.values)
                  Expanded(
                    child: Semantics(
                      selected: style == option,
                      child: Material(
                        color: style == option ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(7),
                        elevation: style == option ? 1 : 0,
                        shadowColor: const Color(0x30233958),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(7),
                          onTap: () => setState(() => style = option),
                          child: SizedBox(
                            height: 32,
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  option.label,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: style == option ? accent : muted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    final rail = Material(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, wide ? 26 : 10, 16, wide ? 16 : 0),
            child: Flex(
              direction: wide ? Axis.vertical : Axis.horizontal,
              crossAxisAlignment: wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
              children: [
                if (wide) const _Brand() else const Expanded(child: _Brand()),
                if (wide)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(5, 26, 0, 8),
                    child: Text(
                      'Control style',
                      style: TextStyle(fontSize: 13, color: muted, fontWeight: FontWeight.w500),
                    ),
                  ),
                if (wide) styleSelector else SizedBox(width: 182, child: styleSelector),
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
              SizedBox(width: wide ? 224 : null, height: wide ? null : 110, child: rail),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1320, maxHeight: 970),
                    child: ui.NativeUiHost(
                      renderer: style == ControlStyle.material
                          ? const GalleryRenderer()
                          : const GalleryRenderer.cupertino(),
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

class _Brand extends StatelessWidget {
  const _Brand();
  @override
  Widget build(BuildContext context) => const Row(
    children: [
      FlutterLogo(size: 26),
      SizedBox(width: 8),
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'Native UI',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: ink),
          ),
        ),
      ),
      SizedBox(width: 8),
    ],
  );
}
