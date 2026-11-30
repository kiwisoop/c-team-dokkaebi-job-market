/* 공통 스크립트: 임시 저장소(localStorage), 로그인 상태, 헤더/푸터, 토스트, 유틸
 * ※ 백엔드 연결 전 화면 확인용. 실제 연동 시 이 파일의 Store/Auth 부분을 API 호출로 교체한다.
 * ※ 비밀번호 평문 저장은 데모용이며 실제 서버에서는 반드시 BCrypt 등으로 암호화한다. */
(function (w) {
  'use strict';
  var K = { users: 'dk_users', session: 'dk_session', jobs: 'dk_jobs', posts: 'dk_posts', noti: 'dk_noti', saved: 'dk_saved', seeded: 'dk_seeded_v1', work24: 'dk_work24_at' };

  var Store = {
    get: function (k, def) { try { var v = localStorage.getItem(k); return v ? JSON.parse(v) : def; } catch (e) { return def; } },
    set: function (k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch (e) { /* 저장 불가 환경 무시 */ } }
  };

  function seed() {
    seedDemo();
    /* 학과·재학 구분이 생기기 전에 만들어진 시연 계정에 기본값을 채운다 */
    var DEMO_PROFILE = { student1: ['컴퓨터공학과', '재학생'], alumni1: ['컴퓨터공학과', '졸업생'] };
    var us = Store.get(K.users, []), fixed = false;
    us.forEach(function (u) { var d = DEMO_PROFILE[u.id]; if (d && !u.dept) { u.dept = d[0]; u.status = d[1]; fixed = true; } });
    if (fixed) Store.set(K.users, us);
    /* 고용24 공채속보 실데이터(js/work24-data.js)가 있으면 시연용 공고 대신 사용한다. 새로 받은 데이터일 때만 교체 */
    if (w.WORK24_JOBS && Store.get(K.work24, '') !== w.WORK24_FETCHED_AT) {
      var t = today();
      Store.set(K.jobs, w.WORK24_JOBS.map(function (j) { j.status = j.end < t ? '마감' : '모집중'; return j; }));
      Store.set(K.work24, w.WORK24_FETCHED_AT);
    }
    /* 시연 알림이 예전 시연 공고(jobs.html?id=1)를 가리키면, 실제로 있는 IT·개발 공고로 바꿔 '찾을 수 없음'이 뜨지 않게 한다 */
    if (w.WORK24_JOBS) {
      var jobs = Store.get(K.jobs, []), notis = Store.get(K.noti, []), it = null;
      notis.forEach(function (n, i) {
        var m = /^(?:jobs|job-view)\.html\?id=(\d+)$/.exec(n.link || '');
        if (!m || jobs.some(function (j) { return j.id === +m[1]; })) return;
        it = it || jobs.filter(function (j) { return j.field === (n.field || 'IT·개발') && j.status === '모집중'; })[0] || jobs[0];
        if (it) { notis[i].title = it.title; notis[i].link = 'job-view.html?id=' + it.id; }
      });
      if (it) Store.set(K.noti, notis);
    }
  }
  function seedDemo() {
    if (Store.get(K.seeded, false)) return;
    Store.set(K.users, [
      { id: 'admin', pw: 'admin1234!', name: '관리자', email: 'admin@mokpo.ac.kr', role: 'ADMIN', interests: [] },
      { id: 'student1', pw: 'student1!', name: '이서연', email: 'student1@mokpo.ac.kr', dept: '컴퓨터공학과', status: '재학생', role: 'USER', interests: ['IT·개발'] },
      { id: 'alumni1', pw: 'alumni1234!', name: '김가온', email: 'alumni1@mail.com', dept: '컴퓨터공학과', status: '졸업생', role: 'USER', interests: [] }
    ]);
    Store.set(K.jobs, SEED_JOBS);
    Store.set(K.posts, SEED_POSTS);
    Store.set(K.noti, [
      { id: 1, userId: 'student1', type: 'JOB', title: '백엔드 개발자 (Java/Spring) 신입 채용', field: 'IT·개발', link: 'jobs.html?id=1', at: '2026-11-02 09:12', read: false }
    ]);
    Store.set(K.saved, {});
    Store.set(K.seeded, true);
  }

  function esc(s) {
    return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
      return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
    });
  }
  function now() {
    var d = new Date(), p = function (n) { return n < 10 ? '0' + n : '' + n; };
    return d.getFullYear() + '-' + p(d.getMonth() + 1) + '-' + p(d.getDate()) + ' ' + p(d.getHours()) + ':' + p(d.getMinutes());
  }
  function today() { return now().slice(0, 10); }
  function qs(name) { return new URLSearchParams(location.search).get(name); }
  function nextId(list) { return list.reduce(function (m, x) { return Math.max(m, x.id); }, 0) + 1; }
  /* 외부 링크는 http/https만 허용 (XSS 방지) */
  function safeUrl(u) { return /^https?:\/\//i.test(u) ? u : '#'; }

  /* 서버(Spring)에서 서비스되는 경우의 컨텍스트 경로. 서버 밖에서 열면 null.
   * 서버로 서비스될 때 로그인/회원가입은 목업이 아니라 서버(/member/login, /member/signup)를 사용한다. */
  var SERVER_BASE = (location.protocol.indexOf('http') === 0 && location.pathname.indexOf('/resources/front/') > -1)
    ? location.pathname.split('/resources/front/')[0] : null;

  /* 채용정보 목록: 서버로 서비스되면 서버 목록(/job/list, DB에 수집된 공고)을, 아니면 정적 시연 화면(jobs.html)을 쓴다.
   * 화면 안의 링크·검색은 jobs.html 로 두고, 서버에서는 아래에서 검색 조건 이름을 서버 것으로 바꿔 넘긴다. */
  var JOB_PARAM = { q: 'keyword', type: 'companyType', field: 'jobType', region: 'region', career: 'career', emp: 'employmentType', status: 'status', sort: 'sort', page: 'pageNum' };
  function serverJobsUrl(search) {
    var out = new URLSearchParams();
    new URLSearchParams(search || '').forEach(function (v, k) { if (JOB_PARAM[k] && v) out.set(JOB_PARAM[k], v); });
    var s = out.toString();
    return SERVER_BASE + '/job/list' + (s ? '?' + s : '');
  }
  function jobsHref() { return SERVER_BASE !== null ? SERVER_BASE + '/job/list' : 'jobs.html'; }
  if (SERVER_BASE !== null && /\/jobs\.html$/.test(location.pathname)) location.replace(serverJobsUrl(location.search));

  var Auth = {
    current: function () {
      var id = Store.get(K.session, null);
      if (!id) return null;
      return Store.get(K.users, []).filter(function (u) { return u.id === id; })[0] || null;
    },
    login: function (id, pw) {
      var u = Store.get(K.users, []).filter(function (x) { return x.id === id && x.pw === pw; })[0];
      if (!u) return false;
      Store.set(K.session, u.id); return true;
    },
    logout: function () { try { localStorage.removeItem(K.session); } catch (e) {} },
    isAdmin: function () { var u = Auth.current(); return !!u && u.role === 'ADMIN'; },
    /* 로그인 필요 페이지 보호 */
    require: function () {
      if (SERVER_BASE !== null) { location.replace(SERVER_BASE + '/member/login'); return false; }
      if (!Auth.current()) { location.replace('login.html?next=' + encodeURIComponent(location.pathname.split('/').pop() + location.search)); return false; }
      return true;
    },
    update: function (user) {
      var us = Store.get(K.users, []);
      us = us.map(function (u) { return u.id === user.id ? user : u; });
      Store.set(K.users, us);
    }
  };

  var Noti = {
    mine: function () {
      var u = Auth.current(); if (!u) return [];
      return Store.get(K.noti, []).filter(function (n) { return n.userId === u.id; }).sort(function (a, b) { return b.id - a.id; });
    },
    unread: function () { return Noti.mine().filter(function (n) { return !n.read; }).length; },
    push: function (n) {
      var list = Store.get(K.noti, []); n.id = nextId(list); n.at = now(); n.read = false; list.push(n); Store.set(K.noti, list);
    }
  };

  /* 게시글 구분(재학생/졸업생/일반)이 없는 예전 시연 데이터는 목업 원본에서, 그래도 없으면 '일반'으로 읽는다 */
  var Posts = {
    all: function () {
      var seed = w.SEED_POSTS || [], users = Store.get(K.users, []);
      return Store.get(K.posts, []).map(function (p) {
        var s = seed.filter(function (x) { return x.id === p.id && x.writerId === p.writerId; })[0];
        if (!p.category) p.category = s && s.category ? s.category : '일반';
        /* 학과·이름 공개 여부가 없는 예전 글: 시연 원본 → 글쓴이 회원 정보 순으로 채운다 */
        if (p.dept == null) {
          var wr = users.filter(function (x) { return x.id === p.writerId; })[0];
          p.dept = s && s.dept != null ? s.dept : (wr && wr.dept) || '';
          if (p.anon == null) p.anon = !!(s && s.anon);
        }
        return p;
      });
    },
    /* 게시판에 보이는 글쓴이: 학과 + (공개한 경우) 이름. 이름을 숨긴 글은 학과만 보인다 */
    author: function (p) {
      var wr = Store.get(K.users, []).filter(function (x) { return x.id === p.writerId; })[0];
      if (wr && wr.role === 'ADMIN') return '관리자';
      var dept = p.dept || '학과 미입력';
      return p.anon ? dept + ' · 이름 비공개' : dept + ' · ' + p.writer;
    },
    catTag: function (c) {
      var cls = { '재학생': '', '졸업생': 'navy', '일반': 'gray' };
      return c ? '<span class="tag ' + (cls[c] != null ? cls[c] : 'gray') + '">' + esc(c) + '</span>' : '';
    }
  };

  /* ---------- UI ---------- */

  /* 구분 탭 (WAI-ARIA tabs): items = [{ value, label, count, title }], 클릭과 ←/→/Home/End 키로 선택 */
  function segTabs(box, panel, items, selected, onSelect) {
    var pre = box.id || 'tabs';
    box.setAttribute('role', 'tablist');
    box.innerHTML = items.map(function (it, i) {
      var on = it.value === selected;
      return '<button type="button" role="tab" id="' + pre + '-' + i + '" aria-controls="' + panel.id + '" aria-selected="' + on + '" tabindex="' + (on ? 0 : -1) + '"' +
        ' data-value="' + esc(it.value) + '"' + (it.title ? ' title="' + esc(it.title) + '"' : '') + '>' + esc(it.label) +
        (it.count != null ? '<span class="cnt">' + it.count + '</span>' : '') + '</button>';
    }).join('') + '<span class="seg-thumb" aria-hidden="true"></span>';
    box.classList.add('has-thumb');
    /* 선택 표시(남색 막대)가 고른 탭으로 미끄러지듯 옮겨 가 무엇이 바뀌었는지 보여 준다 */
    var thumb = box.querySelector('.seg-thumb');
    function place(btn, animate) {
      if (!btn) return;
      if (!animate) box.classList.add('no-anim');
      thumb.style.left = btn.offsetLeft + 'px';
      thumb.style.width = btn.offsetWidth + 'px';
      if (!animate) { void thumb.offsetWidth; box.classList.remove('no-anim'); }
    }
    function pick(btn, focus) {
      Array.prototype.forEach.call(box.querySelectorAll('[role=tab]'), function (b) { var on = b === btn; b.setAttribute('aria-selected', on); b.tabIndex = on ? 0 : -1; });
      panel.setAttribute('aria-labelledby', btn.id);
      place(btn, true);
      if (focus) btn.focus();
      onSelect(btn.getAttribute('data-value'));
    }
    w.addEventListener('resize', function () { place(box.querySelector('[aria-selected="true"]'), false); });
    box.onclick = function (e) { var b = e.target.closest('[role=tab]'); if (b) pick(b); };
    box.onkeydown = function (e) {
      var bs = Array.prototype.slice.call(box.querySelectorAll('[role=tab]')), i = bs.indexOf(document.activeElement);
      if (i < 0) return;
      var n = e.key === 'ArrowRight' ? (i + 1) % bs.length : e.key === 'ArrowLeft' ? (i - 1 + bs.length) % bs.length : e.key === 'Home' ? 0 : e.key === 'End' ? bs.length - 1 : -1;
      if (n > -1) { e.preventDefault(); pick(bs[n], true); }
    };
    var cur = box.querySelector('[aria-selected="true"]') || box.querySelector('[role=tab]');
    if (cur) panel.setAttribute('aria-labelledby', cur.id);
    place(box.querySelector('[aria-selected="true"]'), false);
    /* 웹폰트가 늦게 적용되면 탭 너비가 바뀌므로 한 번 더 맞춘다 */
    if (document.fonts && document.fonts.ready) document.fonts.ready.then(function () { place(box.querySelector('[aria-selected="true"]'), false); });
  }
  /* 페이지 번호: 10개씩 묶어서 보여 준다.  « 처음 · ‹ 이전 10페이지 · 번호 10개 · 다음 10페이지 › · 끝 » */
  var PAGE_BLOCK = 10;
  function pager(box, page, pages, onGo) {
    box.setAttribute('role', 'navigation');
    box.setAttribute('aria-label', '페이지 이동');
    if (pages <= 1) { box.innerHTML = ''; box.onclick = null; return; }
    var start = Math.floor((page - 1) / PAGE_BLOCK) * PAGE_BLOCK + 1, end = Math.min(start + PAGE_BLOCK - 1, pages);
    function btn(p, label, aria, off, on) {
      return '<button type="button" data-p="' + p + '"' + (on ? ' class="on" aria-current="page"' : '') + (off ? ' disabled' : '') +
        ' aria-label="' + aria + '">' + label + '</button>';
    }
    var h = btn(1, '«', '처음 페이지', page === 1) + btn(start - 1, '‹', '이전 ' + PAGE_BLOCK + '페이지', start === 1);
    for (var i = start; i <= end; i++) h += btn(i, i, i + '페이지', false, i === page);
    h += btn(end + 1, '›', '다음 ' + PAGE_BLOCK + '페이지', end === pages) + btn(pages, '»', '마지막 페이지(' + pages + ')', page === pages);
    box.innerHTML = h;
    box.onclick = function (e) { var b = e.target.closest('button'); if (b && !b.disabled) onGo(+b.dataset.p); };
  }
  function toast(msg, type) {
    var wrap = document.querySelector('.toast-wrap');
    if (!wrap) { wrap = document.createElement('div'); wrap.className = 'toast-wrap'; wrap.setAttribute('role', 'status'); document.body.appendChild(wrap); }
    var t = document.createElement('div'); t.className = 'toast ' + (type || ''); t.textContent = msg; wrap.appendChild(t);
    setTimeout(function () { t.remove(); }, 3000);
  }

  /* 모달: 열리면 초점을 창 안으로 옮기고 Tab 이동을 창 안에 가두며, 닫히면 연 버튼으로 초점을 돌려준다 (웹 접근성)
   * 열 때 방문 기록을 하나 남겨, 휴대폰·브라우저의 뒤로 가기를 누르면 페이지를 떠나지 않고 창만 닫힌다 */
  var lastFocus = null, modalHist = false;
  var FOCUSABLE = 'a[href], button:not([disabled]), input:not([disabled]), select:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex="-1"])';
  function openModal(html, wide) {
    var prev = document.getElementById('modal-back');
    if (prev) prev.remove(); /* 창 위에 새 창을 열 때는 기록을 더 쌓지 않고 내용만 바꾼다 */
    else lastFocus = document.activeElement;
    if (!modalHist) { try { history.pushState({ dkModal: 1 }, ''); modalHist = true; } catch (e) {} }
    var back = document.createElement('div'); back.className = 'modal-back'; back.id = 'modal-back';
    back.innerHTML = '<div class="modal ' + (wide ? 'wide' : '') + '" role="dialog" aria-modal="true" tabindex="-1">' + html + '</div>';
    var dlg = back.querySelector('.modal'), title = dlg.querySelector('h2');
    if (title) { title.id = 'modal-title'; dlg.setAttribute('aria-labelledby', 'modal-title'); }
    back.addEventListener('click', function (e) { if (e.target === back) closeModal(); });
    back.addEventListener('keydown', function (e) {
      if (e.key !== 'Tab') return;
      var f = dlg.querySelectorAll(FOCUSABLE); if (!f.length) return;
      var first = f[0], last = f[f.length - 1];
      if (e.shiftKey && (document.activeElement === first || document.activeElement === dlg)) { e.preventDefault(); last.focus(); }
      else if (!e.shiftKey && document.activeElement === last) { e.preventDefault(); first.focus(); }
    });
    document.body.appendChild(back);
    document.documentElement.classList.add('modal-open');
    var x = back.querySelector('[data-close]'); if (x) x.addEventListener('click', closeModal);
    dlg.focus();
    return back;
  }
  function closeModal(fromHistory) {
    var m = document.getElementById('modal-back'); if (!m) return;
    m.remove();
    document.documentElement.classList.remove('modal-open');
    if (lastFocus && lastFocus.focus && document.body.contains(lastFocus)) lastFocus.focus();
    lastFocus = null;
    /* 닫기 버튼·Esc로 닫았으면 열 때 남긴 기록도 지운다 */
    if (modalHist) { modalHist = false; if (fromHistory !== true) history.back(); }
  }
  w.addEventListener('popstate', function () { if (modalHist) closeModal(true); });
  document.addEventListener('keydown', function (e) {
    if (e.key !== 'Escape') return;
    closeModal();
    /* 모바일 메뉴가 열려 있으면 Esc로 닫고 메뉴 버튼으로 초점을 돌린다 */
    var nav = document.getElementById('nav'), mb = document.getElementById('menu-btn');
    if (nav && nav.classList.contains('open')) { nav.classList.remove('open'); mb.setAttribute('aria-expanded', 'false'); mb.setAttribute('aria-label', '주 메뉴 열기'); mb.focus(); }
  });

  /* 목록 버튼: 목록에서 들어온 경우 브라우저 뒤로 가기처럼 돌아가 검색 조건·페이지·스크롤 위치를 그대로 살린다 */
  function backToList(a, page) {
    if (!a) return;
    a.addEventListener('click', function (e) {
      var from = '';
      try { var r = new URL(document.referrer); if (r.origin === location.origin) from = r.pathname.split('/').pop(); } catch (er) {}
      if (from === page && history.length > 1) { e.preventDefault(); history.back(); }
    });
  }

  /* 관심 분야 알림 등록 창: 회원가입 후 처음 로그인할 때 한 번 뜬다.
   * 어느 버튼(알림 받기·나중에 할게요·×·Esc)으로 닫든 처음 로그인 표시를 지우고 onDone(고른 분야 또는 null)을 한 번 부른다 */
  function askInterests(userId, onDone) {
    var m = openModal('<div class="modal-head"><h2 style="margin:0">관심 분야 알림 등록</h2><button class="x" data-close aria-label="닫기">×</button></div>' +
      '<p class="muted" style="margin-top:0">처음 오셨네요. 관심 분야를 고르면 그 분야에 새 공고가 올라올 때 알림으로 알려 드립니다. 나중에 맞춤 알림 메뉴에서 언제든 바꿀 수 있습니다.</p>' +
      '<div class="chips" role="group" aria-label="관심 분야">' + (w.FIELDS || []).map(function (f) {
        return '<label class="chip"><input type="checkbox" value="' + esc(f) + '"><span>' + esc(f) + '</span></label>';
      }).join('') + '</div><p class="error-msg" id="int-err" role="alert"></p>' +
      '<div class="btn-row" style="justify-content:flex-end"><button type="button" class="btn secondary" id="int-skip">나중에 할게요</button><button type="button" class="btn" id="int-save">알림 받기</button></div>');
    var done = false, mo;
    function finish(picked) {
      if (done) return; done = true; mo.disconnect();
      var us = Store.get(K.users, []);
      us.forEach(function (x) { if (x.id === userId) { x.firstLogin = false; if (picked) x.interests = picked; } });
      Store.set(K.users, us);
      onDone(picked);
    }
    mo = new MutationObserver(function () { if (!document.getElementById('modal-back')) finish(null); });
    mo.observe(document.body, { childList: true });
    m.querySelector('#int-save').addEventListener('click', function () {
      var picked = Array.prototype.map.call(m.querySelectorAll('.chips input:checked'), function (i) { return i.value; });
      if (!picked.length) { m.querySelector('#int-err').textContent = '관심 분야를 하나 이상 골라 주세요. 지금 고르지 않으려면 "나중에 할게요"를 누르세요.'; return; }
      mo.disconnect(); closeModal(true); finish(picked);
    });
    m.querySelector('#int-skip').addEventListener('click', function () { mo.disconnect(); closeModal(true); finish(null); });
    m.addEventListener('change', function () { m.querySelector('#int-err').textContent = ''; });
  }

  function confirmBox(msg, onYes) {
    var m = openModal('<p style="margin-top:0">' + esc(msg) + '</p><div class="btn-row" style="justify-content:flex-end"><button class="btn secondary" data-close>취소</button><button class="btn danger" id="cf-yes">확인</button></div>');
    m.querySelector('#cf-yes').addEventListener('click', function () { closeModal(); onYes(); });
  }

  /* 로고 마스코트 (옆에 사이트 이름이 함께 있으므로 대체 텍스트는 비움)
   * img/logo-mascot.png: 원래 목깨비 그림을 참고해 AI 이미지 생성으로 다시 그린 아이콘 (배경 투명)
   * 취업 서비스에 맞게 정장·서류가방 차림으로 엄지를 든 '첫 출근' 모습 */
  var EMBLEM = '<img class="emblem" src="img/logo-mascot.png?v=2" alt="" width="155" height="200">';

  /* 로그인 링크: 로그인 후 지금 보던 화면으로 돌아오도록 현재 주소를 함께 넘긴다 */
  function loginHref(active) {
    if (active === 'login' || active === 'signup') return 'login.html';
    var here = location.pathname.split('/').pop() || 'index.html';
    return here === 'index.html' && !location.search ? 'login.html' : 'login.html?next=' + encodeURIComponent(here + location.search);
  }
  var askedInterests = false;
  function renderChrome(active) {
    var u = SERVER_BASE !== null ? null : Auth.current(), n = u ? Noti.unread() : 0;
    function link(href, key, label, extra) {
      return '<a href="' + href + '"' + (active === key ? ' class="active" aria-current="page"' : '') + '>' + label + (extra || '') + '</a>';
    }
    /* 하위 메뉴: 마우스를 올리거나 키보드로 들어가면 아래로 펼쳐진다. 위 메뉴 이름을 누르면 전체 목록,
     * 하위 항목을 누르면 그 조건으로 바로 검색한다 (모바일 메뉴에서는 옆의 펼치기 버튼으로 연다) */
    function dropdown(href, key, label, groups) {
      return '<div class="nav-item">' + link(href, key, label) +
        '<button type="button" class="sub-toggle" aria-expanded="false" aria-label="' + label + ' 하위 메뉴 펼치기"><span aria-hidden="true"></span></button>' +
        '<div class="sub">' + groups.map(function (g) {
          return '<div class="sub-col' + (g.wide ? ' wide' : '') + '">' + (g.title ? '<p class="sub-title">' + g.title + '</p>' : '') +
            '<ul>' + g.items.map(function (it) { return '<li><a href="' + it[1] + '">' + esc(it[0]) + '</a></li>'; }).join('') + '</ul></div>';
        }).join('') + '</div></div>';
    }
    var jobMenu = [
      { title: '기업 구분', items: [['전체 공고', 'jobs.html']].concat((w.COMPANY_TYPES || []).map(function (t) { return [t, 'jobs.html?type=' + encodeURIComponent(t)]; })) },
      { title: '분야', wide: true, items: (w.FIELDS || []).map(function (f) { return [f, 'jobs.html?field=' + encodeURIComponent(f)]; }) }
    ];
    var boardMenu = [{ items: [['전체 글', 'board.html']].concat((w.POST_CATS || []).map(function (c) { return [c + ' 게시판', 'board.html?cat=' + encodeURIComponent(c)]; })) }];
    var menu = dropdown(jobsHref(), 'jobs', '채용정보', jobMenu) + dropdown('board.html', 'board', '정보공유 게시판', boardMenu) +
      link(SERVER_BASE !== null ? SERVER_BASE + '/alerts' : 'alerts.html', 'alerts', '맞춤 알림', n ? '<span class="badge">' + n + '<span class="sr-only">건 읽지 않음</span></span>' : '');
    var acct = u ? '<span class="user-name">' + esc(u.name) + '님' + (u.role === 'ADMIN' && u.name !== '관리자' ? '<span class="role">관리자</span>' : '') + '</span><a href="#" id="logout-link">로그아웃</a>'
      : (SERVER_BASE !== null
        ? '<a href="' + SERVER_BASE + '/member/login">로그인</a><a href="' + SERVER_BASE + '/member/signup">회원가입</a>'
        : link(loginHref(active), 'login', '로그인') + link('signup.html', 'signup', '회원가입'));
    var h = document.getElementById('app-header');
    if (h) {
      h.className = 'site-header';
      h.innerHTML = '<a class="skip-link" href="#main">본문 바로가기</a>' +
        '<div class="util-bar"><div class="container"><p class="util-desc">목포대 재학생·졸업생을 위한 통합 취업정보 서비스</p>' +
        /* 서비스 소개는 상단 메뉴에 두지 않고 아래 푸터 링크로만 들어간다 */
        '<div class="util-menu"><div class="acct">' + acct + '</div></div></div></div>' +
        '<div class="gnb-wrap"><div class="container">' +
        '<a class="logo" href="index.html">' + EMBLEM + '<span>목깨비의 취업시장</span></a>' +
        '<button class="menu-btn" id="menu-btn" type="button" aria-label="주 메뉴 열기" aria-expanded="false" aria-controls="nav"><span></span><span></span><span></span></button>' +
        '<nav class="nav" id="nav" aria-label="주 메뉴">' + menu + '</nav></div></div>';
      var mb = document.getElementById('menu-btn');
      mb.addEventListener('click', function () {
        var o = document.getElementById('nav').classList.toggle('open');
        mb.setAttribute('aria-expanded', o); mb.setAttribute('aria-label', o ? '주 메뉴 닫기' : '주 메뉴 열기');
      });
      Array.prototype.forEach.call(h.querySelectorAll('.nav-item'), function (item) {
        var t = item.querySelector('.sub-toggle'), name = item.querySelector('a').textContent;
        /* 모바일 메뉴: 펼치기 버튼으로 하위 메뉴를 연다 */
        t.addEventListener('click', function () {
          item.classList.remove('closed');
          var o = item.classList.toggle('open');
          t.setAttribute('aria-expanded', o); t.setAttribute('aria-label', name + ' 하위 메뉴 ' + (o ? '접기' : '펼치기'));
        });
        /* 데스크톱: Esc 를 누르면 하위 메뉴를 닫고 위 메뉴로 초점을 돌린다 */
        item.addEventListener('keydown', function (e) {
          if (e.key !== 'Escape' || document.getElementById('nav').classList.contains('open')) return;
          item.classList.add('closed'); item.querySelector('a').focus(); e.stopPropagation();
        });
        item.addEventListener('mouseenter', function () { item.classList.remove('closed'); });
        item.addEventListener('mouseleave', function () { item.classList.remove('closed'); });
        item.addEventListener('focusout', function (e) { if (!item.contains(e.relatedTarget)) item.classList.remove('closed'); });
      });
      /* 목록에서 탭·검색을 바꾼 뒤 누를 수도 있으니 누르는 순간의 주소로 다시 맞춘다 */
      var li = h.querySelector('.acct a[href^="login.html"]');
      if (li) li.addEventListener('click', function () { li.href = loginHref(active); });
      var lo = document.getElementById('logout-link');
      if (lo) lo.addEventListener('click', function (e) { e.preventDefault(); Auth.logout(); toast('로그아웃 되었습니다.', 'ok'); setTimeout(function () { location.href = 'index.html'; }, 600); });
    }
    var main = document.querySelector('main');
    if (main && !main.id) main.id = 'main';
    if (main) main.setAttribute('tabindex', '-1');
    /* 회원가입 후 처음 로그인: 들어온 화면(보통 메인)을 뒤에 띄워 둔 채 관심 분야 알림 등록 창을 한 번 띄운다 */
    if (u && u.firstLogin && !askedInterests && active !== 'login' && active !== 'signup') {
      askedInterests = true;
      setTimeout(function () {
        askInterests(u.id, function (picked) {
          toast(picked ? '관심 분야 ' + picked.length + '개를 등록했습니다. 새 공고가 올라오면 알려 드릴게요.' : '관심 분야는 맞춤 알림 메뉴에서 언제든 정할 수 있습니다.', 'ok');
          if (picked && active === 'alerts') setTimeout(function () { location.reload(); }, 900);
        });
      }, 600);
    }
    /* 서버(Spring Security) 로그인 상태 반영: 관리자 계정이면 메뉴에 '관리자' 링크를 붙인다 */
    try {
      var base = location.pathname.indexOf('/resources/front/') > -1 ? location.pathname.split('/resources/front/')[0] : '';
      /* 서버 없이 화면만 띄웠을 때는 물어볼 서버가 없으므로 요청하지 않는다 (콘솔 404 방지) */
      if (SERVER_BASE !== null && w.fetch) {
        w.fetch(base + '/member/me', { credentials: 'same-origin' }).then(function (r) { return r.ok ? r.json() : null; }).then(function (me) {
          if (!me || !me.authenticated) return;
          var navEl = document.getElementById('nav');
          if (me.admin && navEl && !navEl.querySelector('[data-admin]')) {
            var a = document.createElement('a');
            a.href = base + '/admin/main'; a.textContent = '관리자'; a.setAttribute('data-admin', '');
            navEl.appendChild(a);
          }
          var acctEl = document.querySelector('.util-menu .acct');
          if (acctEl) {
            acctEl.innerHTML = '<span class="user-name">' + esc(me.name) + '님</span><a href="#" id="logout-link">로그아웃</a>';
            document.getElementById('logout-link').addEventListener('click', function (e) {
              e.preventDefault();
              var fm = document.createElement('form');
              fm.method = 'post'; fm.action = base + '/logout';
              var t = document.createElement('input');
              t.type = 'hidden'; t.name = me.csrfParam; t.value = me.csrfToken;
              fm.appendChild(t); document.body.appendChild(fm); fm.submit();
            });
          }
        }).catch(function () {});
      }
    } catch (err) {}
    var f = document.getElementById('app-footer');
    if (f) {
      f.className = 'site-footer';
      f.innerHTML = '<div class="container">' +
        '<ul class="footer-links"><li><a href="' + jobsHref() + '">채용정보</a></li><li><a href="board.html">정보공유 게시판</a></li><li><a href="' + (SERVER_BASE !== null ? SERVER_BASE + '/alerts' : 'alerts.html') + '">맞춤 알림</a></li><li><a href="about.html">서비스 소개</a></li></ul>' +
        '<div class="footer-brand">' + EMBLEM + '<span>목깨비의 취업시장</span></div>' +
        '<div class="footer-info"><p>국립목포대학교 컴퓨터공학과 C팀 프로젝트</p>' +
        '<p>화면 시연용 서비스입니다. 입력한 정보는 지금 사용 중인 브라우저에만 저장됩니다.</p></div>' +
        '<p class="copyright">© 2026 목깨비의 취업시장</p></div>';
    }
  }

  /* 입력 검증 유틸 */
  function setErr(input, msg) {
    var f = input.closest('.field'); if (!f) return;
    f.classList.toggle('invalid', !!msg);
    var e = f.querySelector('.error-msg');
    if (e) {
      e.textContent = msg || '';
      /* 화면낭독기가 오류 문구를 입력칸 설명으로 읽도록 연결 */
      if (!e.id && input.id) e.id = input.id + '-err';
      var ids = (input.getAttribute('aria-describedby') || '').split(/\s+/).filter(function (x) { return x && x !== e.id; });
      if (msg && e.id) ids.push(e.id);
      if (ids.length) input.setAttribute('aria-describedby', ids.join(' ')); else input.removeAttribute('aria-describedby');
    }
    if (msg) input.setAttribute('aria-invalid', 'true'); else input.removeAttribute('aria-invalid');
  }

  seed();
  w.DK = { K: K, Store: Store, Auth: Auth, Noti: Noti, Posts: Posts, segTabs: segTabs, esc: esc, now: now, today: today, qs: qs, nextId: nextId, safeUrl: safeUrl,
    toast: toast, openModal: openModal, closeModal: closeModal, confirmBox: confirmBox, renderChrome: renderChrome, setErr: setErr, backToList: backToList, pager: pager, askInterests: askInterests,
    resetDemo: function () { try { Object.keys(K).forEach(function (k) { localStorage.removeItem(K[k]); }); } catch (e) {} location.reload(); } };
})(window);
