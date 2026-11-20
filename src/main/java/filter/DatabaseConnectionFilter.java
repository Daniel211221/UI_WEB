package filter;

import dal.DBContext;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;

import java.io.IOException;

/**
 * Filter tự động giải phóng kết nối JDBC ThreadLocal về HikariCP Pool cuối mỗi HTTP request.
 * Đảm bảo Zero Connection Leak (Kế hoạch v2.0 - Điều chỉnh 1).
 */
@WebFilter(filterName = "DatabaseConnectionFilter", urlPatterns = {"/*"})
public class DatabaseConnectionFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        try {
            chain.doFilter(request, response);
        } finally {
            DBContext.releaseThreadConnection();
        }
    }

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    @Override
    public void destroy() {}
}
