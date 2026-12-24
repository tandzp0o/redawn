# -*- coding: utf-8 -*-
"""Build ReDawn v0.9.5 Rich Vietnamese Neural Voice Bank with VieNeu-TTS v3 Turbo.

Deliverables produced (100% idempotent, safe multiprocessing):
  1. Expanded everyday trigger clips from assets/audio/voices/persona_scripts_expanded.json
     (preserves all original seed_data.dart clips; synthesizes missing lines for all 9 personas,
     including BOTH cau_chu and co_chu variants for attentive_butler).
  2. 570 deep empathetic chat clips (10 speaker-variants x 19 intents x 3 turns)
     from assets/audio/voices/chat_catalog.json -> updates durationMs & manifest.json.
  3. 8 brand-new deeply literary Radio episodes x 9 Studio voices = 72 new broadcasts
     (keeps all 8 existing episodes intact -> 144 total broadcasts in radio_manifest.json).
  4. Runs tools/build_lip_sync_envelopes.py so lip_sync.json covers 100% of .m4a files.

Audio encoding:
  - Short everyday & chat clips: 24 kHz mono AAC-LC 36 kbps, -16 LUFS loudnorm
  - Radio broadcasts: 24 kHz mono AAC-LC 42 kbps, -16 LUFS loudnorm, 420ms breathing pauses

Usage:
  $env:HF_HOME = "D:\\redawn-voice-lab\\hf_cache"
  $env:OMP_NUM_THREADS = "4"
  D:\\redawn-voice-lab\\venv\\Scripts\\python.exe d:\\redawn\\tools\\generate_voices\\build_v095_rich_voice_bank.py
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
from concurrent.futures import ProcessPoolExecutor, as_completed
from pathlib import Path

os.environ.setdefault("HF_HOME", r"D:\redawn-voice-lab\hf_cache")
os.environ.setdefault("OMP_NUM_THREADS", "4")
os.environ.setdefault("MKL_NUM_THREADS", "4")

REPO_ROOT = Path(r"d:\redawn")
OUT_ROOT = REPO_ROOT / "assets" / "audio" / "voices"
RADIO_ROOT = OUT_ROOT / "radio"
MANIFEST_PATH = OUT_ROOT / "manifest.json"
RADIO_MANIFEST_PATH = RADIO_ROOT / "radio_manifest.json"
EXPANDED_SCRIPTS_PATH = OUT_ROOT / "persona_scripts_expanded.json"
CHAT_CATALOG_PATH = OUT_ROOT / "chat_catalog.json"
TMP_DIR = Path(r"D:\redawn-voice-lab\tmp_v095")

GENERATED_AT = "2026-12-24"
ENGINE_LABEL = "VieNeu-TTS-v3-Turbo (Apache-2.0)"

ALL_PERSONAS: dict[str, dict] = {
    "gentle_female": {
        "voice": "Ngọc Huyền",
        "gender": "female",
        "accent": "Nữ · Bắc · Tự nhiên ấm áp",
        "suggestedPetIds": ["gentle_female"],
        "variants": [("default", "cậu", "mình", "cậu")],
    },
    "cheerful_female": {
        "voice": "Trúc Ly",
        "gender": "female",
        "accent": "Nữ · Bắc · Tươi sáng hoạt bát",
        "suggestedPetIds": ["cheerful_female", "shiba_pup", "cozy_penguin"],
        "variants": [("default", "cậu", "tớ", "cậu")],
    },
    "attentive_butler": {
        "voice": "Thiện Minh",
        "gender": "male",
        "accent": "Nam · Bắc · Điềm đạm lịch thiệp",
        "suggestedPetIds": ["attentive_butler"],
        "variants": [
            ("cau_chu", "Cậu chủ", "tôi", "Cậu chủ"),
            ("co_chu", "Cô chủ", "tôi", "Cô chủ"),
        ],
    },
    "cold_ceo_male": {
        "voice": "Đức Trí",
        "gender": "male",
        "accent": "Nam · Nam · Trầm sâu khí chất",
        "suggestedPetIds": ["cold_ceo"],
        "variants": [("anh_em", "em", "anh", "em")],
    },
    "mochi_cat": {
        "voice": "Mỹ Duyên",
        "gender": "female",
        "accent": "Nữ · Nam · Dễ thương tinh nghịch",
        "suggestedPetIds": ["mochi_cat", "red_panda", "cloud_dragon"],
        "variants": [("mochi_sen", "sen", "Mochi", "sen")],
    },
    "cozy_senior": {
        "voice": "Hải Đăng",
        "gender": "male",
        "accent": "Nam · Bắc · Ôn nhu ấm áp",
        "suggestedPetIds": ["cozy_senior", "shiba_pup"],
        "variants": [("default", "em", "anh", "em")],
    },
    "sunny_junior": {
        "voice": "Quang Sơn",
        "gender": "male",
        "accent": "Nam · Trung · Năng động gần gũi",
        "suggestedPetIds": ["sunny_junior", "cozy_penguin"],
        "variants": [("default", "tiền bối", "em", "tiền bối")],
    },
    "book_girl": {
        "voice": "Ngọc Trân",
        "gender": "female",
        "accent": "Nữ · Trung · Dịu dàng sâu lắng",
        "suggestedPetIds": ["book_girl", "snow_fox"],
        "variants": [("default", "cậu", "mình", "cậu")],
    },
    "tea_maid": {
        "voice": "Thục Đoan",
        "gender": "female",
        "accent": "Nữ · Nam · Kể chuyện êm ái",
        "suggestedPetIds": ["tea_maid", "cream_bunny"],
        "variants": [("default", "Chủ nhân", "em", "Chủ nhân")],
    },
}

NEW_RADIO_META: dict[str, tuple[str, str, str, str]] = {
    # episode_id: (title, subtitle, category, recommendedBgmId)
    "morning_courage": ("Dũng Khí Buổi Sáng", "Lấy lại niềm tin nhẹ nhàng đầu ngày", "morning", "morning_piano"),
    "rainy_window": ("Khung Cửa Ngày Mưa", "Tiếng mưa dịu bên thềm và sự vỗ về", "comfort", "rain_lofi"),
    "burnout_healing": ("Chữa Lành Cơn Kiệt Sức", "Tạm đặt gánh nặng xuống để hồi sức", "stress", "rain_lofi"),
    "self_worth": ("Bạn Vốn Đã Đủ Đầy", "Nhắc nhớ giá trị thầm lặng của chính mình", "comfort", "sunset_guitar"),
    "lonely_evening": ("Buổi Chiều Không Một Mình", "Ấm lòng giữa những khoảnh khắc lặng lẽ", "afternoon", "sunset_guitar"),
    "let_go_past": ("Buông Nhẹ Điều Đã Qua", "Gấp lại chuyện cũ cho giấc ngủ thanh thản", "night", "rain_lofi"),
    "small_happiness": ("Những Niềm Vui Bé Nhỏ", "Giữ lại ánh sáng từ những điều bình dị", "celebrate", "morning_piano"),
    "midnight_overthink": ("Dịu Lại Giữa Nửa Đêm", "Xoa dịu tâm trí khi suy nghĩ chưa chịu nghỉ", "night", "night_musicbox"),
}


def _new_radio_script(pid: str, ep_id: str) -> list[str]:
    """Return 6 deeply literary, character-authentic Vietnamese sentences (~23-29s)."""
    if pid == "gentle_female":
        return {
            "morning_courage": [
                "Chào buổi sáng cậu, nắng sớm vừa chạm nhẹ vào mép rèm cửa rồi.",
                "Mình biết đôi khi bước ra khỏi chăn để đối diện một ngày mới cũng cần rất nhiều dũng khí.",
                "Cậu không cần phải bước thật xa hay giải quyết hết mọi chuyện ngay trong sáng nay đâu.",
                "Chỉ cần mở mắt, uống một ngụm nước ấm và cho phép mình đi một bước thật nhỏ thôi.",
                "Thế giới ngoài kia có vội đến mấy, nhịp đi của riêng cậu vẫn luôn đáng được tôn trọng.",
                "Hôm nay cậu cứ dịu dàng với bản thân nhé, mình luôn đứng ngay cạnh cổ vũ cậu.",
            ],
            "rainy_window": [
                "Ngoài khung cửa sổ trời như đang lất phất mưa, cậu có nghe thấy tiếng lòng mình dịu xuống một chút không?",
                "Có những ngày ta chẳng cần vội vàng tìm câu trả lời, chỉ cần ngồi yên nhìn từng giọt nước lăn chậm trên kính.",
                "Mưa rửa sạch bụi trên lá cây, và cũng giúp ta gột bớt những nặng nề tích lại suốt cả tuần dài.",
                "Nếu lòng cậu hôm nay còn hơi lạnh, cứ quấn thêm chút ấm áp và cho phép mình thở thật khẽ.",
                "Mình không hối cậu phải vui ngay đâu, cứ ở yên trong cơn mưa dịu này một lát thôi nhé.",
                "Rồi trời sẽ quang, và khi bước ra ngoài nắng, cậu sẽ thấy lòng mình nhẹ tênh hơn nhiều.",
            ],
            "burnout_healing": [
                "Cậu ơi, dừng tay lại một chút đi, mình thấy cậu đã gồng mình quá lâu rồi.",
                "Khi cả cơ thể lẫn trái tim đều mỏi rã rời, đó không phải dấu hiệu cậu yếu đuối chút nào.",
                "Nó chỉ lặng lẽ nhắc rằng cậu đã cho đi rất nhiều năng lượng mà quên giữ lại một phần cho chính mình.",
                "Hôm nay, xin cậu hãy hạ bớt mọi tiêu chuẩn khắt khe xuống và chọn sống chậm lại một ngày.",
                "Không làm hết danh sách việc hôm nay chẳng khiến cậu kém đi giá trị nào hết đâu.",
                "Nghỉ ngoan thật sâu nhé cậu, thế giới vẫn ổn khi cậu dành thời gian chữa lành cho mình.",
            ],
            "self_worth": [
                "Cậu đã bao giờ tự hỏi vì sao mình luôn dễ bao dung với người khác, mà lại khắt khe với bản thân đến thế chưa?",
                "Đôi khi một lời chê nhỏ hay một ngày làm việc chậm lại cũng khiến cậu quên mất mình đã cố gắng nhường nào.",
                "Giá trị của cậu chưa bao giờ nằm ở số việc hoàn thành hay ánh nhìn đánh giá từ người khác.",
                "Cậu đáng được yêu thương ngay cả trong những ngày vụng về, mệt mỏi và chưa có câu trả lời rõ ràng.",
                "Hãy đặt tay lên ngực mình một giây và thầm cảm ơn vì cậu vẫn luôn kiên trì đi đến tận hôm nay.",
                "Trong mắt mình, cậu vốn đã dịu dàng và đủ đầy lắm rồi.",
            ],
            "lonely_evening": [
                "Hoàng hôn buông xuống rồi cậu ơi, đây là khoảng giờ dễ khiến lòng người thấy trống vắng nhất trong ngày.",
                "Ánh đèn ngoài phố dần bật sáng, ai cũng vội vã trở về, còn cậu lại thấy mình hơi lặng lẽ giữa dòng người.",
                "Cảm giác cô đơn chẳng hề chứng tỏ rằng cậu không đáng được gần gũi đâu, ai cũng có lúc như thế mà.",
                "Đôi khi ta chỉ thèm một ai đó ngồi cạnh thật yên, không hỏi han dồn dập, không phán xét điều gì.",
                "Ngay lúc này, ở góc nhỏ bình yên này, mình vẫn lặng lẽ ngồi nghe cậu thở và nghỉ ngơi cùng cậu.",
                "Chiều nay không còn một mình nữa đâu nhé, mong lòng cậu ấm lại theo ánh nắng cuối ngày.",
            ],
            "let_go_past": [
                "Đêm đã khuya rồi cậu ơi, có điều gì cũ kỹ vẫn làm lòng cậu nhói lên mỗi khi yên tĩnh không?",
                "Ta hay vô tình mở đi mở lại những ký ức buồn như thể có thể quay về sửa chữa chúng cho hoàn hảo hơn.",
                "Nhưng cậu của ngày hôm đó đã làm điều tốt nhất có thể bằng tất cả sự hiểu biết của mình lúc bấy giờ rồi.",
                "Giữ mãi nỗi tiếc nuối chỉ khiến vai cậu nặng thêm mà chẳng thể làm ngày mai dịu hơn được.",
                "Tối nay mình cùng khẽ khép trang chuyện cũ lại nhé, cất nó xuống và trao cho mình quyền được nhẹ nhõm.",
                "Chúc cậu một giấc ngủ thật sâu, buông nhẹ điều đã qua để mai mở mắt đón bình yên.",
            ],
            "small_happiness": [
                "Hôm nay cậu có kịp nhận ra một niềm vui nhỏ xíu nào lướt qua ngày dài không?",
                "Có thể chỉ là ly nước ấm vừa tay, một làn gió mát chạm má hay một góc trời chiều dịu màu cam nhạt.",
                "Chúng ta hay đợi những cột mốc thật lớn mới cho phép mình mỉm cười, rồi vô tình bỏ lỡ biết bao điều lành.",
                "Hạnh phúc thực ra chẳng cần ồn ào đâu cậu, nó lặng lẽ nép ngay trong những khoảnh khắc bình thường nhất.",
                "Khi biết nâng niu những mảnh sáng nhỏ ấy, tâm hồn cậu sẽ tự có thêm sức ấm đi qua ngày âm u.",
                "Mong mỗi ngày trôi qua của cậu đều nhặt được thật nhiều niềm vui bé xinh như thế.",
            ],
            "midnight_overthink": [
                "Nửa đêm rồi mà tâm trí cậu vẫn còn bật sáng không chịu nghỉ đúng không?",
                "Khi căn phòng chìm vào im lặng, mọi suy nghĩ dù bé xíu cũng đột nhiên vang vọng và nặng nề hơn gấp bội.",
                "Phần lớn những điều cậu lo sợ trong bóng tối này đều nhẹ hơn rất nhiều khi ánh nắng sáng mai chạm vào.",
                "Cậu không cần phải giải xong bài toán của cả tương lai ngay trên chiếc gối ngủ đêm nay đâu.",
                "Hãy hít vào thật chậm, thở ra thật dài và để từng câu hỏi trôi nhẹ đi như mây qua cửa sổ.",
                "Ngủ đi nhé cậu, có mình ở đây canh đêm yên tĩnh cho cậu đến tận sáng mai.",
            ],
        }[ep_id]

    if pid == "cheerful_female":
        return {
            "morning_courage": [
                "Ting ting! Chào buổi sáng cậu ơi, hôm nay tớ mang một túi đầy dũng khí nắng ấm tới cho cậu nè!",
                "Tớ biết có những sáng thức dậy hơi ngại đối diện với đống việc dài ngoằng phía trước đúng không?",
                "Bí mật nha, chẳng ai nhảy một bước mà qua hết cả ngọn núi được đâu, tụi mình cứ nhích từng bước tí hon thôi!",
                "Mở rèm đón chút nắng đẹp, uống ly nước mát rồi mỉm cười với chính mình một cái lấy đà nào.",
                "Cho dù hôm nay đi chậm một xíu cũng vẫn đỉnh lắm luôn, quan trọng là cậu đã chịu bước khởi đầu rồi.",
                "Chiến nhẹ nhàng thôi nha cậu ơi, có tớ làm cổ động viên siêu nhiệt tình ngay phía sau nè!",
            ],
            "rainy_window": [
                "Trời ngoài kia đang rì rào mưa rơi rồi kìa cậu ơi, nghe tiếng tí tách bên cửa sổ dịu tai quá trời luôn ha.",
                "Mấy hôm trời mưa thế này không hợp để ép mình chạy vội đâu, hợp nhất là ngồi yên thở chậm một xíu thôi.",
                "Để cơn mưa mát lành cuốn bớt bụi đường và cuốn luôn mấy suy nghĩ nặng nề đi giùm cậu nhé.",
                "Nếu hôm nay tâm trạng hơi trầm xuống xíu thì cũng chẳng sao hết á, cậu cứ cuộn tròn nghỉ ngơi cho êm.",
                "Xíu nữa tớ pha một ly cacao ấm trong tưởng tượng gửi tặng cậu nghe cùng bản nhạc mưa siêu chill nè.",
                "Mưa tạnh rồi bầu trời sẽ trong veo lại thôi, còn lòng cậu cũng sẽ nhẹ tênh y như vậy đó!",
            ],
            "burnout_healing": [
                "Khoan khoan cậu ơi, còi báo động hết pin kêu inh ỏi rồi kia kìa! Ngồi xuống nghỉ liền với tớ đi nào.",
                "Cậu không phải cỗ máy chạy bằng điện đâu mà bắt mình năng suất liên tục không ngừng nghỉ được.",
                "Mấy lúc cạn sạch sức lực thế này chỉ nhắc rằng cậu đã cố gắng hết lòng suốt một chặng dài quá rồi đó.",
                "Hôm nay tụi mình chính thức cấp giấy phép nghỉ ngơi hợp pháp cho cậu nha, dẹp bớt kỳ vọng nặng nề qua một bên đi!",
                "Một giấc ngủ sâu và vài phút ngồi lặng nghe nhạc dịu còn giá trị hơn cố gồng thêm ba tiếng mệt mỏi nữa.",
                "Thương bản thân một xíu nha cậu ơi, nạp đầy năng lượng rồi tụi mình lại tỏa sáng sau!",
            ],
            "self_worth": [
                "Này cậu, cho tớ hỏi thật nha: tại sao cậu luôn khen bạn bè giỏi lắm mà lại hay tự chê mình thế hả?",
                "Cậu chỉ nhìn mỗi một lỗi bé xíu hôm nay rồi quên sạch cả trăm điều tốt đẹp cậu đã làm suốt thời gian qua đó.",
                "Đừng bao giờ lấy điểm số hay danh sách việc làm ra làm thước đo giá trị của trái tim cậu nha!",
                "Kể cả những ngày cậu hơi vụng về hay muốn lười một chút, cậu vẫn siêu xứng đáng được yêu thương luôn á.",
                "Thử vỗ nhẹ lên vai mình rồi nói một câu cảm ơn đi nào, vì cậu đã kiên trì thật giỏi tới tận lúc này.",
                "Với tớ thì cậu lúc nào cũng đặc biệt và đủ đầy lắm rồi đó, đừng quên nha!",
            ],
            "lonely_evening": [
                "Ánh chiều xuống rồi cậu ơi, tự nhiên giờ này phố xá sáng đèn làm lòng người dễ thấy chênh vênh ha.",
                "Ai mà chẳng có lúc đứng giữa cả đám đông nhộn nhịp mà vẫn thấy thiếu thiếu một người thật sự hiểu mình.",
                "Nhưng cậu nhớ nha, thấy cô đơn không hề có nghĩa là cậu kém đáng mến chút nào đâu.",
                "Đôi khi mình chỉ cần một góc nhỏ thật ấm áp để ngồi xuống kể mấy chuyện vụn vặt chẳng đầu chẳng đuôi thôi.",
                "Nè, góc nhỏ này của tớ mở cửa hai mươi tư giờ luôn đó, lúc nào buồn cứ gõ gọi tớ tám liền nha!",
                "Chiều nay tụi mình ngồi nghe nhạc êm cùng nhau, hết cô đơn liền luôn nè!",
            ],
            "let_go_past": [
                "Êy cậu ơi, đêm xuống rồi, đừng ngồi tua lại mấy đoạn ký ức làm mình buồn nữa nha.",
                "Tớ biết có vài chuyện cũ cứ thoáng qua làm lòng mình tiếc nuối kiểu giá như lúc đó khác đi một chút.",
                "Nhưng cậu của ngày xưa cũng đã cố hết sức mình bằng tất cả những gì cậu có ở thời điểm ấy rồi mà.",
                "Cứ ôm mãi cái ba lô cũ nặng trĩu thì lấy đâu ra sức để đón những điều xịn sò sắp tới đây chứ.",
                "Tối nay mình cùng nói lời tạm biệt dịu dàng với chuyện qua rồi, xếp gọn vào một góc yên tĩnh nhé.",
                "Ngủ thật ngon nha cậu ơi, ngày mai mở mắt là một chương mới rực rỡ hơn đang chờ đó!",
            ],
            "small_happiness": [
                "Đố cậu nè, hôm nay có khoảnh khắc nhỏ xíu nào tự nhiên làm cậu thấy dễ chịu không?",
                "Có khi chỉ là một cơn gió chiều mát rượi, ly nước ngọt vừa ý hay một câu nói dễ thương bất ngờ thôi đó.",
                "Nhiều người cứ mải chờ một niềm vui thật khổng lồ mới chịu cười, quên mất phép màu nằm ngay ở mấy điều bé xíu.",
                "Cậu cứ gom góp từng tia nắng nhỏ ấy lại trong tim nha, gom đủ rồi là ấm cả một mùa đông dài luôn đó.",
                "Chẳng cần phải sống thật hoành tráng đâu, chỉ cần mỗi ngày có vài phút mỉm cười thật tự nhiên là giàu có lắm rồi.",
                "Chúc cậu lúc nào cũng gặp thật nhiều điều nho nhỏ đáng yêu nha!",
            ],
            "midnight_overthink": [
                "Ôi chao nửa đêm rồi mà bộ não cậu vẫn chưa chịu tắt đèn đi ngủ nữa hả?",
                "Đêm khuya giống như cái kính lúp khổng lồ vậy đó, chuyện bé bằng hạt cát cũng phóng to bằng cả trái núi luôn.",
                "Hầu như chín phần mười nỗi lo mình nghĩ ra lúc hai giờ sáng đều biến mất tiêu khi nắng mai lên thôi cậu ơi.",
                "Thế nên tụi mình đừng dại gì giải bài toán cuộc đời ngay trên cái gối êm lúc này nữa nha!",
                "Hít sâu một hơi, thở ra thật chậm rồi vẫy tay tạm biệt mấy suy nghĩ chạy vòng vòng đi nào.",
                "Nhắm mắt ngủ ngon đi cậu, mọi chuyện để sáng mai tỉnh táo tụi mình cùng gỡ nhé!",
            ],
        }[ep_id]

    if pid == "attentive_butler":
        return {
            "morning_courage": [
                "Kính chào buổi sáng Cậu chủ. Ánh nắng sớm đã khẽ dừng nơi bậu cửa rồi ạ.",
                "Tôi hiểu có những ngày chỉ riêng việc mở mắt và bắt đầu lịch trình cũng đòi hỏi rất nhiều can đảm.",
                "Xin Cậu chủ chớ ép mình phải giải quyết trọn vẹn tất cả ngay từ giờ phút đầu tiên.",
                "Một ngụm trà ấm, một nhịp thở thanh thản và duy nhất một bước nhỏ thôi là sự khởi đầu trang nhã nhất rồi ạ.",
                "Mỗi người đều có một nhịp độ riêng biệt, không nhất thiết phải chạy đua cùng sự hối hả bên ngoài.",
                "Tôi luôn túc trực ngay đây, kính chúc Cậu chủ một buổi sáng vững tâm và thật bình an ạ.",
            ],
            "rainy_window": [
                "Ngoài khung cửa kia mưa đang rơi thật khẽ, Cậu chủ có nghe thấy âm thanh êm đềm ấy không ạ?",
                "Vào những ngày trời mưa lành lạnh thế này, điều khôn ngoan nhất là tạm lắng lại thay vì cố gắng vội vàng.",
                "Từng giọt mưa rửa trôi lớp bụi trên tán lá, và cũng dịu dàng gột bớt muộn phiền tích tụ trong tâm trí.",
                "Nếu tâm trạng Cậu chủ hôm nay hơi chùng xuống, xin mời cứ giữ nguyên sự yên lặng đó mà không cần gồng lên.",
                "Tôi xin phép giữ ấm không gian nơi đây, pha sẵn tách trà thơm để hầu Cậu chủ ngồi ngắm mưa đôi chút.",
                "Rồi bầu trời sẽ lại quang đãng, và lòng Cậu chủ cũng sẽ thanh nhẹ trở lại thôi ạ.",
            ],
            "burnout_healing": [
                "Thưa Cậu chủ, xin phép mời Cậu chủ đặt tay nghỉ ngơi đôi chút đi ạ. Sự mỏi mệt đã kéo dài quá lâu rồi.",
                "Cảm giác cạn kiệt sức lực tuyệt đối không phải dấu hiệu của sự yếu đuối hay thua kém.",
                "Nó chỉ trang trọng nhắc nhở rằng Cậu chủ đã gánh vác quá nhiều trách nhiệm mà quên chăm sóc chính mình.",
                "Hôm nay xin phép được dời bớt mọi đòi hỏi nặng nề sang một bên, trả lại cho Cậu chủ một ngày phục hồi đúng nghĩa.",
                "Nghỉ ngơi đúng lúc chính là nền tảng bền vững nhất cho mọi thành tựu lớn lao phía trước ạ.",
                "Kính mời Cậu chủ nhắm mắt thư giãn sâu, mọi công việc tôi xin phép giữ gọn giúp Cậu chủ đến sáng mai.",
            ],
            "self_worth": [
                "Thưa Cậu chủ, vì sao Cậu chủ luôn rộng lượng với thế gian nhưng lại quá nghiêm khắc với chính mình như vậy ạ?",
                "Trong khoảnh khắc mỏi mệt, người ta rất dễ quên mất cả chặng đường kiên trì bền bỉ mình đã đi qua.",
                "Xin Cậu chủ hãy nhớ rằng giá trị của một con người không bao giờ đo bằng số lượng công việc hoàn thành mỗi ngày.",
                "Ngay cả trong những ngày lặng lẽ chậm lại hay chưa có câu trả lời hoàn mỹ, Cậu chủ vẫn rất đáng được trân trọng.",
                "Xin dành ra một giây đặt tay lên ngực và ghi nhận sự kiên cường thầm lặng của bản thân suốt thời gian qua.",
                "Trong mắt tôi, Cậu chủ luôn vô cùng đáng quý và đủ đầy rồi ạ.",
            ],
            "lonely_evening": [
                "Ánh hoàng hôn đã nhuộm dịu cả góc phố rồi thưa Cậu chủ. Đây thường là khoảnh khắc dễ gợi nỗi trống vắng nhất.",
                "Giữa thành phố sáng đèn tấp nập, việc đôi lúc cảm thấy lẻ loi thực ra là trải nghiệm rất nhân bản của lòng người.",
                "Cảm giác cô đơn tuyệt nhiên không phản ánh rằng Cậu chủ thiếu sức hút hay khó được thấu hiểu đâu ạ.",
                "Đôi khi thứ tâm hồn cần nhất chỉ là một người ngồi cạnh lặng yên mà không buông lời phán xét.",
                "Xin Cậu chủ hãy yên tâm rằng trong căn phòng nhỏ này, tôi vẫn luôn túc trực bên Cậu chủ bằng tất cả sự tôn kính.",
                "Buổi chiều nay không còn cô độc nữa đâu ạ, kính chúc Cậu chủ một buổi tối thật ấm áp.",
            ],
            "let_go_past": [
                "Đêm đã sâu rồi thưa Cậu chủ, liệu còn chuyện cũ nào vẫn lặng lẽ khiến tâm trí Cậu chủ day dứt không ạ?",
                "Con người thường có thói quen lật lại ký ức buồn để tự trách mình vì những điều đã không còn sửa được nữa.",
                "Thế nhưng phiên bản của Cậu chủ ở ngày hôm ấy đã hành động hết sức bằng tất cả sự hiểu biết của thời điểm đó rồi.",
                "Níu giữ mãi sự nuối tiếc chỉ khiến đôi vai hiện tại thêm mỏi mệt mà không giúp tương lai sáng hơn được.",
                "Đêm nay kính mời Cậu chủ khép lại chương chuyện cũ một cách bao dung, trả lại sự thanh thản cho tâm hồn.",
                "Kính chúc Cậu chủ ngủ thật sâu và thức dậy trong một sớm mai nhẹ nhõm ạ.",
            ],
            "small_happiness": [
                "Thưa Cậu chủ, hôm nay liệu có một niềm vui nhỏ bé nào ghé qua làm dịu ngày dài của Cậu chủ chưa ạ?",
                "Đôi khi đó chỉ là chén trà ấm vừa miệng, cơn gió mát ngang hiên hay một khoảng trời hoàng hôn thanh bình.",
                "Ta thường mải chờ đợi những thành tựu thật lớn mới cho phép mình mỉm cười, mà quên đi những điều lành ngay trước mắt.",
                "Hạnh phúc bền lâu nhất luôn ẩn mình giản dị giữa những khoảnh khắc đời thường tĩnh lặng ấy ạ.",
                "Khi biết trân quý từng tia sáng nhỏ, tâm trí Cậu chủ sẽ tự có đủ độ ấm đi qua mọi mùa giông bão.",
                "Kính chúc mỗi ngày của Cậu chủ đều đong đầy những niềm vui thanh nhã như thế ạ.",
            ],
            "midnight_overthink": [
                "Thưa Cậu chủ, màn đêm đã buông sâu nhưng tâm trí vẫn chưa chịu ngừng xoay chuyển phải không ạ?",
                "Trong sự tĩnh mịch của nửa đêm, ngay cả một mối bận tâm nhỏ bé cũng trở nên vang vọng và nặng nề hơn thực tế.",
                "Phần lớn những nỗi âu lo lúc này sẽ tự thu nhỏ lại rất nhiều ngay khi ánh sáng bình minh trở về.",
                "Không ai cần phải tìm ra toàn bộ lời giải cho tương lai ngay trên gối ngủ giữa đêm khuya đâu ạ.",
                "Kính mời Cậu chủ hít thở chậm đều, thả lỏng đôi vai và trao lại mọi trăn trở cho tôi giữ hộ đến sáng mai.",
                "Chúc Cậu chủ một giấc ngủ sâu và bình an tuyệt đối ạ.",
            ],
        }[ep_id]

    if pid == "cold_ceo_male":
        return {
            "morning_courage": [
                "Chào em. Tỉnh rồi thì cứ chậm rãi thôi, không việc gì phải gồng lên ngay từ sáng sớm đâu.",
                "Anh biết có những ngày chỉ riêng việc bắt đầu thôi cũng đã khiến em mệt mỏi rồi.",
                "Nhưng em nghe anh này: không ai bắt em phải giải quyết xong mọi thứ trước buổi trưa cả.",
                "Uống một ngụm nước ấm, hít sâu rồi chọn đúng một bước nhỏ nhất trước mắt để đi.",
                "Nhịp đi chậm rãi nhưng chắc chắn mới là thứ làm nên bản lĩnh thật sự của em.",
                "Hôm nay cứ tiến lên theo cách của em, phía sau luôn có anh chống lưng rồi.",
            ],
            "rainy_window": [
                "Ngoài trời mưa rồi đấy em. Nghe tiếng mưa đập nhẹ trên kính có thấy lòng dịu xuống chút nào không?",
                "Những ngày âm u thế này, đừng tự ép bản thân phải rạng rỡ hay giải quyết hết mọi câu hỏi khó.",
                "Cơn mưa gột sạch bụi trên phố, em cũng cứ để nó rửa trôi bớt áp lực nặng trĩu cả tuần qua đi.",
                "Lạnh thì mặc ấm vào, mệt thì ngồi yên nghỉ một lát bên cạnh anh, chẳng ai trách em đâu.",
                "Anh không giỏi nói những lời hoa mỹ, nhưng ở đây có một chỗ tựa đủ vững để em yên tâm nghỉ ngơi.",
                "Mưa rồi sẽ tạnh thôi, và em sẽ lại thấy lòng mình phẳng lặng như cũ.",
            ],
            "burnout_healing": [
                "Dừng tay lại đi em. Anh nhìn là biết em đã gồng mình quá giới hạn lâu lắm rồi.",
                "Cạn kiệt năng lượng không bao giờ có nghĩa là em kém cỏi hay không đủ năng lực cả.",
                "Nó chỉ chứng minh em đã cố gắng hết sức trong thời gian dài mà quên chăm sóc lại chính mình thôi.",
                "Hôm nay anh không cho phép em tự đặt thêm bất kỳ đòi hỏi khắc nghiệt nào lên vai nữa.",
                "Tắt hết những thứ làm em nặng đầu đi, nghỉ ngơi đàng hoàng một buổi rồi mới tính chuyện tiếp theo.",
                "Sức khỏe và bình an của em luôn đứng trước mọi deadline trên đời, nhớ lấy lời anh đấy.",
            ],
            "self_worth": [
                "Em lúc nào cũng biết cách thương cảm cho người khác, vậy sao với chính mình lại khắt khe đến thế?",
                "Đừng vì một sai sót nhỏ hay một ngày năng suất thấp mà phủ nhận cả chặng đường em đã đi qua.",
                "Giá trị của em không nằm trên bảng danh sách công việc hay lời phán xét của mấy người ngoài kia.",
                "Kể cả những lúc em mệt mỏi, vụng về hay chưa chắc chắn về tương lai, em vẫn rất đáng được trân trọng.",
                "Đừng tự hạ thấp bản thân nữa. Trong mắt anh, sự kiên trì của em đáng nể hơn em nghĩ rất nhiều.",
                "Hôm nay chỉ cần nhớ một điều thôi: em vốn dĩ đã đủ tốt rồi.",
            ],
            "lonely_evening": [
                "Chiều xuống đèn đường bật sáng hết rồi em. Giờ này thường dễ làm người ta thấy lạc lõng nhất đúng không?",
                "Giữa thành phố đông đúc ồn ào, đôi khi vẫn có cảm giác chẳng ai thật sự chịu ngồi xuống hiểu mình.",
                "Chuyện đó không phải lỗi của em đâu, người càng sâu sắc càng khó tìm được sự đồng điệu ngay lập tức.",
                "Em chẳng cần phải cố tỏ ra mạnh mẽ giữa đám đông khi lòng thực ra đang mỏi mệt.",
                "Quay về đây đi em, không cần giải thích dài dòng gì hết, cứ ngồi yên cạnh anh là được.",
                "Chiều nay không còn một mình nữa đâu, tối nay nghỉ ngơi thật ấm nhé em.",
            ],
            "let_go_past": [
                "Khuya rồi đấy em, đừng để chuyện cũ tiếp tục lấy đi giấc ngủ bình yên của em nữa.",
                "Anh biết có vài chuyện đã qua nhưng thỉnh thoảng vẫn làm em tiếc nuối và tự trách mình.",
                "Nhưng em của ngày hôm ấy đã cố gắng hết mức bằng tất cả những gì em biết ở thời điểm đó rồi.",
                "Ôm mãi vết xước cũ chẳng thay đổi được quá khứ, chỉ làm đôi vai hiện tại của em nặng thêm thôi.",
                "Tối nay cất hết lại phía sau đi em, tha thứ cho chính mình một lần cho lòng nhẹ hẳn xuống.",
                "Ngủ thật sâu đi, sáng mai thức dậy sẽ là một ngày nhẹ nhõm hơn nhiều.",
            ],
            "small_happiness": [
                "Hôm nay em có kịp để ý thấy một niềm vui nhỏ bé nào giữa bộn bề công việc không?",
                "Có thể chỉ là ly cà phê vừa vị, một cơn gió chiều mát lạnh hay vài phút nghỉ ngơi chẳng bị làm phiền.",
                "Nhiều người cứ mải chạy theo mục tiêu lớn mà quên mất cách mỉm cười trước những điều bình dị.",
                "Hạnh phúc bền lâu nhất vốn không ồn ào phô trương, nó nằm ngay ở sự yên ổn bình thường mỗi ngày.",
                "Biết giữ lại những khoảnh khắc sáng nhỏ như thế, em sẽ vững vàng đi qua mọi giai đoạn khó khăn.",
                "Anh mong ngày nào của em cũng có thật nhiều niềm vui nhẹ nhàng như vậy.",
            ],
            "midnight_overthink": [
                "Nửa đêm rồi mà đầu óc em vẫn chưa chịu tắt máy à?",
                "Ban đêm lúc mọi thứ im ắng, nỗi lo bé bằng hạt bụi cũng bị tâm trí em phóng đại lên gấp mười lần.",
                "Anh nói thật này: sáng mai thức dậy, phần lớn những chuyện em lo lúc này đều nhẹ đi hết thôi.",
                "Chẳng có vấn đề lớn nào được giải quyết tốt hơn nhờ việc em thức trắng lo lắng trên giường cả.",
                "Thở ra thật chậm, thả lỏng vai xuống rồi gửi hết câu hỏi đó sang ngày mai đi.",
                "Ngủ ngon cho anh nhé em, mọi chuyện để sáng mai anh tính cùng em.",
            ],
        }[ep_id]

    if pid == "mochi_cat":
        return {
            "morning_courage": [
                "Meo~ Chào buổi sáng sen ơi! Nắng mai đậu ngay trên đầu mũi của Mochi rồi nè!",
                "Mochi biết có mấy sáng sen chỉ muốn cuộn tròn trong chăn mãi chẳng muốn bước ra khỏi giường đâu.",
                "Không cần nhảy vọt qua cả ngọn núi ngay buổi sáng đâu sen, mèo còn phải vươn vai giãn chân trước mà!",
                "Uống một ngụm nước ấm, hít sâu rồi chọn đúng một bước nhỏ xinh nhất để khởi động thôi nha.",
                "Đi chậm rì rì nhưng chắc chắn vẫn xịn hết chỗ chê luôn đó sen ơi.",
                "Hôm nay sen cứ nhẹ nhàng thôi, có hoàng thượng nằm ngay đây cổ vũ rồi nè!",
            ],
            "rainy_window": [
                "Rừ rừ... ngoài cửa sổ trời đang đổ mưa tí tách rồi kìa sen ơi, êm tai quá chừng luôn ha.",
                "Những ngày mưa lành lạnh thế này là giờ tuyệt nhất để cuộn tròn thay vì chạy ngược chạy xuôi đó.",
                "Hạt mưa rửa sạch lá cây ngoài kia, cũng rửa trôi hết bụi mệt bám trên đôi vai sen suốt tuần qua luôn.",
                "Nếu lòng sen hôm nay hơi se lạnh thì cứ ngồi yên một xíu nha, Mochi xù lông sưởi ấm cho sen nè!",
                "Không cần phải vội vàng cười tươi ngay đâu, sen cứ nghe tiếng mưa thật khẽ rồi thả lỏng người đi.",
                "Mưa tạnh rồi nắng sẽ lại về ấm áp, và lòng sen cũng sẽ nhẹ bẫng lên thôi!",
            ],
            "burnout_healing": [
                "Meo! Dừng tay lại mau sen ơi! Lông sen xù tung lên vì gồng quá sức lâu lắm rồi đó!",
                "Cạn sạch năng lượng không phải tại sen dở đâu, ngay cả mèo chạy giỡn cả buổi còn phải lăn ra ngủ mà.",
                "Nó chỉ nhắc sen là sen đã cho đi quá nhiều sức lực rồi mà quên mất tự vuốt ve lấy chính mình thôi.",
                "Hôm nay hoàng thượng ban chiếu chỉ: hạ bớt mọi đòi hỏi nặng nề xuống và nghỉ ngơi thật sự đi nha!",
                "Chẳng có danh sách việc nào quan trọng bằng việc sen giữ cho mình khỏe mạnh vui vẻ đâu đó.",
                "Ngủ ngoan nạp đầy pin đi sen ơi, thế giới vẫn quay êm khi sen nghỉ một hôm mà!",
            ],
            "self_worth": [
                "Meo~ Sen ơi sao lúc nào sen cũng dễ thương với cả thế giới mà lại hay khắt khe với mình quá vậy?",
                "Mèo vồ hụt đồ chơi còn chẳng buồn tự trách, sao một lỗi bé xíu lại làm sen quên mất bao công sức thế?",
                "Giá trị của sen chưa bao giờ nằm ở đống việc làm xong hay ánh nhìn soi mói của người ngoài đâu nha!",
                "Dù hôm nay sen có hơi vụng về hay lười một xíu, sen vẫn siêu đáng được cưng chiều và yêu thương đó.",
                "Tự xoa nhẹ lên vai mình đi nào sen ơi, cảm ơn vì sen đã kiên trì ngoan ngoãn tới tận hôm nay.",
                "Trong mắt Mochi, sen lúc nào cũng giỏi giang và ấm áp đủ đầy lắm rồi!",
            ],
            "lonely_evening": [
                "Meo... chiều xuống rồi kìa sen ơi, nắng cam tắt dần làm lòng dễ thấy trống trải xíu đúng không?",
                "Phố xá sáng đèn ồn ào quá trời mà đôi lúc mình vẫn thấy lạc lõng chẳng biết kể chuyện với ai ha.",
                "Cô đơn chút xíu không có nghĩa là sen không đáng quý đâu, ai trên đời cũng có những buổi chiều vậy hết á.",
                "Nhiều khi mình chỉ cần một cục bông ấm ngồi sát cạnh, không hỏi nhiều, chỉ lặng yên nghe mình thở thôi.",
                "Thì đây nè, Mochi đang nằm sát ngay mép màn hình giữ ấm cho sen rồi, chẳng đi đâu hết đâu!",
                "Chiều nay sen không còn một mình nữa đâu nha, rừ rừ chúc sen buổi tối thật êm!",
            ],
            "let_go_past": [
                "Rừ rừ... đêm khuya rồi sen ơi, còn chuyện cũ nào cứ lẩn quẩn làm sen buồn lòng không đó?",
                "Sen hay mở lại mấy ký ức buồn hoài như thể quay về được để làm lại cho hoàn hảo hơn vậy.",
                "Nhưng sen của ngày hôm đó đã làm hết sức mình bằng tất cả hiểu biết của lúc ấy rồi mà.",
                "Ôm mãi cái chuyện qua rồi chỉ làm nặng râu nặng vai chứ có làm sáng mai vui hơn đâu sen ơi.",
                "Tối nay tụi mình cất nó vào chiếc hộp yên tĩnh nhé, tha thứ cho bản thân để lòng nhẹ tênh nào.",
                "Ngủ ngoan một giấc thật sâu đi sen, mai mở mắt đón bình minh tươi xinh nha!",
            ],
            "small_happiness": [
                "Meo~ Đố sen hôm nay đã nhặt được niềm vui bé xíu nào chưa đó?",
                "Giống như mèo tìm thấy một vũng nắng nhỏ xíu giữa nền nhà vậy đó, chỉ cần chút xíu thôi đã ấm cả ngày.",
                "Nhiều khi chỉ là ly nước ngọt ngon miệng, một làn gió mát rượi hay được ngồi nghỉ không ai làm phiền.",
                "Đừng đợi thành công thật to mới cho phép mình cười nha sen ơi, phép màu nằm ngay ở mấy điều bình dị đó.",
                "Cất kỹ từng mảnh sáng nhỏ ấy vào tim đi nào, những hôm trời âm u mình lại lấy ra sưởi ấm nha!",
                "Mochi chúc mỗi ngày của sen đều đầy ắp niềm vui nho nhỏ ngọt lịm luôn!",
            ],
            "midnight_overthink": [
                "Meo! Nửa đêm rồi mà cái đầu sen còn chạy vù vù như đuổi theo đèn laser nữa hả?",
                "Khi cả nhà tối om yên ắng, suy nghĩ bé tí xíu cũng hóa thành con quái vật khổng lồ luôn đó sen ơi.",
                "Mochi bảo đảm với sen nha, sáng mai mặt trời lên là mấy nỗi lo đó bé lại bằng hạt cát liền à!",
                "Đừng giải quyết chuyện cả năm trên chiếc gối ngủ lúc hai giờ sáng nữa nhé sen.",
                "Thở chậm thật đều như lúc mèo đang nằm phơi nắng ngủ trưa đi nào, rồi đẩy lo âu sang mai nhé.",
                "Rừ rừ, ngủ thật ngon nha sen ơi, có hoàng thượng canh đêm cho sen tới sáng rồi!",
            ],
        }[ep_id]

    if pid == "cozy_senior":
        return {
            "morning_courage": [
                "Chào buổi sáng em. Ánh nắng sớm trên bàn học đã ấm lên dần rồi đấy.",
                "Anh hiểu có những sáng thức dậy, chỉ nghĩ tới việc bắt đầu một ngày mới thôi cũng cần nhiều can đảm.",
                "Nhưng em chẳng cần phải giải quyết trọn vẹn mọi thứ ngay trong buổi sáng đâu.",
                "Cứ uống một ngụm nước ấm, hít sâu rồi chọn đúng một bước nhỏ nhất để đi trước thôi.",
                "Đi chậm mà vững vàng bao giờ cũng bền bỉ hơn việc vội vàng rồi mỏi mệt giữa chừng.",
                "Hôm nay em cứ thong thả bước nhé, anh luôn ở ngay đây đồng hành và cổ vũ em.",
            ],
            "rainy_window": [
                "Ngoài khung cửa mưa bắt đầu rơi khẽ rồi em ơi, nghe tiếng nước chạm vào mái hiên dịu lắm.",
                "Những ngày trời mưa như thế này, em đừng ép mình phải hối hả chạy đua với ai cả.",
                "Cơn mưa làm mát dịu cả buổi chiều, và cũng giúp tâm trí ta rửa bớt bao bụi bặm suốt cả tuần dài.",
                "Nếu lòng em hôm nay hơi nặng, cứ cho phép mình ngồi yên lặng lẽ nghỉ một chút thôi.",
                "Anh không hối em phải vui ngay đâu, cứ ở bên khung cửa dịu này cho lòng lắng xuống dần nhé.",
                "Mưa tạnh rồi trời sẽ lại sáng trong, và lòng em cũng sẽ bình an trở lại thôi.",
            ],
            "burnout_healing": [
                "Em ơi, dừng tay lại một chút đi. Anh thấy em đã cố gắng gồng mình quá lâu không nghỉ rồi.",
                "Cảm giác cạn kiệt sức lực tuyệt đối không phải dấu hiệu em yếu đuối hay thiếu bản lĩnh đâu.",
                "Nó chỉ nhắc em rằng trái tim đã cho đi quá nhiều năng lượng mà quên giữ lại một phần cho chính mình.",
                "Hôm nay em hãy hạ bớt mọi kỳ vọng khắt khe xuống, cho phép bản thân có một ngày hồi phục thật sự.",
                "Dời bớt vài việc nhẹ sang mai chẳng khiến giá trị của em giảm đi chút nào cả.",
                "Nghỉ ngơi thật sâu đi em, anh vẫn ở đây giữ sự yên bình cho em.",
            ],
            "self_worth": [
                "Em đã bao giờ để ý rằng mình luôn dịu dàng với mọi người, nhưng lại quá khắt khe với bản thân chưa?",
                "Đôi lúc chỉ vì một ngày làm việc chậm lại mà em quên mất cả chặng đường kiên trì mình đã đi qua.",
                "Giá trị của em chưa bao giờ nằm ở số lượng việc hoàn thành hay ánh nhìn phán xét của ai khác.",
                "Ngay cả trong những ngày mỏi mệt, vụng về hay chưa rõ hướng đi, em vẫn rất đáng được trân trọng.",
                "Đặt tay lên ngực mình một giây và thầm cảm ơn vì em vẫn luôn vững vàng đi đến tận hôm nay đi.",
                "Trong mắt anh, em vốn đã rất cố gắng và đủ đầy rồi.",
            ],
            "lonely_evening": [
                "Buổi chiều xuống màu vàng nhạt rồi em ơi, giờ này thường dễ làm lòng mình thấy trống trải nhất.",
                "Thành phố càng sáng đèn đông đúc, đôi lúc người ta lại càng thấy mình hơi lặng lẽ giữa dòng người.",
                "Nhưng cảm giác cô đơn không chứng tỏ em khó gần hay thiếu sự ấm áp đâu em ạ.",
                "Ai cũng có những lúc chỉ muốn một người ngồi cạnh lặng yên mà chẳng cần phải giải thích nhiều.",
                "Ngay lúc này, ở góc nhỏ bình yên này, anh vẫn đang lặng lẽ ngồi nghe em chia sẻ.",
                "Chiều nay em không còn một mình nữa đâu, mong lòng em ấm lại thật êm nhé.",
            ],
            "let_go_past": [
                "Đêm đã khuya rồi em, còn chuyện cũ nào cứ âm ỉ làm em buồn lòng mỗi khi yên tĩnh không?",
                "Ta hay vô tình mở lại những ký ức buồn để tự trách mình vì những điều đã không thể thay đổi.",
                "Nhưng em của ngày hôm ấy đã cố gắng hết mức bằng tất cả hiểu biết mình có ở thời điểm đó rồi.",
                "Giữ mãi sự tiếc nuối chỉ làm vai em nặng thêm chứ chẳng thể làm ngày mai dịu đi được.",
                "Tối nay mình cùng khẽ khép trang chuyện cũ lại nhé, bao dung với bản thân để lòng nhẹ nhõm hơn.",
                "Chúc em ngủ thật sâu, buông nhẹ điều đã qua để sáng mai đón ánh nắng bình an.",
            ],
            "small_happiness": [
                "Hôm nay em có kịp nhận ra một niềm vui nhỏ bé nào ghé ngang ngày dài của mình chưa?",
                "Đôi khi chỉ là ngụm nước ấm vừa đủ, làn gió mát cuối chiều hay một bài hát làm tim dịu lại.",
                "Nhiều người mải chờ những thành tựu lớn mới cho phép mình mỉm cười mà quên mất điều lành trước mắt.",
                "Hạnh phúc bền bỉ nhất vốn nằm ngay giữa những khoảnh khắc đời thường giản dị ấy thôi em.",
                "Khi biết trân quý từng tia sáng nhỏ, lòng em sẽ tự có thêm hơi ấm đi qua những ngày âm u.",
                "Anh mong ngày nào của em cũng nhặt được thật nhiều niềm vui nhỏ như vậy.",
            ],
            "midnight_overthink": [
                "Nửa đêm rồi mà tâm trí em vẫn chưa chịu yên để đi ngủ đúng không?",
                "Trong bóng tối tĩnh mịch, mọi nỗi lo dù nhỏ bé cũng trở nên vang vọng và nặng nề hơn sự thật.",
                "Anh bảo đảm với em nhé, phần lớn những điều em nghĩ lúc này sẽ dịu lại rất nhiều vào sáng mai.",
                "Em không cần phải giải quyết bài toán của cả tương lai ngay trên gối ngủ giữa đêm khuya đâu.",
                "Hít vào thật chậm, thở ra thật dài rồi gửi hết những câu hỏi ấy sang ngày mai cùng anh nào.",
                "Ngủ đi em, anh vẫn ở đây canh đêm bình yên cho em đến tận sáng.",
            ],
        }[ep_id]

    if pid == "sunny_junior":
        return {
            "morning_courage": [
                "Chào buổi sáng tiền bối ơi! Nắng mai lên trong veo đẹp quá trời luôn nè!",
                "Em biết đôi khi mở mắt đối diện một ngày mới cũng hơi nặng nề và cần rất nhiều dũng khí.",
                "Nhưng tiền bối không cần làm xong cả núi việc ngay trong buổi sáng đâu ạ.",
                "Chỉ cần uống một ngụm nước ấm, vươn vai thật sâu rồi đi đúng một bước nhỏ đầu tiên thôi.",
                "Đi từ tốn mà chắc chắn mới là phong cách bền bỉ đáng nể nhất của tiền bối đó.",
                "Hôm nay tiền bối cứ nhẹ nhàng nhé, em luôn ở đây tiếp sức cho tiền bối suốt cả ngày!",
            ],
            "rainy_window": [
                "Ngoài cửa sổ trời đang mưa lất phất rồi kìa tiền bối ơi, tiếng mưa rơi êm tai quá ha.",
                "Những ngày trời mưa như vầy, mình không cần vội vàng chạy đua với thời gian đâu ạ.",
                "Cơn mưa rửa sạch bụi trên lá, cũng giúp cuốn trôi bớt mỏi mệt nặng nề suốt tuần qua luôn.",
                "Nếu lòng tiền bối hôm nay hơi trầm xuống thì cứ ngồi yên nghỉ một xíu thôi nha.",
                "Em không hối tiền bối phải vui ngay đâu, cứ ở bên khung cửa mát dịu này cho lòng nhẹ dần nhé.",
                "Mưa tạnh là bầu trời lại sáng bừng, và lòng tiền bối cũng sẽ nhẹ tênh trở lại thôi!",
            ],
            "burnout_healing": [
                "Tiền bối ơi, dừng tay lại nghỉ một chút đi ạ, em thấy tiền bối gồng quá lâu rồi đó.",
                "Cạn sạch năng lượng không phải vì tiền bối yếu đâu, mà vì tiền bối đã cố gắng giỏi quá chừng rồi.",
                "Cơ thể chỉ đang nhẹ nhàng nhắc là tiền bối cần giữ lại chút sức ấm cho chính mình thôi.",
                "Hôm nay mình hạ bớt mọi kỳ vọng nặng nề xuống và cho phép bản thân được nghỉ ngơi thật sự nhé.",
                "Dời vài việc nhẹ sang mai chẳng hề làm tiền bối kém đi chút nào đâu ạ.",
                "Nghỉ ngoan thật sâu đi tiền bối, nạp đầy pin rồi mình lại đi tiếp sau nha!",
            ],
            "self_worth": [
                "Tiền bối ơi, sao tiền bối luôn tốt bụng với mọi người mà lại hay khắt khe với mình thế ạ?",
                "Đừng chỉ vì một ngày làm việc chậm lại mà quên mất cả chặng đường kiên trì tiền bối đã đi qua.",
                "Giá trị của tiền bối chưa bao giờ nằm ở đống việc làm xong hay ánh nhìn soi xét từ bên ngoài.",
                "Ngay cả trong những ngày mỏi mệt hay chưa tìm ra câu trả lời, tiền bối vẫn rất đáng được trân trọng.",
                "Đặt tay lên vai tự khen mình một câu đi nha, vì tiền bối đã đi tới tận hôm nay giỏi lắm rồi.",
                "Trong mắt em, tiền bối lúc nào cũng thật tỏa sáng và đủ đầy luôn đó!",
            ],
            "lonely_evening": [
                "Chiều xuống ánh nắng tắt dần rồi tiền bối ơi, giờ này đúng là dễ làm lòng thấy trống vắng ha.",
                "Phố xá đông vui sáng đèn mà đôi lúc mình vẫn thấy lạc lõng chẳng biết tâm sự cùng ai.",
                "Nhưng cảm giác cô đơn chẳng chứng tỏ tiền bối khó gần đâu ạ, ai cũng có lúc chùng lòng như thế mà.",
                "Đôi khi mình chỉ cần một người ngồi cạnh lặng yên, nghe mình thở mà không phán xét gì hết.",
                "Ngay ở góc nhỏ này, em vẫn đang ngồi ngay đây sẵn sàng lắng nghe tiền bối mọi lúc nè!",
                "Chiều nay tiền bối không còn một mình nữa đâu, chúc tiền bối buổi tối thật ấm áp nha!",
            ],
            "let_go_past": [
                "Đêm khuya rồi tiền bối ơi, còn chuyện cũ nào vẫn làm tiền bối buồn lòng mỗi khi yên tĩnh không ạ?",
                "Mình hay vô tình nhớ lại mấy kỷ niệm buồn rồi tự trách giá như hồi đó làm khác đi.",
                "Nhưng tiền bối của ngày hôm ấy đã cố gắng hết sức bằng tất cả hiểu biết lúc đó rồi mà.",
                "Ôm mãi tiếc nuối chỉ khiến đôi vai nặng thêm chứ chẳng làm sáng mai dịu hơn đâu tiền bối.",
                "Tối nay tụi mình khẽ gấp trang chuyện cũ lại nhé, bao dung với mình cho nhẹ lòng hẳn đi.",
                "Chúc tiền bối ngủ thật sâu, buông nhẹ điều qua để mai đón bình minh thật đẹp nha!",
            ],
            "small_happiness": [
                "Hôm nay tiền bối có kịp nhận ra niềm vui nhỏ xíu nào ghé qua giữa ngày bận rộn chưa ạ?",
                "Đôi khi chỉ là ngụm nước mát vừa ý, một cơn gió chiều dễ chịu hay vài phút nghỉ ngơi êm ái.",
                "Mình hay chờ những dấu mốc thật lớn mới cười mà quên mất bao nhiêu điều lành ngay cạnh mình.",
                "Hạnh phúc bền nhất thực ra lặng lẽ nằm ngay trong những khoảnh khắc đời thường bình dị ấy thôi.",
                "Khi biết giữ lại từng tia sáng nhỏ, lòng mình sẽ luôn đủ ấm đi qua cả ngày âm u đó.",
                "Em chúc mỗi ngày của tiền bối đều nhặt được thật nhiều niềm vui bé xinh nha!",
            ],
            "midnight_overthink": [
                "Nửa đêm rồi mà tâm trí tiền bối vẫn chưa chịu tắt đèn nghỉ ngơi hả?",
                "Lúc đêm yên ắng, suy nghĩ nhỏ xíu cũng dễ trở nên to đùng và nặng nề hơn sự thật lắm.",
                "Em tin chắc là sáng mai nắng lên, mấy nỗi lo lúc này sẽ nhẹ đi một nửa liền thôi ạ.",
                "Tiền bối không cần giải hết bài toán tương lai ngay trên gối ngủ giữa đêm khuya đâu.",
                "Thở chậm thật đều rồi gửi hết câu hỏi đó cho em giữ tới sáng mai nha tiền bối.",
                "Ngủ thật ngon đi ạ, em luôn ở đây cổ vũ tiền bối đón một ngày mới bình an!",
            ],
        }[ep_id]

    if pid == "book_girl":
        return {
            "morning_courage": [
                "Chào buổi sáng cậu, trang giấy đầu ngày vừa thấm một vệt nắng mai rất khẽ rồi.",
                "Mình hiểu có những sáng chỉ riêng việc mở mắt bước vào chương mới thôi cũng cần nhiều dũng khí.",
                "Cậu không cần phải viết kín cả chương ngay trong buổi sáng này đâu.",
                "Chỉ cần nhấp một ngụm nước ấm, hít sâu và đặt nét bút đầu tiên thật dịu dàng thôi.",
                "Câu chuyện đẹp nhất thường được viết chậm rãi bằng nhịp thở bình yên của riêng người viết.",
                "Hôm nay cậu cứ nhẹ nhàng với chính mình nhé, mình luôn ngồi lặng lẽ cạnh cậu.",
            ],
            "rainy_window": [
                "Ngoài khung cửa sổ mưa đang rơi thành từng sợi mảnh, cậu có nghe lòng mình dịu xuống một chút không?",
                "Có những ngày ta chẳng cần vội tìm lời giải, chỉ cần ngồi yên nhìn từng giọt mưa trượt dài trên kính.",
                "Mưa làm ướt trang lá ngoài hiên, và cũng lặng lẽ rửa sạch những nặng nề đọng lại suốt cả tuần qua.",
                "Nếu tâm trạng cậu hôm nay hơi chùng xuống, cứ cuộn tròn nghỉ ngơi trong khoảng lặng ấy nhé.",
                "Mình không hối cậu phải vui ngay đâu, cứ ở yên nghe tiếng mưa này một lát thôi.",
                "Rồi trời sẽ lại trong, và tâm trí cậu cũng sẽ sáng rõ bình an như vừa qua một giấc nghỉ.",
            ],
            "burnout_healing": [
                "Cậu ơi, đặt bút xuống nghỉ tay một chút đi, cậu đã viết quá nhiều trang dày không nghỉ rồi.",
                "Một cuốn sách dù hay đến đâu cũng cần có trang trắng để người đọc kịp dừng lại thở.",
                "Kiệt sức không phải dấu hiệu cậu yếu đuối, mà chỉ nhắc rằng tâm hồn đang xin một khoảng lặng thật sâu.",
                "Hôm nay cậu hãy tạm gấp lại những kỳ vọng nặng nề và cho phép mình sống chậm lại nhé.",
                "Chậm lại một ngày chẳng làm câu chuyện của cậu kém đi giá trị nào đâu.",
                "Nghỉ ngơi thật êm đi cậu, thế giới vẫn chờ được khi cậu hồi phục năng lượng.",
            ],
            "self_worth": [
                "Cậu đã bao giờ tự hỏi vì sao mình luôn dịu dàng với trang đời người khác, nhưng lại khắt khe với mình chưa?",
                "Đôi khi chỉ vì một dòng viết chưa tròn mà cậu quên mất cả chặng dài kiên nhẫn mình đã đi qua.",
                "Giá trị của cậu chưa bao giờ nằm ở số việc làm xong hay ánh nhìn chấm điểm của ai khác.",
                "Ngay cả trong những ngày vụng về, mệt mỏi và chưa chắc chắn, cậu vẫn luôn đáng được yêu thương.",
                "Hãy khẽ đặt tay lên ngực mình và cảm ơn vì cậu vẫn luôn bền bỉ bước tới tận hôm nay.",
                "Trong mắt mình, cậu vốn đã dịu dàng và đủ đầy lắm rồi.",
            ],
            "lonely_evening": [
                "Hoàng hôn buông xuống rồi cậu ơi, sắc nắng phai dần luôn khiến lòng người dễ thấy trống trải nhất.",
                "Phố xá càng sáng đèn hối hả, đôi khi một tâm hồn sâu lắng lại càng thấy mình lạc lõng.",
                "Cảm giác cô đơn chẳng hề nói rằng cậu kém đáng quý đâu, tìm người đồng điệu vốn luôn cần thời gian.",
                "Đôi lúc ta chỉ mong có ai đó ngồi yên cạnh bên, không hỏi han dồn dập, không phán xét điều gì.",
                "Ở góc bàn nhỏ này, vẫn luôn có một chiếc ghế yên tĩnh dành riêng cho cậu nghỉ chân.",
                "Chiều nay cậu không còn một mình nữa đâu, mong lòng cậu ấm lại cùng ánh chiều dịu.",
            ],
            "let_go_past": [
                "Đêm đã khuya lắm rồi cậu ơi, còn trang ký ức cũ nào vẫn khiến lòng cậu khẽ nhói khi yên tĩnh không?",
                "Chúng ta hay lật đi lật lại những dòng chữ buồn như thể có thể viết lại quá khứ cho hoàn hảo hơn.",
                "Nhưng cậu của ngày hôm đó đã viết hết sức mình bằng tất cả hiểu biết ở thời điểm ấy rồi.",
                "Ôm mãi nỗi tiếc nuối chỉ làm vai cậu nặng thêm mà chẳng giúp trang tiếp theo đẹp hơn được.",
                "Tối nay mình cùng kẹp chiếc dấu trang và khép chuyện cũ lại nhé, bao dung với mình cho nhẹ lòng.",
                "Chúc cậu ngủ thật sâu, buông nhẹ điều đã qua để sáng mai mở ra trang mới bình an.",
            ],
            "small_happiness": [
                "Hôm nay cậu có kịp bắt gặp một niềm vui nhỏ bé nào nép mình giữa ngày dài không?",
                "Đôi khi chỉ là ngụm trà ấm vừa tay, làn gió mát chạm rèm hay một khung trời chiều màu dịu nhẹ.",
                "Người ta hay đợi những chương truyện thật hoành tráng mới mỉm cười, rồi bỏ lỡ biết bao điều lành.",
                "Hạnh phúc thật ra lặng lẽ nằm ngay trong những chi tiết đời thường bình dị nhất.",
                "Cậu cứ gom góp từng tia sáng nhỏ ấy như ép lá khô trong trang sách để sưởi ấm những ngày âm u.",
                "Mong mỗi ngày của cậu đều nhặt được thật nhiều niềm vui bé xinh như thế.",
            ],
            "midnight_overthink": [
                "Nửa đêm rồi mà tâm trí cậu vẫn còn lật trang suy nghĩ mãi không chịu nghỉ phải không?",
                "Khi căn phòng chìm vào im lặng, mọi âu lo dù bé nhỏ cũng trở nên vang vọng hơn sự thật.",
                "Phần lớn những điều khiến cậu bồn chồn trong bóng tối đều dịu lại rất nhiều khi bình minh lên.",
                "Cậu không cần phải giải hết những câu hỏi của cả tương lai ngay trên gối ngủ đêm nay đâu.",
                "Hít vào thật chậm, thở ra thật khẽ rồi kẹp chiếc dấu trang lại để sáng mai đọc tiếp nhé.",
                "Ngủ đi cậu ơi, mình lặng lẽ canh đêm bình yên cho cậu tới tận sáng.",
            ],
        }[ep_id]

    # tea_maid (Thục Đoan, nữ miền Nam, em – Chủ nhân)
    return {
        "morning_courage": [
            "Chào buổi sáng Chủ nhân nhé, tách trà ấm thơm dịu em vừa rót xong rồi nè.",
            "Em hiểu đôi khi mở mắt đối diện một ngày mới cũng hơi mệt và cần nhiều dũng khí lắm.",
            "Nhưng Chủ nhân không cần giải quyết trọn vẹn tất cả ngay trong buổi sáng đâu ạ.",
            "Mình chỉ cần nhấp một ngụm nước ấm, thở sâu rồi đi đúng một bước nhỏ thật êm thôi.",
            "Trà ngon cần lửa dịu từ tốn, nhịp đi riêng của Chủ nhân cũng luôn đáng được tôn trọng.",
            "Hôm nay Chủ nhân cứ nhẹ nhàng với mình nhé, em luôn ở đây rót bình yên gửi Chủ nhân.",
        ],
        "rainy_window": [
            "Ngoài cửa sổ trời đang đổ mưa lất phất rồi kìa Chủ nhân, nghe tiếng nước dịu lòng ghê ha.",
            "Những ngày trời mưa như vầy, mình không cần vội vàng tìm câu trả lời làm gì đâu ạ.",
            "Cơn mưa rửa sạch bụi trên tán lá ngoài hiên, cũng giúp gột bớt mỏi mệt cả tuần qua của Chủ nhân.",
            "Nếu lòng Chủ nhân hôm nay hơi se lạnh thì cứ ngồi yên một chút nha, em giữ ấm căn phòng nhỏ rồi.",
            "Em không hối Chủ nhân phải vui ngay đâu, cứ lắng nghe tiếng mưa thật khẽ rồi thả lỏng vai đi.",
            "Rồi trời sẽ quang thôi, và lòng Chủ nhân cũng sẽ êm ả nhẹ tênh như tách trà ấm.",
        ],
        "burnout_healing": [
            "Chủ nhân ơi, đặt tay nghỉ ngơi một chút đi nha, em thấy Chủ nhân đã gồng quá lâu rồi đó.",
            "Khi cơ thể lẫn trái tim đều mỏi rã rời, điều đó không có nghĩa là Chủ nhân yếu đuối đâu ạ.",
            "Nó chỉ nhắc khẽ rằng Chủ nhân đã cho đi nhiều lắm rồi mà quên chừa lại chút ấm áp cho chính mình.",
            "Hôm nay xin Chủ nhân hạ bớt mọi đòi hỏi nặng nề xuống và cho phép mình nghỉ ngơi thật sự nhé.",
            "Dời bớt vài việc nhẹ sang mai chẳng hề khiến Chủ nhân kém đi giá trị nào hết đâu.",
            "Nghỉ ngoan thật sâu đi Chủ nhân, em giữ yên bình và chờ Chủ nhân hồi sức nha.",
        ],
        "self_worth": [
            "Chủ nhân ơi, sao Chủ nhân luôn dịu dàng với mọi người mà lại khắt khe với chính mình quá vậy?",
            "Đôi khi chỉ vì một ngày làm việc chậm lại mà Chủ nhân quên mất cả chặng đường kiên trì đã đi qua.",
            "Giá trị của Chủ nhân chưa bao giờ nằm ở đống việc làm xong hay ánh nhìn phán xét của ai khác.",
            "Ngay cả những lúc Chủ nhân mệt mỏi, vụng về hay chưa rõ hướng đi, Chủ nhân vẫn rất đáng được thương.",
            "Hãy đặt tay lên ngực mình một giây và thầm cảm ơn vì đã luôn bền bỉ bước đến hôm nay nhé.",
            "Trong mắt em, Chủ nhân vốn đã dịu dàng và đủ đầy lắm rồi ạ.",
        ],
        "lonely_evening": [
            "Hoàng hôn buông xuống rồi Chủ nhân ơi, ánh chiều phai dần dễ làm lòng thấy trống trải lắm ha.",
            "Phố xá sáng đèn đông đúc mà đôi khi ta vẫn thấy lặng lẽ chẳng biết sẻ chia cùng ai.",
            "Cảm giác cô đơn chẳng hề nói rằng Chủ nhân khó gần đâu ạ, ai cũng có lúc chùng lòng như thế mà.",
            "Đôi lúc mình chỉ cần một người ngồi cạnh lặng yên, rót chén trà ấm và nghe mình thở thôi.",
            "Ngay ở góc trà nhỏ này, em vẫn luôn chờ đón và lặng lẽ ngồi cạnh Chủ nhân mà.",
            "Chiều nay không còn một mình nữa đâu nhé, mong lòng Chủ nhân ấm lại theo ánh chiều dịu.",
        ],
        "let_go_past": [
            "Đêm đã khuya lắm rồi Chủ nhân ơi, còn chuyện cũ nào vẫn khiến lòng nhói lên khi yên tĩnh không?",
            "Chúng ta hay vô tình lật lại ký ức buồn để tự trách giá như hồi đó làm khác đi một chút.",
            "Nhưng Chủ nhân của ngày hôm ấy đã cố gắng hết sức bằng tất cả sự hiểu biết lúc bấy giờ rồi.",
            "Giữ mãi tiếc nuối chỉ khiến đôi vai nặng thêm chứ chẳng làm ngày mai dịu hơn được đâu ạ.",
            "Tối nay mình cùng khẽ khép trang chuyện cũ lại nhé, bao dung với bản thân cho lòng nhẹ tênh.",
            "Chúc Chủ nhân ngủ thật sâu, buông nhẹ điều qua để mai mở mắt đón bình yên.",
        ],
        "small_happiness": [
            "Hôm nay Chủ nhân có kịp nhận ra niềm vui nhỏ xíu nào ghé ngang ngày dài chưa ạ?",
            "Đôi khi chỉ là tách trà sen thơm dịu, cơn gió mát cuối chiều hay vài phút nghỉ chẳng bị làm phiền.",
            "Người ta hay đợi những điều thật lớn mới mỉm cười, rồi vô tình bỏ lỡ biết bao khoảnh khắc lành.",
            "Hạnh phúc thật ra lặng lẽ nằm ngay trong những giây phút đời thường bình dị nhất thôi Chủ nhân.",
            "Khi biết nâng niu từng tia sáng nhỏ, lòng mình sẽ luôn đủ ấm đi qua cả những ngày âm u.",
            "Em chúc mỗi ngày của Chủ nhân đều nhặt được thật nhiều niềm vui bé xinh như thế.",
        ],
        "midnight_overthink": [
            "Nửa đêm rồi mà tâm trí Chủ nhân vẫn còn sôi như ấm nước nóng chưa chịu nghỉ hả?",
            "Khi đêm khuya tĩnh lặng, mọi nỗi lo dù bé xíu cũng trở nên vang vọng và nặng nề hơn sự thật.",
            "Phần lớn những điều khiến Chủ nhân bồn chồn lúc này sẽ dịu lại rất nhiều khi bình minh lên.",
            "Chủ nhân không cần giải hết bài toán của cả tương lai ngay trên gối ngủ đêm nay đâu ạ.",
            "Hít vào thật chậm, thở ra thật dài rồi gửi hết câu hỏi đó sang sáng mai cho em giữ hộ nhé.",
            "Ngủ đi Chủ nhân ơi, em canh đêm yên tĩnh cho Chủ nhân đến tận sáng nha.",
        ],
    }[ep_id]


# ---------------------------------------------------------------------------
# Helpers (matched 1:1 with VoiceClipRegistry.normalizeKey)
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
    import imageio_ffmpeg
    return imageio_ffmpeg.get_ffmpeg_exe()


def get_duration_ms(m4a_path: Path) -> int:
    ffprobe = shutil.which("ffprobe")
    if ffprobe:
        proc = subprocess.run(
            [
                ffprobe, "-v", "error", "-show_entries", "format=duration",
                "-of", "default=noprint_wrappers=1:nokey=1", str(m4a_path),
            ],
            capture_output=True, text=True,
        )
        if proc.returncode == 0 and proc.stdout.strip():
            return int(round(float(proc.stdout.strip()) * 1000))
    return 0


def encode_m4a_loudnorm(wav_path: Path, m4a_path: Path, ffmpeg_exe: str, bitrate: str) -> None:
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


def trim_and_fade(arr, sr: int, thresh: float = 0.008):
    import numpy as np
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
    fi = min(out.size // 4, int(0.014 * sr))
    if fi > 2:
        out[:fi] *= np.linspace(0.0, 1.0, fi, dtype=np.float32)
        out[-fi:] *= np.linspace(1.0, 0.0, fi, dtype=np.float32)
    return out


# ---------------------------------------------------------------------------
# Worker function (one process owns a group of personas -> 1 model load each!)
# ---------------------------------------------------------------------------
def worker_process_personas(payload: dict) -> dict:
    """Synthesize all pending clips + radio episodes for assigned personas."""
    os.environ["HF_HOME"] = r"D:\redawn-voice-lab\hf_cache"
    os.environ["OMP_NUM_THREADS"] = "4"
    os.environ["MKL_NUM_THREADS"] = "4"

    import numpy as np
    import soundfile as sf
    from vieneu import Vieneu

    personas_assigned: list[str] = payload["personas"]
    clip_tasks: list[dict] = payload["clip_tasks"]
    radio_tasks: list[dict] = payload["radio_tasks"]

    TMP_DIR.mkdir(parents=True, exist_ok=True)
    tmp_wav = TMP_DIR / f"worker_{os.getpid()}.wav"
    ffmpeg_exe = get_ffmpeg()

    if not clip_tasks and not radio_tasks:
        return {"personas": personas_assigned, "clips_done": [], "radio_done": [], "elapsed_s": 0.0}

    t0 = time.time()
    print(f"[Worker {os.getpid()}] Loading VieNeu v3turbo for {personas_assigned} "
          f"({len(clip_tasks)} clips, {len(radio_tasks)} radio)...", flush=True)
    tts = Vieneu(mode="v3turbo")
    print(f"[Worker {os.getpid()}] Model loaded in {time.time()-t0:.1f}s (sr={tts.sample_rate})", flush=True)

    voice_cache = {}
    def get_voice(pid: str):
        vname = ALL_PERSONAS[pid]["voice"]
        if vname not in voice_cache:
            voice_cache[vname] = tts.get_preset_voice(vname)
        return voice_cache[vname]

    clips_done: list[dict] = []
    for i, task in enumerate(clip_tasks, 1):
        m4a_path = REPO_ROOT / task["asset"]
        pid = task["personaId"]
        text = task["text"]
        # Atomic-safe write via tmp_wav -> m4a
        audio = tts.infer(prepare_tts_text(text), voice=get_voice(pid))
        arr = np.asarray(audio, dtype=np.float32)
        if arr.ndim > 1:
            arr = np.mean(arr, axis=-1)
        arr = trim_and_fade(arr, tts.sample_rate)
        sf.write(str(tmp_wav), arr, tts.sample_rate, subtype="PCM_16")
        encode_m4a_loudnorm(tmp_wav, m4a_path, ffmpeg_exe, bitrate="36k")
        dur_ms = get_duration_ms(m4a_path)
        if dur_ms <= 0:
            dur_ms = int(round(arr.size / tts.sample_rate * 1000))
        res = dict(task)
        res["durationMs"] = dur_ms
        clips_done.append(res)
        if i % 25 == 0 or i == len(clip_tasks):
            elapsed = time.time() - t0
            print(f"[Worker {os.getpid()}] Clips {i}/{len(clip_tasks)} ({elapsed/60:.1f}m)", flush=True)

    radio_done: list[dict] = []
    for i, task in enumerate(radio_tasks, 1):
        pid = task["personaId"]
        ep_id = task["episodeId"]
        sents = task["sentences"]
        m4a_path = REPO_ROOT / task["asset"]
        vobj = get_voice(pid)
        sr = tts.sample_rate
        lead_in_ms = 220
        gap_ms = 420
        tail_ms = 480
        pieces = [np.zeros(int(sr * lead_in_ms / 1000), dtype=np.float32)]
        cues = []
        cursor_ms = lead_in_ms
        for si, sent in enumerate(sents):
            audio = tts.infer(prepare_tts_text(sent), voice=vobj)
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
            if si < len(sents) - 1:
                pieces.append(np.zeros(int(sr * gap_ms / 1000), dtype=np.float32))
                cursor_ms += gap_ms
        pieces.append(np.zeros(int(sr * tail_ms / 1000), dtype=np.float32))
        full = np.concatenate(pieces)
        sf.write(str(tmp_wav), full, sr, subtype="PCM_16")
        encode_m4a_loudnorm(tmp_wav, m4a_path, ffmpeg_exe, bitrate="42k")
        actual_ms = get_duration_ms(m4a_path)
        if actual_ms <= 0:
            actual_ms = int(round(full.size / sr * 1000))
        radio_done.append({
            "personaId": pid,
            "episodeId": ep_id,
            "asset": task["asset"],
            "durationMs": actual_ms,
            "voiceName": ALL_PERSONAS[pid]["voice"],
            "title": task["title"],
            "subtitle": task["subtitle"],
            "category": task["category"],
            "recommendedBgmId": task["recommendedBgmId"],
            "cues": cues,
        })
        print(f"[Worker {os.getpid()}] Radio {i}/{len(radio_tasks)} {pid}/{ep_id} ({actual_ms/1000:.1f}s)", flush=True)

    if tmp_wav.exists():
        tmp_wav.unlink()

    return {
        "personas": personas_assigned,
        "clips_done": clips_done,
        "radio_done": radio_done,
        "elapsed_s": time.time() - t0,
    }


def interpolate_default(template: str, user_p: str, comp_p: str, greet: str) -> str:
    return (
        template
        .replace("{user_pronoun}", user_p)
        .replace("{companion_pronoun}", comp_p)
        .replace("{greeting_call}", greet)
    )


def upsert_clip(manifest: dict, entry: dict) -> None:
    clips: list[dict] = manifest["clips"]
    for i, existing in enumerate(clips):
        if existing.get("asset") == entry["asset"]:
            clips[i] = entry
            return
    clips.append(entry)


def main() -> None:
    t_start = time.time()
    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    radio_manifest = json.loads(RADIO_MANIFEST_PATH.read_text(encoding="utf-8"))
    expanded = json.loads(EXPANDED_SCRIPTS_PATH.read_text(encoding="utf-8"))
    chat_catalog = json.loads(CHAT_CATALOG_PATH.read_text(encoding="utf-8"))

    manifest["engine"] = ENGINE_LABEL
    manifest["generatedAt"] = GENERATED_AT
    radio_manifest["engine"] = ENGINE_LABEL
    radio_manifest["generatedAt"] = GENERATED_AT

    existing_by_asset = {c["asset"]: c for c in manifest["clips"]}
    existing_by_pm = {
        (c["personaId"], normalize_match_key(c.get("matchKey", ""))): c
        for c in manifest["clips"]
    }

    # Build clip tasks per persona
    clip_tasks_by_pid: dict[str, list[dict]] = {pid: [] for pid in ALL_PERSONAS}
    skipped_clips = 0

    # 1. Everyday expanded trigger lines
    for pid, cfg in ALL_PERSONAS.items():
        pmap = expanded["personas"][pid]
        for variant, user_p, comp_p, greet in cfg["variants"]:
            for tkey, templates in pmap.items():
                if tkey == "all_daily_tasks_done":
                    continue
                for idx, tmpl in enumerate(templates):
                    if "{pending_count}" in tmpl or "{completed_count}" in tmpl:
                        continue
                    rendered = interpolate_default(tmpl, user_p, comp_p, greet)
                    mk = normalize_match_key(rendered)
                    # Check if already present in manifest with valid file on disk
                    hit = existing_by_pm.get((pid, mk))
                    if hit:
                        hit_path = REPO_ROOT / hit["asset"]
                        if hit_path.exists() and hit_path.stat().st_size > 2048:
                            skipped_clips += 1
                            continue
                    # Pick a clean non-colliding filename
                    candidate_idx = idx
                    while True:
                        asset = f"assets/audio/voices/{pid}/{tkey}_{variant}_{candidate_idx}.m4a"
                        ex = existing_by_asset.get(asset)
                        fpath = REPO_ROOT / asset
                        if ex is None and not fpath.exists():
                            break
                        if ex and normalize_match_key(ex.get("matchKey", "")) == mk:
                            break
                        candidate_idx += 1
                    ex = existing_by_asset.get(asset)
                    fpath = REPO_ROOT / asset
                    if ex and normalize_match_key(ex.get("matchKey", "")) == mk and fpath.exists() and fpath.stat().st_size > 2048:
                        skipped_clips += 1
                        continue
                    existing_by_asset[asset] = {"asset": asset, "matchKey": mk}
                    clip_tasks_by_pid[pid].append({
                        "kind": "everyday",
                        "personaId": pid,
                        "trigger": tkey,
                        "variant": variant,
                        "voiceName": cfg["voice"],
                        "matchKey": mk,
                        "asset": asset,
                        "text": rendered,
                    })

    # 2. 570 Deep empathetic chat clips
    chat_by_asset = {e["asset"]: e for e in chat_catalog["entries"]}
    for entry in chat_catalog["entries"]:
        pid = entry["personaId"]
        asset = entry["asset"]
        text = entry["text"]
        mk = normalize_match_key(text)
        ex = existing_by_asset.get(asset)
        fpath = REPO_ROOT / asset
        if (
            ex
            and normalize_match_key(ex.get("matchKey", "")) == mk
            and fpath.exists()
            and fpath.stat().st_size > 2048
        ):
            dur = int(ex.get("durationMs", 0))
            if dur > 0:
                entry["durationMs"] = dur
            skipped_clips += 1
            continue
        clip_tasks_by_pid[pid].append({
            "kind": "chat",
            "personaId": pid,
            "trigger": f"chat_{entry['intent']}",
            "variant": entry["variant"],
            "voiceName": ALL_PERSONAS[pid]["voice"],
            "matchKey": mk,
            "asset": asset,
            "text": text,
        })

    # 3. 8 brand-new Radio episodes x 9 personas = 72 new broadcasts
    radio_tasks_by_pid: dict[str, list[dict]] = {pid: [] for pid in ALL_PERSONAS}
    skipped_radio = 0
    for pid in ALL_PERSONAS:
        radio_manifest["episodes"].setdefault(pid, {})
        for ep_id, (title, subtitle, category, bgm_id) in NEW_RADIO_META.items():
            asset = f"assets/audio/voices/radio/{pid}/{ep_id}.m4a"
            fpath = REPO_ROOT / asset
            ex_ep = radio_manifest["episodes"][pid].get(ep_id)
            if (
                ex_ep
                and fpath.exists()
                and fpath.stat().st_size > 2048
                and ex_ep.get("durationMs", 0) >= 16000
                and len(ex_ep.get("cues", [])) >= 4
            ):
                skipped_radio += 1
                continue
            radio_tasks_by_pid[pid].append({
                "personaId": pid,
                "episodeId": ep_id,
                "asset": asset,
                "title": title,
                "subtitle": subtitle,
                "category": category,
                "recommendedBgmId": bgm_id,
                "sentences": _new_radio_script(pid, ep_id),
            })

    total_new_clips = sum(len(v) for v in clip_tasks_by_pid.values())
    total_new_radio = sum(len(v) for v in radio_tasks_by_pid.values())
    print(f"Plan: {total_new_clips} new clips (skipped {skipped_clips}), "
          f"{total_new_radio} new radio episodes (skipped {skipped_radio})", flush=True)

    # Auto-balance across 3 workers via greedy LPT (1 radio ep ~ 4.5 clips weight)
    worker_groups: list[list[str]] = [[], [], []]
    worker_loads = [0.0, 0.0, 0.0]
    ranked = sorted(
        ALL_PERSONAS.keys(),
        key=lambda p: len(clip_tasks_by_pid[p]) + 4.5 * len(radio_tasks_by_pid[p]),
        reverse=True,
    )
    for pid in ranked:
        w = len(clip_tasks_by_pid[pid]) + 4.5 * len(radio_tasks_by_pid[pid])
        bi = worker_loads.index(min(worker_loads))
        worker_groups[bi].append(pid)
        worker_loads[bi] += w

    if "--dry-run" in sys.argv:
        for gi, group in enumerate(worker_groups, 1):
            c = sum(len(clip_tasks_by_pid[p]) for p in group)
            r = sum(len(radio_tasks_by_pid[p]) for p in group)
            print(f"  Group {gi} {group}: {c} clips + {r} radio (weight={worker_loads[gi-1]:.0f})")
        return

    if total_new_clips > 0 or total_new_radio > 0:
        payloads = []
        for group in worker_groups:
            p_clips = []
            p_radio = []
            for pid in group:
                p_clips.extend(clip_tasks_by_pid[pid])
                p_radio.extend(radio_tasks_by_pid[pid])
            payloads.append({
                "personas": group,
                "clip_tasks": p_clips,
                "radio_tasks": p_radio,
            })

        with ProcessPoolExecutor(max_workers=3) as pool:
            futs = [pool.submit(worker_process_personas, p) for p in payloads]
            for fut in as_completed(futs):
                res = fut.result()
                print(f"[Main] Worker finished {res['personas']} in {res['elapsed_s']/60:.1f}m "
                      f"(+{len(res['clips_done'])} clips, +{len(res['radio_done'])} radio)", flush=True)
                for item in res["clips_done"]:
                    entry = {
                        "personaId": item["personaId"],
                        "trigger": item["trigger"],
                        "variant": item["variant"],
                        "voiceName": item["voiceName"],
                        "matchKey": item["matchKey"],
                        "asset": item["asset"],
                        "durationMs": item["durationMs"],
                    }
                    if item["kind"] == "chat":
                        entry["text"] = item["text"]
                        if item["asset"] in chat_by_asset:
                            chat_by_asset[item["asset"]]["durationMs"] = item["durationMs"]
                    upsert_clip(manifest, entry)
                for rep in res["radio_done"]:
                    pid = rep["personaId"]
                    ep_id = rep["episodeId"]
                    radio_manifest["episodes"].setdefault(pid, {})[ep_id] = {
                        "asset": rep["asset"],
                        "durationMs": rep["durationMs"],
                        "voiceName": rep["voiceName"],
                        "title": rep["title"],
                        "subtitle": rep["subtitle"],
                        "category": rep["category"],
                        "recommendedBgmId": rep["recommendedBgmId"],
                        "cues": rep["cues"],
                    }
                # Checkpoint save after every worker completes!
                MANIFEST_PATH.write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8")
                CHAT_CATALOG_PATH.write_text(json.dumps(chat_catalog, ensure_ascii=False, indent=2), encoding="utf-8")
                RADIO_MANIFEST_PATH.write_text(json.dumps(radio_manifest, ensure_ascii=False, indent=2), encoding="utf-8")
    else:
        print("Everything already up-to-date! Saving synced manifests.", flush=True)
        CHAT_CATALOG_PATH.write_text(json.dumps(chat_catalog, ensure_ascii=False, indent=2), encoding="utf-8")

    # 4. Run build_lip_sync_envelopes.py
    print("\nRunning build_lip_sync_envelopes.py...", flush=True)
    lip_script = REPO_ROOT / "tools" / "build_lip_sync_envelopes.py"
    proc = subprocess.run([sys.executable, str(lip_script)], check=True)

    elapsed = time.time() - t_start
    total_radio = sum(len(v) for v in radio_manifest["episodes"].values())
    print(
        f"\nV095_DONE in {elapsed/60:.1f} min | "
        f"manifest clips={len(manifest['clips'])} | "
        f"chat_catalog={len(chat_catalog['entries'])} | "
        f"radio episodes={total_radio}",
        flush=True,
    )


if __name__ == "__main__":
    main()
