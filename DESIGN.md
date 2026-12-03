---
version: alpha
name: EasyCut
description: Dark-first AI video editor. Indigo accent, elevated dark surfaces, gradient CTAs, layered shadows.
colors:
  # --- Dark-first palette (UI 默认，:root 即暗色) ---
  bg-base: "#0A0A0F"
  bg-elevated: "#12121A"
  bg-card: "#1A1A25"
  bg-hover: "#22222E"
  bg-input: "#16161F"
  text: "#F0F0F5"
  text2: "#A0A0B0"
  text3: "#707080"
  text4: "#505060"
  primary: "#6366F1"
  primary-light: "#818CF8"
  primary-dark: "#4F46E5"
  primary-fill: "#4F46E5"
  success: "#10B981"
  error: "#EF4444"
  error-fill: "#DC2626"
  warning: "#F59E0B"
  info: "#3B82F6"
  border: "#2A2A38"
  border-active: "#6366F1"
rounded:
  sm: 6px
  md: 8px
  lg: 12px
  xl: 16px
  full: 999px
spacing:
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 20px
  xxl: 24px
  xxxl: 32px
typography:
  display:
    fontFamily: -apple-system
    fontSize: 20px
    fontWeight: 600
    lineHeight: 1.25
    letterSpacing: "-0.02em"
  heading:
    fontFamily: -apple-system
    fontSize: 18px
    fontWeight: 600
    lineHeight: 1.3
    letterSpacing: "-0.02em"
  body:
    fontFamily: -apple-system
    fontSize: 16px
    fontWeight: 400
    lineHeight: 1.5
    letterSpacing: "0em"
  label:
    fontFamily: -apple-system
    fontSize: 14px
    fontWeight: 500
    lineHeight: 1.4
    letterSpacing: "0em"
  caption:
    fontFamily: -apple-system
    fontSize: 12px
    fontWeight: 400
    lineHeight: 1.4
    letterSpacing: "0em"
components:
  button-primary:
    backgroundColor: "{colors.primary-fill}"
    textColor: "#FFFFFF"
    typography: "{typography.body}"
    rounded: "{rounded.sm}"
    padding: 8px 14px
  button-gradient:
    backgroundColor: "{colors.primary-fill}"
    textColor: "#FFFFFF"
    typography: "{typography.body}"
    rounded: "{rounded.md}"
    padding: 10px 16px
  input:
    backgroundColor: "{colors.bg-input}"
    textColor: "{colors.text}"
    typography: "{typography.body}"
    rounded: "{rounded.sm}"
    padding: 8px 12px
  card:
    backgroundColor: "{colors.bg-card}"
    textColor: "{colors.text}"
    typography: "{typography.heading}"
    rounded: "{rounded.md}"
    padding: 16px
  card-elevated:
    backgroundColor: "{colors.bg-elevated}"
    textColor: "{colors.text}"
    typography: "{typography.heading}"
    rounded: "{rounded.lg}"
    padding: 20px
  sidebar:
    backgroundColor: "{colors.bg-elevated}"
    textColor: "{colors.text2}"
    rounded: "0px"
    padding: 16px
  badge:
    backgroundColor: "{colors.primary-fill}"
    textColor: "#FFFFFF"
    typography: "{typography.caption}"
    rounded: "{rounded.full}"
    padding: 2px 8px
  chip-warning:
    backgroundColor: "{colors.warning}"
    textColor: "#000000"
    typography: "{typography.caption}"
    rounded: "{rounded.full}"
    padding: 2px 8px
  chip-error:
    backgroundColor: "{colors.error-fill}"
    textColor: "#FFFFFF"
    typography: "{typography.caption}"
    rounded: "{rounded.full}"
    padding: 2px 8px
  chip-success:
    backgroundColor: "{colors.success}"
    textColor: "#000000"
    typography: "{typography.caption}"
    rounded: "{rounded.full}"
    padding: 2px 8px
---

# EasyCut 设计系统

## Overview

EasyCut 是**暗色优先**的 AI 视频剪辑工作台。与 resume-craft 的 Apple-minimal 不同，它走**深色编辑器**路线：近黑背景、靛蓝（`#6366F1`）accent、渐变主 CTA、分层阴影——像一台专业调色/剪辑软件的控制台，而不是一张白纸。

视觉语言：**暗色画布 `#0A0A0F` 托起抬升面板 `#1A1A25`，唯一的品牌色是靛蓝 `#6366F1`**（`--primary`），主按钮用靛蓝→浅靛渐变，卡片有 `--shadow-sm/md/lg` 分层。密度高、控件多（视频参数、LUT、模板、预设），但用层级而非边框分区。

> **已知缺陷（记录）**：`toggleTheme()` 会翻转 `data-theme`，但 CSS **只定义了 `:root` 的暗色值，没有 `[data-theme="light"]` 覆盖块**——因此「浅色」切换目前不改任何颜色（回退到 `:root` 暗色）。`assets/css/tokens.css` 定义了一套 `--bg/--text/--primary`（蓝 `#2563EB`）令牌，但 **UI 并未引用它**（UI 用自己内联的 `--bg-*/--text*` 变量）。两者是两套独立系统，需在后续统一。

## Colors

### Accent（靛蓝，唯一品牌色）

- **primary `#6366F1`** — 唯一品牌 accent。主按钮、激活态、边框激活、进度条、选中态。与白字对比度约 4.7:1（AA）。
- **primary-light `#818CF8`** — 渐变终点、hover 提亮、次要强调。
- **primary-dark `#4F46E5`** — 按压/深色态。

### Surface（暗色层级）

- **bg-base `#0A0A0F`** — 页面画布，近黑。
- **bg-elevated `#12121A`** — 侧栏、抬升层。
- **bg-card `#1A1A25`** — 卡片。
- **bg-hover `#22222E`** — hover 态。
- **bg-input `#16161F`** — 输入框底。

### Text

- **text `#F0F0F5`** — 主文字（亮，暗底上 14.7:1）。
- **text2 `#A0A0B0`** — 次级。
- **text3 `#707080`** — 辅助/占位。
- **text4 `#505060`** — 最弱（仅大号/装饰）。

### 语义色

success `#10B981` / warning `#F59E0B` / error `#EF4444` / info `#3B82F6`。深色底上语义色需配深/浅文字以过 AA（`chip-warning`/`chip-success` 用近黑字，`chip-error` 用白字）。

### Border

- **border `#2A2A38`** — 分隔线、描边。
- **border-active `#6366F1`** — 激活/聚焦描边（用 primary，不用第二色）。

## Typography

系统字体栈：`-apple-system, BlinkMacSystemFont, "PingFang SC", "Microsoft YaHei", Inter, sans-serif`。无 webfont。

| Role | Size | Weight | 用途 |
|---|---|---|---|
| display | 20px | 600 | 页头、大数字 |
| heading | 18px | 600 | 卡片/区块标题 |
| body | 16px | 400 | 正文、按钮、输入值 |
| label | 14px | 500 | field label |
| caption | 12px | 400 | 微标注、辅助 |

## Layout Principles

- **单栏工作台**：左侧固定工具/参数面板（`--sidebar-width: 240px`，折叠 72px）+ 右侧内容区。
- **间距**：4 的倍数（4/8/12/16/20/24/32）。卡片内边距 16–20px，分组 24px。
- **高度**：控件 36–40px，主 CTA 稍高。

## Elevation & Depth

本系统**使用阴影**（区别于 resume-craft 的零阴影）：

- **shadow-sm** `0 2px 8px rgba(0,0,0,.2)` — 卡片。
- **shadow-md** `0 4px 16px rgba(0,0,0,.3)` — 抬升面板、浮层。
- **shadow-lg** `0 8px 32px rgba(0,0,0,.4)` — 模态、抽屉。

深度来源：近黑画布 vs 抬升面板的亮度差 + 上述阴影 + 主 CTA 渐变。

## Shapes

- 卡片 8px、抬升 12px、大浮层 16px、按钮/输入 6px、胶囊 999px。
- **主 CTA 用渐变**（`linear-gradient(135deg, primary, primary-light)`）——这是 EasyCut 的视觉身份，**不要**套用 resume-craft 的「零渐变」规则。

## Components

- **button-primary** — 靛蓝实底白字 6px 圆角。
- **button-gradient** — 主 CTA：靛蓝→浅靛渐变，10×16px 内边距。
- **input** — `bg-input` 底、6px 圆角、`border` 描边；聚焦描边变 `primary`。
- **card** / **card-elevated** — 8px/12px 圆角，`bg-card`/`bg-elevated` 底 + `shadow-sm`/`shadow-md`。
- **sidebar** — `bg-elevated` 面板，右侧折叠按钮，`--sidebar-width` 240/72px。
- **badge** — 靛蓝胶囊白字；语义 chip 用 success/warning/error。

## Do's and Don'ts

- **Do** 用靛蓝 `#6366F1` 作唯一品牌 accent；hover 用 `#818CF8`。
- **Do** 深色控件在近黑画布上用抬升面板 + 阴影分层。
- **Do** 聚焦/激活描边用 `border-active`（= primary），不引入第二色。
- **Do** 语义色配深/浅文字过 AA（warn/success 配近黑字，error 配白字）。
- **Don't** 引入第二个品牌色（青/紫/绿只作语义色）。
- **Don't** 把主 CTA 改成平铺纯色（渐变是身份）；但次要按钮可平铺。
- **Don't** 用 `assets/css/tokens.css` 的 `--bg/--text/--primary`——那是未接线的一套，改它不生效；改 UI 内联的 `:root` 变量才生效。
- **Don't** 假设主题切换有浅色模式——当前只有暗色 palette，浅色切换无效果（见 Overview 已知缺陷）。
