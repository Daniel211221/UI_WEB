package security;

import org.bouncycastle.crypto.generators.Argon2BytesGenerator;
import org.bouncycastle.crypto.params.Argon2Parameters;

import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Arrays;
import java.util.Base64;
import java.util.concurrent.Semaphore;
import java.util.concurrent.TimeUnit;

/**
 * Argon2id password hashing using the PHC string format.
 * Parameters: v=19, m=19456 KiB, t=2, p=1, 16-byte random salt, 32-byte output.
 */
public final class PasswordHasher {
    public static final int MEMORY_KIB = 19_456;
    public static final int ITERATIONS = 2;
    public static final int PARALLELISM = 1;
    private static final int SALT_BYTES = 16;
    private static final int HASH_BYTES = 32;
    private static final int MAX_PASSWORD_CHARS = 256;
    private static final int MAX_ENCODED_LENGTH = 255;
    private static final SecureRandom SECURE_RANDOM = new SecureRandom();
    // At most three KDF operations concurrently. The current policy uses about 57 MiB total;
    // parser bounds keep a future stronger hash below about 96 MiB total (32 MiB per slot).
    private static final Semaphore KDF_SLOTS = new Semaphore(3, true);
    private static final Base64.Encoder PHC_ENCODER = Base64.getEncoder().withoutPadding();
    private static final Base64.Decoder PHC_DECODER = Base64.getDecoder();

    private PasswordHasher() {
    }

    public static String hash(String password) {
        if (password == null) {
            throw new IllegalArgumentException("Password must not be null.");
        }
        char[] chars = password.toCharArray();
        try {
            return hash(chars);
        } finally {
            Arrays.fill(chars, '\0');
        }
    }

    /** Hashes a caller-owned character array without modifying it. */
    public static String hash(char[] password) {
        if (password == null || password.length == 0 || password.length > MAX_PASSWORD_CHARS) {
            throw new IllegalArgumentException("Password length is invalid.");
        }

        char[] passwordCopy = password.clone();
        byte[] salt = new byte[SALT_BYTES];
        byte[] derived = new byte[HASH_BYTES];
        SECURE_RANDOM.nextBytes(salt);
        try {
            derive(passwordCopy, salt, MEMORY_KIB, ITERATIONS, PARALLELISM, derived);
            String encoded = "$argon2id$v=19$m=" + MEMORY_KIB
                    + ",t=" + ITERATIONS + ",p=" + PARALLELISM
                    + "$" + PHC_ENCODER.encodeToString(salt)
                    + "$" + PHC_ENCODER.encodeToString(derived);
            if (encoded.length() > MAX_ENCODED_LENGTH) {
                throw new IllegalStateException("Encoded password hash exceeds database column capacity.");
            }
            return encoded;
        } finally {
            Arrays.fill(passwordCopy, '\0');
            Arrays.fill(salt, (byte) 0);
            Arrays.fill(derived, (byte) 0);
        }
    }

    public static boolean verify(String password, String encodedHash) {
        if (password == null || password.length() > MAX_PASSWORD_CHARS) {
            return false;
        }
        char[] chars = password.toCharArray();
        try {
            return verify(chars, encodedHash);
        } finally {
            Arrays.fill(chars, '\0');
        }
    }

    public static boolean verify(char[] password, String encodedHash) {
        if (password == null || password.length == 0 || password.length > MAX_PASSWORD_CHARS) {
            return false;
        }

        ParsedHash parsed = parse(encodedHash);
        if (parsed == null) {
            return false;
        }

        char[] passwordCopy = password.clone();
        byte[] actual = new byte[parsed.hash.length];
        try {
            derive(passwordCopy, parsed.salt, parsed.memoryKiB, parsed.iterations,
                    parsed.parallelism, actual);
            return MessageDigest.isEqual(parsed.hash, actual);
        } catch (RuntimeException ex) {
            return false;
        } finally {
            Arrays.fill(passwordCopy, '\0');
            Arrays.fill(actual, (byte) 0);
            Arrays.fill(parsed.salt, (byte) 0);
            Arrays.fill(parsed.hash, (byte) 0);
        }
    }

    /** Returns true only for a structurally valid Argon2id PHC string we can safely verify. */
    public static boolean isEncodedHash(String encodedHash) {
        ParsedHash parsed = parse(encodedHash);
        if (parsed == null) {
            return false;
        }
        Arrays.fill(parsed.salt, (byte) 0);
        Arrays.fill(parsed.hash, (byte) 0);
        return true;
    }

    private static void derive(char[] password, byte[] salt, int memoryKiB,
                               int iterations, int parallelism, byte[] output) {
        Argon2Parameters.Builder builder = new Argon2Parameters.Builder(Argon2Parameters.ARGON2_id)
                .withVersion(Argon2Parameters.ARGON2_VERSION_13)
                .withIterations(iterations)
                .withMemoryAsKB(memoryKiB)
                .withParallelism(parallelism)
                .withSalt(salt);
        Argon2Parameters parameters = builder.build();
        boolean acquired = false;
        try {
            acquired = KDF_SLOTS.tryAcquire(15, TimeUnit.SECONDS);
            if (!acquired) {
                throw new IllegalStateException("Password hashing capacity is temporarily busy.");
            }
            Argon2BytesGenerator generator = new Argon2BytesGenerator();
            generator.init(parameters);
            generator.generateBytes(password, output);
        } catch (InterruptedException ex) {
            Thread.currentThread().interrupt();
            throw new IllegalStateException("Password hashing was interrupted.", ex);
        } finally {
            parameters.clear();
            builder.clear();
            if (acquired) {
                KDF_SLOTS.release();
            }
        }
    }

    private static ParsedHash parse(String encoded) {
        if (encoded == null || encoded.length() < 70 || encoded.length() > MAX_ENCODED_LENGTH) {
            return null;
        }
        try {
            String[] parts = encoded.split("\\$", -1);
            if (parts.length != 6 || !parts[0].isEmpty()
                    || !"argon2id".equals(parts[1]) || !"v=19".equals(parts[2])) {
                return null;
            }

            int memory = -1;
            int iterations = -1;
            int parallelism = -1;
            int seen = 0;
            String[] parameters = parts[3].split(",", -1);
            if (parameters.length != 3) {
                return null;
            }
            for (String parameter : parameters) {
                String[] pair = parameter.split("=", -1);
                if (pair.length != 2) {
                    return null;
                }
                switch (pair[0]) {
                    case "m" -> {
                        if ((seen & 1) != 0) return null;
                        seen |= 1;
                        memory = Integer.parseInt(pair[1]);
                    }
                    case "t" -> {
                        if ((seen & 2) != 0) return null;
                        seen |= 2;
                        iterations = Integer.parseInt(pair[1]);
                    }
                    case "p" -> {
                        if ((seen & 4) != 0) return null;
                        seen |= 4;
                        parallelism = Integer.parseInt(pair[1]);
                    }
                    default -> { return null; }
                }
            }
            if (seen != 7) {
                return null;
            }

            // Do not accept a lower-cost Argon2 hash that silently weakens the current
            // policy. The upper bounds also limit CPU/memory cost for corrupted DB values.
            if (memory < MEMORY_KIB || memory > 32_768
                    || iterations < ITERATIONS || iterations > 4
                    || parallelism < PARALLELISM || parallelism > 2) {
                return null;
            }

            if (!parts[4].matches("[A-Za-z0-9+/]+") || !parts[5].matches("[A-Za-z0-9+/]+")) {
                return null;
            }
            byte[] salt = PHC_DECODER.decode(parts[4]);
            byte[] hash = PHC_DECODER.decode(parts[5]);
            if (salt.length < 16 || salt.length > 32 || hash.length < 32 || hash.length > 64
                    || !PHC_ENCODER.encodeToString(salt).equals(parts[4])
                    || !PHC_ENCODER.encodeToString(hash).equals(parts[5])) {
                Arrays.fill(salt, (byte) 0);
                Arrays.fill(hash, (byte) 0);
                return null;
            }
            return new ParsedHash(memory, iterations, parallelism, salt, hash);
        } catch (IllegalArgumentException ex) {
            return null;
        }
    }

    private record ParsedHash(int memoryKiB, int iterations, int parallelism,
                              byte[] salt, byte[] hash) {
    }
}
