package model;

import java.sql.Timestamp;

public class FeedbackReply {
    private int reply_id;
    private int feedback_id;
    private int admin_id;
    private String reply_text;
    private Timestamp created_at;


    public FeedbackReply() {
    }

    public FeedbackReply(int reply_id, int feedback_id, int admin_id, String reply_text, Timestamp created_at) {
        this.reply_id = reply_id;
        this.feedback_id = feedback_id;
        this.admin_id = admin_id;
        this.reply_text = reply_text;
        this.created_at = created_at;
    }

    // Getters và Setters


    public int getReply_id() {
        return reply_id;
    }

    public void setReply_id(int reply_id) {
        this.reply_id = reply_id;
    }

    public int getFeedback_id() {
        return feedback_id;
    }

    public void setFeedback_id(int feedback_id) {
        this.feedback_id = feedback_id;
    }

    public int getAdmin_id() {
        return admin_id;
    }

    public void setAdmin_id(int admin_id) {
        this.admin_id = admin_id;
    }

    public String getReply_text() {
        return reply_text;
    }

    public void setReply_text(String reply_text) {
        this.reply_text = reply_text;
    }

    public Timestamp getCreated_at() {
        return created_at;
    }

    public void setCreated_at(Timestamp created_at) {
        this.created_at = created_at;
    }
}