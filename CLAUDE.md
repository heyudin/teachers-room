@AGENTS.md

# 북트래커 프로젝트 가이드

## 프로젝트 개요
개인용 독서 기록 웹앱. 카카오 책 검색으로 책을 등록하고, 독서 상태·감상문·인용문·평점을 기록한다.
로그인 기반 비공개 서비스 (Supabase Auth 사용).

## 기술 스택
- Next.js 16 (App Router) + TypeScript
- Supabase (PostgreSQL DB + Auth)
- Tailwind CSS v4 + shadcn/ui
- date-fns, lucide-react, pretendard

## 폴더 구조
```
app/
  (auth)/login/          # 로그인 페이지
  (app)/                 # 로그인 필요한 페이지들 (route group)
    library/             # 내 서재
      [itemId]/          # 책 상세/수정
    search/              # 책 검색
    calendar/            # 월간 캘린더
  api/                   # Route Handlers
    books/search/        # 카카오 책 검색 프록시
  layout.tsx
  globals.css
components/
  ui/                    # shadcn/ui 자동 생성 컴포넌트
  (기능별 컴포넌트)
lib/
  supabase/
    client.ts            # 브라우저용 Supabase 클라이언트
    server.ts            # 서버용 Supabase 클라이언트
  utils.ts               # shadcn cn() 유틸
supabase/
  migrations/            # SQL 마이그레이션 파일
```

## 네이밍 컨벤션
- 컴포넌트 파일: PascalCase (`BookCard.tsx`)
- 유틸/훅 파일: camelCase (`useLibrary.ts`)
- 라우트 파일: Next.js 규칙 그대로 (`page.tsx`, `layout.tsx`)
- CSS 변수: kebab-case (`--color-point`)
- DB 컬럼: snake_case (`library_item_id`)
- TypeScript 타입: PascalCase (`LibraryItem`)

## Supabase 클라이언트 사용 규칙

### 서버 컴포넌트 / Route Handler / Server Action
```ts
import { createClient } from "@/lib/supabase/server";
const supabase = await createClient();
```

### 클라이언트 컴포넌트
```ts
import { createClient } from "@/lib/supabase/client";
const supabase = createClient();
```

> 브라우저 클라이언트를 서버에서 절대 사용하지 말 것.

## Next.js 16 주의사항
- `params`, `searchParams`는 반드시 `await` 필요
  ```ts
  // ❌ 틀림
  export default function Page({ params }) { const id = params.itemId }
  // ✅ 올바름
  export default async function Page(props) { const { itemId } = await props.params }
  ```
- 인증 미들웨어 파일명: `proxy.ts` (middleware.ts 아님)
- `revalidateTag`는 두 번째 인자(cacheLife) 필요

## 디자인 토큰
| 토큰 | 값 | 용도 |
|---|---|---|
| `--color-point` | `#FF5722` | 주요 액션, 강조 |
| `--color-point-hover` | `#E64A19` | 호버 상태 |
| `--background` | `oklch(1 0 0)` | 흰 배경 |
| `--foreground` | `oklch(0.145 0 0)` | 기본 텍스트 |

Tailwind에서 사용:
```html
<button class="bg-point text-white hover:bg-point-hover">...</button>
```

## Git 컨벤션
- 브랜치: `feat/xxx`, `fix/xxx`, `refactor/xxx`
- 커밋: Conventional Commits, 한글, 50자 이내
  - `feat: 책 검색 페이지 구현`
  - `fix: 완독 날짜 저장 오류 수정`
  - `chore: shadcn/ui 초기 설정`
- main은 항상 작동하는 버전 유지
- 작업 완료 후 PR → main 머지
