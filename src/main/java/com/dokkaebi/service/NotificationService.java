package com.dokkaebi.service;

import java.util.List;

import com.dokkaebi.domain.NotificationVO;

public interface NotificationService {

    List<NotificationVO> getMine(String userid);

    int countUnread(String userid);

    List<String> getInterests(String userid);

    /** 관심 분야를 통째로 교체 저장. 허용 목록(JobFields)에 없는 값은 무시한다. 저장된 개수를 돌려준다. */
    int saveInterests(String userid, List<String> fields);

    /** 알림을 읽음 처리하고 이동할 경로를 돌려준다. 본인 알림이 아니거나 경로가 없으면 null. */
    String openAndGetLink(String userid, Long notiId);

    int markAllRead(String userid);
}
