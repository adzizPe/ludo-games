import 'dart:math';
import 'package:azurium_ui/azurium_ui.dart' as ui;
import 'package:flutter/material.dart';

// Both source illustrations use a 900 × 1600 canvas. Crop in source coordinates
// so the baked-in buttons and loading bar never enter the visible area.
class _Artwork extends StatelessWidget {
  final String file;
  final Rect source;
  const _Artwork(this.file, this.source);
  @override
  Widget build(BuildContext context) => ClipRect(
      child: FittedBox(
          fit: BoxFit.fill,
          child: SizedBox.fromSize(
              size: source.size,
              child: Stack(children: [
                Positioned(
                    left: -source.left,
                    top: -source.top,
                    width: 900,
                    height: 1600,
                    child: Image.asset('assets/images/$file.webp',
                        excludeFromSemantics: true))
              ]))));
}

class OriginalSplash extends StatelessWidget {
  const OriginalSplash({super.key});
  static const duration = Duration(milliseconds: 1850);
  static const _dots = _Artwork('splash', Rect.fromLTWH(403, 1264, 106, 106));
  static const _sky = _Artwork('splash', Rect.fromLTWH(0, 0, 900, 92));
  static const _art = _Artwork('splash', Rect.fromLTWH(0, 92, 900, 1172));
  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Semantics(
        label: 'Ludo Games, memuat. Azurium Digital Studio',
        excludeSemantics: true,
        child: ColoredBox(
            color: const Color(0xff092465),
            child: LayoutBuilder(builder: (context, box) {
              final w = box.maxWidth, h = box.maxHeight;
              final inset = MediaQuery.paddingOf(context).bottom;
              final footer = min(w / 6, h * .1);
              final spinner = min(52.0, h * .076);
              final bottom = footer + inset + spinner + min(42.0, h * .060);
              final height = h - bottom;
              final width =
                  min(max(w, height * .63), min(w * 1.064, height * .91));
              // Keep all four pawns in view, letting the sky take extra height.
              final sceneHeight = min(height, width * 1172 / 900 * 1.055);
              final skyHeight = height - sceneHeight;
              return Stack(clipBehavior: Clip.hardEdge, children: [
                Positioned.fill(
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                            gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: const [
                      Color(0xff03429b),
                      Color(0xff1751aa),
                      Color(0xff081949),
                      Color(0xff0f2460)
                    ],
                                stops: [
                      0,
                      .45,
                      height / h,
                      1
                    ])))),
                Positioned(
                    left: (w - width) / 2,
                    top: 0,
                    width: width,
                    height: height,
                    child: ShaderMask(
                        blendMode: BlendMode.dstIn,
                        shaderCallback: (bounds) => LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: const [Colors.white, Colors.transparent],
                            stops: const [.945, 1]).createShader(bounds),
                        child: ShaderMask(
                            blendMode: BlendMode.dstIn,
                            shaderCallback: (bounds) => LinearGradient(
                                    colors: width < w
                                        ? const [
                                            Colors.transparent,
                                            Colors.white,
                                            Colors.white,
                                            Colors.transparent
                                          ]
                                        : const [Colors.white, Colors.white],
                                    stops: width < w
                                        ? const [0, .08, .92, 1]
                                        : null)
                                .createShader(bounds),
                            child: Stack(fit: StackFit.expand, children: [
                              if (skyHeight > 0)
                                Positioned(
                                    top: 0,
                                    left: 0,
                                    right: 0,
                                    height: skyHeight + 1,
                                    child: _sky),
                              Positioned(
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  height: sceneHeight,
                                  child: _art)
                            ])))),
                Positioned(
                    bottom: inset,
                    left: 0,
                    right: 0,
                    height: footer,
                    child: ShaderMask(
                        blendMode: BlendMode.dstIn,
                        shaderCallback: (bounds) => const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.white,
                                  Colors.white
                                ],
                                stops: [
                                  0,
                                  .45,
                                  1
                                ]).createShader(bounds),
                        child: const _Artwork(
                            'splash', Rect.fromLTWH(0, 1450, 900, 150)))),
                Positioned(
                    top: height,
                    left: 0,
                    right: 0,
                    bottom: footer + inset,
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          SizedBox.square(
                              dimension: spinner,
                              child: RepaintBoundary(
                                  child: TweenAnimationBuilder<double>(
                                      duration: reduced
                                          ? Duration.zero
                                          : OriginalSplash.duration,
                                      tween: Tween(
                                          begin: 0, end: reduced ? 0 : 2.3),
                                      builder: (_, turns, child) =>
                                          RotationTransition(
                                              key: const ValueKey(
                                                  'loading-dots'),
                                              turns:
                                                  AlwaysStoppedAnimation(turns),
                                              child: child),
                                      child: RepaintBoundary(
                                          child: ShaderMask(
                                              blendMode: BlendMode.dstIn,
                                              shaderCallback: (bounds) =>
                                                  const RadialGradient(colors: [
                                                    Colors.white,
                                                    Colors.transparent
                                                  ], stops: [
                                                    .8,
                                                    1
                                                  ]).createShader(bounds),
                                              child: _dots))))),
                          Flexible(
                              child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('Memuat...',
                                      style: ui
                                          .title(
                                              min(18, h * .032), Colors.white)
                                          .copyWith(
                                              fontStyle: FontStyle.italic))))
                        ]))
              ]);
            })));
  }
}

class OriginalMenuArt extends StatelessWidget {
  const OriginalMenuArt({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
      label: 'Ludo Games',
      child: RepaintBoundary(
          child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (rect) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.white,
                        Colors.white,
                        Colors.transparent
                      ],
                      stops: [
                        0,
                        .062,
                        .88,
                        1
                      ]).createShader(rect),
              child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => const LinearGradient(colors: [Colors.transparent, Colors.white, Colors.white, Colors.transparent], stops: [0, .12, .88, 1])
                      .createShader(rect),
                  child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (rect) => const RadialGradient(center: Alignment(.84, -.83), radius: .115, colors: [Colors.transparent, Colors.white], stops: [.69, 1]).createShader(rect),
                      child: const _Artwork('menu', Rect.fromLTWH(0, 0, 900, 842)))))));
}
