import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';

/// The phase card from the approved Round 6 Job, Sign and Finish boards, in
/// the Eden UI v3 look (eden-ui-flutter#96): one card per phase ("On Site",
/// "Wrap-up") whose header folds the phase's rows in and out.
///
/// New in v3, so always v3. The rows are the caller's, usually
/// `EdenChecklistRow`s, stacked with a hairline between them. Every word is
/// the caller's: [title], and [summary] such as "2 of 4".
///
/// Uncontrolled by default, starting from [initiallyExpanded]. Pass
/// [expanded] to control it: a tap then only calls [onExpandedChanged].
class EdenChecklistGroup extends StatefulWidget {
  const EdenChecklistGroup({
    super.key,
    required this.title,
    required this.children,
    this.summary,
    this.initiallyExpanded = true,
    this.expanded,
    this.onExpandedChanged,
  });

  /// The phase name.
  final String title;

  /// A quieter line at the right of the header, such as "2 of 4".
  final String? summary;

  /// The phase's rows.
  final List<Widget> children;

  /// Where an uncontrolled card starts.
  final bool initiallyExpanded;

  /// When given, the card is controlled and shows this.
  final bool? expanded;

  /// Called with the value a tap asks for.
  final ValueChanged<bool>? onExpandedChanged;

  @override
  State<EdenChecklistGroup> createState() => _EdenChecklistGroupState();
}

class _EdenChecklistGroupState extends State<EdenChecklistGroup>
    with SingleTickerProviderStateMixin {
  late bool _open = widget.expanded ?? widget.initiallyExpanded;
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 120),
    value: _open ? 1 : 0,
  );

  @override
  void didUpdateWidget(EdenChecklistGroup old) {
    super.didUpdateWidget(old);
    final bool? e = widget.expanded;
    if (e != null && e != _open) _set(e);
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  void _set(bool open) {
    setState(() => _open = open);
    open ? _turn.forward() : _turn.reverse();
  }

  void _tap() {
    final bool want = !_open;
    widget.onExpandedChanged?.call(want);
    if (widget.expanded == null) _set(want);
  }

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final String? sum = widget.summary;
    final BorderRadius radius = BorderRadius.circular(12);

    final Widget header = Semantics(
      container: true,
      button: true,
      expanded: _open,
      label: <String>[widget.title, ?sum].join(', '),
      excludeSemantics: true,
      child: DecoratedBox(
        key: const ValueKey<String>('eden-checklist-group-header'),
        decoration: BoxDecoration(
          color: t.bg,
          border: _open ? Border(bottom: BorderSide(color: t.border)) : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: _tap,
            overlayColor: edenNeutralOverlay(t),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: kEdenPhoneMinTarget),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: edenPhoneText(16, FontWeight.w700, t.text),
                      ),
                    ),
                    if (sum != null) ...<Widget>[
                      const SizedBox(width: 10),
                      Text(
                        sum,
                        style: edenPhoneText(
                          14,
                          FontWeight.w400,
                          t.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(width: 10),
                    RotationTransition(
                      key: const ValueKey<String>(
                        'eden-checklist-group-chevron',
                      ),
                      turns: Tween<double>(begin: 0, end: 0.25).animate(_turn),
                      child: Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: t.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return DecoratedBox(
      key: const ValueKey<String>('eden-checklist-group'),
      decoration: BoxDecoration(
        color: t.surface,
        border: Border.all(color: t.border),
        borderRadius: radius,
      ),
      // Inset by the border so the header's fill never paints over the
      // card's outline (a folded card would otherwise have none).
      child: Padding(
        padding: const EdgeInsets.all(1),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              header,
              if (_open)
                for (int i = 0; i < widget.children.length; i++) ...<Widget>[
                  if (i > 0) Divider(height: 1, thickness: 1, color: t.border),
                  widget.children[i],
                ],
            ],
          ),
        ),
      ),
    );
  }
}
