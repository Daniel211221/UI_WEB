package model;

public class Slider {
    private int slider_id;
    private String title;
    private String image_url;
    private int status_slider; // 1 là hiển thị, 0 là ẩn

    // Constructor không tham số
    public Slider() {
    }

    // Constructor có tham số
    public Slider(int slider_id, String title, String image_url, int status_slider) {
        this.slider_id = slider_id;
        this.title = title;
        this.image_url = image_url;
        this.status_slider = status_slider;
    }

    // Getter và Setter
    public int getSlider_id() {
        return slider_id;
    }
    public void setSlider_id(int slider_id) {
        this.slider_id = slider_id;
    }
    public String getTitle() {
        return title;
    }
    public void setTitle(String title) {
        this.title = title;
    }
    public String getImage_url() {
        return image_url;
    }
    public void setImage_url(String image_url) {
        this.image_url = image_url;
    }
    public int getStatus_slider() {
        return status_slider;
    }
    public void setStatus_slider(int status_slider) {
        this.status_slider = status_slider;
    }
}