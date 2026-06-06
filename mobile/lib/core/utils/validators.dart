import 'package:reactive_forms/reactive_forms.dart';

class AppValidators {
  static Validator<dynamic> passwordStrength = Validators.delegate(
  (AbstractControl<dynamic> control) {
    final value = control.value as String?;
    if (value == null || value.isEmpty) return null;

    final errors = <String, dynamic>{};

    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      errors['uppercase'] = true;
    }

    if (!RegExp(r'[0-9]').hasMatch(value)) {
      errors['number'] = true;
    }

    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\/~`]').hasMatch(value)) {
      errors['specialCharacter'] = true;
    }

    return errors.isEmpty ? null : {'passwordStrength': errors};
  },
);


  static Validator<dynamic> mustMatch(
      String controlName,
      String matchingControlName,
      ) {
    return Validators.delegate((AbstractControl<dynamic> control) {
      final form = control as FormGroup;

      final controlValue = form.control(controlName).value;
      final matchingValue = form.control(matchingControlName).value;

      if (controlValue != matchingValue) {
        return {'mustMatch': true};
      }

      return null;
    });
  }
}