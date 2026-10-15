package model;

import java.sql.Timestamp;

public class Feedback {
    private int feedback_id;
    private int product_id;
    private int user_id;
    private int rating;
    private String comment;
    private boolean purchased;
    private int edit_count;
    private String status_fb;
    private Timestamp created_at;
    private Timestamp updated_at;
    private int likes;
    private String fullname;
    private String reply_text;
    private int dislikes;
    private int userReaction;
    private FeedbackAnalysis analysis;

    public Feedback() {
    }

    public Feedback(int feedback_id, int product_id, int user_id, int rating, String comment,
                    boolean purchased, int edit_count, String status_fb, Timestamp created_at, Timestamp updated_at, int likes) {
        this.feedback_id = feedback_id;
        this.product_id = product_id;
        this.user_id = user_id;
        this.rating = rating;
        this.comment = comment;
        this.purchased = purchased;
        this.edit_count = edit_count;
        this.status_fb = status_fb;
        this.created_at = created_at;
        this.updated_at = updated_at;
        this.likes = likes;
    }

    // Getters và Setters


    public int getFeedback_id() {
        return feedback_id;
    }

    public void setFeedback_id(int feedback_id) {
        this.feedback_id = feedback_id;
    }

    public int getProduct_id() {
        return product_id;
    }

    public void setProduct_id(int product_id) {
        this.product_id = product_id;
    }

    public int getUser_id() {
        return user_id;
    }

    public void setUser_id(int user_id) {
        this.user_id = user_id;
    }

    public int getRating() {
        return rating;
    }

    public void setRating(int rating) {
        this.rating = rating;
    }

    public String getComment() {
        return comment;
    }

    public void setComment(String comment) { this.comment = comment;    }

    public boolean isPurchased() { return purchased;    }

    public void setPurchased(boolean purchased) { this.purchased = purchased;    }

    public int getEdit_count() {
        return edit_count;
    }

    public void setEdit_count(int edit_count) {
        this.edit_count = edit_count;
    }

    public String getStatus_fb() {
        return status_fb;
    }

    public void setStatus_fb(String status_fb) {
        this.status_fb = status_fb;
    }

    public Timestamp getCreated_at() {
        return created_at;
    }

    public void setCreated_at(Timestamp created_at) {
        this.created_at = created_at;
    }

    public Timestamp getUpdated_at() {
        return updated_at;
    }

    public void setUpdated_at(Timestamp updated_at) {
        this.updated_at = updated_at;
    }

    public int getLikes() {
        return likes;
    }

    public void setLikes(int likes) {
        this.likes = likes;
    }

    public String getFullname() {
        return fullname;
    }

    public void setFullname(String fullname) {
        this.fullname = fullname;
    }

    public String getReply_text() { return reply_text;    }

    public void setReply_text(String reply_text) { this.reply_text = reply_text;    }

    public int getDislikes() { return dislikes;    }

    public void setDislikes(int dislikes) { this.dislikes = dislikes;    }

    public int getUserReaction() { return userReaction;    }

    public void setUserReaction(int userReaction) { this.userReaction = userReaction;    }

    public FeedbackAnalysis getAnalysis() { return analysis; }

    public void setAnalysis(FeedbackAnalysis analysis) { this.analysis = analysis; }
}