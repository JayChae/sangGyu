# TODO

사이트 주인이 채워 줘야 진행되는 항목들.

## 콘텐츠

- [ ] **영문 제목 4점과 재료 영문 표기 (임시)** — 우리가 옮긴 것이라 작가
      확인 필요. 제목 (인스타에 없는 작품들):
      고속도로 위 소실점 → *Highway Vanishing Point* ·
      좁은 문 → *The Narrow Gate* · 잔디 자르기 → *Mowing the Lawn* ·
      새로운 수 → *A New Number*.
      주소(slug)도 이 제목을 따름 — 제목이 바뀌면 주소도 바꿀지 결정.
      재료 (작가가 12월 1일에 한국어로 보냄):
      산화철, 흑연, 석고 → *Iron oxide, graphite, plaster* (고속도로 위 소실점) ·
      산화철, 산화구리 → *Iron oxide, copper oxide* (좁은 문, 폐허풍경).
- [ ] **Cock, Imagine 재구성** — 11월 8일 표에는 있었는데 사진이 안 왔고,
      11월 27일 표와 12월 14일 표에는 없음. 아직 올릴 작품인지 확인 (올린다면
      사진과 영문 제목·연도·재료·크기 필요).
- [ ] **작가노트 문장 확인 (2026-12-14 글)** — '밀려난 것에 대한 재조명' 넷째
      문단의 "부수는 파괴와"가 맞는지 확인 (영문은 "Destruction"). 보내온
      그대로 올려 둠.
- [ ] **음각된 다시 올리기** — 작가 요청(2026-12-02)으로 일단 내림. 다시 올릴
      때 알려 주면 git 기록에서 페이지와 사진을 되살림 (WORKS.md).
      그때 확인할 것: 임시 영문 제목 *Imprinted in Negative* (11월 8일 로드킬
      노트 영문의 "life imprinted in negative"에서 가져옴), 재료 영문 표기
      *Fur, feathers* (모피, 깃털), 새 태그 (12월 14일 표에 음각된 줄이 없음).
- [ ] **한국어 작품 제목 확인** — 인스타 영문 제목과 다른 것들: 폐허풍경 (Beyond the Predetermined),
      산화형상 #N (Open Lack – Oxidized Figures #N), 추상인체 (Study of
      Abstract Body #3).
- [ ] **이방인 "검은 배경으로"** — 작가가 보낸 세 점 합친 사진(이방인메인.png)은
      이미 검은 바탕이라 그대로 맨 앞에 걸었음. 페이지 자체를 검게 해 달라는
      뜻이었는지 확인.

## 설정

- [ ] **커스텀 도메인 (도메인을 바꿀 때만)** — 지금은
      `https://sanggyu.pages.dev` 기준으로
      canonical/hreflang/og:url/og:image/sitemap 이 모두 절대경로임. 도메인이
      바뀌면 `scripts/pages.py` 의 `ORIGIN` 을 고치고 `public/` 전체에서
      옛 주소를 새 주소로 일괄 치환 (전시 페이지 작가 소개의 링크 문구 포함).
