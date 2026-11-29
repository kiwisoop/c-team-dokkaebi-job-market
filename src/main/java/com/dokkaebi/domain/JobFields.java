package com.dokkaebi.domain;

import java.util.Arrays;
import java.util.Collections;
import java.util.List;

/** 맞춤 알림(관심 분야)과 공고 등록에서 공통으로 쓰는 분야 목록 */
public final class JobFields {

    public static final List<String> FIELDS = Collections.unmodifiableList(Arrays.asList(
            "IT·개발", "디자인", "마케팅", "영업", "경영·사무", "생산·제조", "교육", "의료·보건", "공공·공기업"));

    private JobFields() {
    }
}
