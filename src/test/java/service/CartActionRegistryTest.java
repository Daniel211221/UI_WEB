package service;

import org.junit.jupiter.api.Test;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.atomic.AtomicInteger;

import static org.junit.jupiter.api.Assertions.assertEquals;

class CartActionRegistryTest {
    @Test
    void acceptsNewActionAndRecognizesSameActionRetry() {
        CartActionRegistry registry = new CartActionRegistry();

        assertEquals(CartActionRegistry.Status.NEW_ACTION,
                registry.inspect("action-1", 10));
        registry.markCompleted("action-1", 10);
        assertEquals(CartActionRegistry.Status.ALREADY_COMPLETED,
                registry.inspect("action-1", 10));
    }

    @Test
    void rejectsReusingActionIdForAnotherProduct() {
        CartActionRegistry registry = new CartActionRegistry();
        registry.markCompleted("action-1", 10);

        assertEquals(CartActionRegistry.Status.KEY_REUSED_FOR_DIFFERENT_PRODUCT,
                registry.inspect("action-1", 11));
    }

    @Test
    void concurrentRetriesApplyOneMutationWhenGuardedBySessionLock() throws Exception {
        CartActionRegistry registry = new CartActionRegistry();
        Object sessionLock = new Object();
        AtomicInteger mutations = new AtomicInteger();
        ExecutorService pool = Executors.newFixedThreadPool(8);
        try {
            List<Future<?>> futures = new ArrayList<>();
            for (int i = 0; i < 32; i++) {
                futures.add(pool.submit(() -> {
                    synchronized (sessionLock) {
                        if (registry.inspect("same-action", 42) == CartActionRegistry.Status.NEW_ACTION) {
                            mutations.incrementAndGet();
                            registry.markCompleted("same-action", 42);
                        }
                    }
                }));
            }
            for (Future<?> future : futures) future.get();
            assertEquals(1, mutations.get());
        } finally {
            pool.shutdownNow();
        }
    }


    @Test
    void rejectsReusingActionIdForDifferentCartOperation() {
        CartActionRegistry registry = new CartActionRegistry();
        registry.markCompleted("action-2", "PROCESS_CART:QUANTITY:10:1", "ADD_TO_CART", 1, "cart-plus");
        assertEquals(CartActionRegistry.Status.KEY_REUSED_FOR_DIFFERENT_PRODUCT,
                registry.inspectAction("action-2", "PROCESS_CART:QUANTITY:10:-1").status());
    }

    @Test
    void completedActionPreservesOriginalBehaviorPayloadForRetry() {
        CartActionRegistry registry = new CartActionRegistry();
        registry.markCompleted("action-3", "PROCESS_CART:QUANTITY:10:1", "ADD_TO_CART", 1, "cart-plus");
        CartActionRegistry.ActionSnapshot snapshot = registry.inspectAction(
                "action-3", "PROCESS_CART:QUANTITY:10:1");
        assertEquals(CartActionRegistry.Status.ALREADY_COMPLETED, snapshot.status());
        assertEquals("ADD_TO_CART", snapshot.eventType());
        assertEquals(1, snapshot.eventQuantity());
        assertEquals("cart-plus", snapshot.eventData());
    }

    @Test
    void evictsOldestEntryWhenBoundIsReached() {
        CartActionRegistry registry = new CartActionRegistry();
        for (int i = 0; i < 1025; i++) {
            String key = "action-" + i;
            registry.markCompleted(key, i);
        }

        assertEquals(CartActionRegistry.Status.NEW_ACTION,
                registry.inspect("action-0", 0));
        assertEquals(CartActionRegistry.Status.ALREADY_COMPLETED,
                registry.inspect("action-1024", 1024));
    }
}
