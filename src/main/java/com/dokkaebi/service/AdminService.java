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
     * 공고를 직접 등록한다. 고용24/잡알리오 수집 공고와 같은 항목(NCS 직무, 지역, 경력, 고용형태, 학력,
     * 지원자격·우대사항·전형절차)으로 저장하고, notifyField 가 있으면 그 분야를 관심 분야로 가진 회원에게 알림을 보낸다.
     * @param notifyField 알림 보낼 관심 분야 (비어 있으면 알림 없음)
     * @return 알림을 받은 인원 수 (등록된 공고 번호는 job.getJobId() 로 확인)
     */
    int registerJobAndNotify(JobVO job, String notifyField);
}
