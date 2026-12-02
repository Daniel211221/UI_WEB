package security;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.Arrays;
import java.util.regex.Pattern;

/** Creates high-entropy, URL-safe, one-time reset tokens and their SHA-256 storage digests. */
public final class PasswordResetTokens {
    private static final SecureRandom RANDOM = new SecureRandom();
    private static final Pattern TOKEN_PATTERN = Pattern.compile("^[A-Za-z0-9_-]{43}$");

    private PasswordResetTokens() {
    }

    /** 32 random bytes encoded as unpadded Base64URL (43 characters). */
    public static String generate() {
        byte[] bytes = new byte[32];
        RANDOM.nextBytes(bytes);
        try {
            return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
        } finally {
            java.util.Arrays.fill(bytes, (byte) 0);
        }
    }

    public static boolean isValidFormat(String token) {
        return token != null && TOKEN_PATTERN.matcher(token).matches();
    }

    /** Store only this digest, never the raw token. */
    public static byte[] digest(String token) {
        if (!isValidFormat(token)) {
            throw new IllegalArgumentException("Invalid reset token format.");
        }
        byte[] tokenBytes = token.getBytes(StandardCharsets.US_ASCII);
        try {
            return MessageDigest.getInstance("SHA-256").digest(tokenBytes);
        } catch (NoSuchAlgorithmException ex) {
            throw new IllegalStateException("SHA-256 is unavailable.", ex);
        } finally {
            Arrays.fill(tokenBytes, (byte) 0);
        }
    }
}
