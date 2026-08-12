package model;

public class FeedbackMedia {
    private int media_id;
    private int feedback_id;
    private String media_url;
    private String media_type; // "image" hoặc "video"

    public FeedbackMedia() {
    }

    public FeedbackMedia(int media_id, int feedback_id, String media_url, String media_type) {
        this.media_id = media_id;
        this.feedback_id = feedback_id;
        this.media_url = media_url;
        this.media_type= media_type;
    }

    // Getters và Setters

    public int getMedia_id() {
        return media_id;
    }

    public void setMedia_id(int media_id) {
        this.media_id = media_id;
    }

    public int getFeedback_id() {
        return feedback_id;
    }

    public void setFeedback_id(int feedback_id) {
        this.feedback_id = feedback_id;
    }

    public String getMedia_url() {
        return media_url;
    }

    public void setMedia_url(String media_url) {
        this.media_url = media_url;
    }

    public String getMedia_type() {
        return media_type;
    }

    public void setMedia_type(String media_type) {
        this.media_type = media_type;
    }
}