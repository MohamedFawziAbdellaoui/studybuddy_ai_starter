import 'package:flutter/material.dart';

/// Champ mot de passe avec bouton afficher / masquer.
///
/// Stateful uniquement pour l'état visuel (masqué ou non), ce que les règles
/// du projet autorisent. La valeur sort uniquement par [onSaved].
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.validator,
    required this.onSaved,
    this.onSubmitted,
    this.enabled = true,
  });

  final FormFieldValidator<String> validator;
  final FormFieldSetter<String> onSaved;
  final VoidCallback? onSubmitted;
  final bool enabled;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      enabled: widget.enabled,
      obscureText: _obscured,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.password],
      onFieldSubmitted: (_) => widget.onSubmitted?.call(),
      decoration: InputDecoration(
        labelText: 'Mot de passe',
        prefixIcon: const Icon(Icons.lock_outline),
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          tooltip: _obscured ? 'Afficher' : 'Masquer',
          icon: Icon(_obscured ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _obscured = !_obscured),
        ),
      ),
      validator: widget.validator,
      onSaved: widget.onSaved,
    );
  }
}
