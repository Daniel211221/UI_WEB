package security;

import org.junit.jupiter.api.Test;

import java.util.Arrays;

import static org.junit.jupiter.api.Assertions.*;

class PasswordResetTokensTest {
    @Test
    void generatesHighEntropyUrlSafeTokens() {
        String first = PasswordResetTokens.generate();
        String second = PasswordResetTokens.generate();

        assertEquals(43, first.length());
        assertTrue(PasswordResetTokens.isValidFormat(first));
        assertTrue(PasswordResetTokens.isValidFormat(second));
        assertNotEquals(first, second);
    }

    @Test
    void storesOnlyStableSha256DigestAndRejectsMalformedTokens() {
        String token = PasswordResetTokens.generate();
        byte[] first = PasswordResetTokens.digest(token);
        byte[] second = PasswordResetTokens.digest(token);
        try {
            assertEquals(32, first.length);
            assertArrayEquals(first, second);
            assertFalse(Arrays.equals(first, token.getBytes(java.nio.charset.StandardCharsets.US_ASCII)));
        } finally {
            Arrays.fill(first, (byte) 0);
            Arrays.fill(second, (byte) 0);
        }
        assertFalse(PasswordResetTokens.isValidFormat("short"));
        assertThrows(IllegalArgumentException.class, () -> PasswordResetTokens.digest("bad-token"));
    }
}
