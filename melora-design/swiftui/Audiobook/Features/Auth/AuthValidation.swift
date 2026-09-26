import Foundation

/// Local, offline validation rules used by the auth screens.
enum AuthValidation {
    /// Number of digits in the verification code.
    static let codeLength = 4
    /// Minimum password length.
    static let minPasswordLength = 8

    static func isValidEmail(_ value: String) -> Bool {
        let trimmed = value.trimmingCharacters(in: .whitespaces)
        return trimmed.wholeMatch(of: /[A-Z0-9a-z._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}/) != nil
    }

    /// Returns a user-facing message, or `nil` when the password is acceptable.
    static func passwordIssue(_ value: String) -> String? {
        if value.count < minPasswordLength {
            return "Use at least \(minPasswordLength) characters."
        }
        if value.firstMatch(of: /[A-Za-z]/) == nil || value.firstMatch(of: /[0-9]/) == nil {
            return "Include at least one letter and one number."
        }
        return nil
    }
}
