package security;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class PasswordPolicyTest {
    @Test
    void acceptsCurrentPolicyExamples() {
        assertTrue(PasswordPolicy.isValid("Example@123"));
        assertTrue(PasswordPolicy.isValid("A1b2c3#4"));
    }

    @Test
    void rejectsMissingDigitOrSymbolOrInvalidCharacters() {
        assertFalse(PasswordPolicy.isValid("Example@@"));
        assertFalse(PasswordPolicy.isValid("Example123"));
        assertFalse(PasswordPolicy.isValid("Example 1@"));
        assertFalse(PasswordPolicy.isValid("Mậtkhẩu@123"));
    }

    @Test
    void rejectsNullTooShortAndTooLongValues() {
        assertFalse(PasswordPolicy.isValid(null));
        assertFalse(PasswordPolicy.isValid("A1@"));
        assertFalse(PasswordPolicy.isValid("A".repeat(129) + "1@"));
    }
}
