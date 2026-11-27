package com.dokkaebi.service;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import java.util.TreeSet;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.dokkaebi.collector.JobCollector;
import com.dokkaebi.domain.JobCriteria;
import com.dokkaebi.domain.JobFileVO;
import com.dokkaebi.domain.JobVO;
import com.dokkaebi.mapper.JobMapper;

@Service
public class JobServiceImpl implements JobService {

    private static final Logger log = LoggerFactory.getLogger(JobServiceImpl.class);

    private static final List<String> REGION_ORDER = Arrays.asList(
        "서울", "부산", "대구", "인천", "광주", "대전", "울산", "세종",
        "경기", "강원", "충북", "충남", "전북", "전남", "경북", "경남", "제주"
    );

    private static final List<String> CAREER_ORDER = Arrays.asList("신입", "경력", "신입+경력");

    @Autowired
    private JobMapper jobMapper;

    @Autowired
    private List<JobCollector> jobCollectors;

    @Override
    public List<JobVO> getList(JobCriteria cri) {
        return jobMapper.getListWithPaging(cri);
    }

    @Override
    public int getTotal(JobCriteria cri) {
        return jobMapper.getTotalCount(cri);
    }

    @Override
    @Transactional
    public JobVO get(Long jobId) {
        JobVO job = jobMapper.read(jobId);
        if (job == null) {
            return null;
        }

        if (!"Y".equals(job.getDetailFetched())) {
            JobCollector collector = collectorFor(job.getSource());
            if (collector != null) {
                JobVO detail = collector.fetchDetail(job.getSourceJobId());
                if (detail != null) {
                    copyDetail(job, detail);
                    jobMapper.updateDetail(job);

                    if (detail.getFiles() != null && !detail.getFiles().isEmpty()) {
                        jobMapper.deleteFilesByJobId(jobId);
                        for (JobFileVO file : detail.getFiles()) {
                            file.setJobId(jobId);
                            jobMapper.insertFile(file);
                        }
                    }
                }
            }
        }

        job.setFiles(jobMapper.getFilesByJobId(jobId));
        return job;
    }

    @Override
    @Transactional
    public int refresh() {
        int totalMerged = 0;
        if (jobCollectors == null || jobCollectors.isEmpty()) {
            log.warn("No JobCollector beans found");
            return 0;
        }
        for (JobCollector collector : jobCollectors) {
            totalMerged += refresh(collector);
        }
        return totalMerged;
    }

    private int refresh(JobCollector collector) {
        log.info("Starting job refresh: source={}", collector.getSourceName());
        int totalMerged = 0;
        int pageNo = 1;
        int numOfRows = 100;

        try {
            List<JobVO> jobs = collector.fetchList(pageNo, numOfRows);
            totalMerged += mergeAll(jobs);

            int totalCount = collector.getTotalCount();
            int totalPages = (int) Math.ceil((double) totalCount / numOfRows);

            for (pageNo = 2; pageNo <= Math.min(totalPages, 10); pageNo++) {
                jobs = collector.fetchList(pageNo, numOfRows);
                totalMerged += mergeAll(jobs);
            }

            log.info("Job refresh completed for {}: {} jobs", collector.getSourceName(), totalMerged);
        } catch (Exception e) {
            log.error("Error during job refresh: {}", collector.getSourceName(), e);
        }
        return totalMerged;
    }

    private int mergeAll(List<JobVO> jobs) {
        int merged = 0;
        if (jobs == null) {
            return 0;
        }
        for (JobVO job : jobs) {
            try {
                jobMapper.merge(job);
                if ("Y".equals(job.getDetailFetched()) && job.getQualifyCn() != null) {
                    JobVO saved = jobMapper.readBySourceId(job.getSource(), job.getSourceJobId());
                    if (saved != null) {
                        job.setJobId(saved.getJobId());
                        jobMapper.updateDetail(job);
                        if (job.getFiles() != null && !job.getFiles().isEmpty()) {
                            jobMapper.deleteFilesByJobId(saved.getJobId());
                            for (JobFileVO file : job.getFiles()) {
                                file.setJobId(saved.getJobId());
                                jobMapper.insertFile(file);
                            }
                        }
                    }
                }
                merged++;
            } catch (Exception e) {
                log.error("Error merging job: {} / {}", job.getSource(), job.getSourceJobId(), e);
            }
        }
        return merged;
    }

    private JobCollector collectorFor(String source) {
        if (jobCollectors == null) {
            return null;
        }
        if (source != null) {
            for (JobCollector collector : jobCollectors) {
                if (source.equalsIgnoreCase(collector.getSourceName())) {
                    return collector;
                }
            }
        }
        return jobCollectors.isEmpty() ? null : jobCollectors.get(0);
    }

    private void copyDetail(JobVO job, JobVO detail) {
        if (detail.getTitle() != null) job.setTitle(detail.getTitle());
        if (detail.getOrgName() != null) job.setOrgName(detail.getOrgName());
        if (detail.getCompanyType() != null) job.setCompanyType(detail.getCompanyType());
        if (detail.getHireTypeNm() != null) job.setHireTypeNm(detail.getHireTypeNm());
        if (detail.getEmploymentType() != null) job.setEmploymentType(detail.getEmploymentType());
        if (detail.getUrl() != null) job.setUrl(detail.getUrl());
        if (detail.getQualifyCn() != null) job.setQualifyCn(detail.getQualifyCn());
        if (detail.getPrefCn() != null) job.setPrefCn(detail.getPrefCn());
        if (detail.getProcedureCn() != null) job.setProcedureCn(detail.getProcedureCn());
        if (detail.getNcsCd() != null) job.setNcsCd(detail.getNcsCd());
        if (detail.getNcsNm() != null) job.setNcsNm(detail.getNcsNm());
        if (detail.getJobType() != null) job.setJobType(detail.getJobType());
        if (detail.getWorkRgnNm() != null) job.setWorkRgnNm(detail.getWorkRgnNm());
        if (detail.getRegion() != null) job.setRegion(detail.getRegion());
        if (detail.getCareer() != null) job.setCareer(detail.getCareer());
        if (detail.getRecrutSeNm() != null) job.setRecrutSeNm(detail.getRecrutSeNm());
        if (detail.getEducation() != null) job.setEducation(detail.getEducation());
        if (detail.getAcbgCondNm() != null) job.setAcbgCondNm(detail.getAcbgCondNm());
        if (detail.getHireCnt() != null) job.setHireCnt(detail.getHireCnt());
        if (detail.getStartDate() != null) job.setStartDate(detail.getStartDate());
        if (detail.getEndDate() != null) job.setEndDate(detail.getEndDate());
    }

    @Override
    public List<String> getRegions() {
        return sortKnown(splitTokens(jobMapper.getDistinctRegions()), REGION_ORDER);
    }

    @Override
    public List<String> getJobTypes() {
        return new ArrayList<String>(new TreeSet<String>(splitTokens(jobMapper.getDistinctJobTypes())));
    }

    @Override
    public List<String> getEmploymentTypes() {
        return new ArrayList<String>(new TreeSet<String>(splitTokens(jobMapper.getDistinctEmploymentTypes())));
    }

    @Override
    public List<String> getCareers() {
        return sortKnown(splitTokens(jobMapper.getDistinctCareers()), CAREER_ORDER);
    }

    @Override
    public List<String> getCompanyTypes() {
        return new ArrayList<String>(new TreeSet<String>(splitTokens(jobMapper.getDistinctCompanyTypes())));
    }

    private List<String> splitTokens(List<String> raw) {
        Set<String> set = new LinkedHashSet<String>();
        if (raw == null) {
            return new ArrayList<String>();
        }
        for (String value : raw) {
            if (value == null) {
                continue;
            }
            for (String part : value.split(",")) {
                String token = part.trim();
                if (token.isEmpty()) {
                    continue;
                }
                if ("전남광주".equals(token)) {
                    set.add("광주");
                    set.add("전남");
                } else {
                    set.add(token);
                }
            }
        }
        return new ArrayList<String>(set);
    }

    private List<String> sortKnown(List<String> values, List<String> preferred) {
        List<String> result = new ArrayList<String>();
        Set<String> remain = new LinkedHashSet<String>(values);
        for (String item : preferred) {
            if (remain.remove(item)) {
                result.add(item);
            }
        }
        List<String> rest = new ArrayList<String>(remain);
        rest.sort(null);
        result.addAll(rest);
        return result;
    }
}
