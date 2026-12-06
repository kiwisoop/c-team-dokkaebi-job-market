package com.dokkaebi.controller;

import java.text.SimpleDateFormat;
import java.util.Date;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.propertyeditors.CustomDateEditor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.WebDataBinder;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.InitBinder;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.dokkaebi.domain.JobVO;
import com.dokkaebi.service.AdminService;
import com.dokkaebi.service.JobService;

/** 관리자 전용 화면: /admin/** (ROLE_ADMIN) */
@Controller
@RequestMapping("/admin")
@PreAuthorize("hasRole('ROLE_ADMIN')")
public class AdminController {

    private static final Logger log = LoggerFactory.getLogger(AdminController.class);

    @Autowired
    private AdminService adminService;

    @Autowired
    private JobService jobService;

    @InitBinder
    public void initBinder(WebDataBinder binder) {
        SimpleDateFormat fmt = new SimpleDateFormat("yyyy-MM-dd");
        fmt.setLenient(false);
        binder.registerCustomEditor(Date.class, new CustomDateEditor(fmt, true));
    }

    @GetMapping({ "", "/" })
    public String index() {
        return "redirect:/admin/main";
    }

    /** 대시보드 */
    @GetMapping("/main")
    public String main(Model model) {
        model.addAttribute("stats", adminService.getStats());
        model.addAttribute("recent", adminService.getRecentNotifications(5));
        return "admin/main";
    }

    /** 채용정보 수집(잡알리오 등) 실행 */
    @PostMapping("/job/refresh")
    public String refresh(RedirectAttributes rttr) {
        log.info("admin: job refresh");
        int count = jobService.refresh();
        rttr.addFlashAttribute("message", count + "건의 채용정보를 갱신했습니다.");
        return "redirect:/admin/main";
    }

    /** 메시지 발송 화면 */
    @GetMapping("/notice")
    public String noticeForm(Model model) {
        model.addAttribute("members", adminService.getMembers());
        model.addAttribute("recent", adminService.getRecentNotifications(20));
        return "admin/notice";
    }

    @PostMapping("/notice")
    public String notice(@RequestParam("to") String to,
                         @RequestParam("title") String title,
                         @RequestParam(value = "link", required = false) String link,
                         RedirectAttributes rttr) {
        try {
            int n = adminService.sendMessage(to, title, link);
            rttr.addFlashAttribute("message", n + "명에게 메시지를 보냈습니다.");
        } catch (IllegalArgumentException e) {
            rttr.addFlashAttribute("error", e.getMessage());
        }
        return "redirect:/admin/notice";
    }

    /** 공고 직접 등록 화면 */
    @GetMapping("/job/register")
    public String jobForm(Model model) {
        model.addAttribute("fields", com.dokkaebi.domain.JobFields.FIELDS);
        model.addAttribute("jobTypes", jobService.getJobTypes());
        model.addAttribute("companyTypes", jobService.getCompanyTypes());
        model.addAttribute("employmentTypes", jobService.getEmploymentTypes());
        model.addAttribute("educations", java.util.Arrays.asList("학력무관", "고졸", "대졸(2~3년)", "대졸(4년)", "석사", "박사"));
        model.addAttribute("careers", jobService.getCareers());
        java.util.List<String> sido = java.util.Arrays.asList("서울", "부산", "대구", "인천", "광주", "대전", "울산", "세종",
                "경기", "강원", "충북", "충남", "전북", "전남", "경북", "경남", "제주", "지역무관");
        model.addAttribute("regions", sido);
        return "admin/jobRegister";
    }

    @PostMapping("/job/register")
    public String jobRegister(JobVO job,
                              @RequestParam(value = "notifyField", required = false) String notifyField,
                              RedirectAttributes rttr) {
        try {
            int n = adminService.registerJobAndNotify(job, notifyField);
            rttr.addFlashAttribute("message",
                    "공고를 등록했습니다. 알림 대상 " + n + "명에게 알림을 보냈습니다.");
        } catch (IllegalArgumentException e) {
            rttr.addFlashAttribute("error", e.getMessage());
            return "redirect:/admin/job/register";
        }
        return "redirect:/admin/job/register";
    }

    /** 회원 목록 */
    @GetMapping("/members")
    public String members(Model model) {
        model.addAttribute("members", adminService.getMembers());
        return "admin/members";
    }
}
