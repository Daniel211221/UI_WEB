package dal;

import model.BehaviorFeatures;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.DayOfWeek;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Tạo feature cho Behavior SVM prefix-v4c.
 * Chỉ tối đa 5 event PRODUCT_VIEW/ADD_TO_CART trước PURCHASE đầu tiên được đưa vào X.
 * Các feature mở rộng được tạo deterministic trong model.BehaviorFeatures.
 */
public class BehaviorFeatureDAO extends DBContext {
    private static final Logger LOGGER=Logger.getLogger(BehaviorFeatureDAO.class.getName());
    private record EventPoint(Timestamp time,String type,Integer productId){}

    public Optional<BehaviorFeatures> loadFeatures(long sessionId){
        if(connection==null||sessionId<=0)return Optional.empty();
        String sessionSql="SELECT user_id, started_at FROM dbo.CustomerBehaviorSession WHERE session_id = ?";
        String eventSql="SELECT event_time, event_type, product_id FROM dbo.CustomerBehaviorEvent "
                +"WHERE session_id = ? AND event_type IN ('PRODUCT_VIEW','ADD_TO_CART','PURCHASE') "
                +"ORDER BY event_time, event_id";
        Integer userId; Timestamp sessionStartedAt;
        try(PreparedStatement st=connection.prepareStatement(sessionSql)){
            st.setLong(1,sessionId);
            try(ResultSet rs=st.executeQuery()){
                if(!rs.next())return Optional.empty();
                int v=rs.getInt("user_id"); userId=rs.wasNull()?null:v;
                sessionStartedAt=rs.getTimestamp("started_at");
            }
        }catch(SQLException ex){logProblem("đọc behavior session",ex);return Optional.empty();}

        List<EventPoint> events=new ArrayList<>();
        try(PreparedStatement st=connection.prepareStatement(eventSql)){
            st.setLong(1,sessionId);
            try(ResultSet rs=st.executeQuery()){
                while(rs.next()){
                    String type=rs.getString("event_type");
                    if("PURCHASE".equals(type))break; // không cho transaction nhìn vào feature
                    if(events.size() >= 5)break; // khớp pipeline prefix-v4c
                    int product=rs.getInt("product_id");
                    events.add(new EventPoint(rs.getTimestamp("event_time"),type,rs.wasNull()?null:product));
                }
            }
        }catch(SQLException ex){logProblem("đọc behavior events",ex);return Optional.empty();}
        if(events.isEmpty())return Optional.empty();

        int eventCount=events.size(),viewCount=0,addToCartCount=0,viewsAfterFirstCart=0;
        Set<Integer> uniqueItems=new HashSet<>(),uniqueViewItems=new HashSet<>(),uniqueCartItems=new HashSet<>();
        Timestamp first=events.getFirst().time(),last=events.getLast().time(),firstCart=null,previous=null;
        double gapTotalSec=0,maxGapSec=0;
        for(EventPoint e:events){
            if("PRODUCT_VIEW".equals(e.type())){
                viewCount++; if(e.productId()!=null)uniqueViewItems.add(e.productId());
                if(firstCart!=null&&e.time().after(firstCart))viewsAfterFirstCart++;
            }else if("ADD_TO_CART".equals(e.type())){
                addToCartCount++; if(firstCart==null)firstCart=e.time();
                if(e.productId()!=null)uniqueCartItems.add(e.productId());
            }
            if(e.productId()!=null)uniqueItems.add(e.productId());
            if(previous!=null){
                double gap=Math.max(0.0,e.time().getTime()-previous.getTime())/1000.0;
                gapTotalSec+=gap; maxGapSec=Math.max(maxGapSec,gap);
            }
            previous=e.time();
        }
        double durationSec=Math.max(0.0,last.getTime()-first.getTime())/1000.0;
        double timeToFirstCartSec=firstCart==null?0.0:Math.max(0.0,firstCart.getTime()-first.getTime())/1000.0;
        double timeSinceFirstCartSec=firstCart==null?0.0:Math.max(0.0,last.getTime()-firstCart.getTime())/1000.0;
        double meanGapSec=eventCount<=1?0.0:gapTotalSec/(eventCount-1);
        double weekend=isWeekendUtc(last)?1.0:0.0;
        double returning=isReturningUser(sessionId,userId,sessionStartedAt)?1.0:0.0;
        double lastEventIsCart="ADD_TO_CART".equals(events.getLast().type())?1.0:0.0;
        double cartEventRatio=eventCount==0?0.0:(double)addToCartCount/eventCount;
        double cartRepeatCount=Math.max(0,addToCartCount-uniqueCartItems.size());

        return Optional.of(new BehaviorFeatures(durationSec,eventCount,viewCount,addToCartCount,
                uniqueItems.size(),timeToFirstCartSec,meanGapSec,maxGapSec,weekend,returning,
                uniqueViewItems.size(),uniqueCartItems.size(),viewsAfterFirstCart,lastEventIsCart,
                timeSinceFirstCartSec,cartEventRatio,cartRepeatCount));
    }

    private boolean isReturningUser(long sessionId,Integer userId,Timestamp startedAt){
        if(userId==null||startedAt==null)return false;
        String sql="SELECT CASE WHEN EXISTS (SELECT 1 FROM dbo.CustomerBehaviorSession previous "
                +"WHERE previous.user_id=? AND previous.session_id<>? AND (previous.started_at<? "
                +"OR (previous.started_at=? AND previous.session_id<?))) THEN 1 ELSE 0 END";
        try(PreparedStatement st=connection.prepareStatement(sql)){
            st.setInt(1,userId);st.setLong(2,sessionId);st.setTimestamp(3,startedAt);st.setTimestamp(4,startedAt);st.setLong(5,sessionId);
            try(ResultSet rs=st.executeQuery()){return rs.next()&&rs.getInt(1)==1;}
        }catch(SQLException ex){logProblem("tính is_returning",ex);return false;}
    }
    private boolean isWeekendUtc(Timestamp startedAt){
        if(startedAt==null)return false;
        DayOfWeek d=startedAt.toInstant().atZone(ZoneOffset.UTC).getDayOfWeek();
        return d==DayOfWeek.SATURDAY||d==DayOfWeek.SUNDAY;
    }
    private void logProblem(String action,SQLException ex){LOGGER.log(Level.WARNING,"Không thể {0}: {1}",new Object[]{action,ex.getMessage()});}
}
