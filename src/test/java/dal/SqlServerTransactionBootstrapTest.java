package dal;

import org.junit.jupiter.api.Test;

import java.lang.reflect.Proxy;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

class SqlServerTransactionBootstrapTest {

    @Test
    void disablesImplicitModeBeginsOneExplicitTransactionAndChecksIt() throws Exception {
        List<String> executedSql = new ArrayList<>();
        Connection connection = fakeConnection(executedSql, 0, 1);

        SqlServerTransactionBootstrap.beginExplicitTransactionForApplicationLock(connection);

        assertEquals(List.of(
                "SELECT @@TRANCOUNT;",
                "SET IMPLICIT_TRANSACTIONS OFF;",
                "BEGIN TRANSACTION;",
                "SELECT @@TRANCOUNT;"
        ), executedSql);
    }

    @Test
    void rejectsAConnectionThatAlreadyHasAnOpenTransaction() {
        List<String> executedSql = new ArrayList<>();
        Connection connection = fakeConnection(executedSql, 1, 1);

        assertThrows(SQLException.class,
                () -> SqlServerTransactionBootstrap.beginExplicitTransactionForApplicationLock(connection));

        assertEquals(List.of("SELECT @@TRANCOUNT;"), executedSql,
                "Must not create a nested transaction or continue to the application lock.");
    }

    @Test
    void rejectsAnUnexpectedTransactionCountAfterBegin() {
        List<String> executedSql = new ArrayList<>();
        Connection connection = fakeConnection(executedSql, 0, 2);

        assertThrows(SQLException.class,
                () -> SqlServerTransactionBootstrap.beginExplicitTransactionForApplicationLock(connection));

        assertEquals("BEGIN TRANSACTION;", executedSql.get(2));
    }

    private static Connection fakeConnection(List<String> executedSql,
                                             int initialCount,
                                             int countAfterBegin) {
        final int[] queryCount = {0};

        ResultSet resultSet = (ResultSet) Proxy.newProxyInstance(
                ResultSet.class.getClassLoader(), new Class<?>[]{ResultSet.class},
                (proxy, method, args) -> switch (method.getName()) {
                    case "next" -> true;
                    case "getInt" -> queryCount[0]++ == 0 ? initialCount : countAfterBegin;
                    case "close" -> null;
                    case "isClosed" -> false;
                    case "unwrap" -> throw new SQLException("Not a wrapper.");
                    case "isWrapperFor" -> false;
                    default -> defaultValue(method.getReturnType());
                });

        Statement statement = (Statement) Proxy.newProxyInstance(
                Statement.class.getClassLoader(), new Class<?>[]{Statement.class},
                (proxy, method, args) -> switch (method.getName()) {
                    case "execute" -> {
                        executedSql.add((String) args[0]);
                        yield false;
                    }
                    case "executeQuery" -> {
                        executedSql.add((String) args[0]);
                        yield resultSet;
                    }
                    case "close" -> null;
                    case "isClosed" -> false;
                    case "unwrap" -> throw new SQLException("Not a wrapper.");
                    case "isWrapperFor" -> false;
                    default -> defaultValue(method.getReturnType());
                });

        return (Connection) Proxy.newProxyInstance(
                Connection.class.getClassLoader(), new Class<?>[]{Connection.class},
                (proxy, method, args) -> switch (method.getName()) {
                    case "createStatement" -> statement;
                    case "isClosed" -> false;
                    case "close" -> null;
                    case "unwrap" -> throw new SQLException("Not a wrapper.");
                    case "isWrapperFor" -> false;
                    default -> defaultValue(method.getReturnType());
                });
    }

    private static Object defaultValue(Class<?> type) {
        if (!type.isPrimitive() || type == void.class) return null;
        if (type == boolean.class) return false;
        if (type == char.class) return '\0';
        if (type == byte.class) return (byte) 0;
        if (type == short.class) return (short) 0;
        if (type == int.class) return 0;
        if (type == long.class) return 0L;
        if (type == float.class) return 0F;
        if (type == double.class) return 0D;
        return null;
    }
}
