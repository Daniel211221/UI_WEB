package model;
import java.sql.Timestamp;

public class FeedbackReaction {
    private int feedback_id;
    private int user_id;
    private int reaction_type;
    private Timestamp created_at;

    public FeedbackReaction() {    }

    public FeedbackReaction(int feedback_id, int user_id, int reaction_type, Timestamp created_at) {
        this.feedback_id = feedback_id;
        this.user_id = user_id;
        this.reaction_type = reaction_type;
        this.created_at = created_at;
    }

    public int getFeedback_id() {
        return feedback_id;
    }

    public void setFeedback_id(int feedback_id) {
        this.feedback_id = feedback_id;
    }

    public int getUser_id() {
        return user_id;
    }

    public void setUser_id(int user_id) {
        this.user_id = user_id;
    }

    public int getReaction_type() {
        return reaction_type;
    }

    public void setReaction_type(int reaction_type) {
        this.reaction_type = reaction_type;
    }

    public Timestamp getCreated_at() {
        return created_at;
    }

    public void setCreated_at(Timestamp created_at) {
        this.created_at = created_at;
    }
}
