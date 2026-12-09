from pathlib import Path
import json,re,hashlib,shutil,struct,xml.etree.ElementTree as ET

OUT=Path(__file__).resolve().parents[1]
R=OUT.parents[1]; P=R/'product/energy-factory-art-p2-r2'
def read(p):return p.read_text()
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def j(p):return json.loads(read(p))
def put(p,x):p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(x,ensure_ascii=False,indent=2))
def gd_dict(name,constant):
 s=read(P/f'src/formal/ui/{name}.gd');m=re.search(r'const '+constant+r'\s*:?=\s*(\{.*?\})',s,re.S)
 return json.loads(re.sub(r',\s*([}\]])',r'\1',m[1]))

catalog={n:j(P/f'content/formal-f1-content-1.0.1/{n}.json') for n in ['buildings','fields','technology','economy-time']}
demo_path=R/'release/2026-10-30_formal_test_a_hotfix/demo-save/world-1.json';demo=j(demo_path);demo=json.loads(demo['payload'])
sources=[]
for path in [P/'src/formal/formal_main.gd',P/'src/formal/session/session.gd',*sorted((P/'src/formal/ui').glob('*.gd'))]:
 lines=read(path).splitlines();sources.append({'path':str(path),'sha256':sha(path),'lines':len(lines),'functions':[{'name':m[1],'line':i} for i,l in enumerate(lines,1) if (m:=re.match(r'(?:static )?func (\w+)',l))]})
protected={str(f):sha(f) for d in [P/'src',P/'content',R/'release/2026-10-30_formal_test_a_hotfix/demo-save'] for f in d.rglob('*') if f.is_file()}
put(OUT/'_authoring/protection-before.json',protected)

assets=[]; bysrc={}
def asset(src,cat,use,status='现有资产；接入状态以消费者记录为准',replacement='无本轮替换',name=None):
 src=src.resolve()
 if str(src) in bysrc:return bysrc[str(src)]
 suffix=src.suffix; ident='AS-'+hashlib.sha256(str(src).encode()).hexdigest()[:12];dst=OUT/'assets'/cat/(ident+'-'+src.name);dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(src,dst)
 if suffix=='.png':w,h=struct.unpack('>II',src.read_bytes()[16:24])
 else:
  a=ET.parse(src).getroot().attrib;v=a.get('viewBox','0 0 0 0').split();w=a.get('width',v[2]);h=a.get('height',v[3])
 row={'id':ident,'name':name or src.stem,'category':cat,'use':use,'size':[w,h],'source':str(src),'file':str(dst.relative_to(OUT)),'sha256':sha(src),'usage':status,'replacement':replacement};assets.append(row);bysrc[str(src)]=row['file'];return row['file']

fieldArt={}
selection=j(R/'research/FT09-art-baseline-20261016/runtime-selection.json')
for row in selection['terrain']:
 f=row['id'];fieldArt[f]={}
 for t in ['day','night']:
  src=(R/row['whole']) if t=='day' else R/f'research/art-delivery-20261022-night/N2/{f}-whole-night.png'
  fieldArt[f][t]=asset(src,'场地整图',f+' '+('白天' if t=='day' else '夜晚')+'整场背景','F01/F02 已接入；其余为交付候选、当前产品回退分格地形' if f not in ['F01','F02'] else '产品已接入',name=f+' · '+next(x['name'] for x in catalog['fields']['fields'] if x['id']==f)+' · '+t)

for folder,cat,use in [('art-v005/menu-b','建筑菜单','22 类菜单缩略图；32px 原生 SVG'),('ui-remainder-v1','UI组件','界面图标、按钮、面板与通知'),('art-b04','B04状态','状态覆盖层、徽章和逐帧动效'),('art-v004','旧版及地形','建筑、地形与旧状态'),('art-v005/buildings','建筑场景','v005 场景建筑；四方向 day/night'),('art-v005/menu','替换菜单','旧 v005 菜单；menu-b 为当前菜单方向')]:
 for f in sorted((P/'assets/formal'/folder).rglob('*.svg')):
  state='产品资产'; repl='无本轮替换'
  if folder=='art-v004' and f.parent.name=='states':state='旧状态层；B04 有更新替代';repl='使用 art-b04/common 徽章，旧版保留仅供追溯'
  if folder=='art-v004' and f.name[:2].upper() in ['C1','C3','G2','G3','S1']:state='旧版；v005 已覆盖';repl='不作为新版缺图的静默回退'
  if folder=='art-v005/menu':state='未选用旧菜单';repl='menu-b'
  if 'chevron' in f.name:state='unused：无消费证据';repl='保留，暂不接入'
  asset(f,cat,use,state,repl)
for f in sorted((R/'research/art-delivery-20261022-night/menu').glob('*.png')):
 asset(f,'菜单尺寸衍生','32/48/64px 尺寸对照','研究交付衍生；不等于产品已接入', 'menu-b 方向优先')
for f in sorted((R/'research/art-delivery-20261022-night/thumbs').glob('*.png')):asset(f,'场地缩略图','区域菜单缩略图','研究预览，当前运行时按场地主题绘制')

geom=gd_dict('art_v004','GEOM');v5=gd_dict('art_v005','MAP')
sprites={};menus={};icons={}
for b in catalog['buildings']['buildings']:
 k=b['id'];sprites[k]={};menus[k]={}
 for t in ['day','night']:
  o=v5.get(k+'-r0-'+t)
  src=P/(o[0].replace('res://','') if o else f'assets/formal/art-v004/buildings/{k.lower()}-r0-{t}-v004.svg')
  sprites[k][t]={'file':bysrc[str(src.resolve())],'geom':o[1:] if o else geom[k][0]}
  menus[k][t]=bysrc[str((P/f'assets/formal/art-v005/menu-b/{k}-menu-B-32-{t}.svg').resolve())]
for f in (P/'assets/formal/ui-remainder-v1').glob('*.svg'):icons[f.stem.replace('efui-','')]=bysrc[str(f.resolve())]
helpTitles=gd_dict('help_panel','TITLES');helpBodies=gd_dict('help_panel','BODIES');goals=gd_dict('tutorial_panel','GOALS')
# H12 is an explicit design proposal replacing the old real-clock visual policy.
helpBodies['H12']='经营时间决定日照、需求和电价。60 经营秒为一经营小时，一个经营日为 1440 经营秒。\n主题默认随经营时钟：06:00–18:00 为白天，其他时段为夜晚；无法读取经营时钟时显示白天。首次新档从经营 06:00 开始，不读取电脑凌晨来决定画面。\n可在设置手动选择白天或夜晚。主题仅影响画面，不改变经营规则。本版本设置仅本次会话生效。'

pages=[]
def page(id,name,category,kind,state='default',priority='P1',notes='',body='',actions=None,source=None,**kw):
 x={'id':id,'name':name,'category':category,'kind':kind,'state':state,'priority':priority,'status':'pending','notes':notes,'body':body,'actions':actions or [],'source':source or 'src/formal/formal_main.gd','variants':[],**kw};pages.append(x);return x
for id,name,state in [('A-01','默认 · demo 8 台设备','default'),('A-02','建造 · G1 1×1','build'),('A-03','选中 · G1 1×1','selected'),('A-04','全场 · 适应场地','fit'),('A-05','新档空场 · 2000 C','empty'),('A-06','全链断开 · 缺少 N2','disconnected'),('A-07','离线结果 toast','offline'),('A-08','只读 · 地图可浏览','readonly'),('A-09','旧档不兼容 · blocked','blocked'),('A-10','保存故障 · halt','halt'),('A-11','破产 · 本轮结束','bankrupt')]:
 page(id,name,'A 主界面','main',state,priority='P0',matrix=True,notes='默认 A；自动主题跟经营时钟；设备节点默认隐藏；G1 逻辑 1×1；未购区只用迷雾、不画角括号。新档空场和 demo 明确分离。')

page('T-01','首次新档 · 新手引导 1/5','首次新档与引导','main','empty',priority='P0',notes='1/5 是首段五步导览，不是全游戏 8 段教程。卡片独占底部引导区，目标卡合并；新档不显示离线报告。')
page('T-02','开始引导 → TUT-01','首次新档与引导','tutorial','TUT-01',priority='P0',notes='开始引导直接打开 TUT-01，焦点到“去建造 G1”；不能只改变卡片文字。')
for n in range(1,9):page('TUT-%02d'%n,'教程 '+('TUT-%02d'%n),'首次新档与引导','tutorial','TUT-%02d'%n,body=goals['TUT-%02d'%n],source='src/formal/ui/tutorial_panel.gd')
for id,name,st,body in [('T-03','教程完成','complete','仅在真实经营事件且成功保存后显示完成。TUT-01：完成一次真实售电。'),('T-04','跳过引导','skip','跳过本段指导，不标为已完成；你仍可自由建造，并从教程入口复看。'),('T-05','教程复看','review','复看不会清除完成记录，不重复发放奖励；教程本身不发放金币或 RP。')]:page(id,name,'首次新档与引导','tutorial',st,body=body)
page('T-06','旧档 · 保留备份开新局','首次新档与引导','dialog','archive',priority='P0',body='当前存档与内容 1.0.1 不兼容。\n完整备份旧档后，在原位置创建当前版本的新档。\n不删除旧文件；失败时恢复原目录，仍停留在当前界面。',actions=['返回','备份旧档并开新局'],notes='路径使用安全占位“原存档目录 → 时间戳备份目录”；不在截图泄露个人目录。',source='src/formal/formal_main.gd:1921')
page('T-07','离线回来 · 引导仍可见','首次新档与引导','main','offline-guide',priority='P0',notes='提案：首次指导未结束时，离线结果先显示右侧非模态摘要，不遮引导。手动查看完整报告；与旧 D1 自动弹卡存在行为差异，需集中确认。')
page('T-08','残留锁 · 接管确认','首次新档与引导','dialog','takeover',priority='P0',body='检测到存档占用或上次异常退出留下的锁。\n请先确认另一个游戏窗口已关闭。接管成功后重新读取存档。\n接管失败仍保持只读，不丢弃当前文件。',actions=['保持只读','已关闭其他窗口，接管'],source='src/formal/formal_main.gd:2332')

for code,title,st in [('REG','区域','region'),('OPS','运营','operations'),('RES','研究','research'),('DEV','设备','devices')]:
 for v,label in [('list','列表'),('detail','详情'),('empty','空态'),('locked','锁定'),('alert','告警')]:
  page(code+'-'+v.upper(),title+' · '+label,'信息页','info',st,mode=v,source='src/formal/ui/information_shell.gd',notes='列表和详情保留上下文；条件不满足显示全部原因。空态不是删除页面，告警提供可定位入口。')

for mode,label in [('auto','自动 · 跟经营时间'),('day','白天'),('night','夜晚')]:page('SET-'+mode.upper(),'设置 · '+label,'系统与帮助','settings',mode,priority='P0',source='src/formal/ui/settings_panel.gd',notes='自动策略为本轮明确提案；仅本次生效说明常驻。缩放改变界面密度、不改变地图占地。B 仍未实现，布局开关不伪装可用。')
for hid,title in helpTitles.items():page(hid,hid+' · '+title,'系统与帮助','help',hid,body=helpBodies[hid],source='src/formal/ui/help_panel.gd',notes='H12 文案替换为经营时钟主题提案；其余直接读取当前帮助正文。帮助可定位但不自动标已读。' if hid=='H12' else '正文来自当前版本帮助；打开或定位不会自动标记已读。')
for id,name,kind,st in [('SYS-NOTICE','通知历史','history','list'),('SYS-NOTICE-EMPTY','通知历史 · 暂无','history','empty'),('SYS-PROGRESS','成就与进度','progress','list'),('SYS-PROGRESS-DONE','成就完成通知','progress','done')]:page(id,name,'系统与帮助',kind,st,notes='完成状态只从成功保存的历史读取；示例完成态是只读场景提案，不修改存档。')

dialogs=[
 ('EXP-01','扩建 E1 · 科技锁定','expansion','locked','需要先研究 T1-01。\n新增 41 格 × 12 C = 492 C。\n当前 980 C；科技不足时购买不可用。',['返回','前往研究']),
 ('EXP-02','扩建 E1 · 购买确认','expansion','ready','新增可建 41 格 · 492 C。\n当前 980 C → 购买后 488 C。\n永久禁建地形不计费；保存成功后去除 E1 迷雾。',['取消','确认购买 · 492 C']),
 ('EXP-03','扩建完成 · 迷雾消散','main','expanded','',[]),
 ('EXP-04','扩建 · 资金不足','expansion','poor','新增 41 格，需 492 C。\n边界场景：余额 400 C，还差 92 C。\n未执行购买，土地保持未购。',['返回','确认购买（不可用）']),
 ('FLOW-SAVE','保存成功','dialog','saved','进度已保存。\n只有保存成功后，交易和完成通知才显示成功。',['知道了']),
 ('FLOW-SAVE-FAIL','保存失败 · 重试','dialog','savefail','进度未保存。时间与操作已暂停。\n地图停留在保存失败之前；本次结果不得显示为成功。',['查看帮助','重试保存']),
 ('FLOW-RECOVERY','离线结果 · 已计入存档','dialog','report','离线经营已经结算并保存，无需领取。\n报告字段：有效时长 / 截断时长 / 金币变化 / RP变化 / 维修 / 救助 / 热损坏。\n当前 demo 没有离线回执；此页为字段提案，数值显示“待回执”。',['知道了']),
 ('FLOW-RECOVERING','恢复中 · 补算进度','dialog','recovering','正在读取存档并补算离线经营。\n进度由恢复任务提供，完成前暂停操作。\n结果成功保存后显示报告；失败则进入保存故障。',['正在恢复…']),
 ('FLOW-IMPORT','导入 · 文件与版本校验','dialog','import','选择本地存档文件。\n先校验格式、内容版本与完整性，展示预览后才允许替换。\n当前 formal UI 未找到导入消费者；这里只确认设计方向，不能据此实现存档变更。',['取消','选择文件…']),
 ('FLOW-EXPORT','导出 · 本地副本','dialog','export','导出一份已经成功保存的进度副本。\n显示内容版本、保存代数和保存时间。\n当前 formal UI 未找到导出消费者；文件命名与覆盖规则待统筹核定。',['取消','选择导出位置…']),
 ('FLOW-IMPORT-ERROR','导入失败 · 保留当前进度','dialog','import-error','无法导入：内容版本不匹配。\n当前进度没有替换。可返回选择其他文件。\n禁止把失败数据当作新档；本页为待决流程。',['返回','重新选择文件']),
 ('FLOW-END','结束本轮 · 明确清除与保留','dialog','new-round','结束第 1 轮，开始第 2 轮。\n清除：本轮设备、库存、单座等级、扩建与付费场地；金币重置为 2000 C。\n保留：科技、RP、成就、图纸。\n保存成功才开始新一轮；此操作不可撤销。',['返回','确认结束本轮']),
 ('FLOW-UPGRADE','G1 · 单座升级确认','dialog','upgrade','仅升级 #1 G1：L0 → L1，费用 288 C。\n当前 demo 未研究 T1-01，按钮不可用。\n位置、占地 1×1、热量、寿命保持，其他设备不变。',['返回','确认升级（不可用）']),
 ('FLOW-REPAIR','热损坏 · 热修确认','dialog','repair','边界场景：G1 热损坏。\n热修费用 120 C · 10 秒；维修不降温，修完后暂停发电。\n需要手动恢复，取消不退费用。',['返回','确认热修 · 120 C']),
 ('FLOW-CANCEL-REPAIR','取消维修确认','dialog','cancel-repair','取消当前维修，已付费用不退。\n保留当前热量与寿命；该台暂停，不会自动再修。',['继续维修','确认取消维修']),
 ('FLOW-SELL','出售设备确认','dialog','sell','出售 #1 G1 风力发电机。\n按成交时剩余寿命重新计算退款，升级与维修费用不退。\n当前 demo 满寿命建造价 360 C；理论退款上限 36 C，实际按成交时计算。',['返回','确认出售']),
 ('FLOW-ACTIVATE','场地启用确认','dialog','activate','F02 河湾工厂 · 启用费 2000 C。\n需要研究 T2-00；启用只获得初始土地，不赠送设备。\n当前 demo 980 C，还差 1020 C；科技未解锁。',['返回','确认启用（不可用）']),
]
for id,name,kind,st,body,acts in dialogs:page(id,name,'弹窗与流程',kind,st,body=body,actions=acts,notes='来自当前内容合同；金额与条件见页面。标“边界场景”的状态仅用于设计，不是 demo 实测结果。' if st not in ['import','export','import-error'] else 'needs-decision：formal 当前无对应用户入口；设计提案不代表授权存档功能。')
for id,name,st,body,acts in [
 ('LAY-01','布局草稿 · 未应用','draft','草稿只是预览，经营继续。保存图纸不改变游戏。',['关闭','保存图纸','应用到游戏…']),
 ('LAY-02','布局报价 · 二次确认','quote','冻结报价：保留 8 台，购买 0 台，出售 0 台，净差额 0 C。\n图纸与场地相同；确认前变化需重新报价。',['返回草稿','确认应用']),
 ('LAY-03','布局变化 · 需要重新确认','stale','当前布局或价格已变化，原报价未执行。\n重新查看差额与风险后再确认。',['返回草稿','重新报价']),
 ('LAY-04','图纸保存成功','saved','图纸已保存；游戏布局尚未改变。\n名称、场地、种类、位置、朝向被保存；不保存金币、寿命、库存。',['返回草稿']),
 ('LAY-05','图纸保存失败','error','图纸未保存，草稿保留。\n请重试或另存为新图纸；不宣称游戏已应用。',['返回草稿','重试保存图纸']),
 ('LAY-06','关闭草稿 · 丢弃确认','discard','尚有未保存的草稿。关闭会丢弃这些草稿编辑。\n已排队或待保存的游戏交易不能用关闭撤销。',['继续编辑','丢弃草稿并关闭']),
 ('LAY-07','载入图纸到草稿','load','仅可载入同一场地图纸。\n载入会替换当前草稿，游戏本身不变；有未保存草稿时需确认。',['返回','载入到草稿']),
 ('LAY-08','删除图纸确认','delete','删除选中的本地图纸。\n当前游戏布局不变；删除后图纸不可恢复。',['保留图纸','确认删除图纸']),
 ('LAY-09','布局资金不足 · 保留确认','poor','资金不足时不自动执行。\n保留确认后，资金足够仍需再次明确确认；草稿变化取消原确认。',['返回草稿','再次确认（不可用）']),
 ('LAY-10','布局交易排队 / 待保存','queued','操作已排队。关闭视图不会取消已排队交易。\n保存成功前不显示已应用；失败转入保存故障。',['关闭视图']),
 ('LAY-11','图纸空列表 / 读取失败','empty','本场暂无图纸。可保存当前草稿建立第一份。\n读取失败时显示原因与重试入口，不伪装为空列表。',['重试读取','保存当前草稿'])]:page(id,name,'弹窗与流程','layout' if st=='draft' else 'dialog',st,body=body,actions=acts,source='src/formal/ui/layout_dialog.gd')

for k,label in [('all','全部 22 类'),('generator','发电设施'),('cooler','散热设施'),('storage','储能设施'),('consumer','客户接入'),('research','科研设施'),('network','四段电网')]:page('BUILD-'+k.upper(),'建造菜单 · '+label,'建造','catalog',k,notes='分类为待确认提案。两行卡片：名称；金额、占地、解锁条件。列表可滚动，不把 22 项塞进一屏。')
for id,name,st in [('BUILD-LOCKED','未解锁 · 逐项原因','locked'),('BUILD-PLACE','合法放置 · G1 1×1','place'),('BUILD-INVALID','禁止放置 · 已占 / 未购 / 地形','invalid'),('BUILD-MOVE','选中移动 · 保持数据','move'),('BUILD-HOVER','悬停 · 单个名称提示','hover'),('BUILD-REMOTE','远景 · 聚合状态徽章','remote')]:page(id,name,'建造','main',st,source='src/formal/ui/map_input.gd',notes='放置/移动以实际 footprint 定义；G1 一格底座，高塔视觉可外溢。R 旋转，Enter 确认，Esc 取消；移动不改金币/热量/寿命。')
for k in ['blocked','readonly','halt','bankrupt','offline','empty','error','stale-lock']:
 page('STATE-'+k.upper(),k+' · 状态与恢复入口','状态与异常','main' if k!='error' else 'dialog',k,priority='P0',body='当前页面读取失败；保留上下文，提供重试与帮助，不把错误伪装为空态。' if k=='error' else '',actions=['查看帮助','重试'] if k=='error' else [])
for st,name,body in [
 ('expired','发电机寿命耗尽','G1 寿命 0 秒；正常维修 45 C / 5 秒。正常耗尽不等于热损坏。'),
 ('overheat','发电机超温','边界场景：G1 热量 120 H。高于 100 H，每秒额外扣 10 寿命秒；暂停后残热仍可能扣寿命。'),
 ('paused','设备暂停','这台 G1 已暂停发电；本场其他设备保持原状。残热不自动消失。'),
 ('field-paused','本场暂停','本场发电已暂停；可以恢复本场发电。此状态不同于保存故障 halt。'),
 ('repairing','普通维修进度','G1 普通维修已付 45 C，共 5 秒；状态示意剩余 3 秒。维修期间不发电，散热继续。'),
 ('heat-repairing','热修进度','G1 热修已付 120 C，共 10 秒；状态示意剩余 6 秒。修完暂停，需手动恢复。'),
 ('auto-maint','自动正常维护已开启','边界场景：T2-01 已研究，开启本场自动正常维护；只修正常耗尽，不修热损坏。'),
 ('storage-charge','储能正在充电','S1 充电状态示意；显示库存、容量、实际充电速率、充电来源。数值须从本秒实绩读取。'),
 ('storage-discharge','储能正在放电','S1 放电状态示意；受库存与速率共同约束，不能以额定速率冒充实绩。'),
 ('storage-idle','储能停止 / 待机','S1 本秒不充不放；保留库存，显示停止原因。'),
 ('storage-pending','储能等待首个结算秒','S1 尚无已结算实绩；实际充放电显示待结算，而不是 0。'),
 ('network-capacity','网络容量与瓶颈','N1 / N2 / N3 / N4 显示本段总容量、实际通过量与瓶颈原因；位置不影响自动电网连接。'),
 ('normal-repair-ready','正常维修可用','G1 寿命耗尽、未超温，可正常维修。报价 45 C / 5 秒；资金足够且状态允许才可提交。'),
 ('selection-gone','选中设备已不存在','设备列表刷新后选中的 ID 不再存在；清除详情并恢复到列表，不能沿用旧 ID 提交。')]:
 page('DEVICE-'+st.upper(),name,'状态与异常','device-state',st,body=body,source='src/formal/formal_main.gd:1690',notes='边界场景提案：不是当前 demo 的存档状态。字段、费用和规则来自 content 1.0.1 与 selected_detail；示意值不写回存档。')
page('B-01','B 布局 · 沉浸地图与底部指挥栏','B 布局','main','default',notes='仅方向稿；共享组件、真实数据与 A 相同，信息页后续复用。当前产品尚无 B 实现，不标已确认。',layout='B',single=True)

actualroot=P/'docs/verification/evidence/ui-layout/hotfix2/suite-hotfix2/jobs'
for p in pages:
 combos=[(1280,100,'day')] if p.get('single') else [(w,s,t) for w in [1280,1920] for s in ([100,125,150] if p.get('matrix') else [100]) for t in (['day','night'] if p.get('matrix') else ['night'] if p['state']=='night' else ['day'])]
 for w,s,t in combos:
  vid=f'{p["id"]}--{w}-{s}-{t}';fn='mockup.png' if (w,s,t)==combos[0] else f'mockup-{w}-{s}-{t}.png';v={'id':vid,'width':w,'height':720 if w==1280 else 1080,'scale':s,'theme':t,'file':f'pages/{p["id"]}/{fn}','actual':None,'actualNote':'无同状态运行截图；本页仅为设计提案，待实现后逐页复核。'}
  act=None;st=p['state'];tag=''
  if p['kind']=='main' and st in ['default','build','selected','fit'] and p.get('layout')!='B':act=actualroot/f'a1-shot/screens/a1-{w}x{v["height"]}@{s}-{st}.png';tag='A1-shot 测试夹具；不等同于 8 台 demo，主题未在文件名证明'
  if p['kind']=='main' and st=='empty' and s==100 and t=='day':act=actualroot/f'firstrun-shot/screens/firstrun-{w}x{v["height"]}-default.png';tag='hotfix2 实际 UI 新档空场'
  if p['id']=='A-01' and s==100 and t=='day':act=actualroot/f'firstrun-shot/screens/firstrun-{w}x{v["height"]}-demo-layout.png';tag='hotfix2 实际 UI · 8 台 demo'
  m={'settings':'settings','help':'help','tutorial':'tutorial','layout':'draft'}.get(p['kind'])
  if m:
   act=actualroot/f'matrix-shot/screens/{w}x{v["height"]}-{s}-{t}-{m}.png';tag='hotfix2 同类面板实际截图；非本主题/同数据逐页复验'
  if act and act.exists():
   dest=OUT/'pages'/p['id']/('actual.png' if (w,s,t)==combos[0] else f'actual-{w}-{s}-{t}.png');dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(act,dest);v.update(actual=str(dest.relative_to(OUT)),actualSource=str(act),actualHash=sha(act),actualNote=tag+'；来自 suite-hotfix2 既有运行，非本轮重新运行 release。')
  p['variants'].append(v)

coverage=[]
mapping={
 'formal_main.gd':['A-01','A-02','A-03','A-04','A-05','T-01','T-06','T-07','T-08','SYS-NOTICE','SYS-PROGRESS','FLOW-END','FLOW-SAVE','FLOW-SAVE-FAIL'],
 'information_shell.gd':[p['id'] for p in pages if p['kind']=='info'],
 'information_projection.gd':['REG-LIST','OPS-LIST','RES-LIST','DEV-LIST'], 'information_text.gd':['REG-DETAIL','OPS-DETAIL','RES-DETAIL','DEV-DETAIL'],
 'settings_panel.gd':['SET-AUTO','SET-DAY','SET-NIGHT'], 'help_panel.gd':list(helpTitles), 'tutorial_panel.gd':['T-02','T-03','T-04','T-05',*goals],
 'layout_dialog.gd':[p['id'] for p in pages if p['id'].startswith('LAY-')], 'expansion_dialog.gd':['EXP-01','EXP-02','EXP-03','EXP-04'],
 'confirm_dialog.gd':['FLOW-UPGRADE','FLOW-REPAIR','FLOW-CANCEL-REPAIR','FLOW-END','FLOW-SELL','FLOW-ACTIVATE','T-06','T-08'],
 'recovery_results.gd':['FLOW-RECOVERY'], 'selection_panel.gd':['A-03','BUILD-MOVE','FLOW-UPGRADE','FLOW-REPAIR'],
 'build_menu.gd':[p['id'] for p in pages if p['id'].startswith('BUILD-')], 'overview_panel.gd':['A-01','A-05','A-06'],
 'map_input.gd':['BUILD-PLACE','BUILD-INVALID','BUILD-MOVE','BUILD-HOVER'], 'map_overlay.gd':['BUILD-HOVER','BUILD-REMOTE','A-06'],
 'field_view.gd':['A-04','EXP-03','BUILD-PLACE','BUILD-INVALID'], 'operating_feedback.gd':['OPS-LIST','OPS-ALERT'],
 'field_thumbnail.gd':['REG-LIST'], 'layout_spec.gd':['A-01','A-02','A-03','A-04'], 'reasons.gd':['BUILD-INVALID','STATE-ERROR'],
 'session.gd':['STATE-'+x.upper() for x in ['blocked','readonly','halt','bankrupt','offline','stale-lock']],
}
for s in sources:
 fn=Path(s['path']).name;ids=mapping.get(fn,[])
 if not ids and fn in ['grid_basis.gd','art_v004.gd','art_v005.gd','art_b04.gd','field_art.gd','menu_art.gd','ui_art.gd']:
  coverage.append({'surface':fn+' · 图形/资源基础组件','source':s['path'],'line':1,'pages':['A-01','BUILD-PLACE'],'status':'covered','note':'非独立页面；资源库列明实际资产；基础组件通过父页面设计覆盖。'});continue
 coverage.append({'surface':fn,'source':s['path'],'line':next((f['line'] for f in s['functions'] if f['name'] in ['_ready','_build','start']),1),'pages':ids,'status':'covered' if ids else 'not covered','note':'按可见面板/状态对应，不表示所有内部函数均需要单页。' if ids else '未识别独立可见面板；需后续核对消费者。'})
for p in pages:coverage.append({'surface':p['name'],'source':str(P/p['source'].split(':')[0]),'line':int(p['source'].split(':')[1]) if ':' in p['source'] else 1,'pages':[p['id']],'status':'proposal' if p['id'].startswith('FLOW-IMPORT') or p['id']=='FLOW-EXPORT' or p['id']=='B-01' else 'covered','note':'设计已给出；formal 当前未找到入口，待决，不代表已实现。' if p['id'].startswith('FLOW-IMPORT') or p['id']=='FLOW-EXPORT' else '全部变体在对应设计卡内。'})
for name,reason in [('B 其余页面/状态','用户本轮只要求 B 默认方向；不展开。'),('系统原生文件选择器细节','导入导出无 formal 消费者；本轮只给选择前后流程，不伪造 macOS/Windows 原生截图。'),('减弱动态 / 窗口模式 / 快捷键配置','当前设置标未接入，本轮禁用说明保留；没有主动新增功能设计。')]:coverage.append({'surface':name,'source':'scope','line':0,'pages':[],'status':'not covered','note':reason})
data={'version':'EF-DESIGN-20261030-R1','base':'8dad8678f7e833936d4c05a84b4989c86da417b8','root':str(OUT),'catalog':catalog,'demo':demo,'demoSource':str(demo_path),'demoSha256':sha(demo_path),'assets':assets,'fieldArt':fieldArt,'sprites':sprites,'menus':menus,'icons':icons,'pages':pages,'coverage':coverage,'sources':sources,'helpTitles':helpTitles,'goals':goals,'decisions':[
 {'id':'D01','name':'主题自动跟经营时钟','proposal':'06:00–18:00 白天；其余夜晚；读取失败白天；手动 day/night 保留。同步修改 H12 与设置文案。','affected':['SET-AUTO','H12','A-05']},
 {'id':'D02','name':'首次引导优先于离线弹卡','proposal':'新档无离线回执不弹卡；回访且引导未完成时先显示 toast，可手动查看完整报告；不再强制先关离线卡。','affected':['T-01','T-07','FLOW-RECOVERY']},
 {'id':'D03','name':'小窗口 150% 的密度','proposal':'保留导航与主要操作，概览变窄并独立滚动；建造详情与列表不互相覆盖。','affected':['A-02','A-03','SET-AUTO']},
 {'id':'D04','name':'导入/导出范围','proposal':'formal 当前没有用户入口。先审核本轮提案；是否接入和存档安全契约由统筹另立任务，设计批准不等于批准存档改动。','affected':['FLOW-IMPORT','FLOW-EXPORT','FLOW-IMPORT-ERROR']},
 {'id':'D05','name':'F03–F06 场地与地形合同','proposal':'展示已有交付候选；当前产品仅 F01/F02 整图，后四场仍用分格地形。已有美术与 mask 差异不在本轮擅改。','affected':['REG-LIST','REG-DETAIL']},
 {'id':'D06','name':'建造分类与搜索','proposal':'按 6 类筛选 22 种设备，两行卡片和未解锁原因常驻。当前代码尚无分类；确认后统筹安排纯 UI 实现。','affected':['BUILD-ALL','BUILD-LOCKED']},
 {'id':'D07','name':'5 步导览与 8 段教程的名称','proposal':'卡片保留“新手引导 1/5”；教程面板标“经营教程 1/8”，明确前者为首段引导。','affected':['T-01','T-02','TUT-01']}
]}
put(OUT/'_authoring/data.json',data)
print(json.dumps({'pages':len(pages),'variants':sum(len(p['variants']) for p in pages),'assets':len(assets),'actual':sum(bool(v['actual']) for p in pages for v in p['variants']),'protected':len(protected)},ensure_ascii=False))
