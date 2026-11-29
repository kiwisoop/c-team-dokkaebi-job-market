package com.dokkaebi.collector;

import java.io.ByteArrayInputStream;
import java.nio.charset.StandardCharsets;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

import javax.xml.parsers.DocumentBuilder;
import javax.xml.parsers.DocumentBuilderFactory;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.util.UriComponentsBuilder;
import org.w3c.dom.Document;
import org.w3c.dom.Element;
import org.w3c.dom.NodeList;

import com.dokkaebi.domain.JobFileVO;
import com.dokkaebi.domain.JobVO;

@Component
public class Work24JobCollector implements JobCollector {

    private static final Logger log = LoggerFactory.getLogger(Work24JobCollector.class);
    private static final String LIST_URL = "https://www.work24.go.kr/cm/openApi/call/wk/callOpenApiSvcInfo210L21.do";
    private static final String DETAIL_URL = "https://www.work24.go.kr/cm/openApi/call/wk/callOpenApiSvcInfo210D21.do";
    private static final String SOURCE = "WORK24";

    @Value("${work24.serviceKey:}")
    private String serviceKey;

    private final RestTemplate restTemplate = new RestTemplate();
    private int lastTotalCount = 0;

    @Override
    public String getSourceName() {
        return SOURCE;
    }

    @Override
    public int getTotalCount() {
        return lastTotalCount;
    }

    @Override
    public List<JobVO> fetchList(int pageNo, int numOfRows) {
        List<JobVO> jobs = new ArrayList<JobVO>();
        if (isBlank(serviceKey)) {
            log.warn("work24.serviceKey not configured");
            return jobs;
        }

        try {
            String url = UriComponentsBuilder.fromHttpUrl(LIST_URL)
                .queryParam("authKey", serviceKey)
                .queryParam("callTp", "L")
                .queryParam("returnType", "XML")
                .queryParam("startPage", pageNo)
                .queryParam("display", numOfRows)
                .build(false)
                .toUriString();

            log.info("Fetching Work24 공채속보 list: startPage={}, display={}", pageNo, numOfRows);
            Document doc = parseXml(getUtf8(url));
            if (doc == null) {
                return jobs;
            }

            Element root = doc.getDocumentElement();
            String total = text(root, "total");
            if (total != null) {
                lastTotalCount = Integer.parseInt(total);
            }

            SimpleDateFormat sdf = new SimpleDateFormat("yyyyMMdd");
            NodeList items = root.getElementsByTagName("dhsOpenEmpInfo");
            for (int i = 0; i < items.getLength(); i++) {
                Element item = (Element) items.item(i);
                JobVO job = new JobVO();
                job.setSource(SOURCE);
                job.setSourceJobId(text(item, "empSeqno"));
                job.setTitle(text(item, "empWantedTitle"));
                job.setOrgName(text(item, "empBusiNm"));
                job.setCompanyType(text(item, "coClcdNm"));
                job.setHireTypeNm(normalizeList(text(item, "empWantedTypeNm")));
                job.setEmploymentType(job.getHireTypeNm());
                job.setUrl(firstNonBlank(text(item, "empWantedHomepgDetail"), text(item, "empWantedMobileUrl")));

                String startStr = text(item, "empWantedStdt");
                String endStr = text(item, "empWantedEndt");
                if (startStr != null && startStr.length() == 8) {
                    job.setStartDate(sdf.parse(startStr));
                }
                if (endStr != null && endStr.length() == 8) {
                    job.setEndDate(sdf.parse(endStr));
                }

                if (isBlank(job.getSourceJobId()) || isBlank(job.getTitle())) {
                    continue;
                }

                try {
                    applyDetail(job, fetchDetail(job.getSourceJobId()));
                    Thread.sleep(80);
                } catch (InterruptedException ie) {
                    Thread.currentThread().interrupt();
                } catch (Exception e) {
                    log.warn("Work24 detail enrich failed for {}: {}", job.getSourceJobId(), e.getMessage());
                }

                jobs.add(job);
            }

            log.info("Fetched {} Work24 jobs (total: {})", jobs.size(), lastTotalCount);
        } catch (Exception e) {
            log.error("Error fetching Work24 job list", e);
        }
        return jobs;
    }

    @Override
    public JobVO fetchDetail(String sourceJobId) {
        if (isBlank(serviceKey) || isBlank(sourceJobId)) {
            return null;
        }
        try {
            String url = UriComponentsBuilder.fromHttpUrl(DETAIL_URL)
                .queryParam("authKey", serviceKey)
                .queryParam("returnType", "XML")
                .queryParam("callTp", "D")
                .queryParam("empSeqno", sourceJobId)
                .queryParam("empSelfintroOfferYn", "Y")
                .queryParam("empSelsOfferYn", "Y")
                .queryParam("empRecrOfferYn", "Y")
                .build(false)
                .toUriString();

            log.info("Fetching Work24 job detail: empSeqno={}", sourceJobId);
            Document doc = parseXml(getUtf8(url));
            if (doc == null) {
                return null;
            }
            Element root = doc.getDocumentElement();
            JobVO job = new JobVO();
            job.setSource(SOURCE);
            job.setSourceJobId(sourceJobId);
            job.setTitle(text(root, "empWantedTitle"));
            job.setOrgName(text(root, "empBusiNm"));
            job.setCompanyType(text(root, "coClcdNm"));
            job.setHireTypeNm(normalizeList(text(root, "empWantedTypeNm")));
            job.setEmploymentType(job.getHireTypeNm());
            job.setUrl(firstNonBlank(text(root, "empWantedHomepgDetail"), text(root, "empWantedHomepg"), text(root, "empWantedMobileUrl")));

            List<String> regions = new ArrayList<String>();
            List<String> careers = new ArrayList<String>();
            List<String> edus = new ArrayList<String>();
            int hireCnt = 0;
            boolean hasHireCnt = false;
            StringBuilder qualify = new StringBuilder();

            NodeList recrNodes = root.getElementsByTagName("empRecrListInfo");
            for (int i = 0; i < recrNodes.getLength(); i++) {
                Element recr = (Element) recrNodes.item(i);
                String name = text(recr, "empRecrNm");
                String jobCont = text(recr, "jobCont");
                String career = text(recr, "empWantedCareerNm");
                String edu = text(recr, "empWantedEduNm");
                String etc = text(recr, "sptCertEtc");
                String region = text(recr, "workRegionNm");
                String memo = text(recr, "empRecrMemoCont");
                String cnt = text(recr, "recrPsncnt");
                if (region != null) {
                    regions.add(region);
                }
                if (career != null) {
                    careers.add(career);
                }
                if (edu != null) {
                    edus.add(edu);
                }
                if (cnt != null) {
                    try {
                        hireCnt += Integer.parseInt(cnt.replaceAll("[^0-9]", ""));
                        hasHireCnt = true;
                    } catch (NumberFormatException ignored) {
                    }
                }
                if (name != null || jobCont != null || etc != null) {
                    if (qualify.length() > 0) {
                        qualify.append("\n\n");
                    }
                    qualify.append("[모집부문]");
                    if (name != null) {
                        qualify.append("\n").append(name);
                    }
                    if (jobCont != null) {
                        qualify.append("\n직무: ").append(jobCont);
                    }
                    if (career != null) {
                        qualify.append("\n지원자격(경력): ").append(career);
                    }
                    if (edu != null) {
                        qualify.append("\n지원자격(학력): ").append(edu);
                    }
                    if (etc != null) {
                        qualify.append("\n지원자격(기타):\n").append(etc);
                    }
                    if (region != null) {
                        qualify.append("\n근무지: ").append(region);
                    }
                    if (cnt != null) {
                        qualify.append("\n모집인원: ").append(cnt);
                    }
                    if (memo != null) {
                        qualify.append("\n비고: ").append(memo);
                    }
                }
            }

            appendSection(qualify, "공통사항", text(root, "recrCommCont"));
            appendSection(qualify, "모집 요약", text(root, "empnRecrSummaryCont"));
            appendSection(qualify, "제출서류", text(root, "empSubmitDocCont"));
            appendSection(qualify, "접수방법", text(root, "empRcptMthdCont"));
            appendSection(qualify, "합격자발표", text(root, "empAcptPsnAnncCont"));
            appendSection(qualify, "문의", text(root, "inqryCont"));

            job.setQualifyCn(qualify.length() == 0 ? null : qualify.toString());
            job.setPrefCn(text(root, "empnEtcCont"));

            StringBuilder procedure = new StringBuilder();
            NodeList selNodes = root.getElementsByTagName("empSelsListInfo");
            int step = 1;
            for (int i = 0; i < selNodes.getLength(); i++) {
                Element sel = (Element) selNodes.item(i);
                // skip self-intro question nodes that only have selfintroQstCont
                String selsNm = text(sel, "selsNm");
                if (selsNm == null && text(sel, "selsCont") == null && text(sel, "selsSchdCont") == null) {
                    continue;
                }
                if (procedure.length() > 0) {
                    procedure.append("\n");
                }
                procedure.append(step++).append(". ");
                if (selsNm != null) {
                    procedure.append(selsNm);
                }
                String schd = text(sel, "selsSchdCont");
                String cont = text(sel, "selsCont");
                String memo = text(sel, "selsMemoCont");
                if (schd != null) {
                    procedure.append(" (").append(schd).append(")");
                }
                if (cont != null) {
                    procedure.append("\n").append(cont);
                }
                if (memo != null) {
                    procedure.append("\n").append(memo);
                }
            }
            job.setProcedureCn(procedure.length() == 0 ? null : procedure.toString());

            List<String> jobCds = new ArrayList<String>();
            List<String> jobNms = new ArrayList<String>();
            NodeList jobNodes = root.getElementsByTagName("empJobsListInfo");
            for (int i = 0; i < jobNodes.getLength(); i++) {
                Element je = (Element) jobNodes.item(i);
                String cd = text(je, "jobsCd");
                String nm = text(je, "jobsCdKorNm");
                if (cd != null) {
                    jobCds.add(cd);
                }
                if (nm != null) {
                    jobNms.add(nm);
                }
            }
            job.setNcsCd(joinUnique(jobCds));
            job.setNcsNm(joinUnique(jobNms));
            job.setJobType(job.getNcsNm());

            String regionNm = joinUnique(regions);
            job.setWorkRgnNm(regionNm);
            job.setRegion(regionNm);
            String careerNm = joinUnique(careers);
            job.setCareer(careerNm);
            job.setRecrutSeNm(careerNm);
            String eduNm = joinUnique(edus);
            job.setEducation(eduNm);
            job.setAcbgCondNm(eduNm);
            if (hasHireCnt) {
                job.setHireCnt(hireCnt);
            }

            List<JobFileVO> files = new ArrayList<JobFileVO>();
            NodeList fileNodes = root.getElementsByTagName("regFileListInfo");
            for (int i = 0; i < fileNodes.getLength(); i++) {
                Element fe = (Element) fileNodes.item(i);
                String name = text(fe, "regFileNm");
                if (name == null) {
                    continue;
                }
                JobFileVO file = new JobFileVO();
                file.setSortNo(i + 1);
                file.setFileName(name);
                file.setFileType("A");
                files.add(file);
            }
            if (!files.isEmpty()) {
                job.setFiles(files);
            }

            SimpleDateFormat sdf = new SimpleDateFormat("yyyyMMdd");
            String startStr = text(root, "empWantedStdt");
            String endStr = text(root, "empWantedEndt");
            if (startStr != null && startStr.length() == 8) {
                job.setStartDate(sdf.parse(startStr));
            }
            if (endStr != null && endStr.length() == 8) {
                job.setEndDate(sdf.parse(endStr));
            }
            return job;
        } catch (Exception e) {
            log.error("Error fetching Work24 job detail: {}", sourceJobId, e);
            return null;
        }
    }

    private void applyDetail(JobVO job, JobVO detail) {
        if (detail == null) {
            return;
        }
        copyIfPresent(job, detail);
        job.setDetailFetched("Y");
        job.setFiles(detail.getFiles());
    }

    static void copyIfPresent(JobVO job, JobVO detail) {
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

    private String getUtf8(String url) {
        ResponseEntity<byte[]> response = restTemplate.getForEntity(url, byte[].class);
        byte[] body = response.getBody();
        if (body == null || body.length == 0) {
            return null;
        }
        return new String(body, StandardCharsets.UTF_8);
    }

    private Document parseXml(String xml) throws Exception {
        if (isBlank(xml)) {
            return null;
        }
        DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();
        factory.setNamespaceAware(false);
        factory.setExpandEntityReferences(false);
        try {
            factory.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
            factory.setFeature("http://xml.org/sax/features/external-general-entities", false);
            factory.setFeature("http://xml.org/sax/features/external-parameter-entities", false);
        } catch (Exception ignored) {
        }
        DocumentBuilder builder = factory.newDocumentBuilder();
        return builder.parse(new ByteArrayInputStream(xml.getBytes(StandardCharsets.UTF_8)));
    }

    private static String text(Element parent, String tag) {
        NodeList nodes = parent.getElementsByTagName(tag);
        if (nodes.getLength() == 0) {
            return null;
        }
        String value = nodes.item(0).getTextContent();
        if (value == null) {
            return null;
        }
        value = value.trim();
        return value.isEmpty() ? null : value;
    }

    private static void appendSection(StringBuilder sb, String title, String body) {
        if (body == null) {
            return;
        }
        if (sb.length() > 0) {
            sb.append("\n\n");
        }
        sb.append("[").append(title).append("]\n").append(body);
    }

    private static String normalizeList(String raw) {
        if (raw == null) {
            return null;
        }
        return joinUnique(java.util.Arrays.asList(raw.split("[,|]")));
    }

    private static String joinUnique(List<String> values) {
        Set<String> set = new LinkedHashSet<String>();
        if (values != null) {
            for (String value : values) {
                if (value == null) {
                    continue;
                }
                for (String part : value.split("[,|]")) {
                    String token = part.trim();
                    if (!token.isEmpty()) {
                        set.add(token);
                    }
                }
            }
        }
        if (set.isEmpty()) {
            return null;
        }
        StringBuilder sb = new StringBuilder();
        for (String token : set) {
            if (sb.length() > 0) {
                sb.append(",");
            }
            sb.append(token);
        }
        return sb.toString();
    }

    private static String firstNonBlank(String... values) {
        if (values == null) {
            return null;
        }
        for (String value : values) {
            if (!isBlank(value)) {
                return value;
            }
        }
        return null;
    }

    private static boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }
}
