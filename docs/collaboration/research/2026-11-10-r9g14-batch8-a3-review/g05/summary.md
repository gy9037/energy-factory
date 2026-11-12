# R9g14 第八批 A3 静态视觉复验 · g05 组小结

- 范围：A-INCOME-PENDING（5）、BUILD-INVALID（8）、BUILD-LOCKED（1），共 14 张；均为第八批 hash 与第七批不同的图（suite-r3r9g14b8-r2，HEAD 62537c90）。
- 方法：只用 Read/Write；每张 path 都实际看过（本组没有 hash 相同的重复图）；sha256 取自 todo.json，未由本人重算。设计图每页最多读 2 张（BUILD-LOCKED 只读 1 张）；before_path 读了 2 张（A-INCOME-PENDING 1280@125 day、BUILD-INVALID 1280@100 day）。
- 判定口径：A3 第 1 节（与效果图一致才算 PASS）；断行按 decisions §12.2 四条。

## 计数

| 页 | PASS | FAIL | PARTIAL | not-viewed |
|---|---|---|---|---|
| A-INCOME-PENDING | 0 | 5 | 0 | 0 |
| BUILD-INVALID | 0 | 8 | 0 | 0 |
| BUILD-LOCKED | 0 | 1 | 0 | 0 |
| **组内合计** | **0** | **14** | **0** | **0** |

FAIL 都来自既有的页面级设计差异：多出的新手教程横幅、场地标签位置、底栏主题段与“D3 · 可建地 · #2 C1”、BUILD-INVALID 多出的散热警告框和红色错误条、左栏末卡裁切、右栏头部结构等。这些差异不是本批改动造成的（见各 page-*.json）。

## 各项判定

- **W1/W2：resolved（只就本组而言）。** BUILD-INVALID 散热警告框改为“热量超过 100 后”后，8 张图都没有行首禁则标点，没有拆开数字与单位或拉丁/数字串，非段末行行尾也没有 ≥2 字空白。A-INCOME-PENDING 和 BUILD-LOCKED 的可见文字都是单行，四条均无问题。文案改动偏离原文，实现者已在 D8 §6 第 4 条列为需设计决定；本人不判定是否接受。
- **W3：not-in-group**（帮助页不在本组）。
- **B2：not-in-group。** 本组没有 B2 列出的滚动区。建造列表末卡被裁属 D8 §5 明列的不在范围项，所以不算 B2 未修。
- **B2b：not-in-group。**

## 第七批已知问题

- C2-R9g14B7-G10-02（警告框首行“超过”后 2–3 字行尾空白）：**resolved**。
- C2-R9g14B7-G10-01（“发/生”拆开）：**按 §12 不计**（汉字间断行）。
- 以下仍在，**not-resolved**，均不在第八批范围：
  - BUILD-INVALID 150% 左栏末卡只露上半
  - 150% 警告框文字仍是小字号
  - 两页的页面级差异

## 新差异

- **C2-R9g14B8-G05-01**（BUILD-INVALID，1920 六个变体，minor）：红色错误条“与已有设备 #2 重叠”左端图标被条左边框裁去；设计里也没有这个错误条。推断不是本批引起，但没有读第七批 1920 同位置图核对，归因待核。
- **C2-R9g14B8-G05-02**（BUILD-INVALID，minor）：警告框文字下方有约 1.5–2.5 行空白。与第七批 1280@100 day 对照，确认不是本批引起。
- 没有发现本批引起的回退：没有文字消失、截断，也没有布局跳动。

## 声明

- 本组结果由统筹与其他组合并核定。本组单独分账，不并入以下旧分账：
  - 580 图、538 FAIL
  - 第一批 180、第二批 204、第三批 108、第四批 132、第五批 216
  - 第六批 1147、第七批 541
- 所有发布门槛不受影响。本人不代批准、不签门槛，也不宣称“视觉通过”。
- 产物（g05 目录）：acceptance.json、page-A-INCOME-PENDING.json、page-BUILD-INVALID.json、page-BUILD-LOCKED.json、findings.json、summary.md。没有 commit、PR。
