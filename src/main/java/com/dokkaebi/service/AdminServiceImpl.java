package com.dokkaebi.service;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Pattern;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.dokkaebi.domain.AdminMemberVO;
import com.dokkaebi.domain.JobVO;
import com.dokkaebi.domain.NotificationVO;
import com.dokkaebi.mapper.AdminMapper;
import com.dokkaebi.mapper.JobMapper;
import com.dokkaebi.mapper.MemberMapper;

@Service
public class AdminServiceImpl implements AdminService {

    public static final String MANUAL_SOURCE = "MANUAL";

    /** http/https 주소 또는 사이트 내 경로(/로 시작)만 허용 */
    private static final Pattern LINK_PATTERN =
            Pattern.compile("^(https?://\\S+|/[\\w\\-/.?=&%]*)$");

    @Autowired
    private AdminMapper adminMapper;

    @Autowired
    private JobMapper jobMapper;

    @Autowired
    private MemberMapper memberMapper;

    @Override
    public Map<String, Integer> getStats() {
        Map<String, Integer> stats = new LinkedHashMap<String, Integer>();
        stats.put("members", adminMapper.countMembers());
        stats.put("jobs", adminMapper.countJobs());
        stats.put("notifications", adminMapper.countNotifications());
        return stats;
    }

    @Override
    public List<AdminMemberVO> getMembers() {
        return adminMapper.getMembers();
    }

    @Override
    public List<NotificationVO> getRecentNotifications(int limit) {
        return adminMapper.getRecentNotifications(limit);
    }

    @Override
    @Transactional
    public int sendMessage(String to, String title, String link) {
        String t = trim(title);
        if (t.isEmpty()) {
            throw new IllegalArgumentException("제목을 입력해 주세요.");
        }
        if (t.length() > 100) {
            throw new IllegalArgumentException("제목은 100자 이내로 입력해 주세요.");
        }
        String l = trim(link);
        if (!l.isEmpty() && !LINK_PATTERN.matcher(l).matches()) {
            throw new IllegalArgumentException("확인 경로는 http/https 주소 또는 / 로 시작하는 사이트 내 경로만 입력할 수 있습니다.");
        }

        List<String> targets;
        if ("*".equals(to)) {
            targets = adminMapper.getNormalUserIds();
        } else {
            if (to == null || memberMapper.countByUserid(to) == 0) {
                throw new IllegalArgumentException("받는 사람을 찾을 수 없습니다.");
            }
            targets = new ArrayList<String>();
            targets.add(to);
        }

        for (String userid : targets) {
            adminMapper.insertNotification(build(userid, "ADMIN", t, null, l));
        }
        return targets.size();
    }

    @Override
    @Transactional
    public int registerJobAndNotify(JobVO job) {
        String title = trim(job.getTitle());
        String field = trim(job.getJobType());
        if (title.isEmpty()) {
            throw new IllegalArgumentException("공고 제목을 입력해 주세요.");
        }
        if (trim(job.getOrgName()).isEmpty()) {
            throw new IllegalArgumentException("기관/기업명을 입력해 주세요.");
        }
        if (field.isEmpty()) {
            throw new IllegalArgumentException("분야를 입력해 주세요.");
        }
        if (job.getStartDate() != null && job.getEndDate() != null
                && job.getEndDate().before(job.getStartDate())) {
            throw new IllegalArgumentException("마감일은 시작일보다 빠를 수 없습니다.");
        }
        String url = trim(job.getUrl());
        if (!url.isEmpty() && !url.matches("^https?://\\S+$")) {
            throw new IllegalArgumentException("지원 링크는 http/https 주소만 입력할 수 있습니다.");
        }

        job.setTitle(title);
        job.setJobType(field);
        job.setUrl(url.isEmpty() ? null : url);
        job.setSource(MANUAL_SOURCE);
        job.setSourceJobId("M" + System.currentTimeMillis());
        job.setDetailFetched("Y");
        jobMapper.insert(job);

        String link = "/job/get?jobId=" + job.getJobId();
        List<String> targets = adminMapper.getUserIdsByInterest(field);
        for (String userid : targets) {
            adminMapper.insertNotification(build(userid, "JOB", title, field, link));
        }
        return targets.size();
    }

    private static NotificationVO build(String userid, String type, String title, String field, String link) {
        NotificationVO n = new NotificationVO();
        n.setUserid(userid);
        n.setNotiType(type);
        n.setTitle(title);
        n.setField(field);
        n.setLink(link == null || link.isEmpty() ? null : link);
        return n;
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }
}
