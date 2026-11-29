package com.dokkaebi.mapper;

import java.util.List;

import org.apache.ibatis.annotations.Param;

import com.dokkaebi.domain.NotificationVO;

/** 회원 본인의 알림 / 관심 분야 */
public interface NotificationMapper {

    List<NotificationVO> getMine(@Param("userid") String userid);

    int countUnread(@Param("userid") String userid);

    NotificationVO read(@Param("notiId") Long notiId, @Param("userid") String userid);

    int markRead(@Param("notiId") Long notiId, @Param("userid") String userid);

    int markAllRead(@Param("userid") String userid);

    List<String> getInterests(@Param("userid") String userid);

    int deleteInterests(@Param("userid") String userid);

    int insertInterest(@Param("userid") String userid, @Param("field") String field);
}
