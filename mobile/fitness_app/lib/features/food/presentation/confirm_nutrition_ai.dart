import 'package:flutter/material.dart';

import '../../../shared/app_language.dart';

Future<bool> confirmNutritionAi(
    BuildContext context, AppStrings strings) async {
  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(strings.isEnglish
              ? 'Send to AI for analysis?'
              : '¿Enviar a la IA para analizar?'),
          content: Text(strings.isEnglish
              ? 'Killogram may send the image and the nutrition details you enter to OpenRouter and its AI provider. Avoid including faces or personal information. You can enter the values manually instead.'
              : 'Killogram puede enviar la imagen y los datos de nutrición ingresados a OpenRouter y al proveedor de IA. Evitá incluir caras o información personal. También podés ingresar los valores a mano.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(strings.cancelButton),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                  strings.isEnglish ? 'Allow and send' : 'Permitir y enviar'),
            ),
          ],
        ),
      ) ??
      false;
}
