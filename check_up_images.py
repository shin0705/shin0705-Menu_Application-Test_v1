import json
import os
import requests
import time

# ══════════════════════════════════════════════════════════
#  설정
# ══════════════════════════════════════════════════════════
PIXABAY_API_KEY = "55077738-a1f23c9c0376b9d8403a86f62"   # ← 키 입력

DELAY_SECONDS = 0.5

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
JSON_PATH  = os.path.join(SCRIPT_DIR, "assets", "data", "foods.json")

CATEGORY_DIR = {
    "korean":   os.path.join(SCRIPT_DIR, "assets", "images", "korean"),
    "japanese": os.path.join(SCRIPT_DIR, "assets", "images", "japanese"),
    "chinese":  os.path.join(SCRIPT_DIR, "assets", "images", "chinese"),
    "western":  os.path.join(SCRIPT_DIR, "assets", "images", "western"),
    "fastfood": os.path.join(SCRIPT_DIR, "assets", "images", "fastfood"),
    "dessert":  os.path.join(SCRIPT_DIR, "assets", "images", "dessert"),
}

NAME_TO_EN = {
    # korean
    "김치찌개": "kimchi jjigae", "된장찌개": "doenjang jjigae", "순두부찌개": "sundubu jjigae",
    "부대찌개": "budae jjigae", "청국장": "cheonggukjang", "삼계탕": "samgyetang",
    "갈비탕": "galbitang", "설렁탕": "seolleongtang", "육개장": "yukgaejang",
    "감자탕": "gamjatang", "불고기": "bulgogi", "삼겹살": "samgyeopsal",
    "제육볶음": "jeyuk bokkeum", "닭갈비": "dakgalbi", "보쌈": "bossam",
    "족발": "jokbal", "비빔밥": "bibimbap", "김밥": "gimbap",
    "라면": "Korean ramyeon", "냉면": "naengmyeon", "칼국수": "kalguksu",
    "쫄면": "jjolmyeon", "잔치국수": "janchi guksu", "떡볶이": "tteokbokki",
    "순대": "Korean sundae sausage", "튀김": "Korean twigim", "계란말이": "gyeran mari",
    "잡채": "japchae", "파전": "pajeon", "김치볶음밥": "kimchi bokkeumbap",
    "오므라이스": "omurice", "돈까스": "Korean donkatsu", "닭볶음탕": "dakbokkeumtang",
    "곱창구이": "gopchang grilled", "막창구이": "makchang grilled", "낙곱새": "nakgopsae",
    "아구찜": "agujjim", "코다리조림": "kodari jorim", "갈치조림": "galchi jorim",
    "고등어구이": "grilled mackerel Korean", "꽁치구이": "grilled saury Korean",
    "닭강정": "dakgangjeong", "닭발": "dakbal spicy chicken feet", "순두부": "sundubu soft tofu",
    "콩나물국": "kongnamul soup", "미역국": "miyeok seaweed soup", "북엇국": "bugeo soup",
    "황태해장국": "hwangtae soup", "갈비찜": "galbijjim braised ribs", "닭찜": "braised chicken Korean",
    "두부조림": "dubu jorim", "해장국": "haejangguk", "추어탕": "chueotang loach soup",
    "쌈밥": "ssambap Korean wrap", "영양밥": "Korean mixed grain rice", "떡국": "tteokguk rice cake soup",
    # japanese
    "초밥": "sushi", "사시미": "sashimi", "라멘": "ramen", "우동": "udon",
    "소바": "soba", "돈카츠": "tonkatsu", "규동": "gyudon", "가츠동": "katsudon",
    "텐동": "tendon tempura bowl", "오코노미야키": "okonomiyaki", "타코야키": "takoyaki",
    "카레라이스": "Japanese curry rice", "야키소바": "yakisoba", "오니기리": "onigiri",
    "스키야키": "sukiyaki", "샤브샤브": "shabu shabu", "가라아게": "karaage",
    "타마고야키": "tamagoyaki", "나베": "nabe hotpot", "장어덮밥": "unadon eel bowl",
    "차슈덮밥": "chashu pork bowl", "카츠카레": "katsu curry", "멘치카츠": "menchi katsu",
    "에비후라이": "ebi fry shrimp", "타코라이스": "taco rice Okinawa", "우메보시": "umeboshi",
    "미소시루": "miso soup", "규카츠": "gyukatsu beef cutlet", "야키니쿠": "yakiniku BBQ",
    "히야시츄카": "hiyashi chuka cold noodles", "야키토리": "yakitori skewer",
    "에비타르타르": "shrimp tartar", "고로케": "korokke croquette", "메론빵": "melon pan bread",
    "도라야키": "dorayaki", "모찌": "mochi", "단팥빵": "anpan red bean bun",
    "말차아이스크림": "matcha ice cream", "말차라떼": "matcha latte", "말차케이크": "matcha cake",
    "당고": "dango", "카스테라": "castella cake", "크림파르페": "parfait dessert",
    "푸딩": "Japanese pudding", "스시롤": "sushi roll maki", "텐푸라": "tempura",
    "네기토로동": "negitoro tuna bowl", "사케동": "salmon rice bowl", "이나리스시": "inari sushi",
    "오조니": "ozoni soup", "이자카야안주": "izakaya appetizer", "낫토": "natto",
    "아게다시두부": "agedashi tofu", "치라시스시": "chirashi sushi",
    # chinese
    "짜장면": "jajangmyeon black bean noodles", "짬뽕": "jjamppong spicy noodle soup",
    "탕수육": "sweet sour pork", "볶음밥": "Chinese fried rice", "마파두부": "mapo tofu",
    "깐풍기": "crispy spicy chicken Chinese", "양장피": "Chinese cold dish", "유산슬": "Chinese stir fry",
    "고추잡채": "pepper pork stir fry", "군만두": "potstickers fried", "물만두": "boiled dumplings",
    "샤오롱바오": "xiaolongbao soup dumplings", "마라탕": "malatang hotpot", "마라샹궈": "mala xiangguo",
    "훠궈": "Chinese hotpot", "동파육": "dongpo pork", "북경오리": "Peking duck",
    "꿔바로우": "crispy sweet sour pork", "중국식볶음면": "chow mein", "탄탄면": "dan dan noodles",
    "완탕면": "wonton noodle soup", "완탕수프": "wonton soup", "춘권": "spring roll",
    "하가우": "har gow dim sum", "슈마이": "shumai dumpling", "차슈": "char siu BBQ pork",
    "볶음국수": "Chinese fried noodles", "레몬치킨": "lemon chicken", "오렌지치킨": "orange chicken",
    "마늘새우": "garlic shrimp", "칠리새우": "chili shrimp", "토마토계란볶음": "tomato egg stir fry",
    "두부튀김": "fried tofu", "바오번": "bao bun", "두부탕": "tofu soup",
    "팔보채": "eight treasure stir fry", "잡탕밥": "Chinese mixed rice", "난젠완즈": "lion head meatball",
    "마라룽샤": "mala crayfish", "베이징탕후루": "tanghulu candied", "지단차오판": "egg fried rice",
    "쏸라탕": "hot sour soup", "꽁바오지딩": "kung pao chicken", "파오차이": "Chinese pickled vegetables",
    "홍사오러우": "red braised pork belly", "딤섬": "dim sum", "유린기": "Chinese steamed chicken",
    "사천탕수육": "Sichuan sweet sour pork", "부추만두": "chive dumplings", "마라훠궈": "mala hotpot",
    # western
    "스테이크": "steak beef", "파스타": "pasta", "까르보나라": "carbonara pasta",
    "알리오올리오": "aglio olio pasta", "라자냐": "lasagna", "리조또": "risotto",
    "피자": "pizza", "감바스": "gambas al ajillo", "샐러드": "fresh salad",
    "샌드위치": "sandwich", "파니니": "panini", "오믈렛": "omelette",
    "에그베네딕트": "eggs benedict", "BBQ립": "BBQ ribs", "맥앤치즈": "mac and cheese",
    "그라탱": "gratin", "수프": "cream soup", "미네스트로네": "minestrone soup",
    "바게트": "baguette", "칠리콘카르네": "chili con carne", "뇨끼": "gnocchi",
    "라따뚜이": "ratatouille", "카르파초": "carpaccio", "포카치아": "focaccia",
    "아사이볼": "acai bowl", "스테이크샐러드": "steak salad", "클램차우더": "clam chowder",
    "뮤니에르": "fish meuniere", "코코뱅": "coq au vin", "비프스튜": "beef stew",
    # fastfood
    "햄버거": "hamburger", "핫도그": "hot dog", "칠리핫도그": "chili dog",
    "감자튀김": "french fries", "웨지감자": "potato wedges", "치킨너겟": "chicken nuggets",
    "버팔로윙": "buffalo wings", "프라이드치킨": "fried chicken",
    "양념치킨": "Korean spicy fried chicken", "간장치킨": "Korean soy sauce chicken",
    "치킨랩": "chicken wrap", "타코": "taco", "부리또": "burrito",
    "퀘사디아": "quesadilla", "나초": "nachos", "또띠아칩": "tortilla chips",
    "피쉬앤칩스": "fish and chips", "클럽샌드위치": "club sandwich",
    "포테이토칩": "potato chips", "모짜렐라스틱": "mozzarella sticks",
    "치즈볼": "cheese balls", "어니언링": "onion rings", "콘도그": "corn dog",
    "슬러피조": "sloppy joe", "프레첼": "pretzel", "치킨샐러드랩": "chicken salad wrap",
    "베이글": "bagel", "와퍼": "whopper burger",
    # dessert
    "아이스크림": "ice cream", "젤라또": "gelato", "케이크": "cake slice",
    "치즈케이크": "cheesecake", "롤케이크": "Swiss roll cake", "컵케이크": "cupcake",
    "티라미수": "tiramisu", "마카롱": "macaron", "도넛": "donut",
    "와플": "waffle", "팬케이크": "pancake", "크레페": "crepe",
    "프렌치토스트": "French toast", "푸딩": "pudding", "빙수": "bingsu shaved ice",
    "브라우니": "brownie", "쿠키": "cookie", "마들렌": "madeleine",
    "에클레어": "eclair", "슈크림": "cream puff", "크로와상": "croissant",
    "허니브레드": "honey bread", "초코파이": "choco pie", "에그타르트": "egg tart",
    "크렘브륄레": "creme brulee", "바클라바": "baklava", "판나코타": "panna cotta",
    "츄러스": "churros", "젤리": "jelly dessert", "수플레": "souffle",
    "무스케이크": "mousse cake", "몽블랑": "mont blanc cake", "다쿠아즈": "dacquoise",
    "캐러멜라떼": "caramel latte",
}

# ══════════════════════════════════════════════════════════
#  폴더 생성
# ══════════════════════════════════════════════════════════
for path in CATEGORY_DIR.values():
    os.makedirs(path, exist_ok=True)

# ══════════════════════════════════════════════════════════
#  기존 이미지 전체 삭제
# ══════════════════════════════════════════════════════════
deleted = 0
for folder in CATEGORY_DIR.values():
    if not os.path.exists(folder):
        continue
    for f in os.listdir(folder):
        os.remove(os.path.join(folder, f))
        deleted += 1
print(f"🗑️  기존 이미지 {deleted}개 삭제 완료\n")

# ══════════════════════════════════════════════════════════
#  JSON 로드
# ══════════════════════════════════════════════════════════
with open(JSON_PATH, encoding="utf-8") as f:
    foods = json.load(f)

# ══════════════════════════════════════════════════════════
#  다운로드 함수 (Pixabay)
# ══════════════════════════════════════════════════════════
def download_image(query: str, save_path: str) -> bool:
    url = "https://pixabay.com/api/"
    params = {
        "key":        PIXABAY_API_KEY,
        "q":          query,
        "image_type": "photo",
        "category":   "food",
        "per_page":   3,
        "safesearch": "true",
    }
    try:
        res = requests.get(url, params=params, timeout=10)
        res.raise_for_status()
        hits = res.json().get("hits", [])
        if not hits:
            return False
        img_url  = hits[0]["webformatURL"]
        img_data = requests.get(img_url, timeout=15).content
        with open(save_path, "wb") as f:
            f.write(img_data)
        return True
    except Exception as e:
        print(f"    오류: {e}")
        return False

# ══════════════════════════════════════════════════════════
#  메인 다운로드
# ══════════════════════════════════════════════════════════
stats = {"ok": 0, "skip": 0, "fail": 0}
total = len(foods)

for i, item in enumerate(foods, 1):
    name     = item["name"]
    img_file = item["image"]
    category = item.get("category", "")
    save_dir = CATEGORY_DIR.get(category)

    if not save_dir:
        continue

    save_path = os.path.join(save_dir, img_file)

    if os.path.exists(save_path):
        print(f"  [{i}/{total}] ⏭️  스킵: {category}/{img_file}")
        stats["skip"] += 1
        continue

    query = NAME_TO_EN.get(name, name)
    print(f"  [{i}/{total}] ⬇️  [{query}] → {category}/{img_file}")

    ok = download_image(query, save_path)
    if ok:
        print(f"           ✅ 저장 완료")
        stats["ok"] += 1
    else:
        print(f"           ❌ 실패")
        stats["fail"] += 1

    time.sleep(DELAY_SECONDS)

# ══════════════════════════════════════════════════════════
#  요약
# ══════════════════════════════════════════════════════════
print()
print("=" * 55)
print(f"  🗑️  기존 삭제        : {deleted}개")
print(f"  ✅ 다운로드 성공    : {stats['ok']}개")
print(f"  ⏭️  스킵 (이미 존재) : {stats['skip']}개")
print(f"  ❌ 다운로드 실패    : {stats['fail']}개")
print("=" * 55)
print("\n저장 위치: assets/images/카테고리명/")