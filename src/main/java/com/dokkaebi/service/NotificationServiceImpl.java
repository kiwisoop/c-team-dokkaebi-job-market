package com.dokkaebi.service;

import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.dokkaebi.domain.JobFields;
import com.dokkaebi.domain.NotificationVO;
import com.dokkaebi.mapper.NotificationMapper;

@Service
public class NotificationServiceImpl implements NotificationService {

    @Autowired
    private NotificationMapper notificationMapper;

    @Override
    public List<NotificationVO> getMine(String userid) {
        return notificationMapper.getMine(userid);
    }

    @Override
    public int countUnread(String userid) {
        return notificationMapper.countUnread(userid);
    }

    @Override
    public List<String> getInterests(String userid) {
        return notificationMapper.getInterests(userid);
    }

    @Override
    @Transactional
    public int saveInterests(String userid, List<String> fields) {
        Set<String> valid = new LinkedHashSet<String>();
        if (fields != null) {
            for (String f : fields) {
                if (f != null && JobFields.FIELDS.contains(f.trim())) {
                    valid.add(f.trim());
                }
            }
        }
        notificationMapper.deleteInterests(userid);
        for (String f : valid) {
            notificationMapper.insertInterest(userid, f);
        }
        return valid.size();
    }

    @Override
    @Transactional
    public String openAndGetLink(String userid, Long notiId) {
        if (notiId == null) {
            return null;
        }
        NotificationVO n = notificationMapper.read(notiId, userid);
        if (n == null) {
            return null;
        }
        notificationMapper.markRead(notiId, userid);
        return n.getLink();
    }

    @Override
    public int markAllRead(String userid) {
        return notificationMapper.markAllRead(userid);
    }
}
