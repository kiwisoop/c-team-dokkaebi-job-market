package com.dokkaebi.service;

import java.util.List;
import java.util.Map;

import com.dokkaebi.domain.AdminMemberVO;
import com.dokkaebi.domain.JobVO;
import com.dokkaebi.domain.NotificationVO;

public interface AdminService {

    /** 대시보드 통계 (members, jobs, notifications) */
    Map<String, Integer> getStats();

    List<AdminMemberVO> getMembers();

    List<NotificationVO> getRecentNotifications(int limit);

    /**
     * 사용자에게 관리자 메시지 발송.
     * @param to "*" 이면 전체 일반 회원, 아니면 해당 아이디
     * @return 발송한 인원 수
     */
    int sendMessage(String to, String title, String link);

    /**
     * 공고를 직접 등록하고 해당 분야를 관심 분야로 가진 회원에게 알림 발송.
     * @return 알림을 받은 인원 수 (등록된 공고 번호는 job.getJobId() 로 확인)
     */
    int registerJobAndNotify(JobVO job);
}
