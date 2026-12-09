# 逐图静态复核

状态：review。当前仅凭已实际查看的 70 张原PNG登记具体范围；完整矩阵自动检查不等于逐图验收。全部SHA256见 static-visual-review.json。没有启动引擎、改产品或应用候选。

新增反例：stage4移动预览同时显示“先选建筑”；候选DEV筛选空态图标被裁、首屏半条仍未解决。文案F04 1280@150首屏未拍到待审地形正文，需要补滚到底的before/after。

## 已检查图片

|原图|核阅范围|结论|说明|
|---|---|---|---|
|core-3/screens/HISTORY-complete-1280-100-day.png|GUI-V01历史内容与装饰图标|no_issue_observed|此前已实际看原图；标题铃铛保留，正文无旧装饰图标遮盖；只对这四张实际截图作可见性结论。|
|core-3/screens/HISTORY-complete-1280-150-day.png|GUI-V01历史内容与装饰图标|no_issue_observed|此前已实际看原图；标题铃铛保留，正文无旧装饰图标遮盖；只对这四张实际截图作可见性结论。|
|core-3/screens/HISTORY-empty-1280-150-night.png|GUI-V01历史内容与装饰图标|no_issue_observed|此前已实际看原图；标题铃铛保留，正文无旧装饰图标遮盖；只对这四张实际截图作可见性结论。|
|core-3/screens/HISTORY-complete-1920-150-night.png|GUI-V01历史内容与装饰图标|no_issue_observed|此前已实际看原图；标题铃铛保留，正文无旧装饰图标遮盖；只对这四张实际截图作可见性结论。|
|final-1-stage4-project/screens/LAY-final-build-1280-125-day.png|LAY标签/合法标记与遮罩|no_issue_observed|工具条标签与地图圆标分离；底部及外边距未见旧状态文字透出。不是全部12组合签验收。|
|final-1-stage4-project/screens/LAY-final-build-1280-125-night.png|LAY标签/合法标记与遮罩|no_issue_observed|工具条标签与地图圆标分离；底部及外边距未见旧状态文字透出。不是全部12组合签验收。|
|final-1-stage4-project/screens/LAY-final-build-1280-150-day.png|LAY标签/合法标记与遮罩|no_issue_observed|工具条标签与地图圆标分离；底部及外边距未见旧状态文字透出。不是全部12组合签验收。|
|final-1-stage4-project/screens/LAY-final-build-1920-150-night.png|LAY标签/合法标记与遮罩|no_issue_observed|工具条标签与地图圆标分离；底部及外边距未见旧状态文字透出。不是全部12组合签验收。|
|final-1-stage4-project/screens/LAY-final-move-1280-125-day.png|LAY移动提示与标记|visible_counterexample|当前对象已是移动预览且地图有移动对象，但图例仍提示先选建筑；1920右侧同时明确可以放下。标签未盖圆标，语义仍矛盾。|
|final-1-stage4-project/screens/LAY-final-move-1280-150-night.png|LAY移动提示与标记|visible_counterexample|当前对象已是移动预览且地图有移动对象，但图例仍提示先选建筑；1920右侧同时明确可以放下。标签未盖圆标，语义仍矛盾。|
|final-1-stage4-project/screens/LAY-final-move-1920-100-day.png|LAY移动提示与标记|visible_counterexample|当前对象已是移动预览且地图有移动对象，但图例仍提示先选建筑；1920右侧同时明确可以放下。标签未盖圆标，语义仍矛盾。|
|final-1-stage4-project/screens/NOTICE-final-1280-100-day.png|NOTICE单行与状态条|no_issue_observed|四张正文单行、没有多行撑高；1280省略号可见，1920全文可见。截图不能证明hover；原生hover由父协调者另提供。|
|final-1-stage4-project/screens/NOTICE-final-1280-125-day.png|NOTICE单行与状态条|no_issue_observed|四张正文单行、没有多行撑高；1280省略号可见，1920全文可见。截图不能证明hover；原生hover由父协调者另提供。|
|final-1-stage4-project/screens/NOTICE-final-1280-150-night.png|NOTICE单行与状态条|no_issue_observed|四张正文单行、没有多行撑高；1280省略号可见，1920全文可见。截图不能证明hover；原生hover由父协调者另提供。|
|final-1-stage4-project/screens/NOTICE-final-1920-150-day.png|NOTICE单行与状态条|no_issue_observed|四张正文单行、没有多行撑高；1280省略号可见，1920全文可见。截图不能证明hover；原生hover由父协调者另提供。|
|n7-1/screens/BUILD-INVALID-1280-150-day-top.png|N7主建造首屏|no_issue_observed|四整卡纵向完整；此结论不签卡片水平长文本。|
|n7-1/screens/BUILD-INVALID-1920-125-night-top.png|REASON原因竖条|no_issue_observed|左红装饰竖条可见，与原因文字分离。|
|n7-1/screens/BUILD-INVALID-1280-150-day-end.png|N7主建造末屏|no_issue_observed|最后四卡纵向整卡，实验基地末卡底边完整；长锁定条件横向显示受限未在本范围关闭。|
|n7-1/screens/BUILD-INVALID-1280-150-day-middle.png|N7自由滚动中途|expected_partial|滚动区上下出现半卡；明确为中途像素位置，按要求记录而不误报端点失败。|
|n7-1/screens/FLOW-CANCEL-REPAIR-1920-150-day-top.png|N7供电节点第一排底框|pixel_verified_partial_scope|此前实际看图且六个昼夜节点底边直线段对middle逐像素相同，y841边框存在，详fcr-node-bottom-pixels.json；未扩展到圆角每像素。|
|n7-1/screens/FLOW-CANCEL-REPAIR-1920-150-night-end.png|N7维修末屏供电图|no_issue_observed|末屏六节点、箭头及底框完整可见；取消维修确认框本身全文及两按钮完整。滚动区顶部前一张卡部分留存，正文未横切。|
|n7-1/screens/FLOW-CANCEL-REPAIR-1280-150-day-top.png|N7维修首屏|limited_visibility|取消维修对话框完整；底层设备参数大部分被模态框遮挡，仅凭此PNG不能单独签底层卡片完整性。|
|n7-1/screens/LAY-01-diff-1280-150-day-end.png|N7差额末屏|no_issue_observed|差额最后两行接入站、朝向完整；这是stage2旧基线，仍可见底层状态文字从外边距透出，不误作stage4遮罩失败。|
|final-1-stage4-project/screens/TOUR-final-1280-150-day-progress0-top.png|N7教程导览top|limited_pass|首屏/末屏整行，末屏TUT08及操作按钮完整；中途允许自由滚动。原边界尾白E2已知仍未通过，图不代替该审查。|
|final-1-stage4-project/screens/TOUR-final-1280-150-day-progress0-middle.png|N7教程导览middle|limited_pass|首屏/末屏整行，末屏TUT08及操作按钮完整；中途允许自由滚动。原边界尾白E2已知仍未通过，图不代替该审查。|
|final-1-stage4-project/screens/TOUR-final-1280-150-day-progress0-end.png|N7教程导览end|limited_pass|首屏/末屏整行，末屏TUT08及操作按钮完整；中途允许自由滚动。原边界尾白E2已知仍未通过，图不代替该审查。|
|copy-1-copy-candidate-r2-project/screens/COPY-H04-1280-150-day.png|未批准文案候选可见性|no_issue_observed|正文科研不降低收益不落单；导航/末位操作完整。 不代表用户已批准文案，不代表所有before逐图人工比较。|
|copy-1-copy-candidate-r2-project/screens/COPY-H05-1280-150-day.png|未批准文案候选可见性|no_issue_observed|逐座升级规则正文、等级/乘数、末位操作完整；段末取整三字整行。 不代表用户已批准文案，不代表所有before逐图人工比较。|
|copy-1-copy-candidate-r2-project/screens/COPY-SET-DAY-1280-150-day.png|未批准文案候选可见性|no_issue_observed|所有设置分组、未保存提示与末位按钮完整。 不代表用户已批准文案，不代表所有before逐图人工比较。|
|copy-1-copy-candidate-r2-project/screens/COPY-SET-DAY-1920-150-day.png|未批准文案候选可见性|no_issue_observed|解释/来源行/本次有效提示完整，未见裁字。 不代表用户已批准文案，不代表所有before逐图人工比较。|
|copy-1-copy-candidate-r2-project/screens/COPY-SET-MIXED-1280-125-day.png|未批准文案候选可见性|no_issue_observed|自动主题说明和启动参数来源完整，来源行换行可读。 不代表用户已批准文案，不代表所有before逐图人工比较。|
|copy-1-copy-candidate-r2-project/screens/COPY-SET-MIXED-1280-150-day.png|未批准文案候选可见性|no_issue_observed|自动主题说明和本会话来源完整，来源行换行可读。 不代表用户已批准文案，不代表所有before逐图人工比较。|
|copy-1-copy-candidate-r2-project/screens/COPY-REG-DETAIL-1920-100-day.png|未批准文案候选可见性|no_issue_observed|地形段原文与区域经营段完整可见。 不代表用户已批准文案，不代表所有before逐图人工比较。|
|copy-1-copy-candidate-r2-project/screens/COPY-REG-LOCKED-1920-150-day.png|未批准文案候选可见性|no_issue_observed|启用之后整段未裁剪，科技/资金条件完整。 不代表用户已批准文案，不代表所有before逐图人工比较。|
|copy-1-copy-candidate-r2-project/screens/COPY-FLOW-ACTIVATE-1920-150-day.png|未批准文案候选可见性|no_issue_observed|启用确认正文三行和两按钮完整；仅为显示核验，未执行启用。 不代表用户已批准文案，不代表所有before逐图人工比较。|
|copy-1-copy-candidate-r2-project/screens/COPY-F04-1280-150-day.png|未批准文案候选可见性|evidence_gap|待审地形正文在屏外，首屏图不能验证该处实际显示；须后续补滚到底before/after。 不代表用户已批准文案，不代表所有before逐图人工比较。|
|copy-1-copy-candidate-r2-project/screens/COPY-F04-1920-125-day.png|未批准文案候选可见性|no_issue_observed|岩峡崖壁地形段可见完整，末行收费二字加句号完整。 不代表用户已批准文案，不代表所有before逐图人工比较。|
|copy-1-copy-candidate-r2-project/screens/COPY-TOUR-1280-150-day-top.png|未批准文案候选可见性|no_issue_observed|导览标题完整，41格作为整单位另起一行，未拆数字/单位。 不代表用户已批准文案，不代表所有before逐图人工比较。|
|copy-1-copy-candidate-r2-project/screens/COPY-TOUR-1280-150-day-middle.png|未批准文案候选可见性|no_issue_observed|六场地费用/科技、全部定位按钮可见；数值单位未拆。 不代表用户已批准文案，不代表所有before逐图人工比较。|
|copy-1-copy-candidate-r2-project/screens/COPY-TOUR-1280-150-day-end.png|未批准文案候选可见性|no_issue_observed|TUT01至08各整行，末位TUT08/操作按钮完整。 不代表用户已批准文案，不代表所有before逐图人工比较。|
|geometry-1-stage4-project/screens/GEO-DEV-top-1280-150-day.png|几何候选DEV首屏|visible_counterexample|此前实际看图：基线第4条/候选第3条半露；候选未解决既有半行，不能误标全新回退。|
|geometry-1-stage4-project/screens/GEO-DEV-empty-1280-150-day.png|几何候选DEV筛选空态|baseline_no_issue|此前实际看图：top→end→筛选0结果后，候选空态图标上半被切，基线完整；确认候选新增回退。|
|geometry-1-geometry-candidate-r2-project/screens/GEO-DEV-top-1280-150-day.png|几何候选DEV首屏|visible_counterexample|此前实际看图：基线第4条/候选第3条半露；候选未解决既有半行，不能误标全新回退。|
|geometry-1-geometry-candidate-r2-project/screens/GEO-DEV-empty-1280-150-day.png|几何候选DEV筛选空态|visible_counterexample|此前实际看图：top→end→筛选0结果后，候选空态图标上半被切，基线完整；确认候选新增回退。|
|geometry-1-geometry-candidate-r2-project/screens/GEO-LAY-U3-1280-150-day.png|几何候选LAY标题|no_issue_observed|此前实际看图：完整工业供电接入站+价格首行和完整图例第二行可读；几何取舍仍需用户批准。|


## NOTICE全12组合补核

1280/1920×100/125/150×昼夜共12张已逐图看完。所有通知保持单行，1280按空间省略，1920全文可见，状态栏末位导航完整。仅验证静态布局；悬停全文可达依据父协调者独立原生证据。新增8张SHA与status/rect/visible_lines测量已录入JSON。


## LAY建造/移动全12组合补核

stage4固定G1场景，建造12张与移动12张全部逐图看完；标签与圆标分离、外边距未见底层文字。移动12张均仍有“移动预览”同时“先选建筑”的矛盾，保留为未关闭项。该结论不覆盖U3长标题、selected各态或所有地图位置。新增17张SHA和caption/rect/hits已入JSON。
