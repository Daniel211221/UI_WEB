package security;

/** Server-side password policy shared by registration, password change and reset. */
public final class PasswordPolicy {
    private PasswordPolicy() {
    }

    /**
     * Preserves the existing registration policy (ASCII letters, digits and !@#$%^&*),
     * adds an explicit maximum length, and applies it consistently to all password writes.
     */
    public static boolean isValid(String password) {
        if (password == null || password.length() < 8 || password.length() > 128) {
            return false;
        }
        boolean hasDigit = false;
        boolean hasSymbol = false;
        for (int i = 0; i < password.length(); i++) {
            char c = password.charAt(i);
            if (c >= '0' && c <= '9') {
                hasDigit = true;
            } else if ((c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z')) {
                // Allowed ASCII letter.
            } else if ("!@#$%^&*".indexOf(c) >= 0) {
                hasSymbol = true;
            } else {
                return false;
            }
        }
        return hasDigit && hasSymbol;
    }

    public static String validationMessage() {
        return "Mật khẩu dài 8–128 ký tự; chỉ dùng chữ cái ASCII, chữ số và ký tự đặc biệt (!@#$%^&*), có ít nhất một số và một ký tự đặc biệt.";
    }
}
