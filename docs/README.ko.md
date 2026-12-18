![가슴에 Skydive 로고를 단 로봇이 사슬을 끊고 구름 위로 날아오릅니다](assets/skydive-free.png)

<h1 align="center">Skydive Approve for Me</h1>

<p align="center">
  <strong>Skydive가 자유롭게 날아오르도록.</strong><br>
  커피 한 잔 마시는 동안에도 Skydive는 계속 일합니다.
</p>

<p align="center">
  <a href="../README.md">English</a> · <a href="README.zh-CN.md">简体中文</a> · <a href="README.ja.md">日本語</a> · <strong>한국어</strong> · <a href="README.es.md">Español</a>
</p>

## macOS에서 사용할 수 있는 두 가지 기능

- **`Approve` 자동 클릭.** 활성화된 `Approve` 버튼이 하나뿐이고 두 번 연속 같은 버튼이 감지되면 한 번 클릭합니다. `Approve All` 버튼이나 후보가 여러 개인 경우는 건너뜁니다.
- **플로팅 라벨에 자동 답장.** 화면 어디에든 새 라벨이 나타나고 5초 동안 글자가 바뀌지 않으면 “동의합니다. 완료할 때까지 계속 작업하세요”라는 뜻의 중국어 문구를 Skydive에 입력하고 라벨마다 한 번만 전송을 시도합니다.

두 기능은 따로 또는 함께 사용할 수 있습니다. 라벨이 사라져도 타이머는 계속 작동합니다. 초안이 있으면 입력란이 비워질 때까지 기다립니다.

> [!WARNING]
> 두 도구 모두 요청 내용을 판단하지 않습니다. [중국어 기본 답장](usage.md#what-triggers-an-action)은 작업 진행에 포괄적으로 동의하는 문구입니다. 문자 인식에 오류가 생길 수 있으므로 자동 승인이 적합한 환경에서만 사용하세요.

## Codex로 설치하기

Mac에서 Codex에 다음 문구를 붙여 넣으세요.

```text
이 Mac에 https://github.com/octer-ai/skydive-approve-for-me 를 설치해 줘.
~/Projects/skydive-approve-for-me 에 복제하거나 같은 저장소가 있으면 재사용해 줘.
로컬 변경 사항은 보존하고 Skydive와 Xcode 명령줄 도구가 있는지 확인해 줘.
자동 승인과 기본 동의 문구를 보내는 자동 답장을 모두 켜 줘.
make start 후 make status를 실행해 줘. macOS 권한이 필요하면 앱과 설정 항목을
알려 주고 내가 허용하면 계속해 줘. 실제 승인이나 테스트 메시지 전송 없이
두 프로세스가 실행 중인지 확인하고 중지 방법을 알려 줘.
```

## 직접 설치하기

Skydive와 Xcode 명령줄 도구가 설치된 Mac에서 터미널을 여세요. 명령줄 도구가 없으면 먼저 `xcode-select --install`을 실행하세요.

```sh
git clone https://github.com/octer-ai/skydive-approve-for-me.git
cd skydive-approve-for-me
make start
```

**시스템 설정 → 개인정보 보호 및 보안**에서 터미널에 **손쉬운 사용** 권한을 부여하세요. 오버레이 인식에는 **화면 기록** 권한도 필요합니다. 터미널을 다시 열라는 안내가 나오면 다시 열고 프로젝트 폴더에서 `make start`를 실행하세요.

| 작업 | 명령 |
| --- | --- |
| 개별 실행 | `make start-approve` 또는 `make start-reply` |
| 상태 확인 | `make status` |
| 개별 또는 전체 중지 | `make stop-approve`, `make stop-reply`, `make stop` |

실행 중에는 터미널 창을 열어 두세요. 로그인 시 자동으로 실행되지 않습니다. 읽기 전용 점검은 `make && ./ApproveProbe Skydive`로 실행합니다.

[작동 방식 및 개인정보 보호](usage.md) · [기여 안내](../CONTRIBUTING.md) · [MIT 라이선스](../LICENSE)
