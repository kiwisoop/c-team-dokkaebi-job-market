package com.dokkaebi.domain;

import java.util.Arrays;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.springframework.web.util.UriComponentsBuilder;

import lombok.Data;

@Data
public class JobCriteria {
    public static final Map<String, List<String>> AREAS;

    static {
        Map<String, List<String>> areas = new LinkedHashMap<String, List<String>>();
        areas.put("수도권", Arrays.asList("서울", "경기", "인천"));
        areas.put("충청권", Arrays.asList("대전", "세종", "충북", "충남"));
        areas.put("호남권", Arrays.asList("광주", "전남", "전북"));
        areas.put("영남권", Arrays.asList("부산", "대구", "울산", "경북", "경남"));
        areas.put("강원권", Arrays.asList("강원"));
        areas.put("제주권", Arrays.asList("제주"));
        AREAS = Collections.unmodifiableMap(areas);
    }

    private int pageNum = 1;
    private int amount = 8;
    private String keyword;
    private String region;
    private String jobType;
    private String employmentType;
    private String career;
    private String companyType;
    private String status;
    private String source;
    private String sort;

    public int getOffset() {
        return (pageNum - 1) * amount;
    }

    public boolean isOngoingOnly() {
        return "ongoing".equals(status) || "모집중".equals(status);
    }

    public boolean isClosedOnly() {
        return "closed".equals(status) || "마감".equals(status);
    }

    public boolean isUnavailableOnly() {
        return "unavailable".equals(status) || "원문확인불가".equals(status);
    }

    public boolean isAreaRegion() {
        return region != null && region.startsWith("area:");
    }

    public List<String> getAreaRegions() {
        if (!isAreaRegion()) {
            return null;
        }
        return AREAS.get(region.substring(5));
    }

    public String getSortKey() {
        return "end".equals(sort) ? "end" : "new";
    }

    /** 홈 목업 검색 폼의 name=q 별칭 */
    public void setQ(String q) {
        if (keyword == null || keyword.isEmpty()) {
            this.keyword = q;
        }
    }

    /** 홈 목업 검색 폼의 name=field 별칭 */
    public void setField(String field) {
        if (jobType == null || jobType.isEmpty()) {
            this.jobType = field;
        }
    }

    public String toQueryString() {
        return UriComponentsBuilder.newInstance()
            .queryParam("pageNum", pageNum)
            .queryParam("amount", amount)
            .queryParam("keyword", keyword == null ? "" : keyword)
            .queryParam("region", region == null ? "" : region)
            .queryParam("jobType", jobType == null ? "" : jobType)
            .queryParam("employmentType", employmentType == null ? "" : employmentType)
            .queryParam("career", career == null ? "" : career)
            .queryParam("companyType", companyType == null ? "" : companyType)
            .queryParam("source", source == null ? "" : source)
            .queryParam("status", status == null ? "" : status)
            .queryParam("sort", getSortKey())
            .toUriString();
    }
}
