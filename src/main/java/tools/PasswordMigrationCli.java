package tools;

import security.PasswordHasher;

import java.io.Reader;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

/**
 * One-time, all-or-nothing migration of legacy TEST users to Argon2id.
 * Defaults to dry-run. The only writable target is Technomous_DB_R3_INSTALL_TEST.
 */
public final class PasswordMigrationCli {
    private static final String EXPECTED_DATABASE = "Technomous_DB_R3_INSTALL_TEST";
    private static final int MAX_LEGACY_PASSWORD_CHARS = 100;

    private PasswordMigrationCli() {
    }

    public static void main(String[] args) {
        boolean apply = false;
        if (args.length > 1) {
            usageAndExit();
        }
        if (args.length == 1) {
            if ("--apply".equals(args[0])) {
                apply = true;
            } else if (!"--dry-run".equals(args[0])) {
                usageAndExit();
            }
        }

        int exitCode = run(apply);
        if (exitCode != 0) {
            System.exit(exitCode);
        }
    }

    private static void usageAndExit() {
        System.err.println("Usage: PasswordMigrationCli [--dry-run | --apply]");
        System.exit(2);
    }

    private static int run(boolean apply) {
        List<LegacyUser> legacyUsers = new ArrayList<>();
        int alreadyHashed = 0;

        try {
            String url = requiredEnvironment("DB_URL");
            String username = requiredEnvironment("DB_USER");
            String password = requiredEnvironment("DB_PASSWORD");

            try (Connection connection = DriverManager.getConnection(url, username, password)) {
                connection.setAutoCommit(false);
                try {
                    String actualDatabase;
                    try (Statement statement = connection.createStatement();
                         ResultSet rs = statement.executeQuery("SELECT DB_NAME()")) {
                        if (!rs.next()) {
                            throw new SQLException("Database identity could not be determined.");
                        }
                        actualDatabase = rs.getString(1);
                    }
                    if (!EXPECTED_DATABASE.equals(actualDatabase)) {
                        throw new IllegalStateException("Database guard rejected the connection.");
                    }
                    System.out.println("Database guard passed: " + EXPECTED_DATABASE);

                    String selectSql = "SELECT user_id, [password] FROM dbo.Users WITH (UPDLOCK, HOLDLOCK) ORDER BY user_id";
                    try (Statement statement = connection.createStatement();
                         ResultSet rs = statement.executeQuery(selectSql)) {
                        while (rs.next()) {
                            int userId = rs.getInt("user_id");
                            char[] value = readPassword(rs.getCharacterStream("password"));
                            if (value.length == 0) {
                                Arrays.fill(value, '\0');
                                throw new IllegalStateException("An empty stored password was found; migration stopped.");
                            }

                            // The existing application UserDAO compares raw values directly in SQL,
                            // so every non-encoded credential in this legacy database is plaintext.
                            // This deliberately supports both the older 8-character seed and the
                            // recovered R3 demo seed (13 characters), plus real legacy accounts.
                            // Old Users.password was VARCHAR(100); anything longer must be reviewed.
                            if (value.length > 100) {
                                Arrays.fill(value, '\0');
                                throw new IllegalStateException("A legacy credential exceeds the audited VARCHAR(100) source limit.");
                            }

                            if (startsWithAsciiIgnoreCase(value, "$argon2id$v=19$") && value.length >= 70) {
                                boolean supportedHash;
                                try {
                                    // This String is created only after matching a PHC Argon2id
                                    // version prefix and minimum encoded length; it is not raw data.
                                    supportedHash = PasswordHasher.isEncodedHash(new String(value));
                                } finally {
                                    Arrays.fill(value, '\0');
                                }
                                if (supportedHash) {
                                    alreadyHashed++;
                                    continue;
                                }
                                throw new IllegalStateException("An invalid Argon2id credential was found; no rows were changed.");
                            }
                            if (looksLikeEncodedCredential(value)) {
                                Arrays.fill(value, '\0');
                                throw new IllegalStateException("An unsupported or ambiguous encoded password was found; no rows were changed.");
                            }

                            // The old DAO stored the submitted value unchanged. Preserve it byte-for-byte
                            // in a char[] and hash it during the apply transaction; never log or print it.
                            legacyUsers.add(new LegacyUser(userId, value));
                        }
                    }

                    System.out.println("Accounts already using supported Argon2id: " + alreadyHashed);
                    System.out.println("Legacy accounts eligible for upgrade: " + legacyUsers.size());

                    if (!apply) {
                        connection.rollback();
                        System.out.println("DRY-RUN ONLY: rolled back; no password rows were changed.");
                        return 0;
                    }

                    String updateSql = "UPDATE dbo.Users SET [password] = ? WHERE user_id = ?";
                    try (PreparedStatement update = connection.prepareStatement(updateSql)) {
                        for (LegacyUser legacyUser : legacyUsers) {
                            String encoded = PasswordHasher.hash(legacyUser.password);
                            if (encoded.length() > 255) {
                                throw new IllegalStateException("An encoded hash exceeded the password column capacity.");
                            }
                            update.setString(1, encoded);
                            update.setInt(2, legacyUser.userId);
                            if (update.executeUpdate() != 1) {
                                throw new SQLException("A user row changed while migration locks were held.");
                            }
                            Arrays.fill(legacyUser.password, '\0');
                        }
                    }

                    connection.commit();
                    System.out.println("SUCCESS: upgraded " + legacyUsers.size() + " account(s) to Argon2id.");
                    System.out.println("No plaintext passwords or password hashes were printed.");
                    return 0;
                } catch (Exception ex) {
                    try {
                        connection.rollback();
                    } catch (SQLException rollbackEx) {
                        ex.addSuppressed(rollbackEx);
                    }
                    throw ex;
                }
            }
        } catch (Exception ex) {
            System.err.println("Migration stopped safely. Any open transaction was rolled back; no credential values were logged.");
            System.err.println("Failure category: " + ex.getClass().getSimpleName());
            if (ex instanceof IllegalStateException && ex.getMessage() != null
                    && ex.getMessage().startsWith("Missing required environment variable:")) {
                System.err.println(ex.getMessage());
            }
            return 1;
        } finally {
            for (LegacyUser legacyUser : legacyUsers) {
                Arrays.fill(legacyUser.password, '\0');
            }
        }
    }


    private static boolean looksLikeEncodedCredential(char[] value) {
        if (value == null || value.length == 0) {
            return false;
        }
        // Inspect char[] directly to avoid creating an immutable String copy of a possible
        // encoded credential. Unknown/ambiguous encoded forms fail closed rather than being
        // treated as raw legacy passwords.
        return value[0] == '$' || value[0] == '{'
                || startsWithAsciiIgnoreCase(value, "pbkdf2")
                || startsWithAsciiIgnoreCase(value, "argon2")
                || startsWithAsciiIgnoreCase(value, "bcrypt")
                || startsWithAsciiIgnoreCase(value, "scrypt")
                || startsWithAsciiIgnoreCase(value, "sha256:")
                || startsWithAsciiIgnoreCase(value, "sha-256:")
                || looksLikeBareHexDigest(value);
    }

    /** Reject unlabelled MD5/SHA-style hex digests rather than double-hashing them as passwords. */
    private static boolean looksLikeBareHexDigest(char[] value) {
        if (value.length != 32 && value.length != 40 && value.length != 64
                && value.length != 96 && value.length != 128) {
            return false;
        }
        for (char c : value) {
            boolean hex = (c >= '0' && c <= '9') || (c >= 'a' && c <= 'f')
                    || (c >= 'A' && c <= 'F');
            if (!hex) {
                return false;
            }
        }
        return true;
    }

    private static boolean startsWithAsciiIgnoreCase(char[] value, String prefix) {
        if (value.length < prefix.length()) {
            return false;
        }
        for (int i = 0; i < prefix.length(); i++) {
            char actual = value[i];
            char expected = prefix.charAt(i);
            if (actual >= 'A' && actual <= 'Z') {
                actual = (char) (actual + ('a' - 'A'));
            }
            if (actual != expected) {
                return false;
            }
        }
        return true;
    }

    private static String requiredEnvironment(String key) {
        String value = System.getenv(key);
        if (value == null || value.isBlank()) {
            throw new IllegalStateException("Missing required environment variable: " + key);
        }
        // SQL passwords are opaque credentials: do not trim meaningful leading/trailing spaces.
        return "DB_PASSWORD".equals(key) ? value : value.trim();
    }

    private static char[] readPassword(Reader reader) throws Exception {
        if (reader == null) {
            throw new IllegalStateException("A NULL password row was found; migration stopped.");
        }
        char[] result = new char[MAX_LEGACY_PASSWORD_CHARS + 1];
        char[] chunk = new char[64];
        int count = 0;
        try (reader) {
            int read;
            while ((read = reader.read(chunk)) != -1) {
                if (count + read > MAX_LEGACY_PASSWORD_CHARS) {
                    throw new IllegalStateException("A legacy password exceeds the supported migration limit.");
                }
                System.arraycopy(chunk, 0, result, count, read);
                count += read;
            }
            return Arrays.copyOf(result, count);
        } finally {
            Arrays.fill(result, '\0');
            Arrays.fill(chunk, '\0');
        }
    }

    private static final class LegacyUser {
        private final int userId;
        private final char[] password;

        private LegacyUser(int userId, char[] password) {
            this.userId = userId;
            this.password = password;
        }
    }
}
