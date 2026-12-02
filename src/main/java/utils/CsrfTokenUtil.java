package utils;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

/** Session-bound synchronizer token for state-changing administrative requests. */
public final class CsrfTokenUtil {
    public static final String SESSION_ATTRIBUTE = "CSRF_TOKEN";
    public static final String PARAMETER_NAME = "_csrf";
    private static final SecureRandom RANDOM = new SecureRandom();

    private CsrfTokenUtil() {
    }

    public static String ensureToken(HttpSession session) {
        synchronized (session) {
            Object current = session.getAttribute(SESSION_ATTRIBUTE);
            if (current instanceof String && !((String) current).isBlank()) {
                return (String) current;
            }
            byte[] bytes = new byte[32];
            RANDOM.nextBytes(bytes);
            String token = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
            session.setAttribute(SESSION_ATTRIBUTE, token);
            return token;
        }
    }

    public static boolean isValid(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null) {
            return false;
        }
        Object expectedObject = session.getAttribute(SESSION_ATTRIBUTE);
        String supplied = request.getParameter(PARAMETER_NAME);
        if (!(expectedObject instanceof String) || supplied == null) {
            return false;
        }
        byte[] expected = ((String) expectedObject).getBytes(StandardCharsets.UTF_8);
        byte[] actual = supplied.getBytes(StandardCharsets.UTF_8);
        return MessageDigest.isEqual(expected, actual);
    }

    public static boolean rejectIfInvalid(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        if (isValid(request)) {
            return false;
        }
        response.sendError(HttpServletResponse.SC_FORBIDDEN, "CSRF token không hợp lệ hoặc đã hết phiên.");
        return true;
    }
}
