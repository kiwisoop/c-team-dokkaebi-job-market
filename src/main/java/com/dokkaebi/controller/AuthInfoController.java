package com.dokkaebi.controller;

import javax.servlet.http.HttpServletRequest;

import org.springframework.security.authentication.AnonymousAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.web.csrf.CsrfToken;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import com.dokkaebi.security.CustomUser;

/**
 * 정적 화면(resources/front/*.html)의 메뉴가 서버 로그인 상태를 알 수 있도록
 * 현재 로그인 정보를 JSON 으로 돌려준다. 비밀번호 등 민감 정보는 포함하지 않는다.
 */
@Controller
public class AuthInfoController {

    @GetMapping(value = "/member/me", produces = "application/json;charset=UTF-8")
    @ResponseBody
    public String me(Authentication auth, HttpServletRequest request) {
        if (auth == null || auth instanceof AnonymousAuthenticationToken || !auth.isAuthenticated()) {
            return "{\"authenticated\":false}";
        }

        String name = auth.getName();
        if (auth.getPrincipal() instanceof CustomUser) {
            CustomUser cu = (CustomUser) auth.getPrincipal();
            if (cu.getMember() != null && cu.getMember().getUsername() != null) {
                name = cu.getMember().getUsername();
            }
        }

        boolean admin = false;
        for (GrantedAuthority ga : auth.getAuthorities()) {
            if ("ROLE_ADMIN".equals(ga.getAuthority())) {
                admin = true;
                break;
            }
        }

        String param = "_csrf";
        String token = "";
        Object attr = request.getAttribute("_csrf");
        if (attr instanceof CsrfToken) {
            param = ((CsrfToken) attr).getParameterName();
            token = ((CsrfToken) attr).getToken();
        }

        return "{\"authenticated\":true,\"admin\":" + admin
                + ",\"name\":" + quote(name)
                + ",\"csrfParam\":" + quote(param)
                + ",\"csrfToken\":" + quote(token) + "}";
    }

    private static String quote(String s) {
        StringBuilder sb = new StringBuilder("\"");
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '"': sb.append("\\\""); break;
                case '\\': sb.append("\\\\"); break;
                case '<': sb.append("\\u003c"); break;
                case '>': sb.append("\\u003e"); break;
                case '&': sb.append("\\u0026"); break;
                default:
                    if (c < 0x20) {
                        sb.append(String.format("\\u%04x", (int) c));
                    } else {
                        sb.append(c);
                    }
            }
        }
        return sb.append('"').toString();
    }
}
