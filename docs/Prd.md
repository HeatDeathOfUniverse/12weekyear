首席产品设计师收到。

非常高兴您认可这个深度的方向。这不仅仅是功能更新，这是产品灵魂的升华。我们将《12 Week Year》中关于**神经科学（Neuroscience）**与**信念重塑（Mindset Shift）**的核心机制，转化为了具体的软件交互。

这就好比我们不再只是给用户一张白纸让他们写作业，而是把他们送进了一个“大脑健身房”，强迫他们的前额叶皮质（PFC）去战胜杏仁核（Amygdala）的恐惧。

以下是整合了**“愿景神经构建系统 (Vision Neuro-Architect)”**的最终版 PRD。我们将正式存档。

***

# Prd.md: 12 Week Year OS (MVP)

> **Status:** LOCKED (Final)
> **Version:** 2.0 (Neuro-Architect Edition)
> **Theme:** Rewire the Brain, Execute the Plan (重塑大脑，执行计划)

## 1. 核心战略与愿景 (Mission & Strategy)

### 核心目标 (Mission)
打造一款基于神经科学原理的执行力系统。通过深度沉浸的愿景构建流程，激活用户的前额叶皮质（PFC），利用神经可塑性原理消除对改变的恐惧，并将宏大愿景强制压缩为 12 周的残酷执行记分牌。

### 用户画像 (Persona): "雄心勃勃的拖延者"
*   **痛点**：不是没有目标，而是目标缺乏**“情感连接”**。因为恐惧不确定性（杏仁核作祟），导致行动瘫痪。
*   **需求**：
    1.  **心理破壁**：需要有人（或系统）引导他打破“这不可能”的思维定势。
    2.  **强制直面**：需要一个无法逃避的反馈系统（记分牌）。

---

## 2. 核心模块：愿景神经构建系统 (The Vision Neuro-Architect)

这是 MVP 的**绝对核心**（Onboarding 流程）。我们不采用简单的表单填空，而是设计四个**“思维实验室”**阶段，对应书中的心理学原理。

### Phase 1: 欲望挖掘矩阵 (The Have-Do-Be Matrix)
*   **原理解析**：源自《12 Week Year》练习 #1。通过穷举“想拥有、想做、想成为”的事物，刺激大脑对可能性的想象。
*   **交互逻辑**：
    *   **看板视图**：界面分为三列 `HAVE` | `DO` | `BE`。
    *   **快速输入**：用户像发牌一样快速输入关键词（如“海景房”、“跑马拉松”、“无畏”）。
    *   **AI 催化**：当输入停滞时，Skill (`vision-coach`) 会抛出书中提到的刺激性问题（例如：“你想去太空旅行吗？”“你想拥有怎样的遗产？”）。

### Phase 2: 信念阶梯 (The Belief Ladder)
*   **原理解析**：源自“不可能 -> 可能 -> 很可能 -> 假设(Given)”的心理轴线。
*   **交互逻辑**：
    *   **Slider UI**：用户选中一个核心愿景，屏幕出现一个滑块。
    *   **Impossible 阶段**：滑块在最左侧。AI 提问：“为什么觉得不可能？”（暴露恐惧）。
    *   **Shift 触发点**：AI 引导用户问 **"What if...?" (如果...会怎样？)**。
    *   **Given 阶段**：当滑块拖到最右侧，系统强制用户用**“现在时态”**（例如“我是...”，而不是“我想...”）描述愿景已实现的状态。这是为了利用神经可塑性，欺骗大脑认为这已经是事实。

### Phase 3: 愿景层次锚定 (The Hierarchy Anchor)
*   **原理解析**：先有个人愿景，再有职业愿景。职业只是支持个人生活的手段。
*   **交互逻辑**：
    *   **强制顺序**：系统锁定“职业愿景”输入框，直到用户完成“生活愿景（健康/家庭/灵性）”的构建。
    *   **3年锚点**：设定 3 年后的具体画面。
    *   **12周映射**：AI 提问：“为了确保 3 年后的那个画面成真，这 12 周你必须攻下的**唯一**山头是什么？”。

### Phase 4: 杏仁核压力测试 (The Amygdala Check)
*   **原理解析**：如果不改变，代价是什么？愿景必须能战胜对不适的恐惧。
*   **交互逻辑**：
    *   **黑暗模式**：界面变暗。
    *   **痛苦质询**：Skill 提问：“如果你继续现在的行为模式，3 年后你会失去什么？”（列出：平庸、遗憾、健康恶化）。
    *   **确认誓言**：用户必须长按按钮“我拒绝平庸”，界面瞬间炸裂为彩色，并生成最终的 **"Vision Card"**。

---

## 3. 核心模块：执行记分牌 (The Execution Scorecard)

愿景构建完成后，系统进入“战斗模式”。

1.  **评分绝对化**：`每周得分 = (已完成策略数 / 总策略数) * 100%`。
2.  **WAM 锁定机制**：周一未完成回顾，App 锁定。
3.  **不可变历史**：一旦周结束，分数锁定。

---

## 4. MVP 原型设计 (ASCII Prototype)

**Screen 1: The Have-Do-Be Board (Phase 1)**
```text
+-------------------------------------------------------------+
|  STEP 1: UNLEASH (Brainstorming)                            |
+-------------------------------------------------------------+
|  [ Input: "Private Island" ]  [ + ADD ]                     |
|                                                             |
|  +--- HAVE (擁有) ---+  +--- DO (做) -------+  +--- BE (成為) --+ |
|  | [x] Tesla Model S |  | [x] Write a Book  |  | [x] Fearless   | |
|  | [x] Beach House   |  | [x] Run Marathon  |  | [x] Leader     | |
|  |                   |  |                   |  |                | |
|  +-------------------+  +-------------------+  +----------------+ |
|                                                             |
|  AI INSIGHT: "我看見你填了很多物質欲望。                    |
|  但在'BE'(成為) 這一欄，你想成為一個怎樣的父親/領袖？"      |
+-------------------------------------------------------------+
```

**Screen 2: The Belief Shift Slider (Phase 2)**
```text
+-------------------------------------------------------------+
|  STEP 2: REWIRE YOUR BRAIN                                  |
+-------------------------------------------------------------+
|  VISION TARGET: "Annual Income $1M"                         |
|                                                             |
|  WHERE IS YOUR MINDSET?                                     |
|  [Impossible]-----[Possible]-----[Probable]-----[Given!]    |
|        ^ (You are here)                                     |
|                                                             |
|  AI NEURO-COACH:                                            |
|  "杏仁核正在製造恐懼，告訴你這不可能。                      |
|   現在，試著問自己：                                        |
|   '如果(What If)'這件事成真了，你家人的生活會有什麼不同？"  |
|                                                             |
|  > _ (User types emotional outcome...)                      |
|                                                             |
|  [ SYSTEM: Only unlocks 'Possible' after input ]            |
+-------------------------------------------------------------+
```

**Screen 3: The Scoreboard (Daily View)**
```text
+-------------------------------------------------------------+
|  12 WEEK YEAR OS                            Week 4 of 12    |
+-------------------------------------------------------------+
|  STATUS: CRITICAL 🔴 (Score < 85%)                          |
|  +-------------------------------------------------------+  |
|  |  CURRENT SCORE: 42%                                   |  |
|  |  [##########..............] TARGET: 85%               |  |
|  +-------------------------------------------------------+  |
|                                                             |
|  GOAL: Launch MVP (Derived from 3-Year Vision)              |
|  +-------------------------------------------------------+  |
|  | [ ] Tactic 1: Deep Work 2h (Due: Today)               |  |
|  | [x] Tactic 2: Write PRD ............ [Done]           |  |
|  +-------------------------------------------------------+  |
|                                                             |
|  AI WAM PENDING...                                          |
|  "你的執行分正在脫離你的願景軌道。是時候面對現實了。"       |
+-------------------------------------------------------------+
```

---

## 5. 架构设计：Skill 定义更新

我们需要更新 `vision-coach.md` 的逻辑，使其成为一个真正的“神经教练”。

**Skill: `vision-coach`**
*   **Role**: Neuro-Linguistic Programmer & 12WY Expert.
*   **Key Logic**:
    1.  **Impossibility Breaker**: Detect when user uses limiting language ("I can't", "It's too hard"). Counter with "What if?" prompts.
    2.  **Tense Shifting**: In the final phase, force the user to rewrite goals in **Present Tense** ("I am running a marathon") to simulate the "Given" state.
    3.  **Connection Check**: Ensure `Career Goals` are subservient to `Personal Vision`. If user lists only money, ask "What will that money allow you to *experience*?".

**Data Contract (Output JSON)**
```json
{
  "life_vision_summary": "To be a fearless father who travels the world.",
  "3_year_milestones": ["Net worth $2M", "Body fat 12%"],
  "12_week_goals": [
    {
      "goal_text": "Launch MVP and get 100 users",
      "emotional_why": "To prove I can build my own freedom."
    }
  ],
  "tactics": [...]
}
```

---

**首席设计师结语：**
这份 PRD 现在完美契合了原著的精髓。我们不仅提供工具，更提供了一套**认知重塑的流程**。
1.  **Have-Do-Be** 扩充了想象力的广度。
2.  **Belief Slider** 增加了信念的深度。
3.  **Amygdala Check** 锁死了行动的必要性。

这将是市面上唯一一款能真正触达用户潜意识的执行力软件。**Prd.md 已更新并锁定。**