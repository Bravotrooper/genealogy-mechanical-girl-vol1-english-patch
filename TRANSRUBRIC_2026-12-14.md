# TransRubric — genealogy_patch

- Corpus: `C:\Users\Primary\Projects\The Genealogy Woven by a Mechanical Girl Vol. 1 - Riona's Sperm Extraction Laboratory-patch`
- Coverage: 5,329 translated units (live game == patch repo, 380/380 files byte-identical)
- Blocks judged: 5 (81 consecutive lines)
- **Mean 92 / median 96 / min 84 / max 98** (stdev 5.8)
- Issue severity: {'trivial': 3, 'minor': 3}

Method: Tencent Hunyuan Hy-MT3 TransRubric — official `RUBRIC_DRAFT_PROMPT` per block, then `TRANSLATION_JUDGE_PROMPT` pointwise scoring (0–100). Judge: `opencode/deepseek-v4.1-flash-free`. Sampling: 5 blocks x <=18 consecutive units from 5 different batches (map script + key config), seed 20261214.

## Block scores

| Block | Context | Lines | Score | Issues |
| --- | --- | --- | --- | --- |
| genealogy_b1 | data/bin/map/003.map#E0/P0/C10/B0 (opening scene) | 16 | **96** | 1 |
| genealogy_b2 | data/bin/map/003.map#E0/P0/C49/B0 (collar scene) | 15 | **96** | 1 |
| genealogy_b3 | data/bin/map/003.map#E6/P0/C0/B2 (transfer scene) | 16 | **84** | 2 |
| genealogy_b4 | src/class Window_KeyConfig.rb#L32#Q1 (key config labels) | 17 | **98** | 0 |
| genealogy_b5 | src/class Window_KeyConfig.rb#L90#Q1 (key rebind help text) | 17 | **86** | 2 |

## genealogy_b1 — data/bin/map/003.map#E0/P0/C10/B0 (opening scene) (score 96, confidence 0.85)

剧情信息、百分比、等待标记与断行结构全部保留，说话人归属正确，语气分层清楚；仅引号风格不统一，无实质错误。

- [target_language_quality/trivial/word/style] 同一段内引号风格不统一：「“コレ”」译为 'this'（单引号），而「“首輪”」在同一区块译为 "collar"（双引号），属排版一致性问题。

## genealogy_b2 — data/bin/map/003.map#E0/P0/C49/B0 (collar scene) (score 96, confidence 0.85)

电击项圈的威胁与物化语气准确，断行与标记保留；仅引号/波浪号排版不一致，无意义错误。

- [instruction_following/trivial/word/style] 「“首輪”よ」译为 "collar"（双引号）、「コレ」译为 this（无引号），引号与全角波浪号「はーい→Okaay～」的排版处理前后不一致。

## genealogy_b3 — data/bin/map/003.map#E6/P0/C0/B2 (transfer scene) (score 84, confidence 0.8)

主线信息（目的地、任务、转送）完整，标签与语气存在两处局部问题：战斗标签漏译「戦闘」，Aria 台词出现明显书面腔。

- [completeness/minor/word/supporting] 场景标签「乳誘惑戦闘」译为「Breast Seduction」，漏掉「戦闘／Battle」，标签含义由战斗场景变成单纯诱惑。
- [target_language_quality/minor/sentence/supporting] #9「んなわけないでしょ？…ちゃんとデータにも出てるんだから」译为「That cannot be it. It is clearly showing in the data.」，语气过于书面（cannot be / It is），与 Aria 干脆的口吻不符，且第二句缺少主语所指。

## genealogy_b4 — src/class Window_KeyConfig.rb#L32#Q1 (key config labels) (score 98, confidence 0.85)

17行标签短小准确，\C[3] 控制码全部保留，带色版与纯文本版译法完全一致，UI 长度适合按钮，未见错误。

- No concrete issue found.

## genealogy_b5 — src/class Window_KeyConfig.rb#L90#Q1 (key rebind help text) (score 86, confidence 0.8)

帮助文本整体可读、控制码保留、重复句一致；改键说明压缩掉「想指定的键」这一限定，另有轻微生硬措辞。

- [completeness/minor/clause/supporting] 「点滅時に指定したいキーを入力で変更できます」译为「press a key when it flashes」，省略了「指定したい（the key you want to assign）」，改键步骤的关键限定丢失。
- [target_language_quality/trivial/phrase/style] 「Press confirm」与「Returns to option selection.」偏生硬，UI 帮助文本通常用「Press the Confirm key」「Return to the options menu」。

## Caveats

- Block-level judgement: each block is scored once as one candidate translation, so a single error lowers the score of its whole block.
- No reference translation exists for these game scripts; adequacy is judged against the Japanese source and the task prompt (line breaks, brackets and control codes preserved).
- Sampling, not an exhaustive audit: defects outside the sampled blocks are not counted.
