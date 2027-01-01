import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_field_tokens.dart';
import '../../theme/brand/eden_surface_v3_tokens.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';

/// Where a step stands, as one segment of the dock's progress bar.
enum EdenDockStepState {
  /// Finished: the field done colour.
  done,

  /// The step the person is on: text ink, and taller than the rest.
  current,

  /// Finished on the phone but not synced yet: dashed.
  waiting,

  /// Still to do: the border colour.
  todo,
}

/// One step of an [EdenDockProgress].
@immutable
class EdenDockStep {
  const EdenDockStep(this.state, {required this.semanticLabel});

  /// Where the step stands.
  final EdenDockStepState state;

  /// What a screen reader says for the segment, such as "Sign, now". The
  /// caller's words: the bar itself is only colour.
  final String semanticLabel;
}

/// The dock's progress: a segmented bar over a label line.
@immutable
class EdenDockProgress {
  const EdenDockProgress({
    required this.steps,
    required this.label,
    this.count,
    this.next,
  });

  /// One segment per step, in order.
  final List<EdenDockStep> steps;

  /// The bold words that start the label line, such as "Checklist".
  final String label;

  /// A quieter count after the label, such as "3 of 7".
  final String? count;

  /// What comes next, at the end of the line. One line, ellipsized.
  final String? next;
}

/// The tone of an [EdenDockNote].
enum EdenDockNoteTone {
  /// Something stops the next step: the late look.
  blocked,

  /// The next step is ready: the quiet "now" fill with done ink.
  ready,

  /// Plain information.
  neutral,
}

/// One line telling the person why the next step is what it is.
@immutable
class EdenDockNote {
  const EdenDockNote(
    this.text, {
    this.tone = EdenDockNoteTone.neutral,
    this.icon,
  });

  /// The words.
  final String text;

  /// How it reads.
  final EdenDockNoteTone tone;

  /// Replaces the tone's default icon.
  final IconData? icon;
}

/// A dock button: the primary or the secondary.
@immutable
class EdenDockAction {
  const EdenDockAction({required this.label, this.onPressed});

  /// The words on the button.
  final String label;

  /// Fires on tap. Null shows the button disabled.
  final VoidCallback? onPressed;
}

/// The square button at the start of the action row (Places on the boards).
@immutable
class EdenDockSideAction {
  const EdenDockSideAction({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
  });

  /// The icon.
  final IconData icon;

  /// What a screen reader says, also its tooltip.
  final String semanticLabel;

  /// Fires on tap.
  final VoidCallback onPressed;
}

/// The next-step dock from the approved Round 6 phone boards (My Day, Job,
/// Sign, Pay, Finish), in the Eden UI v3 look (eden-ui-flutter#92).
///
/// New in v3, so always v3. From the top, every part but the primary is
/// optional: a segmented [progress] bar with its label line, a [note] that
/// says why the next step is what it is, and the action row: a square [side]
/// button, the [primary] and a [secondary].
///
/// Every word is the caller's. Buttons are 56 tall. It never shows a toast:
/// put an inline Undo in the page instead.
class EdenNextStepDock extends StatelessWidget {
  const EdenNextStepDock({
    super.key,
    required this.primary,
    this.secondary,
    this.side,
    this.progress,
    this.note,
  });

  /// The next step's button.
  final EdenDockAction primary;

  /// A second, outlined button beside the primary.
  final EdenDockAction? secondary;

  /// The square button before the primary.
  final EdenDockSideAction? side;

  /// The steps bar and label line.
  final EdenDockProgress? progress;

  /// The reason line.
  final EdenDockNote? note;

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final EdenSurfaceV3Tokens s = context.edenSurfaceV3;
    final Brightness mode = Theme.of(context).brightness;
    final EdenDockProgress? p = progress;
    final EdenDockNote? n = note;

    final List<Widget> parts = <Widget>[
      if (p != null) ...<Widget>[
        _StepsBar(steps: p.steps, tokens: t, mode: mode),
        _LabelLine(progress: p, tokens: t),
      ],
      if (n != null) _Note(note: n, tokens: t, surface: s, mode: mode),
      _ActionRow(
        side: side,
        primary: primary,
        secondary: secondary,
        tokens: t,
        surface: s,
      ),
    ];

    return DecoratedBox(
      key: const ValueKey<String>('eden-next-step-dock'),
      decoration: BoxDecoration(
        color: t.surface,
        border: Border(top: BorderSide(color: t.border)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: mode == Brightness.dark
                ? const Color(0x40000000)
                : const Color(0x0F111928),
            offset: const Offset(0, -6),
            blurRadius: 16,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (int i = 0; i < parts.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(height: 10),
                parts[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StepsBar extends StatelessWidget {
  const _StepsBar({
    required this.steps,
    required this.tokens,
    required this.mode,
  });

  final List<EdenDockStep> steps;
  final EdenBrandTokens tokens;
  final Brightness mode;

  @override
  Widget build(BuildContext context) {
    final EdenFieldStatusColors done = edenFieldStatusColors(
      EdenFieldStatus.done,
      mode,
    );
    final Color waiting = edenFieldStatusColors(
      EdenFieldStatus.waiting,
      mode,
    ).dot;
    return SizedBox(
      height: 8,
      child: Row(
        children: <Widget>[
          for (int i = 0; i < steps.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Semantics(
                label: steps[i].semanticLabel,
                child: Center(
                  child: SizedBox(
                    height: steps[i].state == EdenDockStepState.current ? 8 : 6,
                    width: double.infinity,
                    child: DecoratedBox(
                      key: ValueKey<String>('eden-next-step-dock-step-$i'),
                      decoration: BoxDecoration(
                        color: switch (steps[i].state) {
                          EdenDockStepState.done => done.dot,
                          EdenDockStepState.current => tokens.text,
                          EdenDockStepState.waiting => null,
                          EdenDockStepState.todo => tokens.border,
                        },
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: steps[i].state == EdenDockStepState.waiting
                          ? CustomPaint(painter: _Dashes(waiting))
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 4 on, 4 off, the boards' `repeating-linear-gradient`.
class _Dashes extends CustomPainter {
  const _Dashes(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;
    for (double x = 0; x < size.width; x += 8) {
      canvas.drawRect(
        Rect.fromLTWH(x, 0, (size.width - x).clamp(0, 4), size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => old.color != color;
}

class _LabelLine extends StatelessWidget {
  const _LabelLine({required this.progress, required this.tokens});

  final EdenDockProgress progress;
  final EdenBrandTokens tokens;

  @override
  Widget build(BuildContext context) {
    final TextStyle quiet = edenPhoneText(
      14,
      FontWeight.w400,
      tokens.textSecondary,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: <Widget>[
        Text(
          progress.label,
          style: edenPhoneText(15, FontWeight.w700, tokens.text),
        ),
        if (progress.count != null) ...<Widget>[
          const SizedBox(width: 8),
          Text(progress.count!, style: quiet),
        ],
        const SizedBox(width: 8),
        Expanded(
          child: progress.next == null
              ? const SizedBox.shrink()
              : Text(
                  progress.next!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: quiet,
                ),
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({
    required this.note,
    required this.tokens,
    required this.surface,
    required this.mode,
  });

  final EdenDockNote note;
  final EdenBrandTokens tokens;
  final EdenSurfaceV3Tokens surface;
  final Brightness mode;

  @override
  Widget build(BuildContext context) {
    final (Color fill, Color ink, IconData icon, FontWeight weight) =
        switch (note.tone) {
          EdenDockNoteTone.blocked => (
            surface.lateBg,
            surface.lateInk,
            Icons.error_outline,
            FontWeight.w500,
          ),
          EdenDockNoteTone.ready => (
            surface.nowFill,
            edenFieldStatusColors(EdenFieldStatus.done, mode).ink,
            Icons.check,
            FontWeight.w600,
          ),
          EdenDockNoteTone.neutral => (
            surface.selectedFill,
            tokens.text,
            Icons.info_outline,
            FontWeight.w500,
          ),
        };
    return DecoratedBox(
      key: const ValueKey<String>('eden-next-step-dock-note'),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(note.icon ?? icon, size: 18, color: ink),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                note.text,
                style: edenPhoneText(15, weight, ink, height: 1.35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.side,
    required this.primary,
    required this.secondary,
    required this.tokens,
    required this.surface,
  });

  final EdenDockSideAction? side;
  final EdenDockAction primary;
  final EdenDockAction? secondary;
  final EdenBrandTokens tokens;
  final EdenSurfaceV3Tokens surface;

  @override
  Widget build(BuildContext context) {
    final EdenDockSideAction? sd = side;
    final EdenDockAction? sec = secondary;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (sd != null) ...<Widget>[
            Center(
              child: SizedBox(
                key: const ValueKey<String>('eden-next-step-dock-side'),
                width: 56,
                height: 56,
                child: Tooltip(
                  message: sd.semanticLabel,
                  child: _Tappable(
                    onTap: sd.onPressed,
                    tokens: tokens,
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      border: Border.all(color: tokens.border),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(sd.icon, size: 22, color: tokens.text),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: _DockButton(
              boxKey: const ValueKey<String>('eden-next-step-dock-primary'),
              action: primary,
              tokens: tokens,
              fill: tokens.accent,
              edge: surface.accentEdge,
              ink: tokens.onAccent,
              size: 17,
              weight: FontWeight.w700,
            ),
          ),
          if (sec != null) ...<Widget>[
            const SizedBox(width: 10),
            Expanded(
              child: _DockButton(
                boxKey: const ValueKey<String>('eden-next-step-dock-secondary'),
                action: sec,
                tokens: tokens,
                fill: tokens.surface,
                edge: tokens.border,
                ink: tokens.text,
                size: 16,
                weight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DockButton extends StatelessWidget {
  const _DockButton({
    required this.boxKey,
    required this.action,
    required this.tokens,
    required this.fill,
    required this.edge,
    required this.ink,
    required this.size,
    required this.weight,
  });

  final Key boxKey;
  final EdenDockAction action;
  final EdenBrandTokens tokens;
  final Color fill;
  final Color edge;
  final Color ink;
  final double size;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) {
    final bool enabled = action.onPressed != null;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      child: _Tappable(
        boxKey: boxKey,
        onTap: action.onPressed,
        tokens: tokens,
        decoration: BoxDecoration(
          color: fill,
          border: Border.all(color: edge),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            action.label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: edenPhoneText(
              size,
              weight,
              enabled ? ink : ink.withValues(alpha: 0.38),
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

/// A decorated box with an ink response on top, at least 56 tall.
class _Tappable extends StatelessWidget {
  const _Tappable({
    this.boxKey,
    required this.onTap,
    required this.tokens,
    required this.decoration,
    required this.child,
  });

  final Key? boxKey;
  final VoidCallback? onTap;
  final EdenBrandTokens tokens;
  final BoxDecoration decoration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(12);
    return DecoratedBox(
      key: boxKey,
      decoration: decoration,
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          overlayColor: edenNeutralOverlay(tokens),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
