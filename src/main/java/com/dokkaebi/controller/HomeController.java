package com.dokkaebi.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class HomeController {

	@GetMapping("/")
	public String home() {
		// 메인 화면은 정적 소개 페이지(index.html)를 사용한다
		return "redirect:/resources/front/index.html";
	}
}
