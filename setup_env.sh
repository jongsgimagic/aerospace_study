#!/usr/bin/env bash
# aerospace_study 개발 환경 설치 (Git Bash에서 실행)
# 사용법: bash setup_env.sh <GitHub아이디>
set -e
cd "$(dirname "$0")"
GH_ID="$1"

echo "== 1/6 Python 확인"
PY=""
if command -v py >/dev/null 2>&1 && py -3.11 -c "" >/dev/null 2>&1; then PY="py -3.11"
elif command -v py >/dev/null 2>&1 && py -3 -c "" >/dev/null 2>&1; then PY="py -3"
else
  for c in python python3; do
    P=$(command -v $c 2>/dev/null || true)
    case "$P" in ""|*WindowsApps*) continue;; esac
    PY=$c; break
  done
fi
if [ -z "$PY" ]; then
  echo "Python을 찾지 못했습니다(Microsoft Store 바로가기만 있음)."
  echo "python.org에서 3.11을 설치할 때 'Add python.exe to PATH'를 체크한 뒤 Git Bash를 새로 열어 다시 실행하세요."
  exit 1
fi
echo "사용할 Python: $PY"
$PY -c "import sys; print(sys.version); print(sys.executable)"

echo "== 2/6 가상환경(.venv) 생성"
if [ ! -d .venv ]; then $PY -m venv .venv; else echo ".venv 이미 있음 - 건너뜀"; fi
if [ -f .venv/Scripts/python.exe ] || [ -f .venv/Scripts/python ]; then VPY=.venv/Scripts/python; else VPY=.venv/bin/python; fi

echo "== 3/6 pip 업그레이드"
$VPY -m pip install --upgrade pip

echo "== 4/6 패키지 설치 (3~5분)"
$VPY -m pip install numpy scipy matplotlib pandas sympy control pyserial jupyter

echo "== 5/6 requirements.txt 작성과 import 확인"
$VPY -m pip freeze > requirements.txt
$VPY -c "import numpy, scipy, matplotlib, pandas, sympy, control, serial; print('OK  numpy', numpy.__version__, '/ scipy', scipy.__version__)"

echo "== 6/6 GitHub 원격 저장소 연결"
if [ -n "$GH_ID" ]; then
  URL="git@github.com:${GH_ID}/aerospace_study.git"
  if git remote get-url origin >/dev/null 2>&1; then git remote set-url origin "$URL"; else git remote add origin "$URL"; fi
  git remote -v
else
  echo "GitHub 아이디를 넣지 않아 건너뜀: bash setup_env.sh <아이디> 로 다시 실행하면 연결됩니다."
fi

echo
echo "완료. 가상환경 켜기:  source .venv/Scripts/activate"
