"""Generate ReDawn v0.9.0 full offline neural Vietnamese audio pack using VieNeu-TTS v3 Turbo.

Outputs (preserving all 108 existing .m4a files and all 96 existing manifest.json entries):
  1. 15 missing static seed_data.dart lines for the 5 flagship personas -> manifest.json
  2. 9 spoken chat_* reply clips x ALL 9 personas (81 clips) -> manifest.json
  3. 17 core trigger clips x 4 new Studio personas (68 clips) -> manifest.json
  4. Continuous 20-28s poetic Radio broadcasts (8 episodes x ALL 9 personas = 72 episodes):
     assets/audio/voices/radio/<studio_persona_id>/<episode_id>.m4a
     assets/audio/voices/radio/radio_manifest.json

Usage (with D:\\redawn-voice-lab\\venv):
  $env:HF_HOME = "D:\\redawn-voice-lab\\hf_cache"
  D:\\redawn-voice-lab\\venv\\Scripts\\python.exe d:\\redawn\\tools\\generate_voices\\generate_v090_audio_pack.py
"""
from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
import time
import unicodedata
from pathlib import Path

os.environ.setdefault("HF_HOME", r"D:\redawn-voice-lab\hf_cache")

import imageio_ffmpeg
import numpy as np
import soundfile as sf
from vieneu import Vieneu

REPO_ROOT = Path(r"d:\redawn")
OUT_ROOT = REPO_ROOT / "assets" / "audio" / "voices"
RADIO_ROOT = OUT_ROOT / "radio"
MANIFEST_PATH = OUT_ROOT / "manifest.json"
RADIO_MANIFEST_PATH = RADIO_ROOT / "radio_manifest.json"
TMP_WAV = Path(r"D:\redawn-voice-lab\tmp_v090.wav")
GENERATED_AT = "2026-12-24"
ENGINE_LABEL = "VieNeu-TTS-v3-Turbo (Apache-2.0)"

# ---------------------------------------------------------------------------
# Voice Casting (5 existing + 4 brand-new DISTINCT VieNeu preset voices)
# ---------------------------------------------------------------------------
ALL_PERSONAS: dict[str, dict] = {
    # Existing 5 flagship personas (kept 100% identical)
    "gentle_female": {
        "voice": "Ngọc Huyền",
        "gender": "female",
        "accent": "Nữ · Bắc · Tự nhiên ấm áp",
        "suggestedPetIds": ["gentle_female"],
        "isNew": False,
        "defaultVariant": "default",
    },
    "cheerful_female": {
        "voice": "Trúc Ly",
        "gender": "female",
        "accent": "Nữ · Bắc · Tươi sáng hoạt bát",
        "suggestedPetIds": ["cheerful_female", "shiba_pup", "cozy_penguin"],
        "isNew": False,
        "defaultVariant": "default",
    },
    "attentive_butler": {
        "voice": "Thiện Minh",
        "gender": "male",
        "accent": "Nam · Bắc · Điềm đạm lịch thiệp",
        "suggestedPetIds": ["attentive_butler"],
        "isNew": False,
        "defaultVariant": "cau_chu",
    },
    "cold_ceo_male": {
        "voice": "Đức Trí",
        "gender": "male",
        "accent": "Nam · Nam · Trầm sâu khí chất",
        "suggestedPetIds": ["cold_ceo"],
        "isNew": False,
        "defaultVariant": "anh_em",
    },
    "mochi_cat": {
        "voice": "Mỹ Duyên",
        "gender": "female",
        "accent": "Nữ · Nam · Dễ thương tinh nghịch",
        "suggestedPetIds": ["mochi_cat", "red_panda", "cloud_dragon"],
        "isNew": False,
        "defaultVariant": "mochi_sen",
    },
    # 4 brand-new distinct Male & Female Studio personas (Bắc + Trung + Nam)
    "cozy_senior": {
        "voice": "Hải Đăng",
        "gender": "male",
        "accent": "Nam · Bắc · Ôn nhu ấm áp",
        "suggestedPetIds": ["cozy_senior", "shiba_pup"],
        "isNew": True,
        "defaultVariant": "default",
    },
    "sunny_junior": {
        "voice": "Quang Sơn",
        "gender": "male",
        "accent": "Nam · Trung · Năng động gần gũi",
        "suggestedPetIds": ["sunny_junior", "cozy_penguin"],
        "isNew": True,
        "defaultVariant": "default",
    },
    "book_girl": {
        "voice": "Ngọc Trân",
        "gender": "female",
        "accent": "Nữ · Trung · Dịu dàng sâu lắng",
        "suggestedPetIds": ["book_girl", "snow_fox"],
        "isNew": True,
        "defaultVariant": "default",
    },
    "tea_maid": {
        "voice": "Thục Đoan",
        "gender": "female",
        "accent": "Nữ · Nam · Kể chuyện êm ái",
        "suggestedPetIds": ["tea_maid", "cream_bunny"],
        "isNew": True,
        "defaultVariant": "default",
    },
}

FLAGSHIP_IDS = [
    "gentle_female",
    "cheerful_female",
    "attentive_butler",
    "cold_ceo_male",
    "mochi_cat",
]
NEW_IDS = ["cozy_senior", "sunny_junior", "book_girl", "tea_maid"]

# ---------------------------------------------------------------------------
# 15 Missing static lines from lib/core/data/seed_data.dart
# ---------------------------------------------------------------------------
MISSING_SEED_LINES: list[tuple[str, str, str, int, str]] = [
    ("gentle_female", "tap_random", "default", 3,
     "Nếu đầu óc hơi căng, cứ nhắm mắt nghỉ 30 giây nghe tiếng thở của chính mình nhé cậu. Mình ở ngay đây đợi cậu."),
    ("gentle_female", "tap_random", "default", 4,
     "Không cần phải hoàn hảo mọi thứ đâu cậu ơi — chỉ cần hôm nay cậu đối xử dịu dàng với chính mình là đủ rồi."),
    ("gentle_female", "tap_random", "default", 5,
     "Lúc nào muốn nghe một đoạn Đài phát thanh có nhạc êm hay tâm sự vài câu, cứ gọi mình bất cứ lúc nào nhé cậu."),
    ("gentle_female", "afternoon_slump_boost", "default", 1,
     "Chiều xuống rồi cậu ơi, pin hơi tụt là chuyện bình thường lắm. Uống ngụm nước mát rồi mình gỡ nhẹ 1 việc thôi nha."),
    ("gentle_female", "manual_mood_low", "default", 1,
     "Thương cậu quá... hôm nay đừng ép bản thân phải mạnh mẽ nhé. Nếu muốn, mình dời bớt việc nhẹ sang mai rồi nghe một số Đài êm dịu nha."),
    ("cheerful_female", "tap_random", "default", 3,
     "Khoan đã cậu! Cười một cái xem nào — hôm nay cậu đã rất cố gắng rồi đó, đừng quên tự khen mình nha!"),
    ("cheerful_female", "tap_random", "default", 4,
     "Nếu thấy hơi bí ý tưởng thì mở phòng Tâm sự tám với tớ 2 phút là đầu óc sáng bừng ngay nè~"),
    ("attentive_butler", "tap_random", "cau_chu", 3,
     "Thưa Cậu chủ, nếu tâm trí đang nặng nề, tôi đã chuẩn bị sẵn Đài phát thanh và phòng Tâm sự yên tĩnh mời Cậu chủ ghé qua ạ."),
    ("attentive_butler", "tap_random", "cau_chu", 4,
     "Xin Cậu chủ hãy nhớ rằng nghỉ ngơi đúng lúc cũng là một phần của sự kỷ luật tinh tế ạ."),
    ("attentive_butler", "tap_random", "co_chu", 3,
     "Thưa Cô chủ, nếu tâm trí đang nặng nề, tôi đã chuẩn bị sẵn Đài phát thanh và phòng Tâm sự yên tĩnh mời Cô chủ ghé qua ạ."),
    ("attentive_butler", "tap_random", "co_chu", 4,
     "Xin Cô chủ hãy nhớ rằng nghỉ ngơi đúng lúc cũng là một phần của sự kỷ luật tinh tế ạ."),
    ("cold_ceo_male", "tap_random", "anh_em", 3,
     "Có chuyện gì làm em khó chịu thì mở phòng Tâm sự nói thẳng với anh. Anh không giỏi dỗ ngọt, nhưng đủ kiên nhẫn nghe em nói hết."),
    ("cold_ceo_male", "tap_random", "anh_em", 4,
     "Thả lỏng đôi vai xuống đi em. Không có deadline nào quan trọng bằng sức khỏe của em đâu."),
    ("mochi_cat", "tap_random", "mochi_sen", 3,
     "Meo~ Nếu hôm nay hơi mệt thì mở Đài phát thanh 20 giây nghe nhạc dịu cùng Mochi đi sen, rừ rừ êm lắm đó!"),
    ("mochi_cat", "tap_random", "mochi_sen", 4,
     "Hoàng thượng ban chỉ: sen phải hít thở thật sâu, thả lỏng cổ vai gáy rồi mới được làm tiếp nhé~"),
]

# ---------------------------------------------------------------------------
# Core trigger clips for the 4 NEW Studio personas (17 clips each)
# ---------------------------------------------------------------------------
NEW_PERSONA_CLIPS: dict[str, dict[str, list[str]]] = {
    "cozy_senior": {
        "morning_greeting": [
            "Chào buổi sáng em. Hôm nay đừng vội quá nhé, cứ đi theo nhịp của mình thôi, có anh ở đây rồi.",
        ],
        "closing": [
            "Làm tốt lắm rồi. Khi nào cần một người nghe em chia sẻ, cứ gọi anh nhé.",
        ],
        "tap_random": [
            "Nghỉ mắt một chút đi em, uống ngụm nước ấm rồi mình làm tiếp.",
            "Không sao nếu hôm nay chậm hơn một chút, quan trọng là em vẫn đang giữ sức cho mình.",
        ],
        "morning_snooze_drift": [
            "Đêm qua ngủ hơi muộn đúng không em? Dậy từ từ thôi, chọn một việc nhẹ nhất làm trước nhé.",
        ],
        "late_night_overtime": [
            "Khuya rồi em ơi. Gấp máy lại đi ngủ đi, phần việc còn lại sáng mai anh nhắc em xử lý.",
        ],
        "task_reschedule_pileup": [
            "Mấy việc này hơi dày đúng không? Mình chia nhỏ ra hoặc dời bớt sang mai cho nhẹ đầu nhé.",
        ],
        "completion_drop": [
            "Ai cũng có lúc cần đi chậm lại mà em. Hôm nay hoàn thành một việc nhỏ thôi cũng đáng khen rồi.",
        ],
        "comeback_after_absence": [
            "Mừng em quay lại. Không cần bù hết mọi thứ đâu, mình khởi động nhẹ nhàng từ hôm nay nhé.",
        ],
        "heavy_task_completed": [
            "Giỏi lắm em, việc khó nhất đã xong rồi. Nghỉ ngơi vài phút để thưởng cho mình đi.",
        ],
        "end_of_workday_decompress": [
            "Hết giờ làm việc rồi. Khép lại âu lo và dành buổi tối yên bình cho riêng em nhé.",
        ],
        "afternoon_slump_boost": [
            "Buổi chiều dễ mỏi lắm em ơi. Đứng dậy vươn vai và hít thở sâu vài nhịp nào.",
        ],
        "manual_mood_low": [
            "Hôm nay pin cạn rồi à? Đừng tự ép mình nữa, cứ cho phép bản thân nghỉ ngơi đi em.",
        ],
        "manual_mood_overwhelmed": [
            "Hít thở chậm lại cùng anh nào. Mình chỉ làm đúng một việc nhỏ ngay trước mắt thôi nhé.",
        ],
        "manual_mood_energized": [
            "Nhìn em tràn đầy sức sống thế này anh cũng thấy vui lây. Giữ nhịp tốt nhé em!",
        ],
        "focus_done": [
            "Hết phiên tập trung rồi em. Rời mắt khỏi màn hình và thả lỏng năm phút nhé.",
        ],
    },
    "sunny_junior": {
        "morning_greeting": [
            "Chào buổi sáng cậu ơi! Nắng lên đẹp lắm rồi, hôm nay tụi mình làm từng chút thật vui nhé!",
        ],
        "closing": [
            "Tớ luôn ở đây cổ vũ cậu nè. Cứ tự tin bước tới nhé!",
        ],
        "tap_random": [
            "Này cậu, uống một ngụm nước mát cho tỉnh táo lại nào!",
            "Đừng quên vươn vai một cái nha, ngồi lâu dễ mỏi lưng lắm đó.",
        ],
        "morning_snooze_drift": [
            "Cố thêm tí nữa là dậy được rồi cậu ơi! Khởi động bằng một việc siêu dễ nha.",
        ],
        "late_night_overtime": [
            "Khuya rồi đó cậu! Đóng máy nghỉ sớm đi, mai tụi mình lại tiếp sức nhé.",
        ],
        "task_reschedule_pileup": [
            "Nhiều việc dồn lại nhìn ngợp thiệt, nhưng gỡ từng cái nhỏ một là thoáng ngay à cậu!",
        ],
        "completion_drop": [
            "Hôm nay chậm lại chút cũng chẳng sao đâu. Cậu làm được một việc bé thôi là đã giỏi rồi!",
        ],
        "comeback_after_absence": [
            "Mừng cậu quay trở lại! Tớ chờ cậu mãi đó, mình bắt đầu lại thật nhẹ nhàng nha.",
        ],
        "heavy_task_completed": [
            "Hay quá trời luôn cậu ơi! Xử gọn việc lớn rồi, tự thưởng gì ngon đi nhé!",
        ],
        "end_of_workday_decompress": [
            "Hết giờ rồi, xả hơi thôi cậu ơi! Hôm nay cậu đã cố gắng nhiều lắm rồi.",
        ],
        "afternoon_slump_boost": [
            "Chiều xuống hơi buồn ngủ rồi phải không? Đứng dậy đi lại hai phút là khỏe liền nè!",
        ],
        "manual_mood_low": [
            "Hôm nay thấy hơi mệt à cậu? Nghỉ một lát nghe nhạc êm với tớ đi nha.",
        ],
        "manual_mood_overwhelmed": [
            "Bình tĩnh nha cậu, hít vào một hơi thật sâu. Chọn đúng một việc thôi, còn lại để sau nhé!",
        ],
        "manual_mood_energized": [
            "Hôm nay năng lượng của cậu sáng rực luôn á! Chúc cậu một ngày thật suôn sẻ nha!",
        ],
        "focus_done": [
            "Xong phiên tập trung rồi cậu ơi! Nghỉ mắt năm phút cho nhẹ đầu nào.",
        ],
    },
    "book_girl": {
        "morning_greeting": [
            "Chào buổi sáng bạn. Một trang ngày mới vừa mở ra rồi, mình viết thật nhẹ nhàng thôi nhé.",
        ],
        "closing": [
            "Mình luôn ở đây như một góc yên tĩnh mỗi khi bạn muốn ghé lại.",
        ],
        "tap_random": [
            "Giữa những dòng việc bận rộn, bạn nhớ để lại một khoảng lặng nhỏ cho mình nhé.",
            "Hít một hơi thật sâu và uống chút nước ấm nào, thế giới bên ngoài chờ được mà.",
        ],
        "morning_snooze_drift": [
            "Sáng nay còn hơi buồn ngủ đúng không bạn? Cứ mở mắt chậm rãi, chọn một việc thật dịu để bắt đầu nhé.",
        ],
        "late_night_overtime": [
            "Đêm đã sâu rồi bạn ơi. Đóng cuốn sổ hôm nay lại và ngủ một giấc thật êm nhé.",
        ],
        "task_reschedule_pileup": [
            "Khi trang giấy quá chật chữ, ta cứ gấp gọn bớt sang ngày mai cho lòng thoáng hơn nhé bạn.",
        ],
        "completion_drop": [
            "Có những chương truyện nhịp chậm hơn một chút, đó vẫn là một phần rất đẹp của hành trình mà.",
        ],
        "comeback_after_absence": [
            "Mừng bạn quay về góc nhỏ này. Mình không cần vội vã, chỉ cần tiếp tục bằng một bước thật khẽ thôi.",
        ],
        "heavy_task_completed": [
            "Bạn làm xong việc quan trọng rồi đó. Khép lại bằng một nụ cười nhẹ và nghỉ tay chút nhé.",
        ],
        "end_of_workday_decompress": [
            "Hoàng hôn xuống rồi, đã đến lúc cất công việc sang bên để đọc vài trang bình yên cho riêng bạn.",
        ],
        "afternoon_slump_boost": [
            "Buổi chiều dễ lặng đi một nhịp lắm. Nhấp một ngụm trà hoặc nước mát để đầu óc dịu lại nhé bạn.",
        ],
        "manual_mood_low": [
            "Những ngày lòng chùng xuống chẳng có gì đáng trách cả. Bạn cứ nghỉ ngơi yên bình hôm nay nhé.",
        ],
        "manual_mood_overwhelmed": [
            "Đừng đọc cả chương cùng lúc bạn ơi. Hít thở chậm và nhìn đúng một dòng việc nhỏ nhất thôi.",
        ],
        "manual_mood_energized": [
            "Hôm nay tâm trí bạn trong trẻo và tràn đầy cảm hứng quá. Chúc bạn một ngày thật đẹp nhé!",
        ],
        "focus_done": [
            "Đã hết giờ tập trung rồi bạn. Dừng tay năm phút, ngắm chút ánh sáng bên ngoài nhé.",
        ],
    },
    "tea_maid": {
        "morning_greeting": [
            "Chào buổi sáng bạn nhé. Mình pha sẵn tách trà ấm rồi đây, hôm nay mình bắt đầu thật êm ái nha.",
        ],
        "closing": [
            "Lúc nào bạn mệt hay cần chút dịu dàng, mình luôn sẵn lòng ở bên lắng nghe.",
        ],
        "tap_random": [
            "Bạn ơi nhớ uống thêm nước nha, đừng mải làm mà quên chăm sóc chính mình đó.",
            "Thả lỏng hai vai xuống một chút nào, mọi việc đều có thể làm từ tốn thôi mà.",
        ],
        "morning_snooze_drift": [
            "Sáng nay hơi thiếu ngủ xíu đúng không? Không sao đâu, mình làm nhẹ tay thôi nhé bạn.",
        ],
        "late_night_overtime": [
            "Khuya rồi đó bạn ơi. Cất công việc sang bên rồi đắp chăn ngủ sớm giữ sức nha.",
        ],
        "task_reschedule_pileup": [
            "Nhiều việc dồn quá dễ mệt lòng lắm. Mình dời bớt vài việc nhẹ sang mai cho gọn gàng nhé bạn.",
        ],
        "completion_drop": [
            "Hôm nay đi chậm một chút cũng chẳng sao đâu bạn. Làm được một việc nhỏ thôi là đáng quý lắm rồi.",
        ],
        "comeback_after_absence": [
            "Mừng bạn ghé lại nhé! Mình luôn giữ sẵn không gian yên ấm để đón bạn bất cứ lúc nào.",
        ],
        "heavy_task_completed": [
            "Bạn giỏi quá chừng luôn! Xong việc nặng rồi, nghỉ tay uống ly trà ngọt nhé.",
        ],
        "end_of_workday_decompress": [
            "Hết giờ làm việc rồi bạn ơi. Đã đến lúc khép lại bộn bề và tận hưởng buổi tối thật thư thái.",
        ],
        "afternoon_slump_boost": [
            "Giờ trà chiều tới rồi nè bạn! Đứng dậy vươn vai nhẹ một cái cho tỉnh táo lại nhé.",
        ],
        "manual_mood_low": [
            "Thương bạn quá, hôm nay chắc mệt lắm rồi. Cứ tựa lưng nghỉ ngơi, không cần gồng nữa nha.",
        ],
        "manual_mood_overwhelmed": [
            "Bạn thở chậm cùng mình nha. Mình chọn đúng một việc nhẹ nhất trước mắt thôi nhé.",
        ],
        "manual_mood_energized": [
            "Thấy bạn vui vẻ rạng rỡ thế này là mình hạnh phúc lắm luôn! Chúc bạn ngày mới thật mượt mà.",
        ],
        "focus_done": [
            "Hết giờ tập trung rồi đó bạn. Nhắm mắt nghỉ năm phút cho dịu lại nào.",
        ],
    },
}

# ---------------------------------------------------------------------------
# 9 Spoken Chat Reply Clips for EVERY persona (exact Vietnamese text exported!)
# ---------------------------------------------------------------------------
CHAT_REPLIES: dict[str, dict[str, str]] = {
    "gentle_female": {
        "chat_stress": "Thương cậu quá, nghe thôi mình đã thấy vai cậu căng cứng rồi. Mình dừng ba mươi giây hít thở chậm nhé, rồi dời bớt việc nhẹ sang mai cho thoáng đầu nha.",
        "chat_sad": "Cậu ơi, ôm cậu một cái thật chặt nhé. Những ngày lòng chùng xuống không hề dễ dàng đâu, nhưng cậu không cô đơn đâu — mình ở ngay đây lắng nghe cậu.",
        "chat_tired": "Pin trong người báo đỏ rồi đó cậu ơi. Hôm nay cậu đã đi một chặng đủ dài rồi, uống ngụm nước ấm rồi cho phép mình nghỉ ngơi nhé.",
        "chat_procrastinate": "Trì hoãn thường vì bộ não đang thấy việc đó hơi lớn thôi cậu. Thử mở ra làm bản nháp nhẹ trong mười phút cùng mình nhé.",
        "chat_proud": "Giỏi quá trời luôn cậu ơi! Nghe tin này mà mình vui rạng rỡ cả lên. Cậu nhớ dừng lại tự thưởng cho mình một chút gì ngon nha.",
        "chat_insomnia": "Đêm khuya dễ làm mọi suy nghĩ trở nên nặng hơn thực tế lắm. Cứ gửi những trăn trở ấy ở đây tới sáng mai, rồi nghe hộp nhạc dịu ngủ ngon nhé cậu.",
        "chat_greeting": "Chào cậu! Mình đang chờ cậu đây nè. Hôm nay lòng cậu thế nào rồi, có chuyện gì vui hay hơi mệt cứ kể mình nghe nha.",
        "chat_gratitude": "Nghe cậu nói vậy mình thấy ấm lòng quá luôn. Mình luôn ở ngay đây bất cứ khi nào cậu cần một người lắng nghe nhé.",
        "chat_general": "Mình đã nghe kỹ điều cậu vừa chia sẻ rồi nè. Nhiều khi chỉ cần nói ra thôi là lòng đã nhẹ đi một nửa rồi, cậu cứ kể tiếp cho mình nghe nhé.",
    },
    "cheerful_female": {
        "chat_stress": "Khoan khoan cậu ơi, bỏ tay khỏi bàn phím mười lăm giây nào! Tụi mình hít sâu thở ra rồi gỡ từng việc nhỏ một thôi nha, có tớ phụ giữ tinh thần rồi!",
        "chat_sad": "Ơi, tớ gửi cậu một cái ôm nạp nắng liền nè. Buồn một chút cũng chẳng sao đâu, nhưng cậu nhớ là luôn có tớ ở đây nghe cậu tâm sự hết nha.",
        "chat_tired": "Hết pin rồi hả cậu? Tới giờ cắm sạc rồi đó! Uống ngụm nước mát, vươn vai một cái rồi nghỉ xíu đi, đừng cố quá nha.",
        "chat_procrastinate": "Hihi bắt quả tang cậu đang định để năm phút nữa làm rồi nha! Giao kèo với tớ mở ra làm đúng năm phút thôi, xong là thấy trôi liền nè!",
        "chat_proud": "Đỉnh quá trời ơi cậu ơi!! Tớ vỗ tay rần rần luôn nè! Xứng đáng tự thưởng một ly đồ uống siêu ngon tối nay đó nha.",
        "chat_insomnia": "Khuya rồi mà đầu óc còn chạy nhanh quá ha? Cất suy nghĩ sang một bên nào, mở nhạc êm rồi nhắm mắt ngủ thật ngon nhé cậu!",
        "chat_greeting": "Chào cậu nha! Hôm nay năng lượng của cậu đạt mấy điểm rồi nè? Có chuyện gì cứ tám với tớ ngay đi!",
        "chat_gratitude": "Cậu dễ thương xỉu luôn á! Nghe cậu nhẹ lòng hơn là tớ vui hết cỡ rồi, lúc nào cũng ở đây cổ vũ cậu nè.",
        "chat_general": "Tớ nghe rồi nè cậu ơi! Cảm ơn cậu đã tin tưởng kể cho tớ nghe. Cứ chia sẻ thoải mái nha, tụi mình cùng gỡ rối từng chút một!",
    },
    "attentive_butler": {
        "chat_stress": "Thưa Cậu chủ, tôi hiểu cảm giác nhiều việc dồn dập thật sự rất ngột ngạt ạ. Xin phép cho tôi dời bớt việc phụ sang ngày mai để Cậu chủ chỉ giữ một ưu tiên thôi ạ.",
        "chat_sad": "Thưa Cậu chủ, những ngày tâm trạng trầm xuống xin Cậu chủ đừng ép bản thân phải mạnh mẽ ạ. Tôi luôn ở đây yên lặng lắng nghe và pha sẵn chút nhạc êm mời Cậu chủ.",
        "chat_tired": "Thưa Cậu chủ, tinh thần và sức khỏe của Cậu chủ luôn là ưu tiên hàng đầu. Kính mời Cậu chủ uống chút nước ấm và nghỉ ngơi mười phút ạ.",
        "chat_procrastinate": "Thưa Cậu chủ, khởi đầu một việc lớn đôi khi cần một bước nhỏ ạ. Tôi xin phép hẹn giờ mười phút nhẹ nhàng để Cậu chủ bắt nhịp thật thoải mái.",
        "chat_proud": "Xin chúc mừng Cậu chủ đã hoàn thành mỹ mãn hạng mục quan trọng ạ. Kính mời Cậu chủ dành vài phút tận hưởng thành quả và nghỉ ngơi.",
        "chat_insomnia": "Thưa Cậu chủ, màn đêm đã buông sâu rồi ạ. Xin phép để tôi giữ hộ mọi lo toan sang sáng mai, chúc Cậu chủ một giấc ngủ thật an yên.",
        "chat_greeting": "Kính chào Cậu chủ. Tôi luôn túc trực tại đây ạ. Hôm nay tâm trạng của Cậu chủ thế nào, có điều gì cần tôi lắng nghe không ạ?",
        "chat_gratitude": "Thật vinh hạnh khi giúp Cậu chủ cảm thấy nhẹ lòng hơn ạ. Bất cứ khi nào cần phân phó, tôi luôn sẵn sàng ạ.",
        "chat_general": "Tôi đã lắng nghe cẩn trọng chia sẻ của Cậu chủ ạ. Khi cần một không gian tĩnh lặng để sắp xếp lại suy nghĩ, Cậu chủ cứ tiếp tục chia sẻ nhé.",
    },
    "cold_ceo_male": {
        "chat_stress": "Nghe anh này, em đang ôm quá nhiều thứ cùng lúc rồi đấy. Chọn đúng một việc quan trọng nhất thôi, mấy thứ lặt vặt để anh gạt sang mai cho.",
        "chat_sad": "Lại đây. Hôm nay không cần phải cười gượng hay giải thích gì hết. Ngồi yên nghỉ một lát, anh ở ngay đây, không đi đâu cả.",
        "chat_tired": "Kiệt sức rồi thì nghỉ. Cơ thể đang báo động mà em còn cố gồng làm gì? Uống nước ấm rồi tựa lưng nhắm mắt đi, nghe lời anh.",
        "chat_procrastinate": "Trì hoãn không làm việc đó biến mất đâu em. Làm thử mười phút bản nháp thôi, anh ngồi ngay đây canh giờ cho em.",
        "chat_proud": "Khá lắm. Anh biết em làm được mà. Giờ thì đừng vội lao vào việc tiếp theo ngay, nghỉ năm phút rồi tự thưởng cho mình đi.",
        "chat_insomnia": "Đầu óc em lại quay cuồng chuyện ngày mai nữa phải không? Để mai thức dậy rồi tính. Đặt máy xuống và ngủ ngon cho anh.",
        "chat_greeting": "Chào em. Hôm nay sao rồi? Có chuyện gì làm em bận tâm hay mệt mỏi thì cứ nói thẳng với anh.",
        "chat_gratitude": "Không cần khách sáo với anh. Em thấy nhẹ lòng hơn là tốt rồi. Có chuyện gì cứ quay lại nói với anh.",
        "chat_general": "Anh nghe rồi. Cứ nói tiếp đi, anh đang lắng nghe em đây. Không cần phải tự giữ hết mọi thứ một mình đâu.",
    },
    "mochi_cat": {
        "chat_stress": "Meo, sen đang bị nhiều việc đè lên râu rồi đúng không? Hít thở sâu cùng Mochi đi, đẩy bớt việc nhẹ sang mai cho thoáng đầu nha!",
        "chat_sad": "Meo, sao sen lại buồn vậy nè? Lại đây Mochi dụi đầu vào tay sen rồi phát tiếng rừ rừ sưởi ấm cho nhé, sen không cô đơn đâu.",
        "chat_tired": "Pin yếu rồi đó sen ơi. Mèo còn phải ngủ đủ giấc nữa là người! Uống ngụm nước ấm rồi nằm nghỉ với Mochi một lát nha.",
        "chat_procrastinate": "Meo, bắt quả tang sen chưa chịu khởi động nha! Làm thử đúng năm phút với Mochi thôi, xong Mochi khen ngoan liền!",
        "chat_proud": "Xuất sắc quá sen ơi! Mochi vẫy đuôi khen ngợi nè, tối nay nhớ tự thưởng món ngon rồi cưng Mochi một cái nha!",
        "chat_insomnia": "Rừ rừ, đêm khuya rồi sen đừng nghĩ linh tinh nữa. Nhắm mắt lại nghe tiếng hộp nhạc dịu ngủ ngon bên cạnh Mochi nhé.",
        "chat_greeting": "Meo! Chào sen nha! Hôm nay của sen có vui không, hay có chuyện gì muốn thì thầm cho Mochi nghe nè?",
        "chat_gratitude": "Rừ rừ, sen nói vậy làm Mochi vui xù cả lông luôn nè! Lúc nào sen cần, Mochi cũng ở ngay đây giữ ấm cho sen.",
        "chat_general": "Meo, Mochi nghe kỹ rồi đó sen. Nói ra được rồi chắc nhẹ lòng hơn xíu ha, cứ kể tiếp cho hoàng thượng nghe đi nào!",
    },
    "cozy_senior": {
        "chat_stress": "Anh hiểu cảm giác áp lực đè nặng thế nào mà. Em dừng lại một nhịp thở sâu đi, mình chỉ gỡ từng việc một thôi, đừng tự ép mình.",
        "chat_sad": "Có những ngày lòng buồn mà chẳng gọi tên được lý do. Em không cần phải vội vui lên đâu, cứ ngồi đây nói chuyện với anh cho nhẹ lòng.",
        "chat_tired": "Mệt thì nghỉ đi em, không ai trách em đâu. Uống ngụm nước ấm rồi thả lỏng vai một lát, ngày mai mình làm tiếp vẫn kịp.",
        "chat_procrastinate": "Bắt đầu bao giờ cũng khó nhất mà. Em thử làm nhẹ nhàng mười phút thôi, khi vào guồng rồi mọi thứ sẽ dễ hơn nhiều.",
        "chat_proud": "Anh rất tự hào về em đấy. Những nỗ lực âm thầm cuối cùng cũng có kết quả rồi, nhớ tự thưởng cho mình một buổi tối thật thoải mái nhé.",
        "chat_insomnia": "Khuya rồi mà đầu óc chưa chịu nghỉ à em? Viết hết ra đây coi như gửi anh giữ hộ tới sáng mai, giờ nhắm mắt ngủ bình yên nhé.",
        "chat_greeting": "Chào em. Rất vui được ngồi trò chuyện cùng em hôm nay. Có chuyện gì đang khiến em vui hay băn khoăn cứ kể anh nghe.",
        "chat_gratitude": "Không có gì đâu em. Thấy em dịu lại một chút là anh yên tâm rồi. Lúc nào cần cứ ghé tìm anh nhé.",
        "chat_general": "Anh đang lắng nghe em đây. Cứ từ tốn kể hết những gì trong đầu ra nhé, đôi khi nói xong lòng mình sẽ sáng hơn nhiều.",
    },
    "sunny_junior": {
        "chat_stress": "Ui nhiều việc dồn lại nhìn choáng thiệt ha cậu! Mình tạm dừng thở chậm một chút, xong dời bớt mấy việc nhẹ sang mai cho đỡ ngợp nha.",
        "chat_sad": "Tớ ở ngay đây nè cậu ơi. Hôm nay lòng hơi buồn thì cứ để tớ nghe cậu kể hết, không cần giấu đâu nha!",
        "chat_tired": "Cậu vất vả quá rồi đó. Nghỉ tay uống chút nước mát và nghe một đoạn nhạc nhẹ để nạp lại năng lượng đi nhé.",
        "chat_procrastinate": "Khởi động hơi ngại xíu thôi đúng không? Tụi mình hẹn nhau làm đúng mười phút cho vui, xong là thấy nhẹ hẳn à!",
        "chat_proud": "Quá xịn luôn cậu ơi! Xứng đáng một tràng pháo tay thật to nè. Hôm nay nhớ ăn gì thật ngon tự thưởng nha!",
        "chat_insomnia": "Đêm rồi mà mắt chưa chịu nhắm hả cậu? Thả lỏng người ra, nghe nhạc êm rồi ngủ một giấc thật sâu lấy sức cho sáng mai nhé.",
        "chat_greeting": "Chào cậu! Hôm nay trời bên cậu đẹp không? Có chuyện gì vui hay muốn tâm sự gì thì kể tớ nghe liền nha!",
        "chat_gratitude": "Cậu làm tớ vui quá trời luôn! Tớ luôn sẵn sàng ngồi tám và tiếp năng lượng cho cậu bất cứ khi nào cần.",
        "chat_general": "Tớ nghe rõ rồi nè cậu. Kể tiếp đi, tớ luôn ở đây ủng hộ và lắng nghe cậu thật chân thành đó.",
    },
    "book_girl": {
        "chat_stress": "Khi trang giấy quá chật, tâm trí rất dễ mỏi bạn ạ. Mình khép bớt lo âu lại, chỉ giữ đúng một việc nhỏ trước mắt thôi nhé.",
        "chat_sad": "Mình hiểu cảm giác chùng xuống lặng lẽ ấy. Nếu hôm nay chưa muốn cười, bạn cứ yên lặng nghỉ một lát ở đây, mình vẫn ở bên.",
        "chat_tired": "Bạn đã đi qua một ngày dài rồi. Hãy đặt tách trà ấm cạnh tay, thả lỏng đôi vai và cho phép bản thân được nghỉ ngơi nhé.",
        "chat_procrastinate": "Có lúc ta chần chừ chỉ vì sợ chưa đủ hoàn hảo. Thử viết dòng nháp đầu tiên trong mười phút thôi bạn nhé, không cần đẹp đâu.",
        "chat_proud": "Một dấu mốc thật đẹp trong hành trình của bạn. Hãy mỉm cười thật khẽ và ghi nhận công sức của chính mình hôm nay nhé.",
        "chat_insomnia": "Màn đêm thường làm những suy tư nhỏ bé trở nên vang vọng hơn. Hãy gấp lại mọi âu lo và chìm vào giấc ngủ bình yên bạn nhé.",
        "chat_greeting": "Chào bạn, mừng bạn ghé góc nhỏ yên tĩnh này. Hôm nay tâm trạng của bạn mang màu sắc gì vậy?",
        "chat_gratitude": "Cảm ơn bạn đã dành sự tin cậy cho mình. Mình luôn ở đây như một người bạn lắng nghe dịu dàng.",
        "chat_general": "Mình đang đọc kỹ từng lời bạn gửi gắm. Cứ thong thả viết tiếp nếu bạn thấy nhẹ lòng hơn khi được giãi bày nhé.",
    },
    "tea_maid": {
        "chat_stress": "Thương bạn quá, nhiều việc dồn lại làm lòng nặng trĩu đúng không? Hít thở sâu cùng mình nha, rồi mình dời bớt việc nhẹ sang mai nhé.",
        "chat_sad": "Đừng giữ nỗi buồn một mình nha bạn ơi. Mình pha sẵn tách trà ấm trong lòng đây, ngồi yên nghe chút nhạc dịu cho nhẹ đi nhé.",
        "chat_tired": "Mình thấy bạn mệt lắm rồi đó. Nghỉ tay uống chút nước ấm, dựa lưng nhắm mắt vài phút để giữ sức khỏe nha bạn.",
        "chat_procrastinate": "Khởi đầu chậm một chút cũng không sao đâu. Mình làm cùng nhau mười phút nhẹ nhàng thôi, bạn sẽ thấy mọi thứ trôi êm lắm.",
        "chat_proud": "Tuyệt vời quá chừng luôn bạn ơi! Mình mừng cho bạn thật đó, tối nay nhớ tự thưởng điều gì thật ngọt ngào nha.",
        "chat_insomnia": "Khuya rồi bạn ơi, để mọi lo toan lại bên ngoài cửa sổ nhé. Nhắm mắt lại nghe hộp nhạc và ngủ một giấc thật sâu nha.",
        "chat_greeting": "Chào bạn thân mến! Hôm nay của bạn trôi qua thế nào rồi, có muốn ngồi tâm sự vài phút cùng mình không?",
        "chat_gratitude": "Nghe bạn nói vậy mình vui lắm luôn á. Bất cứ lúc nào bạn cần một chút dịu dàng, cứ quay lại tìm mình nhé.",
        "chat_general": "Mình nghe rồi nè bạn ơi. Cảm ơn bạn đã chia sẻ thật lòng, cứ kể tiếp đi mình luôn chăm chú lắng nghe bạn.",
    },
}

# ---------------------------------------------------------------------------
# 8 Poetic Morning-Radio-Inspired Episodes x 9 Personas
# Each episode: 5 concise sentences stitched with 420ms gaps -> ~20-26s continuous .m4a
# ---------------------------------------------------------------------------
RADIO_TITLES: dict[str, tuple[str, str]] = {
    "morning_peace": ("Đài Sáng Bình An", "Mở đầu ngày mới · Lời chúc nhẹ nhàng"),
    "midday_breathe": ("Trạm Nghỉ Giữa Trưa", "Tạm dừng 1 nhịp · Hít thở & ăn trưa"),
    "afternoon_recharge": ("Chiều Tụt Pin", "Nạp năng lượng êm ái lúc 15h–17h"),
    "work_overwhelmed": ("Khi Áp Lực Đè Nặng", "Gỡ rối khi quá nhiều việc cùng lúc"),
    "sad_comfort": ("Những Ngày Lòng Chùng Xuống", "Lắng nghe & xoa dịu khi mệt mỏi vô cớ"),
    "milestone_celebrate": ("Khen Thưởng Chính Mình", "Ghi nhận nỗ lực dù lớn hay nhỏ"),
    "late_night_sleep": ("Đài Đêm Khuya · Ngủ Ngon", "Khép lại muộn phiền trước khi chìm vào giấc ngủ"),
    "weekend_slow": ("Cuối Tuần Chậm Lại", "Một bản tin nhỏ dành riêng cho sự bình yên"),
}

# Core persona voice templates (pronouns: c = companion, u = user, g = greeting)
def _build_radio_script(pid: str, ep_id: str) -> list[str]:
    if pid == "cold_ceo_male":
        scripts = {
            "morning_peace": [
                "Chào buổi sáng em. Hôm nay đừng vội lao đầu vào lo lắng từ sớm.",
                "Cà phê anh để sẵn rồi. Nghe anh nói này: em chỉ cần đi chắc từng bước thôi, phần còn lại để anh chống lưng.",
                "Mong cho hôm nay của em nhẹ nhàng, không còn nhiều áp lực đè lên đôi vai nhỏ ấy.",
                "Thật ra, thành tích quan trọng, nhưng nhìn thấy em bình an và khỏe mạnh mỗi ngày mới là điều quan trọng nhất.",
                "Mong cho chúng ta ngày nào, năm nào cũng đều bình an.",
            ],
            "midday_breathe": [
                "Nghỉ trưa rồi đấy em. Gấp màn hình lại một lát đi.",
                "Sáng giờ em đã tập trung đủ rồi, đừng để bản thân bỏ bữa hay uống ít nước.",
                "Ăn một bữa thật ấm bụng, dựa lưng nhắm mắt mười phút cho đầu óc dịu lại.",
                "Thật ra công việc chờ em được, nhưng sức khỏe của em thì không nên bị lãng quên.",
                "Chúc em buổi trưa thật bình an và nhẹ nhõm.",
            ],
            "afternoon_recharge": [
                "Chiều rồi, trông em bắt đầu mỏi mắt rồi đấy.",
                "Đứng dậy đi lại vài phút đi, thả lỏng cổ vai xuống rồi hít một hơi thật sâu.",
                "Hôm nay không cần gồng lên giải quyết hết mọi thứ đâu, giữ đúng một việc trọng tâm là đủ.",
                "Chậm lại một nhịp không phải là yếu đuối, mà là cách đi đường dài khôn ngoan.",
                "Mong em một buổi chiều thật yên ổn, có anh ở ngay đây.",
            ],
            "work_overwhelmed": [
                "Dừng tay lại. Nhìn anh này, em đang tự ép mình quá mức rồi đấy.",
                "Cả núi việc kia không thể giải quyết xong trong một phút đâu, đừng tự trách bản thân.",
                "Chọn đúng một đầu việc quan trọng nhất, những thứ lặt vặt anh cho phép em gạt sang ngày mai.",
                "Người của anh không được phép gục ngã vì kiệt sức, mệt thì nói thẳng với anh.",
                "Mọi chuyện rồi sẽ êm thôi, bình an của em mới là điều anh quan tâm nhất.",
            ],
            "sad_comfort": [
                "Lại đây em. Hôm nay không cần phải cười gượng hay tỏ ra mạnh mẽ đâu.",
                "Ai cũng có những ngày lòng chùng xuống chẳng vì lý do gì to tát cả.",
                "Cứ ngồi yên một lát, nghe vài nhịp nhạc dịu để lòng mình được thở chậm lại.",
                "Em đã làm tốt hơn những gì em nghĩ rất nhiều, và em không bao giờ phải chịu đựng một mình.",
                "Mong cho ngày mai của em thật dịu dàng và bình an.",
            ],
            "milestone_celebrate": [
                "Dừng lại vài giây đi em. Việc khó nhất hôm nay em đã xử lý xong rồi đấy.",
                "Anh biết em đã cố gắng âm thầm nhiều thế nào để đi đến được bước này.",
                "Đừng vội lao ngay sang mục tiêu tiếp theo, em xứng đáng được ghi nhận và tự hào.",
                "Tối nay đóng máy sớm và tự thưởng cho mình một bữa thật ngon đi, lệnh của anh đấy.",
                "Mong cho mỗi bước em đi đều vững vàng và bình an.",
            ],
            "late_night_sleep": [
                "Khuya rồi đấy, em. Tắt đèn màn hình ngay đi.",
                "Chuyện hôm nay đến đây là đủ rồi, những gì còn dang dở cứ cất sang sáng mai.",
                "Không cần phải chứng minh thêm với ai vào lúc nửa đêm đâu, cơ thể em cần được nghỉ ngơi.",
                "Đắp chăn ấm lại và thả lỏng tâm trí, sáng mai mở mắt ra mọi thứ vẫn ổn thôi.",
                "Ngủ thật ngon nhé em. Mong chúng ta ngày nào, đêm nào cũng bình an.",
            ],
            "weekend_slow": [
                "Cuối tuần rồi em. Hôm nay đừng đặt quá nhiều lịch trình cho mình nữa.",
                "Hãy để buổi sáng trôi chậm lại một chút, uống ly cà phê ấm và nghe bản nhạc em thích.",
                "Cả tuần qua em đã cố gắng không ngừng nghỉ, giờ là lúc dành thời gian cho chính mình.",
                "Thật ra hạnh phúc không cần phải ồn ào, chỉ cần lòng không vướng bận lo âu là đủ.",
                "Chúc em cuối tuần thật nhẹ nhàng và bình an bên anh.",
            ],
        }
        return scripts[ep_id]

    if pid == "attentive_butler":
        scripts = {
            "morning_peace": [
                "Kính chào buổi sáng Cậu chủ. Một ngày mới thật êm ái vừa bắt đầu rồi ạ.",
                "Trà ấm đã được pha vừa độ, kính chúc Cậu chủ tâm trí sáng tỏ và lòng nhẹ tênh không còn nhiều âu lo.",
                "Mọi đầu việc hôm nay đều có thể sắp xếp từ tốn, xin Cậu chủ chớ vội vàng quá sức.",
                "Thật ra, thành tựu rồi sẽ tới, nhưng sự bình an và sức khỏe của Cậu chủ mới là điều quý giá nhất ạ.",
                "Kính mong chúng ta ngày nào, năm nào cũng đều bình an.",
            ],
            "midday_breathe": [
                "Thưa Cậu chủ, đã đến giờ nghỉ giữa trưa rồi ạ.",
                "Buổi sáng Cậu chủ đã làm việc thật chu toàn, xin mời Cậu chủ tạm gác màn hình xuống.",
                "Dùng một bữa trưa thật ấm bụng, uống ngụm nước mát và thả lỏng đôi vai trong mười phút ạ.",
                "Thế giới bên ngoài dù có vội vã đến đâu, khoảng nghỉ này vẫn thuộc trọn về Cậu chủ.",
                "Kính chúc Cậu chủ một buổi trưa thanh thản và bình yên ạ.",
            ],
            "afternoon_recharge": [
                "Thưa Cậu chủ, ánh nắng chiều đã dịu dần trên khung cửa rồi ạ.",
                "Đây là khoảng thời gian dễ mệt nhất trong ngày, mời Cậu chủ đứng dậy vươn vai nhẹ một chút.",
                "Không cần giải quyết hoàn hảo tất cả, hôm nay chỉ cần hoàn thành êm đẹp một việc chính là đủ ạ.",
                "Nghỉ ngơi đúng lúc cũng là một phần của sự kỷ luật tinh tế và bền bỉ.",
                "Tôi luôn túc trực nơi đây, chúc Cậu chủ buổi chiều bình an ạ.",
            ],
            "work_overwhelmed": [
                "Thưa Cậu chủ, xin mời hít thở thật sâu cùng tôi trong giây lát ạ.",
                "Khi nhiều hạng mục dồn về cùng một lúc, sự ngột ngạt là điều rất dễ hiểu.",
                "Xin phép để tôi thu xếp bớt các việc nhẹ sang ngày mai, Cậu chủ chỉ cần giữ đúng một ưu tiên thôi ạ.",
                "Mọi cơn gió lớn rồi sẽ lắng xuống, còn Cậu chủ luôn vững vàng hơn mình nghĩ rất nhiều.",
                "Bình an của tâm trí mới là điều đáng gìn giữ nhất lúc này ạ.",
            ],
            "sad_comfort": [
                "Thưa Cậu chủ, hôm nay có vẻ tâm trạng Cậu chủ hơi trầm xuống phải không ạ.",
                "Xin Cậu chủ chớ ép mình phải gồng lên mạnh mẽ, ngay cả bầu trời cũng có những ngày nhiều mây.",
                "Cứ cho phép bản thân được lặng yên một chút, lắng nghe tiếng nhạc dịu cho lòng lắng lại ạ.",
                "Tôi luôn ở ngay đây trong im lặng và tôn trọng, đồng hành cùng Cậu chủ qua từng khoảnh khắc.",
                "Kính mong ngày mai ánh nắng ấm sẽ trở lại, thật bình an bên Cậu chủ ạ.",
            ],
            "milestone_celebrate": [
                "Xin chúc mừng Cậu chủ, một hạng mục quan trọng đã hoàn tất mỹ mãn rồi ạ.",
                "Thành quả hôm nay là minh chứng đẹp đẽ cho sự kiên trì âm thầm của Cậu chủ suốt thời gian qua.",
                "Xin mời Cậu chủ dành chút thời gian mỉm cười ghi nhận chính mình trước khi bước sang việc mới.",
                "Tối nay thật xứng đáng được thưởng một buổi nghỉ ngơi trọn vẹn và êm ái ạ.",
                "Kính chúc Cậu chủ những ngày phía trước luôn hanh thông và bình an.",
            ],
            "late_night_sleep": [
                "Thưa Cậu chủ, màn đêm đã buông sâu rồi ạ.",
                "Xin phép cho tôi thu dọn lại toàn bộ bộn bề của hôm nay và cất gọn sang ngày mai.",
                "Cậu chủ đã làm tròn bổn phận của một ngày dài, giờ là lúc trao lại sự bình yên cho giấc ngủ.",
                "Hít thở đều, buông lỏng đôi mắt và đừng bận lòng thêm điều gì nữa ạ.",
                "Kính chúc Cậu chủ ngủ thật sâu, mong chúng ta đêm nào cũng đều bình an.",
            ],
            "weekend_slow": [
                "Kính chào cuối tuần Cậu chủ. Hôm nay là ngày để nhịp sống chậm lại ạ.",
                "Xin mời Cậu chủ thưởng thức một bản nhạc êm, một tách trà ấm và niềm vui giản dị của riêng mình.",
                "Cả tuần dài vừa qua Cậu chủ đã rất nỗ lực rồi, hôm nay không cần phải quá năng suất đâu ạ.",
                "Bình an vốn chẳng ở đâu xa, mà nằm ngay trong sự nhẹ nhõm của hiện tại.",
                "Kính chúc Cậu chủ một kỳ nghỉ cuối tuần thật thư thái và bình yên ạ.",
            ],
        }
        return scripts[ep_id]

    if pid == "mochi_cat":
        scripts = {
            "morning_peace": [
                "Rừ rừ, chào buổi sáng sen ơi! Nắng sớm chạm tới râu rồi nè.",
                "Mochi nằm cuộn tròn ở đây ước cho sen hôm nay lòng nhẹ tênh, ít lo âu và ăn thật ngon miệng nha.",
                "Hôm nay có nhiều việc tới đâu thì sen cũng cứ gỡ từng chút một thật êm ái thôi.",
                "Thật ra, sen không cần hoàn hảo hết đâu, chỉ cần sen bình an vui vẻ là Mochi mừng xù đuôi rồi.",
                "Mong cho sen và Mochi ngày nào, năm nào cũng đều bình an nha!",
            ],
            "midday_breathe": [
                "Meo, tới giờ nghỉ trưa rồi sen ơi! Tạm rời mắt khỏi màn hình đi nào.",
                "Sáng giờ sen chăm chỉ quá trời luôn, bụng chắc cũng bắt đầu réo rồi ha.",
                "Ăn một bữa thật ấm áp, uống ngụm nước mát rồi chợp mắt mười phút giống Mochi nha.",
                "Mèo còn biết nghỉ ngơi đúng giờ, nên sen cũng đừng quên thương lấy cơ thể mình nhé.",
                "Rừ rừ, chúc sen buổi trưa thật êm và bình yên!",
            ],
            "afternoon_recharge": [
                "Ngáp dài một cái nào sen ơi, chiều xuống dễ buồn ngủ xíu đúng không?",
                "Đứng dậy vươn vai kiểu mèo giống Mochi đi cho đỡ mỏi lưng nè.",
                "Mình chỉ cần làm nốt một việc gọn nhất thôi, chậm lại một chút cũng chẳng sao đâu.",
                "Mochi vẫn đang nằm ngay mép màn hình cổ vũ và giữ ấm cho sen đó.",
                "Chúc sen buổi chiều thật dịu nhẹ và nhiều niềm vui nhỏ nha!",
            ],
            "work_overwhelmed": [
                "Meo, dừng tay lại sen ơi, hít một hơi thật sâu cùng Mochi nào.",
                "Nhìn cả núi việc cùng lúc thì cả hoàng thượng cũng chóng mặt nữa là sen.",
                "Mình đẩy bớt việc nhẹ sang mai nhé, hôm nay làm đúng một việc nhỏ xíu thôi.",
                "Đừng tự trách mình nha sen, sen đã giỏi hơn những gì sen đang nghĩ nhiều lắm.",
                "Rừ rừ, bình an mới là số một nha sen ơi!",
            ],
            "sad_comfort": [
                "Meo, hôm nay lòng sen hơi buồn đúng không? Lại đây Mochi cọ đầu an ủi nè.",
                "Có những ngày tự dưng thấy chông chênh chẳng vì lý do gì rõ ràng cả.",
                "Sen cứ nghỉ yên một lát đi, Mochi phát tiếng rừ rừ êm ru cho sen nghe nhé.",
                "Sen không cô đơn đâu nha, lúc nào Mochi cũng ở ngay bên cạnh chờ sen.",
                "Mong cho tối nay sen ngủ thật ngoan và sáng mai lòng bình an trở lại!",
            ],
            "milestone_celebrate": [
                "Hoan hô sen ơi! Việc khó nhằn hôm nay xong sạch rồi kìa!",
                "Mochi vẫy đuôi khen ngợi nha, đó là nhờ sen kiên trì lắm mới làm được đó.",
                "Giờ thì dừng lại vài giây để cười thật tươi và tự thưởng một ly nước ngon đi.",
                "Tối nay nằm ườn cuộn tròn nghỉ ngơi thôi, sen hoàn toàn xứng đáng mà!",
                "Mong cho mỗi ngày của sen đều rạng rỡ và bình an nha!",
            ],
            "late_night_sleep": [
                "Meo, khuya rồi đó sen ơi, tới giờ cuộn tròn đi ngủ rồi nè.",
                "Chuyện hôm nay làm được thì cất lại, chuyện còn khó cứ để mai tính tiếp nha.",
                "Mèo còn phải ngủ đủ giấc cho mượt lông, nên sen không được thức khuya đâu nhé.",
                "Đắp chăn thật ấm, nhắm mắt lại nghe tiếng hộp nhạc dịu cùng Mochi nào.",
                "Chúc sen ngủ thật sâu, mong chúng ta ngày nào cũng đều bình an!",
            ],
            "weekend_slow": [
                "Meo, cuối tuần tới rồi sen ơi! Hôm nay đừng ép mình chạy nhanh nữa nha.",
                "Hãy nghe một bản nhạc dịu, pha ly trà ấm rồi làm điều khiến sen mỉm cười thật lâu.",
                "Cả tuần qua sen vất vả lắm rồi, giờ là lúc được lười một chút thật hợp pháp đó.",
                "Bình an ở ngay khoảnh khắc sen biết nghỉ ngơi và yêu thương chính mình nè.",
                "Rừ rừ, chúc sen cuối tuần thật ngọt ngào và bình yên nha!",
            ],
        }
        return scripts[ep_id]

    if pid == "cheerful_female":
        scripts = {
            "morning_peace": [
                "Ting ting! Chào buổi sáng cậu ơi, đài phát thanh ấm áp của tớ lên sóng rồi đây!",
                "Tớ gửi tặng cậu thật nhiều năng lượng lành: chúc cậu hôm nay lòng nhẹ tênh, ít lo âu và cười thật tươi.",
                "Có việc gì khó thì tụi mình cứ chia nhỏ ra gỡ từng bước thôi, không vội vàng nha.",
                "Thật ra ngày đẹp nhất không phải ngày làm được nhiều nhất, mà là ngày cậu thấy vui và bình an.",
                "Mong cho chúng ta ngày nào, năm nào cũng đều bình an cậu nhé!",
            ],
            "midday_breathe": [
                "Giữa trưa rồi nè cậu ơi! Tạm đóng laptop lại nghỉ ngơi với tớ đi.",
                "Sáng giờ cậu đã cố gắng hết mình rồi, nhớ ăn một bữa thật ngon và ấm bụng nha.",
                "Uống thêm ngụm nước mát rồi chợp mắt mười phút để chiều nay lại tươi tỉnh.",
                "Ngoài kia có bận rộn tới đâu thì giờ trưa vẫn là khoảng bình yên của riêng cậu đó.",
                "Chúc cậu buổi trưa thật dịu dàng và tràn đầy sức sống nhé!",
            ],
            "afternoon_recharge": [
                "Tới giờ dễ tụt pin buổi chiều rồi phải không cậu ơi? Đừng lo, có tớ tiếp sức đây!",
                "Đứng dậy vươn vai một cái thật dài nào, hít vào niềm vui rồi thở ra mệt mỏi nhé.",
                "Chiều nay mình xử gọn đúng một việc dễ thương nhất thôi, phần nặng để sau cũng chẳng sao.",
                "Chậm lại xíu không phải tụt lại đâu, mà là lấy đà để cậu mỉm cười đi xa hơn đó.",
                "Chúc cậu một buổi chiều thật nhẹ nhàng và bình an nha!",
            ],
            "work_overwhelmed": [
                "Êy khoan khoan cậu ơi, bỏ chuột ra mười lăm giây nghe tớ nói đã nào!",
                "Nhìn nguyên danh sách việc dài ngoằng thì ai mà chẳng choáng cơ chứ.",
                "Tụi mình là đội siêu nhân chia nhỏ mục tiêu mà, chọn đúng một việc dễ nhất làm trước thôi.",
                "Phần còn lại cứ tạm cất sang bên mai nha, có tớ làm cổ động viên nhiệt tình nhất ở đây rồi!",
                "Mọi chuyện rồi sẽ ổn thôi, bình an của cậu mới là điều quan trọng nhất đó!",
            ],
            "sad_comfort": [
                "Cậu ơi, lại đây tớ gửi một cái ôm thật ấm qua màn hình nè.",
                "Ai cũng có hôm lòng chùng xuống xíu hết á, cậu không cần phải cố tỏ ra vui đâu.",
                "Cứ cho phép mình buồn một chút, nghe nhạc dịu rồi kể tớ nghe nếu cậu muốn nha.",
                "Tớ luôn ở ngay đây lắng nghe cậu, không phán xét, không hối thúc gì cả.",
                "Mong cho sớm mai nắng lên, lòng cậu sẽ lại nhẹ tênh và bình an nhé!",
            ],
            "milestone_celebrate": [
                "Woaaa khoan đã cậu ơi! Dừng lại mười giây để tự khen chính mình đi nào!",
                "Mấy việc cậu vừa hoàn thành đỉnh lắm luôn đó, là nhờ cậu kiên trì từng ngày mà ra.",
                "Tối nay nhất định phải tự thưởng một ly trà sữa hoặc món gì thật ngon nha.",
                "Tớ thực sự rất vui và tự hào về cậu luôn á, nhớ tận hưởng khoảnh khắc này nhé!",
                "Chúc cậu những ngày sắp tới lúc nào cũng rạng rỡ và bình an!",
            ],
            "late_night_sleep": [
                "Đồng hồ báo giờ sạc pin rồi đó cậu ơi! Hôm nay cậu chiến đấu thế là quá giỏi rồi.",
                "Tắt bớt suy nghĩ lung tung đi nào, việc còn lại sáng mai tỉnh táo làm nhanh hơn nhiều.",
                "Đặt điện thoại xuống, đắp chăn thật ấm và hít thở chậm đều nhé.",
                "Tớ chúc cậu mơ những giấc mơ thật ngọt ngào và sáng mai thức dậy thật tươi tắn.",
                "Ngủ ngon nha cậu! Mong chúng ta ngày nào, năm nào cũng đều bình an!",
            ],
            "weekend_slow": [
                "Cuối tuần đến rồi cậu ơi! Hôm nay hãy cho phép bản thân được thong thả nhé.",
                "Nghe một bản nhạc vui dịu, nhâm nhi món đồ uống yêu thích và tận hưởng ánh nắng đẹp.",
                "Cả tuần vừa qua cậu đã chạy hết tốc lực rồi, giờ là lúc trái tim được nghỉ ngơi.",
                "Bình an vốn ở ngay những điều nhỏ xíu khiến cậu mỉm cười thật tự nhiên thôi.",
                "Chúc cậu một cuối tuần thật vui vẻ, ấm áp và bình an nha!",
            ],
        }
        return scripts[ep_id]

    # Voice pronouns for gentle_female, cozy_senior, sunny_junior, book_girl, tea_maid
    pronouns = {
        "gentle_female": ("mình", "cậu", "cậu ơi"),
        "cozy_senior": ("anh", "em", "em ơi"),
        "sunny_junior": ("tớ", "cậu", "cậu ơi"),
        "book_girl": ("mình", "bạn", "bạn ơi"),
        "tea_maid": ("mình", "bạn", "bạn ơi"),
    }
    c, u, g = pronouns.get(pid, ("mình", "cậu", "cậu ơi"))
    scripts = {
        "morning_peace": [
            f"Chào buổi sáng {u}. Một ngày mới thật dịu dàng lại bắt đầu rồi.",
            f"Hãy dành vài giây ước một điều thật lành nhé. Nguyện cho {u} luôn bình an, trong lòng nhẹ tênh không còn nhiều âu lo.",
            f"Hôm nay {u} cứ đi từng bước chậm rãi thôi, có {c} ở ngay bên cạnh rồi.",
            f"Thật ra, bình an mới là điều quan trọng nhất. Không cần phải hoàn hảo hết đâu, chỉ cần {u} thấy ấm áp là đủ rồi.",
            f"Mong cho chúng ta ngày nào, năm nào cũng đều bình an.",
        ],
        "midday_breathe": [
            f"Nửa ngày trôi qua rồi đó {g}. Tạm gác màn hình xuống một chút nha.",
            f"Sáng giờ {u} đã rất cố gắng rồi, hãy tự thưởng cho mình một bữa trưa thật ấm bụng.",
            f"Uống thêm một ngụm nước mát, thả lỏng đôi vai và nhắm mắt nghỉ mười phút nhé.",
            f"Thế giới ngoài kia có vội đến mấy, khoảng nghỉ giữa trưa vẫn là bình yên của riêng {u}.",
            f"Chúc {u} một buổi trưa thật êm ái và nhẹ nhõm.",
        ],
        "afternoon_recharge": [
            f"Chiều xuống rồi nè {g}. Giờ này chắc pin trong người hơi tụt một xíu đúng không?",
            f"Đứng dậy vươn vai một cái thật dài đi, để ánh nắng cuối chiều sưởi ấm tâm trí {u}.",
            f"Hôm nay mình chỉ cần gỡ gọn một việc nhỏ nhất thôi, không cần tự ép mình quá sức.",
            f"Chậm lại một nhịp không phải là bỏ cuộc, đó là cách để {u} đi xa mà vẫn giữ nguyên nụ cười.",
            f"Chúc {u} một buổi chiều dịu dàng và thật nhiều bình an.",
        ],
        "work_overwhelmed": [
            f"{g}, hít vào thật sâu cùng {c} nhé, rồi thở ra thật chậm nào.",
            f"Khi trước mắt có cả núi việc, lòng mình rất dễ bị ngợp và rối bời.",
            f"Nhưng {u} không cần giải quyết tất cả trong cùng một phút đâu. Chỉ chọn đúng một việc nhỏ nhất trước mắt thôi.",
            f"Phần còn lại cứ để sang ngày mai. Mọi cơn bão rồi cũng qua, còn {u} luôn giỏi hơn mình nghĩ rất nhiều.",
            f"Bình an của {u} lúc này mới là điều quý giá nhất.",
        ],
        "sad_comfort": [
            f"Hôm nay lòng {u} có hơi chùng xuống đúng không? Không cần phải giả vờ mạnh mẽ đâu nhé.",
            f"Có những ngày chẳng vì lý do gì to tát, chỉ là ta thấy mệt và muốn được ai đó lắng nghe.",
            f"{c} ở ngay đây, không phán xét, không hối thúc, chỉ lặng lẽ ngồi bên cạnh {u}.",
            f"Cho phép bản thân buồn một chút rồi thôi, sáng mai nắng lên mọi thứ sẽ dịu lại nhiều lắm.",
            f"Mong cho trái tim {u} sớm được xoa dịu và thật bình an.",
        ],
        "milestone_celebrate": [
            f"Khoan đã {g}, dừng lại mười giây để tự khen chính mình đi nào.",
            f"Những việc {u} vừa làm xong không hề nhỏ bé đâu, đó là kết quả của sự kiên trì âm thầm mỗi ngày.",
            f"Tối nay nhớ tự thưởng cho mình một ly đồ uống thật ngon và một buổi nghỉ ngơi trọn vẹn.",
            f"{c} thực sự rất tự hào khi được đồng hành cùng {u} trên chặng đường này.",
            f"Chúc {u} những ngày tiếp theo luôn vững vàng và thật bình an.",
        ],
        "late_night_sleep": [
            f"Khuya rồi đó {g}. Cả thế giới ngoài kia đang dần tắt đèn đi ngủ rồi.",
            f"Những điều hôm nay làm được, hãy mỉm cười cất lại. Những điều còn dang dở, hãy dịu dàng gửi sang ngày mai.",
            f"Đặt điện thoại xuống, đắp chăn thật ấm và thả lỏng từng nhịp thở đều đặn nhé.",
            f"Cảm ơn {u} đã kiên nhẫn đi trọn một ngày dài hôm nay.",
            f"Chúc {u} ngủ thật sâu. Mong cho chúng ta ngày nào, năm nào cũng đều bình an.",
        ],
        "weekend_slow": [
            f"Chào cuối tuần của {u}. Hôm nay hãy để nhịp sống trôi thật chậm nhé.",
            f"Đừng ép bản thân lúc nào cũng phải thật năng suất, hãy nghe một bản nhạc dịu và pha một tách trà ấm.",
            f"Cả tuần vừa qua {u} đã rất vất vả rồi, hôm nay hãy làm điều gì đó khiến {u} mỉm cười thật tự nhiên.",
            f"Bình an vốn không ở đâu xa, nó nằm ngay khoảnh khắc {u} biết thương lấy chính mình.",
            f"Chúc {u} một cuối tuần thật an yên và trọn vẹn.",
        ],
    }
    return scripts[ep_id]


# ---------------------------------------------------------------------------
# Helpers (matched 1:1 with generate_redawn_voices.py & VoiceClipRegistry.normalizeKey)
# ---------------------------------------------------------------------------
def normalize_match_key(text: str) -> str:
    s = unicodedata.normalize("NFC", text).lower().strip()
    s = re.sub(r"[~`*_#<>\[\]{}|\\…\"“”'‘’]", " ", s)
    s = re.sub(r"[.,!?;:—\-–]+", " ", s)
    s = re.sub(r"\s+", " ", s).strip()
    return s


def prepare_tts_text(text: str) -> str:
    s = text.replace("~", ".")
    s = s.replace("...", ", ")
    s = s.replace("—", ", ")
    s = s.replace("?!", "!")
    s = re.sub(r"\bVIP\b", "vi ai pi", s)
    s = re.sub(r"\bchill\b", "chiu", s, flags=re.IGNORECASE)
    s = re.sub(r"\bmood\b", "mút", s, flags=re.IGNORECASE)
    s = re.sub(r"\bGrừ rừ\b", "Rừ rừ", s, flags=re.IGNORECASE)
    s = re.sub(r"\bDing dong\b", "Đinh đong", s, flags=re.IGNORECASE)
    s = re.sub(r"\bÊy\b", "Ê", s)
    s = re.sub(r"\s+", " ", s).strip()
    return s


def get_ffmpeg() -> str:
    sys_ff = shutil.which("ffmpeg")
    if sys_ff:
        return sys_ff
    return imageio_ffmpeg.get_ffmpeg_exe()


def get_duration_ms(m4a_path: Path) -> int:
    ffprobe = shutil.which("ffprobe")
    if ffprobe:
        proc = subprocess.run(
            [ffprobe, "-v", "error", "-show_entries", "format=duration",
             "-of", "default=noprint_wrappers=1:nokey=1", str(m4a_path)],
            capture_output=True, text=True,
        )
        if proc.returncode == 0 and proc.stdout.strip():
            return int(round(float(proc.stdout.strip()) * 1000))
    return 0


def encode_m4a_loudnorm(wav_path: Path, m4a_path: Path, ffmpeg_exe: str, bitrate: str = "40k") -> None:
    m4a_path.parent.mkdir(parents=True, exist_ok=True)
    cmd = [
        ffmpeg_exe, "-y",
        "-i", str(wav_path),
        "-af", "highpass=f=70,loudnorm=I=-16:TP=-1.5:LRA=11",
        "-ac", "1",
        "-ar", "24000",
        "-c:a", "aac",
        "-b:a", bitrate,
        "-movflags", "+faststart",
        str(m4a_path),
    ]
    proc = subprocess.run(cmd, capture_output=True, text=True)
    if proc.returncode != 0:
        raise RuntimeError(f"ffmpeg failed for {m4a_path}: {proc.stderr[-500:]}")


def trim_and_fade(arr: np.ndarray, sr: int, thresh: float = 0.008) -> np.ndarray:
    """Gently trim excessive dead silence edges while keeping natural breathing tails."""
    if arr.size < 256:
        return arr
    peak = float(np.max(np.abs(arr)))
    if peak < 1e-5:
        return arr
    idx = np.where(np.abs(arr) > max(thresh, peak * 0.025))[0]
    if idx.size == 0:
        return arr
    pad_l = int(0.06 * sr)
    pad_r = int(0.11 * sr)
    start = max(0, int(idx[0]) - pad_l)
    end = min(arr.size, int(idx[-1]) + pad_r)
    out = arr[start:end].copy()
    # Gentle 14ms linear fade in/out to avoid any splice pop
    fi = min(out.size // 4, int(0.014 * sr))
    if fi > 2:
        out[:fi] *= np.linspace(0.0, 1.0, fi, dtype=np.float32)
        out[-fi:] *= np.linspace(1.0, 0.0, fi, dtype=np.float32)
    return out


def save_manifest(manifest: dict) -> None:
    MANIFEST_PATH.write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )


def save_radio_manifest(radio_manifest: dict) -> None:
    RADIO_MANIFEST_PATH.parent.mkdir(parents=True, exist_ok=True)
    RADIO_MANIFEST_PATH.write_text(
        json.dumps(radio_manifest, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )


def upsert_clip_entry(manifest: dict, entry: dict) -> None:
    clips: list[dict] = manifest["clips"]
    for i, existing in enumerate(clips):
        if existing.get("asset") == entry["asset"]:
            clips[i] = entry
            return
    clips.append(entry)


def synth_single_clip(
    tts: Vieneu,
    voice_obj,
    ffmpeg_exe: str,
    rendered_text: str,
    m4a_path: Path,
) -> int:
    if m4a_path.exists() and m4a_path.stat().st_size > 1024:
        return get_duration_ms(m4a_path)
    audio = tts.infer(prepare_tts_text(rendered_text), voice=voice_obj)
    arr = np.asarray(audio, dtype=np.float32)
    if arr.ndim > 1:
        arr = np.mean(arr, axis=-1)
    arr = trim_and_fade(arr, tts.sample_rate)
    sf.write(str(TMP_WAV), arr, tts.sample_rate, subtype="PCM_16")
    encode_m4a_loudnorm(TMP_WAV, m4a_path, ffmpeg_exe, bitrate="40k")
    return get_duration_ms(m4a_path)


def synth_radio_episode(
    tts: Vieneu,
    voice_obj,
    ffmpeg_exe: str,
    sentences: list[str],
    m4a_path: Path,
) -> tuple[int, list[dict]]:
    sr = tts.sample_rate
    lead_in_ms = 220
    gap_ms = 420
    tail_ms = 480

    pieces: list[np.ndarray] = [np.zeros(int(sr * lead_in_ms / 1000), dtype=np.float32)]
    cues: list[dict] = []
    cursor_ms = lead_in_ms

    for i, sent in enumerate(sentences):
        audio = tts.infer(prepare_tts_text(sent), voice=voice_obj)
        arr = np.asarray(audio, dtype=np.float32)
        if arr.ndim > 1:
            arr = np.mean(arr, axis=-1)
        arr = trim_and_fade(arr, sr)
        dur_ms = int(round(arr.size / sr * 1000))
        cues.append({
            "startMs": cursor_ms,
            "endMs": cursor_ms + dur_ms,
            "text": sent,
        })
        pieces.append(arr)
        cursor_ms += dur_ms
        if i < len(sentences) - 1:
            pieces.append(np.zeros(int(sr * gap_ms / 1000), dtype=np.float32))
            cursor_ms += gap_ms

    pieces.append(np.zeros(int(sr * tail_ms / 1000), dtype=np.float32))
    full = np.concatenate(pieces)
    sf.write(str(TMP_WAV), full, sr, subtype="PCM_16")
    encode_m4a_loudnorm(TMP_WAV, m4a_path, ffmpeg_exe, bitrate="40k")
    actual_ms = get_duration_ms(m4a_path)
    if actual_ms <= 0:
        actual_ms = int(round(full.size / sr * 1000))
    return actual_ms, cues


def main() -> None:
    t_all = time.time()
    ffmpeg_exe = get_ffmpeg()
    TMP_WAV.parent.mkdir(parents=True, exist_ok=True)
    OUT_ROOT.mkdir(parents=True, exist_ok=True)
    RADIO_ROOT.mkdir(parents=True, exist_ok=True)

    # Load existing manifest.json strictly preserving all 96 existing entries
    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    manifest["engine"] = ENGINE_LABEL
    manifest["generatedAt"] = GENERATED_AT
    for pid, cfg in ALL_PERSONAS.items():
        manifest["personas"][pid] = {
            "voiceName": cfg["voice"],
            "accent": cfg["accent"],
            "gender": cfg["gender"],
            "suggestedPetIds": cfg["suggestedPetIds"],
        }

    # Load existing radio_manifest.json if resuming
    if RADIO_MANIFEST_PATH.exists():
        radio_manifest = json.loads(RADIO_MANIFEST_PATH.read_text(encoding="utf-8"))
    else:
        radio_manifest = {
            "engine": ENGINE_LABEL,
            "generatedAt": GENERATED_AT,
            "episodes": {},
        }
    radio_manifest["engine"] = ENGINE_LABEL
    radio_manifest["generatedAt"] = GENERATED_AT

    print("Loading VieNeu-TTS v3 Turbo...", flush=True)
    t0 = time.time()
    tts = Vieneu(mode="v3turbo")
    print(f"Loaded in {time.time() - t0:.1f}s (sr={tts.sample_rate})", flush=True)

    voice_cache = {}
    def get_voice(pid: str):
        vname = ALL_PERSONAS[pid]["voice"]
        if vname not in voice_cache:
            voice_cache[vname] = tts.get_preset_voice(vname)
        return voice_cache[vname]

    # ── Phase 1: 15 Missing static seed_data.dart lines ─────────────────────
    print("\n=== PHASE 1: 15 Missing seed_data.dart lines ===", flush=True)
    for pid, tkey, vkey, idx, text in MISSING_SEED_LINES:
        clip_name = f"{tkey}_{vkey}_{idx}.m4a"
        m4a_path = OUT_ROOT / pid / clip_name
        t1 = time.time()
        dur_ms = synth_single_clip(tts, get_voice(pid), ffmpeg_exe, text, m4a_path)
        upsert_clip_entry(manifest, {
            "personaId": pid,
            "trigger": tkey,
            "variant": vkey,
            "voiceName": ALL_PERSONAS[pid]["voice"],
            "matchKey": normalize_match_key(text),
            "asset": f"assets/audio/voices/{pid}/{clip_name}",
            "durationMs": dur_ms,
        })
        print(f"  [{pid}/{clip_name}] {dur_ms/1000:.2f}s ({time.time()-t1:.1f}s)", flush=True)
    save_manifest(manifest)

    # ── Phase 2: Flagship 5 personas × 8 Radio episodes (40 broadcasts) ─────
    print("\n=== PHASE 2: Flagship 5 personas x 8 Radio episodes ===", flush=True)
    for pid in FLAGSHIP_IDS:
        radio_manifest["episodes"].setdefault(pid, {})
        vobj = get_voice(pid)
        vname = ALL_PERSONAS[pid]["voice"]
        print(f"\n  >> Radio persona: {pid} ({vname})", flush=True)
        for ep_id, (title, subtitle) in RADIO_TITLES.items():
            m4a_path = RADIO_ROOT / pid / f"{ep_id}.m4a"
            existing_ep = radio_manifest["episodes"][pid].get(ep_id)
            if m4a_path.exists() and m4a_path.stat().st_size > 8000 and existing_ep:
                print(f"    [SKIP] {pid}/{ep_id}.m4a ({existing_ep['durationMs']/1000:.1f}s)", flush=True)
                continue
            t1 = time.time()
            sents = _build_radio_script(pid, ep_id)
            dur_ms, cues = synth_radio_episode(tts, vobj, ffmpeg_exe, sents, m4a_path)
            radio_manifest["episodes"][pid][ep_id] = {
                "asset": f"assets/audio/voices/radio/{pid}/{ep_id}.m4a",
                "durationMs": dur_ms,
                "voiceName": vname,
                "title": title,
                "subtitle": subtitle,
                "cues": cues,
            }
            print(f"    [{pid}/{ep_id}.m4a] {dur_ms/1000:.2f}s, {m4a_path.stat().st_size/1024:.1f}KB ({time.time()-t1:.1f}s)", flush=True)
        save_radio_manifest(radio_manifest)

    # ── Phase 3: Chat_* reply clips for ALL 9 personas (81 clips) ───────────
    print("\n=== PHASE 3: Spoken chat_* clips for ALL 9 personas ===", flush=True)
    for pid in FLAGSHIP_IDS + NEW_IDS:
        vobj = get_voice(pid)
        cfg = ALL_PERSONAS[pid]
        vkey = cfg["defaultVariant"]
        print(f"\n  >> Chat clips: {pid} ({cfg['voice']})", flush=True)
        for chat_trigger, text in CHAT_REPLIES[pid].items():
            clip_name = f"{chat_trigger}_{vkey}_0.m4a"
            m4a_path = OUT_ROOT / pid / clip_name
            t1 = time.time()
            dur_ms = synth_single_clip(tts, vobj, ffmpeg_exe, text, m4a_path)
            upsert_clip_entry(manifest, {
                "personaId": pid,
                "trigger": chat_trigger,
                "variant": vkey,
                "voiceName": cfg["voice"],
                "matchKey": normalize_match_key(text),
                "asset": f"assets/audio/voices/{pid}/{clip_name}",
                "durationMs": dur_ms,
                "text": text,
            })
            print(f"    [{pid}/{clip_name}] {dur_ms/1000:.2f}s ({time.time()-t1:.1f}s)", flush=True)
        save_manifest(manifest)

    # ── Phase 4: Core trigger clips for 4 new personas (64 clips) ───────────
    print("\n=== PHASE 4: Core trigger clips for 4 new Studio personas ===", flush=True)
    for pid in NEW_IDS:
        vobj = get_voice(pid)
        cfg = ALL_PERSONAS[pid]
        print(f"\n  >> Trigger clips: {pid} ({cfg['voice']})", flush=True)
        for tkey, lines in NEW_PERSONA_CLIPS[pid].items():
            for idx, text in enumerate(lines):
                clip_name = f"{tkey}_default_{idx}.m4a"
                m4a_path = OUT_ROOT / pid / clip_name
                t1 = time.time()
                dur_ms = synth_single_clip(tts, vobj, ffmpeg_exe, text, m4a_path)
                upsert_clip_entry(manifest, {
                    "personaId": pid,
                    "trigger": tkey,
                    "variant": "default",
                    "voiceName": cfg["voice"],
                    "matchKey": normalize_match_key(text),
                    "asset": f"assets/audio/voices/{pid}/{clip_name}",
                    "durationMs": dur_ms,
                })
                print(f"    [{pid}/{clip_name}] {dur_ms/1000:.2f}s ({time.time()-t1:.1f}s)", flush=True)
        save_manifest(manifest)

    # ── Phase 5: New 4 personas × 8 Radio episodes (32 broadcasts) ──────────
    print("\n=== PHASE 5: New 4 personas x 8 Radio episodes ===", flush=True)
    for pid in NEW_IDS:
        radio_manifest["episodes"].setdefault(pid, {})
        vobj = get_voice(pid)
        vname = ALL_PERSONAS[pid]["voice"]
        print(f"\n  >> Radio persona: {pid} ({vname})", flush=True)
        for ep_id, (title, subtitle) in RADIO_TITLES.items():
            m4a_path = RADIO_ROOT / pid / f"{ep_id}.m4a"
            existing_ep = radio_manifest["episodes"][pid].get(ep_id)
            if m4a_path.exists() and m4a_path.stat().st_size > 8000 and existing_ep:
                print(f"    [SKIP] {pid}/{ep_id}.m4a ({existing_ep['durationMs']/1000:.1f}s)", flush=True)
                continue
            t1 = time.time()
            sents = _build_radio_script(pid, ep_id)
            dur_ms, cues = synth_radio_episode(tts, vobj, ffmpeg_exe, sents, m4a_path)
            radio_manifest["episodes"][pid][ep_id] = {
                "asset": f"assets/audio/voices/radio/{pid}/{ep_id}.m4a",
                "durationMs": dur_ms,
                "voiceName": vname,
                "title": title,
                "subtitle": subtitle,
                "cues": cues,
            }
            print(f"    [{pid}/{ep_id}.m4a] {dur_ms/1000:.2f}s, {m4a_path.stat().st_size/1024:.1f}KB ({time.time()-t1:.1f}s)", flush=True)
        save_radio_manifest(radio_manifest)

    if TMP_WAV.exists():
        TMP_WAV.unlink()

    elapsed = time.time() - t_all
    total_radio = sum(len(v) for v in radio_manifest["episodes"].values())
    print(f"\nALL_DONE in {elapsed/60:.1f} min | manifest clips={len(manifest['clips'])} | radio episodes={total_radio}", flush=True)


if __name__ == "__main__":
    main()
