import 'package:flutter/material.dart';

import '../../domain/validators/auth_validators.dart';

/// Champ e-mail : sa valeur sort uniquement par [onSaved].
class EmailField extends StatelessWidget {
  const EmailField({super.key, required this.onSaved, this.enabled = true});

  final FormFieldSetter<String> onSaved;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      enabled: enabled,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autocorrect: false,
      autofillHints: const [AutofillHints.email],
      decoration: const InputDecoration(
        labelText: 'E-mail',
        hintText: 'vous@exemple.com',
        prefixIcon: Icon(Icons.email_outlined),
        border: OutlineInputBorder(),
      ),
      validator: AuthValidators.email,
      onSaved: onSaved,
    );
  }
}
