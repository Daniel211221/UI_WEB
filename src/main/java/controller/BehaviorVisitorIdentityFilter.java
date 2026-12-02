package controller;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

/** Sets a stable, random first-party visitor key for anonymous browser history. */
public final class BehaviorVisitorIdentityFilter implements Filter {
    public static final String REQUEST_ATTRIBUTE = "behaviorVisitorKey";
    public static final String COOKIE_NAME = "behaviorVisitorKey";
    private static final int MAX_AGE_SECONDS = 365 * 24 * 60 * 60;
    private static final Set<String> STATIC_EXTENSIONS = Set.of(
            ".css", ".js", ".map", ".png", ".jpg", ".jpeg", ".gif", ".webp",
            ".svg", ".ico", ".woff", ".woff2", ".ttf", ".eot"
    );

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        if (!(request instanceof HttpServletRequest httpRequest)
                || !(response instanceof HttpServletResponse httpResponse)) {
            chain.doFilter(request, response);
            return;
        }

        // Do not mint visitor cookies for CSS/JS/images/fonts. On a first page load
        // browsers fetch these in parallel; creating a UUID for each static request
        // could make the last Set-Cookie response replace the identity used by tracking.
        if (isStaticResource(httpRequest.getRequestURI())) {
            chain.doFilter(httpRequest, httpResponse);
            return;
        }

        String visitorKey = findValidCookie(httpRequest.getCookies());
        if (visitorKey == null) {
            visitorKey = UUID.randomUUID().toString();
            String contextPath = httpRequest.getContextPath();
            String cookiePath = (contextPath == null || contextPath.isBlank()) ? "/" : contextPath + "/";
            StringBuilder cookie = new StringBuilder(COOKIE_NAME).append('=').append(visitorKey)
                    .append("; Path=").append(cookiePath)
                    .append("; Max-Age=").append(MAX_AGE_SECONDS)
                    .append("; HttpOnly; SameSite=Lax");
            if (httpRequest.isSecure()) {
                cookie.append("; Secure");
            }
            httpResponse.addHeader("Set-Cookie", cookie.toString());
        }

        httpRequest.setAttribute(REQUEST_ATTRIBUTE, visitorKey);
        chain.doFilter(httpRequest, httpResponse);
    }

    private boolean isStaticResource(String requestUri) {
        if (requestUri == null || requestUri.isBlank()) return false;
        String path = requestUri.toLowerCase(Locale.ROOT);
        for (String extension : STATIC_EXTENSIONS) {
            if (path.endsWith(extension)) return true;
        }
        return false;
    }

    private String findValidCookie(Cookie[] cookies) {
        if (cookies == null) {
            return null;
        }
        for (Cookie cookie : cookies) {
            if (COOKIE_NAME.equals(cookie.getName())) {
                try {
                    return UUID.fromString(cookie.getValue()).toString();
                } catch (IllegalArgumentException ignored) {
                    return null;
                }
            }
        }
        return null;
    }
}
