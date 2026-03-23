import json
import os
from pathlib import Path
from difflib import get_close_matches

# ── 경로 설정 ──────────────────────────────────────────────
BASE_DIR = Path(__file__).parent.parent          # 스크립트 위치 기준 상위 폴더
JSON_PATH = BASE_DIR / "assets" / "data" / "foods.json"
IMAGES_DIR = BASE_DIR / "assets" / "images"

# ── 데이터 로드 ────────────────────────────────────────────
with open(JSON_PATH, encoding="utf-8") as f:
    foods = json.load(f)

# JSON에서 요구하는 파일명 목록
required = {item["image"]: item["name"] for item in foods}

# images 폴더에 실제 존재하는 파일명 목록 (소문자 비교용 매핑 포함)
actual_files = set(os.listdir(IMAGES_DIR))
actual_lower = {f.lower(): f for f in actual_files}   # 대소문자 무시 비교용

# ── 결과 분류 ──────────────────────────────────────────────
ok        = []   # 완전 일치 (SKIP)
missing   = []   # 파일 없음
typo      = []   # 이름 유사 (오타 의심)

for img_file, food_name in required.items():
    if img_file in actual_files:
        ok.append(img_file)
    elif img_file.lower() in actual_lower:
        # 대소문자만 다른 경우
        real_name = actual_lower[img_file.lower()]
        typo.append((food_name, img_file, f"대소문자 불일치 → 실제 파일명: '{real_name}'"))
    else:
        # 유사한 파일명 찾기 (오타 탐지)
        close = get_close_matches(img_file, actual_files, n=3, cutoff=0.6)
        if close:
            typo.append((food_name, img_file, f"유사 파일 발견 → {close}"))
        else:
            missing.append((food_name, img_file))

# ── 출력 ───────────────────────────────────────────────────
print("=" * 60)
print(f"✅ 정상 (SKIP)        : {len(ok)}개")
print(f"⚠️  유사 파일 있음     : {len(typo)}개")
print(f"❌ 파일 없음          : {len(missing)}개")
print("=" * 60)

if typo:
    print("\n⚠️  [이름 불일치 / 오타 의심]")
    for food_name, img_file, hint in typo:
        print(f"  {food_name:15s} | {img_file:35s} | {hint}")

if missing:
    print("\n❌ [파일 없음]")
    for food_name, img_file in missing:
        print(f"  {food_name:15s} | {img_file}")

# ── 반대 방향: images에 있지만 JSON에 없는 파일 ────────────
unused = actual_files - set(required.keys())
if unused:
    print(f"\n📁 [images에만 있고 JSON에 없는 파일] ({len(unused)}개)")
    for f in sorted(unused):
        print(f"  {f}")

print("\n✔ 검사 완료")