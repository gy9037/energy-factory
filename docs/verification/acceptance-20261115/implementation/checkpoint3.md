# Checkpoint 3 · LAY-MARK / LAY-OVERLAY

状态：review，非整体通过。Issue #15：https://github.com/gy9037/energy-factory/issues/15 。唯一产品执行者 /root/acceptance_fixes；继承Codex模型，精确后端型号未暴露；session与文件SHA256见 checkpoint3-source.json。无commit/PR/外发/GUI窗口；产品基线a465e382，加前两批及WRAP r1；本批相对冻结r1只有2文件。

## 根因与修改

详情与实际复现见 lay-diagnosis.md。g1_tag_pos 原只避当前锚点名义圆，实际邻格圆以及边缘clamp后几何未参与。现在 _mark_rect 由同一当前帧合法格与原定位计算得到实际绘制圆，供画圈和标签避让共用；草稿启用工具条fallback后，标签三个既有候选都避所有实际圆外4px。候选均失败时，将原标签全文转到已有CenterTitle；没有隐藏当前✓、移动圈、改变合法集合/命中或三栏。主视图未启用新工具条fallback，不因本次草稿规则隐藏额外标签。

标签转移保留原地图注记字体与13px字号（FieldView.LABEL_FS），不是使用CenterTitle原21px把注记放大；fallback清除后恢复原标题粗体与设置字号。字体刷新也保留这一继承关系。正常标题、正文、动作字号均不改。

layout全屏Backdrop改为现有R3.C_BG不透明底色，保持12px外边距、输入拦截、三栏/地图/底栏。Esc仍按原语义退出建造/取消移动，模态仍开；正常关闭按钮关闭。

## 实际验证

- lay-baseline-matrix.gd/json/log：旧版本240例（6组合×明暗×5锚点×4朝向），184例侵入圈外4px保护区。
- lay-stage3-matrix-final.gd/json/log + lay-stage3-baseline-comparison.json：新240例，0相交；144次转工具条均全文匹配。逐例legal_cells与mark_model全等，圆心/半径/显示集合没有改变。包含边缘clamp后的邻格圈。exit0。
- lay-stage3-check-r4.gd/json/log/geometry：真实建造、选中G1、键盘移动长标签、字体刷新、Esc退出/取消、正常关闭，12组合，576 checks / 0 failures，exit0，10965ms。先核实际标签或非空fallback、实际字体测宽、现有工具条内包络/间距、规划图例仍可见、圈完整，随后核Backdrop覆盖/alpha/输入模式。
- stage3-main-regression.gd/json/log：既有case_s3与case_s1d（主地图建造/移动、键盘坐标）247 checks / 0 failures，exit0，4219ms。

## 保留的失败与限制

第一版交互测试误选固定id1（草稿排序后实际为C1而非G1），456/12为测试fixture错误；已改按kind选G1，旧证据保留。r2随后发现真实边界：1280@150昼夜将移动标签放大为标题21px挤空提示，456/2；产品改为保留地图注记原字体后r3为480/0；加字体刷新重放后的最终r4为576/0。没有删除或掩盖失败。

当前完整资金/科技/土地图例在长名称时仍有既有短版fallback，此项属于下一批GEOM-LAY现字体复测，不能在本批宣称已解决。现有工具条fallback承接原标签；当前截图、圆角/底色实际视觉仍待独立GPU核阅。Headless日志保留既有macOS CA错误，正常exit不等于无ERROR。

冻结runtime：.local/energy-factory-collaboration/acceptance-fixes-20261115/stage3-project 。后续产品更改用新副本，不覆盖本批；源码diff与hash见checkpoint3-source.patch/json。
