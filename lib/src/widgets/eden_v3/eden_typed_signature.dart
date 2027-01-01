import 'package:flutter/material.dart';

import '../../theme/brand/eden_brand_tokens.dart';
import '../../theme/brand/eden_surface_v3_tokens.dart';
import '../eden_field_purpose.dart';
import '../eden_phone_shell/eden_phone_shell_style.dart';

/// The "Type name" signature from the approved Round 6 Sign board, in the
/// Eden UI v3 look: a name field, a large italic preview of the name, and an
/// agreement that typing it is a signature.
///
/// New in v3, so always v3. Every word is the caller's ([nameLabel],
/// [agreeLabel]), and so are the name and the agreement: the app decides when
/// signing is allowed. The Draw / Type switch above it is the app's; the drawn
/// pad stays `EdenSignatureCapturePage`.
class EdenTypedSignature extends StatefulWidget {
  const EdenTypedSignature({
    super.key,
    required this.nameLabel,
    required this.name,
    required this.onNameChanged,
    required this.agreeLabel,
    required this.agreed,
    required this.onAgreedChanged,
  });

  /// The field's label, such as "Full name".
  final String nameLabel;

  /// The typed name.
  final String name;

  /// Called as the name is typed.
  final ValueChanged<String> onNameChanged;

  /// The agreement, such as "I agree that typing my name is my signature."
  final String agreeLabel;

  /// Whether the signer has agreed.
  final bool agreed;

  /// Called with the value a tap asks for.
  final ValueChanged<bool> onAgreedChanged;

  @override
  State<EdenTypedSignature> createState() => _EdenTypedSignatureState();
}

class _EdenTypedSignatureState extends State<EdenTypedSignature> {
  late final TextEditingController _c = TextEditingController(
    text: widget.name,
  );

  @override
  void didUpdateWidget(EdenTypedSignature old) {
    super.didUpdateWidget(old);
    if (widget.name != _c.text) _c.text = widget.name;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final EdenBrandTokens t = context.edenBrandTokens;
    final EdenSurfaceV3Tokens s = context.edenSurfaceV3;
    final OutlineInputBorder edge = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: s.controlEdge),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          widget.nameLabel,
          style: edenPhoneText(14, FontWeight.w600, t.text),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _c,
          onChanged: widget.onNameChanged,
          // The signer's full name: autofill offers it and the keyboard is
          // the name keyboard.
          autofillHints: EdenFieldPurpose.personName.semantics.autofillHints,
          keyboardType: EdenFieldPurpose.personName.semantics.keyboardType,
          textCapitalization: TextCapitalization.words,
          style: edenPhoneText(16, FontWeight.w500, t.text),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: t.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            border: edge,
            enabledBorder: edge,
            focusedBorder: edge.copyWith(
              borderSide: BorderSide(color: s.focusRing, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 88),
          child: DecoratedBox(
            key: const ValueKey<String>('eden-typed-signature-preview'),
            decoration: BoxDecoration(
              color: t.surface,
              border: Border.all(color: t.border),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Center(
                heightFactor: 1,
                child: widget.name.isEmpty
                    ? const SizedBox(height: 72)
                    : Text(
                        widget.name,
                        textAlign: TextAlign.center,
                        style: edenPhoneText(
                          28,
                          FontWeight.w500,
                          t.text,
                          height: 1.2,
                        ).copyWith(fontStyle: FontStyle.italic),
                      ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          container: true,
          checked: widget.agreed,
          label: widget.agreeLabel,
          excludeSemantics: true,
          child: Material(
            key: const ValueKey<String>('eden-typed-signature-agree'),
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () => widget.onAgreedChanged(!widget.agreed),
              borderRadius: BorderRadius.circular(8),
              overlayColor: edenNeutralOverlay(t),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: kEdenPhoneMinTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: <Widget>[
                      SizedBox.square(
                        dimension: 24,
                        child: DecoratedBox(
                          key: const ValueKey<String>(
                            'eden-typed-signature-box',
                          ),
                          decoration: BoxDecoration(
                            color: widget.agreed ? t.text : t.surface,
                            border: Border.all(
                              color: widget.agreed ? t.text : s.controlEdge,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: widget.agreed
                              ? Icon(Icons.check, size: 16, color: t.surface)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.agreeLabel,
                          style: edenPhoneText(15, FontWeight.w500, t.text),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
