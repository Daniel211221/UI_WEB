package dal;

import org.junit.jupiter.api.Test;

import java.lang.reflect.Proxy;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.concurrent.atomic.AtomicBoolean;

import static org.junit.jupiter.api.Assertions.*;

class DBContextConnectionProxyTest {

    @Test
    void daoCloseDoesNotClosePhysicalConnectionBeforeRequestCleanup() throws Exception {
        AtomicBoolean physicalClosed = new AtomicBoolean(false);
        AtomicBoolean returnedToPool = new AtomicBoolean(false);
        Connection physical = fakeConnection(physicalClosed);

        Connection requestScoped = DBContext.createCloseShieldProxy(physical, returnedToPool);
        requestScoped.close();

        assertFalse(physicalClosed.get(), "DAO.close() must not close the pooled physical connection");
        assertFalse(requestScoped.isClosed(), "The request-scoped proxy remains usable until request cleanup");
        assertTrue(requestScoped.getAutoCommit());
    }

    @Test
    void releasedConnectionRejectsFurtherCallsAndReportsClosed() throws Exception {
        AtomicBoolean physicalClosed = new AtomicBoolean(false);
        AtomicBoolean returnedToPool = new AtomicBoolean(false);
        Connection physical = fakeConnection(physicalClosed);

        Connection requestScoped = DBContext.createCloseShieldProxy(physical, returnedToPool);
        returnedToPool.set(true);
        physical.close();

        assertTrue(physicalClosed.get());
        assertTrue(requestScoped.isClosed());
        assertThrows(SQLException.class, requestScoped::getAutoCommit);
    }

    @Test
    void unwrapConnectionDoesNotExposePhysicalConnection() throws Exception {
        AtomicBoolean physicalClosed = new AtomicBoolean(false);
        AtomicBoolean returnedToPool = new AtomicBoolean(false);
        Connection physical = fakeConnection(physicalClosed);

        Connection requestScoped = DBContext.createCloseShieldProxy(physical, returnedToPool);

        assertSame(requestScoped, requestScoped.unwrap(Connection.class));
        assertTrue(requestScoped.isWrapperFor(Connection.class));
        assertFalse(requestScoped.isWrapperFor(java.sql.Statement.class));
        assertThrows(SQLException.class, () -> requestScoped.unwrap(java.sql.Statement.class));
        assertFalse(physicalClosed.get());
    }

    private static Connection fakeConnection(AtomicBoolean closed) {
        return (Connection) Proxy.newProxyInstance(
                Connection.class.getClassLoader(),
                new Class<?>[]{Connection.class},
                (proxy, method, args) -> switch (method.getName()) {
                    case "close" -> { closed.set(true); yield null; }
                    case "isClosed" -> closed.get();
                    case "getAutoCommit" -> true;
                    case "isWrapperFor" -> false;
                    case "unwrap" -> throw new SQLException("Not a wrapper");
                    case "toString" -> "FakePhysicalConnection";
                    default -> {
                        Class<?> returnType = method.getReturnType();
                        if (returnType == boolean.class) yield false;
                        if (returnType == int.class) yield 0;
                        if (returnType == long.class) yield 0L;
                        yield null;
                    }
                }
        );
    }
}
