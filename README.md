# claude_config

팀 공용 **Claude Code 글로벌 설정**(`~/.claude`) 템플릿. 클론해서 각자 `~/.claude/`에 복사 후 환경에 맞게 수정해 쓴다.

## 구성

| 파일 | 설명 |
|---|---|
| `CLAUDE.md` | 모든 프로젝트에 주입되는 글로벌 지침. 응답 톤(caveman) · 코딩 원칙(Karpathy 스타일). |
| `settings.json` | Claude Code 설정. 권한 모드 · 상태줄 · 언어 · 알림. |
| `statusline.sh` | 터미널 상태줄 스크립트(모델 · 디렉토리 · git 브랜치 · context% · 비용). `jq`, `git` 필요. |

## 설치

```bash
# 1. 클론
git clone https://github.com/gosu1/claude_config.git
cd claude_config

# 2. ~/.claude 로 복사 (기존 설정 있으면 먼저 백업)
mkdir -p ~/.claude
cp CLAUDE.md settings.json statusline.sh ~/.claude/

# 3. 상태줄 의존 도구 (macOS)
brew install jq   # git은 보통 기본 설치돼 있음
```

## 수정 가이드

### CLAUDE.md
- **톤**: 기본 `caveman`(관사 · 군더더기 제거, 단편 허용, 기술 정확성 유지). 원치 않으면 `## Tone` 섹션을 삭제/수정. 세션 중 끄려면 채팅에 `stop caveman` / `normal mode`.
- **코딩 원칙**: Karpathy 스타일(단순성 우선, 외과적 수정, 추측성 코드 금지). 팀 컨벤션에 맞게 조정.

### settings.json
```json
{
  "permissions": { "defaultMode": "plan" },
  "statusLine": { "type": "command", "command": "~/.claude/statusline.sh", "padding": 0 },
  "language": "korean",
  "agentPushNotifEnabled": true,
  "inputNeededNotifEnabled": true
}
```
- `permissions.defaultMode`: 신규 세션 권한 모드 (`plan` · `default` · `acceptEdits` · `bypassPermissions`). `plan`은 실행 전 계획부터.
- `language`: 응답 언어. 원하는 값으로 변경.
- `*NotifEnabled`: 데스크톱 알림 on/off.

## hook 추가법

`settings.json`에 `hooks` 블록을 더한다. 예) 세션 시작 시 스크립트 실행:
```json
"hooks": {
  "SessionStart": [
    { "hooks": [ { "type": "command", "command": "node ~/.claude/hooks/my-hook.js", "timeout": 5 } ] }
  ]
}
```
- 주요 이벤트: `SessionStart`, `UserPromptSubmit`, `PreToolUse`, `PostToolUse`, `Stop`.
- 스크립트는 `~/.claude/hooks/`에 두고 위처럼 등록한다.

## skill(플러그인) 설치법

skill은 플러그인 마켓플레이스로 관리한다(이 repo엔 미포함 — 각자 설치).
```
/plugin marketplace add anthropics/claude-plugins-official
/plugin install <plugin-name>
```
설치된 플러그인은 `~/.claude/plugins/`에 저장된다.

## 주의 — 개인정보 커밋 금지

`~/.claude` 아래 다음은 **절대 올리지 말 것**(이 repo는 config 파일만 둔다):

- `projects/`, `sessions/` — 전체 대화 로그
- `history.jsonl` — 명령 히스토리
- `backups/` — `.claude.json` 백업(인증 토큰 포함 가능)
- `shell-snapshots/`, `session-env/`, `telemetry/`, `mcp-needs-auth-cache.json`
