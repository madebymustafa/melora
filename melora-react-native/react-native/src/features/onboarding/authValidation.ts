/** Local, offline validation rules used by the auth screens. */
export const AuthValidation = {
  /** Number of digits in the verification code. */
  codeLength: 4,
  /** Minimum password length. */
  minPasswordLength: 8,

  isValidEmail(value: string): boolean {
    return /^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/.test(value.trim());
  },

  /** Returns a user-facing message, or `null` when the password is acceptable. */
  passwordIssue(value: string): string | null {
    if ([...value].length < AuthValidation.minPasswordLength) {
      return `Use at least ${AuthValidation.minPasswordLength} characters.`;
    }
    if (!/[A-Za-z]/.test(value) || !/[0-9]/.test(value)) {
      return 'Include at least one letter and one number.';
    }
    return null;
  },
};
