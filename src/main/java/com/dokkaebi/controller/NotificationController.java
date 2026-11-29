package com.dokkaebi.controller;

import java.security.Principal;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.dokkaebi.domain.JobFields;
import com.dokkaebi.service.NotificationService;

/** 맞춤 알림: 관심 분야 설정 + 내 알림 (로그인한 회원 전용) */
@Controller
@RequestMapping("/alerts")
@PreAuthorize("isAuthenticated()")
public class NotificationController {

    @Autowired
    private NotificationService notificationService;

    @GetMapping({ "", "/" })
    public String list(Principal principal, Model model) {
        String userid = principal.getName();
        model.addAttribute("fields", JobFields.FIELDS);
        model.addAttribute("interests", notificationService.getInterests(userid));
        model.addAttribute("notis", notificationService.getMine(userid));
        model.addAttribute("unread", notificationService.countUnread(userid));
        return "alerts/list";
    }

    @PostMapping("/interests")
    public String saveInterests(@RequestParam(value = "field", required = false) List<String> fields,
                                Principal principal, RedirectAttributes rttr) {
        int n = notificationService.saveInterests(principal.getName(), fields);
        rttr.addFlashAttribute("message", n > 0
                ? "관심 분야가 저장되었습니다. (" + n + "개)"
                : "관심 분야가 모두 해제되었습니다.");
        return "redirect:/alerts";
    }

    @PostMapping("/readAll")
    public String readAll(Principal principal, RedirectAttributes rttr) {
        notificationService.markAllRead(principal.getName());
        rttr.addFlashAttribute("message", "모두 읽음 처리했습니다.");
        return "redirect:/alerts";
    }

    /** 알림 제목을 눌렀을 때: 읽음 처리 후 알림에 걸린 경로로 이동 */
    @GetMapping("/go")
    public String go(@RequestParam("id") Long id, Principal principal) {
        String link = notificationService.openAndGetLink(principal.getName(), id);
        if (link == null || link.trim().isEmpty()) {
            return "redirect:/alerts";
        }
        link = link.trim();
        // 사이트 내 경로("/..." 이면서 "//" 아님) 또는 http/https 주소만 허용
        if ((link.startsWith("/") && !link.startsWith("//")) || link.matches("^https?://\\S+$")) {
            return "redirect:" + link;
        }
        return "redirect:/alerts";
    }
}
