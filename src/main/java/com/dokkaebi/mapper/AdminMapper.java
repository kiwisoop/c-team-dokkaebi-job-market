package com.dokkaebi.mapper;

import java.util.List;

import org.apache.ibatis.annotations.Param;

import com.dokkaebi.domain.AdminMemberVO;
import com.dokkaebi.domain.NotificationVO;

public interface AdminMapper {

    int countMembers();

    int countJobs();

    int countNotifications();

    List<AdminMemberVO> getMembers();

    /** 알림 대상: 활성 상태의 일반 회원 (관리자 제외) */
    List<String> getNormalUserIds();

    /** 해당 분야를 관심 분야로 등록한 일반 회원 */
    List<String> getUserIdsByInterest(@Param("field") String field);

    int insertNotification(NotificationVO noti);

    List<NotificationVO> getRecentNotifications(@Param("limit") int limit);
}
