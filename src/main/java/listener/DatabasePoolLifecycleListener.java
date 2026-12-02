package listener;

import dal.DBContext;
import service.BehaviorTrackingService;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

/** Closes the shared JDBC pool when Tomcat undeploys this web application. */
@WebListener
public final class DatabasePoolLifecycleListener implements ServletContextListener {
    @Override
    public void contextDestroyed(ServletContextEvent event) {
        // Let prediction workers finish/release their own pooled connections first.
        BehaviorTrackingService.shutdown();
        DBContext.releaseThreadConnection();
        DBContext.shutdownDataSource();
    }
}
