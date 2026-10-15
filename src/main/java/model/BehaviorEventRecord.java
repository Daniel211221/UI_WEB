package model;

import java.math.BigDecimal;
import java.sql.Timestamp;

public class BehaviorEventRecord {
    private final long eventId;
    private final String eventType;
    private final Integer productId;
    private final Integer orderId;
    private final Integer quantity;
    private final BigDecimal cartValue;
    private final Timestamp eventTime;
    private final String eventData;

    public BehaviorEventRecord(long eventId,
                               String eventType,
                               Integer productId,
                               Integer orderId,
                               Integer quantity,
                               BigDecimal cartValue,
                               Timestamp eventTime,
                               String eventData) {
        this.eventId = eventId;
        this.eventType = eventType;
        this.productId = productId;
        this.orderId = orderId;
        this.quantity = quantity;
        this.cartValue = cartValue;
        this.eventTime = eventTime;
        this.eventData = eventData;
    }

    public long getEventId() { return eventId; }
    public String getEventType() { return eventType; }
    public Integer getProductId() { return productId; }
    public Integer getOrderId() { return orderId; }
    public Integer getQuantity() { return quantity; }
    public BigDecimal getCartValue() { return cartValue; }
    public Timestamp getEventTime() { return eventTime; }
    public String getEventData() { return eventData; }
}
