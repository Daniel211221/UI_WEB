package dal;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.Objects;

/**
 * Establishes the SQL Server transaction required by transaction-owned application locks.
 *
 * The deployed Microsoft SQL Server JDBC connection switches the session's
 * IMPLICIT_TRANSACTIONS option when JDBC auto-commit is disabled. An EXEC of
 * sp_getapplock does not itself start an implicit T-SQL transaction, so the lock
 * must be preceded by an explicit BEGIN.
 */
final class SqlServerTransactionBootstrap {
    private SqlServerTransactionBootstrap() {
    }

    static void beginExplicitTransactionForApplicationLock(Connection connection)
            throws SQLException {
        Objects.requireNonNull(connection, "connection");

        int before = readTransactionCount(connection);
        if (before != 0) {
            throw new SQLException("Không thể mở transaction Behavior: connection đã có @@TRANCOUNT="
                    + before + ". Từ chối tạo nested transaction.");
        }

        try (Statement statement = connection.createStatement()) {
            statement.execute("SET IMPLICIT_TRANSACTIONS OFF;");
            statement.execute("BEGIN TRANSACTION;");
        }

        int after = readTransactionCount(connection);
        if (after != 1) {
            throw new SQLException("Không mở được đúng một transaction cho Behavior application lock; @@TRANCOUNT="
                    + after + ".");
        }
    }

    private static int readTransactionCount(Connection connection) throws SQLException {
        try (Statement statement = connection.createStatement();
             ResultSet resultSet = statement.executeQuery("SELECT @@TRANCOUNT;")) {
            if (!resultSet.next()) {
                throw new SQLException("SQL Server không trả về @@TRANCOUNT.");
            }
            return resultSet.getInt(1);
        }
    }
}
