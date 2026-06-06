import 'package:reactive_forms/reactive_forms.dart';

class AppValidators {
  static Map<String, dynamic>? passwordStrength(AbstractControl control) {
    final value = control.value as String?;
    if (value == null || value.isEmpty) return null;

    final errors = <String, dynamic>{};

    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      errors['uppercase'] = true;
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      errors['number'] = true;
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\\/~`]').hasMatch(value)) {
      errors['specialCharacter'] = true;
    }

    return errors.isEmpty ? null : {'passwordStrength': errors};
  }

  static ValidatorFunction mustMatch(String controlName, String matchingControlName) {
    return (AbstractControl control) {
      final form = control as FormGroup;
      final controlValue = form.control(controlName).value;
      final matchingValue = form.control(matchingControlName).value;

      if (controlValue != matchingValue) {
        form.control(matchingControlName).setErrors({'mustMatch': true});
        return {'mustMatch': true};
      } else {
        form.control(matchingControlName).removeError('mustMatch');
        return null;
      }
    };
  }
}
