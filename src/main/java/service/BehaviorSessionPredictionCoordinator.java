package service;

import dal.BehaviorFeatureDAO;
import dal.BehaviorPredictionDAO;
import model.BehaviorFeatures;
import model.BehaviorPrediction;

import java.util.Optional;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.ThreadFactory;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Điều phối suy luận và lưu kết quả dự đoán hành vi khách hàng (Kế hoạch v2.0):
 * - Hỗ trợ chạy BẤT ĐỒNG BỘ (Async) qua thread pool nền giới hạn (Daemon threads, queue có chặn).
 *   Khách hàng lướt web không bao giờ bị nghẽn mạng dù Python API bị trễ hay timeout.
 * - Ghi nhận rõ ràng inference_source: 'PYTHON_API' hoặc 'IN_JVM_FALLBACK'.
 */
public final class BehaviorSessionPredictionCoordinator {
    private static final Logger LOGGER = Logger.getLogger(BehaviorSessionPredictionCoordinator.class.getName());

    // Thread pool nền: 2 core threads, tối đa 4 threads, queue giới hạn 500 tasks, luồng Daemon
    private static final ExecutorService ASYNC_EXECUTOR = new ThreadPoolExecutor(
            2, 4, 60L, TimeUnit.SECONDS,
            new ArrayBlockingQueue<>(500),
            new ThreadFactory() {
                private int counter = 0;
                @Override
                public Thread newThread(Runnable r) {
                    Thread t = new Thread(r, "behavior-prediction-worker-" + (++counter));
                    t.setDaemon(true); // Luồng daemon không chặn shutdown của Tomcat
                    return t;
                }
            },
            new ThreadPoolExecutor.DiscardPolicy() // Nếu queue đầy thì bỏ qua và không crash
    );

    private BehaviorSessionPredictionCoordinator() {
    }

    /**
     * Chạy dự đoán hành vi ngầm (Async) để giải phóng luồng HTTP tải trang của khách hàng.
     */
    public static void predictAndStoreAsync(long sessionId) {
        try {
            ASYNC_EXECUTOR.submit(() -> predictAndStore(sessionId));
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Không thể đưa session #{0} vào hàng đợi dự đoán async: {1}",
                    new Object[]{sessionId, e.getMessage()});
        }
    }

    /**
     * Logic suy luận cốt lõi: gọi Python API, fallback in-JVM, lưu DB kèm inference_source.
     */
    public static void predictAndStore(long sessionId) {
        try {
            Optional<BehaviorFeatures> maybeFeatures = new BehaviorFeatureDAO().loadFeatures(sessionId);
            if (maybeFeatures.isEmpty()) {
                return;
            }

            BehaviorFeatures features = maybeFeatures.get();
            Optional<BehaviorPrediction> maybePrediction = Optional.empty();
            String source = "IN_JVM";

            // 1. Ưu tiên gọi Python ML Service
            MlServiceClient client = MlServiceClient.getInstance();
            if (client.isEnabled() && !client.isCircuitOpen()) {
                try {
                    maybePrediction = client.predictBehavior(features);
                    if (maybePrediction.isPresent()) {
                        source = "PYTHON_API";
                    }
                } catch (Exception ex) {
                    LOGGER.log(Level.WARNING, "Lỗi khi gọi MlServiceClient predictBehavior: {0}", ex.getMessage());
                }
            }

            // 2. Cơ chế Fallback in-JVM an toàn
            if (maybePrediction.isEmpty()) {
                BehaviorPredictionService inJvmService = BehaviorPredictionService.getInstance();
                if (inJvmService.isAvailable()) {
                    maybePrediction = inJvmService.predict(features);
                    source = client.isEnabled() ? "IN_JVM_FALLBACK" : "IN_JVM";
                } else {
                    LOGGER.log(Level.WARNING, "Cả Python ML Service lẫn in-JVM Behavior SVM đều chưa sẵn sàng cho session #{0}", sessionId);
                    return;
                }
            }

            if (maybePrediction.isEmpty()) {
                return;
            }

            BehaviorPrediction pred = maybePrediction.get();
            pred.setInferenceSource(source);

            new BehaviorPredictionDAO().insertPrediction(sessionId, features, pred);
        } catch (Exception ex) {
            LOGGER.log(Level.WARNING,
                    "Behavior SVM prediction gặp lỗi nhưng luồng mua sắm chính vẫn tiếp tục an toàn: {0}",
                    ex.getMessage());
        } finally {
            dal.DBContext.releaseThreadConnection();
        }
    }
}
