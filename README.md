# 《杀戮尖塔 2 · 高塔秘卷》九部独立资料片合辑

> *塔门再度洞开之时，被纪元遗忘的先古、未曾记载的异闻、三位异途攀登者、被云雾与深海掩埋的另一重高塔，以及铭刻世代血脉的五脉星盘，也随之苏醒。*

> **适配版本**：`Slay the Spire 2 v0.115.0+` ｜ **前置依赖**：`BaseLib v3.4.10+`（《先古归途》免前置） ｜ **支持平台**：Windows / macOS / Linux / Steam Deck ｜ **最近更新**：`2026-12-28`

**《高塔秘卷》（Codex of the Spire）** 是一套面向《杀戮尖塔 2》（*Slay the Spire 2*）打造的九部大型独立资料片。全系列彼此解耦、自由拆装——你可以只挑选最合心意的一部轻装上阵，也可以将九部尽数启用，拼合出一座更辽阔、也更深不可测的高塔。

## ✨ 系列亮点

- **如出一辙的原版手绘美学**：全系列角色立绘、百余张卡图、奇遇插画、动态怪物与通关结局画卷均沿袭《杀戮尖塔 2》标志性的不透明水粉厚涂与炭黑墨线笔触，无缝融入原版牌组与战场。
- **四十四首全场景原创交响与民乐原声**：为十先古祭坛、49 则异闻事件、三位原创攀登者（含选人试听、营地、普战、精英与首领战）、烬窑与晦阁全场景及六大独立首领、第四幕裂隙与双终局（含枯疫之母涅奥实时升调变奏及通关结局画卷）量身谱写 **44 首高保真立体声无缝循环背景音乐**；多模组混装自动按场景优先级执行丝滑等功率交叉淡入淡出，并实时跟随原版音量滑条与后台静音。
- **彼此呼应的隐秘世界观与世代星盘重构**：十篇先古纪事、三位原创行者的时间线与第四幕隐藏线索互为注脚；更可按需启用《星轨世录》将局外 25 项高自主性夜之星镜养成、18 大颠覆性传人特质与哈迪斯式 33 项热度契约圣坛（满额 80 热度，含三阶王权支配）融入任意角色的高塔征途。
- **克制凝练的玩法构筑**：拒绝繁冗词条堆砌与纯数值灌水——三位职业各自围绕一套直观而耐玩的专属战斗仪盘展开；每一件遗物、每一场奇遇抉择与每一条异变契约都直指核心取舍，兼具构筑深度与原版明快节奏。
- **自由拆装与全系联机无损升级**：全系列九部资料片完整支持 1–4 人单机与多人协作联机（《星轨世录》支持领队统御全局热度/星盘与队友独立配置流派行装的锁步同步），且全系模组 ID 恒定不变，日后覆盖升级即可无损保留时间线、星盘存档与图鉴进度。

## 🚀 一键自动安装与增量更新（免逐个点击 · 自动装入游戏目录）

无需逐一点选 9 个压缩包，也无需手动翻找 Steam 游戏目录——一键安装器会自动扫描全盘 Steam 库定位《杀戮尖塔 2》的 `mods` 文件夹、对比本地已装版本、仅增量下载待装或有更新的模组，并在 `SHA-256` 强校验通过后直接解压到位（无损保留存档进度与自定义 `.cfg` 配置）：

### 🪟 Windows 一键安装 / 更新（两种方式任选）

1. **双击脚本版（推荐留存桌面，日后双击即可一键检查更新）**：单击直链下载 **[`⬇️ 一键安装或更新高塔秘卷Mod_Windows.bat`](%E4%B8%80%E9%94%AE%E5%AE%89%E8%A3%85%E6%88%96%E6%9B%B4%E6%96%B0%E9%AB%98%E5%A1%94%E7%A7%98%E5%8D%B7Mod_Windows.bat?raw=1)**，双击运行后直接按 **`[回车]`** 即可全自动装齐/升级全部 9 部模组（也可输入 `1 3 9` 等序号按需选装，或输入 `U` 卸载指定模组）。
2. **PowerShell 零下载一行直装**：按 `Win + X` 打开「终端 / PowerShell」，粘贴以下命令并回车即可全自动安装到位：

```powershell
$env:STS2_YES=1; irm https://github.com/xianddx/sts2-mods/raw/main/install.ps1 | iex
```

> 💡 去掉开头的 `$env:STS2_YES=1; ` 可打开交互式勾选菜单；若网络直连 GitHub 较慢，可先执行 `$env:STS2_PROXY_PREFIX="你的GitHub加速前缀"` 再运行上述命令（内置官方 64 位 `SHA-256` 强校验防残包或篡改）。

### 🍎 macOS / 🐧 Linux / 🎮 Steam Deck 一键安装 / 更新

打开系统「终端 (Terminal)」，粘贴以下命令并回车（自动适配 macOS `.app/Contents/MacOS/mods`、Linux 原生/Flatpak 与 SteamOS 存储卡库路径）：

```bash
STS2_YES=1 bash -c "$(curl -fsSL https://github.com/xianddx/sts2-mods/raw/main/install.sh)"
```

> 💡 去掉开头的 `STS2_YES=1 ` 可进入交互选装菜单；仓库根目录亦提供双击终端脚本 **[`⬇️ 一键安装或更新高塔秘卷Mod_macOS_Linux.command`](%E4%B8%80%E9%94%AE%E5%AE%89%E8%A3%85%E6%88%96%E6%9B%B4%E6%96%B0%E9%AB%98%E5%A1%94%E7%A7%98%E5%8D%B7Mod_macOS_Linux.command?raw=1)**（浏览器下载后首次运行若提示无执行权限，可在终端执行一次 `chmod +x`）。

## 📥 独立发行包单点直下（手动按需取用）

| 资料片 | 定位 | 版本 | 前置依赖 | 一键直下链接 | 体积 | SHA-256 |
| :--- | :--- | :---: | :---: | :--- | :---: | :---: |
| **先古归途**<br>*Ancients' Return* | 失落先古扩展 | `v1.5.2` | **免前置原生** | [`⬇️ 先古归途Mod_TenAncientsMod_v1.5.2.zip`](releases/%E5%85%88%E5%8F%A4%E5%BD%92%E9%80%94Mod_TenAncientsMod_v1.5.2.zip?raw=1) | 23.11 MB | `c75031400c4f` |
| **尖塔异闻**<br>*Spire Apocrypha* | 全角色奇遇事件 | `v2.11.1` | `BaseLib >= 3.4.10` | [`⬇️ 尖塔异闻Mod_SpireOdysseyMod_v2.11.1.zip`](releases/%E5%B0%96%E5%A1%94%E5%BC%82%E9%97%BBMod_SpireOdysseyMod_v2.11.1.zip?raw=1) | 14.42 MB | `36e173af502e` |
| **淬火行者：炉芯相变**<br>*The Crucible: Core Phase-Shift* | 原创职业角色 | `v2.14.1` | `BaseLib >= 3.4.10` | [`⬇️ 淬火行者_炉芯相变Mod_RepairerMod_v2.14.1.zip`](releases/%E6%B7%AC%E7%81%AB%E8%A1%8C%E8%80%85_%E7%82%89%E8%8A%AF%E7%9B%B8%E5%8F%98Mod_RepairerMod_v2.14.1.zip?raw=1) | 20.13 MB | `8b7403626380` |
| **缀骸异客：血肉嵌合**<br>*The Fleshweaver: Chimeric Graft* | 原创职业角色 | `v2.13.1` | `BaseLib >= 3.4.10` | [`⬇️ 缀骸异客_血肉嵌合Mod_TaxidermistMod_v2.13.1.zip`](releases/%E7%BC%80%E9%AA%B8%E5%BC%82%E5%AE%A2_%E8%A1%80%E8%82%89%E5%B5%8C%E5%90%88Mod_TaxidermistMod_v2.13.1.zip?raw=1) | 17.42 MB | `b67d0b65ea4d` |
| **寻碑游士：朱墨活字**<br>*The Stelewalker: Crimson & Ink* | 原创职业角色 | `v2.2.1` | `BaseLib >= 3.4.10` | [`⬇️ 寻碑游士_朱墨活字Mod_EpigrapherMod_v2.2.1.zip`](releases/%E5%AF%BB%E7%A2%91%E6%B8%B8%E5%A3%AB_%E6%9C%B1%E5%A2%A8%E6%B4%BB%E5%AD%97Mod_EpigrapherMod_v2.2.1.zip?raw=1) | 18.01 MB | `aebdcc7502f5` |
| **烬窑遗火**<br>*The Cinderkilns* | 第二幕平行章节 | `v0.11.1` | `BaseLib >= 3.4.10` | [`⬇️ 烬窑遗火Mod_CinderkilnsMod_v0.11.1.zip`](releases/%E7%83%AC%E7%AA%91%E9%81%97%E7%81%ABMod_CinderkilnsMod_v0.11.1.zip?raw=1) | 25.50 MB | `2c8c561e6225` |
| **晦阁浮影**<br>*The Penumbra* | 第三幕平行章节 | `v0.8.1` | `BaseLib >= 3.4.10` | [`⬇️ 晦阁浮影Mod_PenumbraMod_v0.8.1.zip`](releases/%E6%99%A6%E9%98%81%E6%B5%AE%E5%BD%B1Mod_PenumbraMod_v0.8.1.zip?raw=1) | 20.74 MB | `68972b94d73e` |
| **伪穹真渊**<br>*False Apex, True Abyss* | 第四幕双线终局 | `v0.9.2` | `BaseLib >= 3.4.10` | [`⬇️ 伪穹真渊Mod_ApexAbyssMod_v0.9.2.zip`](releases/%E4%BC%AA%E7%A9%B9%E7%9C%9F%E6%B8%8AMod_ApexAbyssMod_v0.9.2.zip?raw=1) | 28.70 MB | `8f40c7eefaa6` |
| **星轨世录**<br>*Astral Lineage* | 世代星盘与契约大修 | `v0.9.7` | `BaseLib >= 3.4.10` | [`⬇️ 星轨世录Mod_AstralLineageMod_v0.9.7.zip`](releases/%E6%98%9F%E8%BD%A8%E4%B8%96%E5%BD%95Mod_AstralLineageMod_v0.9.7.zip?raw=1) | 4.91 MB | `3cb35eb823d7` |

> 💡 **单包直下提示**：上表链接均已启用 `?raw=1` 直链，**单击文件名即可直接触发浏览器下载**，无需跳转二级页面再点 Download raw file；另附 [`releases/README_安装说明.txt`](releases/README_%E5%AE%89%E8%A3%85%E8%AF%B4%E6%98%8E.txt) 备查。

## 🏛️ 九部资料片巡礼

### Ⅰ · 世界奇谭与失落先古

#### 1. 先古归途 · *Ancients' Return*（`TenAncientsMod` v1.5.2）
> *沉眠于断桥、旧窑、陈卤坛与空戏院中的十位先古，在千年后重返高塔。*

会自己走路的石阶「拗脊」、百摊负行的「驮罗」、掌拓泥娃的「阿摁」、长居陈卤的「瓮姥」、折翼渡鹭「翘趾」、自拆缝线的鱼医「缝鳃」、独坐满堂的「满座」、葬纸甲虫「呷灰」、两头长虫「褶褶」与吞掉半拍的古钟「拾嗒」齐聚第二、三幕。收录 **100 件一物一核的先古遗物**（含多件可于战局中轻点触发的顶栏主动造物）、**10 篇贯通高塔纪年的时间线纪事**及面向全角色的多轮重逢对白；**免前置原生运行**，无论原版或平行章节、单人或联机皆浑然天成。

#### 2. 尖塔异闻 · *Spire Apocrypha*（`SpireOdysseyMod` v2.11.1）
> *高塔的问号格里，从来不只藏着规整的交易。*

囊括 **49 则全角色通用的荒诞奇谭与隐秘寓言**，配以全套手绘水粉插画、**31 件异闻遗物**、**15 张专属卡牌与诅咒**、**3 瓶秘药**及 **7 种原生卡牌附魔**（同梦结、盐封、蜕茧、影随、回途、谐振、衔尾）。在意外垂青的恩赐、暗藏玄机的权衡与跨幕延续的宿命奇遇之间，为漫长攀登添上耐人寻味的暗面世相，且完整支持多人同行时的共识表决。

### Ⅱ · 三位异途攀登者

#### 3. 淬火行者：炉芯相变 · *The Crucible: Core Phase-Shift*（`RepairerMod` v2.14.1）
> *自第七底层冷寂管井重返高塔的淬火行者，胸口跳动着一枚随时可能过载的黄铜炉芯。*

独创环绕能量球的**七阶黄铜压力表盘**，在「低温蓄势、均衡稳态、高温沸腾」三境之间精准控温，借**废料淬炼**与**相变热震**在厚重防御与骤然爆发间反复腾挪；全套手绘水粉卡面与立绘、完整战斗姿态动画、**6 章时间线纪事**及全先古专属对白一应俱全。

#### 4. 缀骸异客：血肉嵌合 · *The Fleshweaver: Chimeric Graft*（`TaxidermistMod` v2.13.1）
> *提着标本瓮与银柳叶刀游走菌丛的缀骸异客，万物生灵在他眼中皆可拆解与重塑。*

围绕随战局扩张的**活体器官槽**展开，将**嫁接、熟化、固定、移回、失活**织成步步为营的生物炼金术，辅以**孢子菌爆**与**外科解剖**衍生出迥异流派；完整收录百余张精炼手绘卡牌、10 件职业遗物、3 瓶秘药、战斗姿态动画与 **6 章手绘纪事**。

#### 5. 寻碑游士：朱墨活字 · *The Stelewalker: Crimson & Ink*（`EpigrapherMod` v2.2.1）
> *寻访残碑断碣的金石寻碑游士，不凭蛮力破敌，而以铜印朱墨落纸成帖。*

独创**三格青铜活字印盘**，以「六枚墨字」（锋/冥/莲/玄/云/月）与「二枚朱印」（燎/影）演化叠字合文质变与朱砂活字匣异字笔力共鸣——五象**摹刻**敌势、**速拓**成章，将八极单字直拼为动态合体【拓片】一挥而就；完整配备百张水粉卡池、专属遗物药水、**6 章金石纪事**与全先古专属重逢对白。

### Ⅲ · 平行章节与隐秘终局

#### 6. 烬窑遗火 · *The Cinderkilns*（`CinderkilnsMod` v0.11.1）
> *踏入第二幕时，或许会推开另一扇尚带余温的窑门。*

以金缮裂瓷、窑变火候与沉寂陶俑构筑起与原版并行的第二幕**「烬窑」**。收录 **20 场全新遭遇**、**31 位手绘动态怪物**（含 3 组精英与 3 位风格鲜明的守关首领）及 **8 则古窑金缮奇遇**，与原版图鉴及多人难度曲线浑然相融，让每一次中段攀登都多出截然不同的破局乐趣。

#### 7. 晦阁浮影 · *The Penumbra*（`PenumbraMod` v0.8.1）
> *荣耀看台的繁华背面，是水银侧镜廊、擒纵钟楼与天鹅绒折幕后的静谧后台。*

作为与原版第三幕并行的镜面章节**「晦阁」**，收录 **18 场独立遭遇**、**24 位风格诡丽的动态手绘怪物**（含三大首领**恐惧模式专属强化与支配词条**）、自然混入第三幕事件池的 **8 则后台奇遇**、**6 件事件遗物**、**3 种卡牌附魔**与零字状态牌【空拍】；在光影错位与节拍停顿间，赋予高塔末段诡谲的节奏张力。

#### 8. 伪穹真渊 · *False Apex, True Abyss*（`ApexAbyssMod` v0.9.2）
> *第三幕的帷幕落下，攀登真的结束了吗？*

寻觅散落前三幕的三道隐秘烙印，让那枚沉海的错种在牌组深处悄然苏醒——是止步于云端粉饰的**「穹顶：原初工坊」**，还是顺着古树深根直坠被抹去的**「塔底：放逐深根」**，一切交由你的抉择揭晓。串联裂隙试炼、双路线守门战与截然不同的终极对决；通关后更献上覆盖 **全部 9 位角色（6 原版 + 3 原创）共 18 幅全屏 6 分镜交互手绘结局画卷**，逐格点亮每位攀登者的真正归宿。

### Ⅳ · 世代星盘与契约大修

#### 9. 星轨世录 · *Astral Lineage*（`AstralLineageMod` v0.9.7）
> *当涅奥隐去旧日赐福，攀塔者以世代塔烬点亮夜之星镜，在契约圣坛前亲手铸就每一局试炼。*

融合跨世代家族星盘与哈迪斯式策略契约的全局规则大修：主界面内置对称 `5 脉 × 5 阶` 共 **25 项高自主性战略能力**的**【夜之星镜】**（满阶 `4,625` 塔烬，涵盖首轮换牌、休息处双动、跨轮留甲存能、最右保留、家学四式起始变法、奖励重掷、命炉易形、净火焚牌、重燃薪火、萃炼灵药、入店典当、购买补货、60 金赊契、精英遗物二选一及首箱皇家三阶秘藏）；踏入高塔时取代传统进阶等级，于**【契约圣坛 · 战前整备】**自由缔结 **33 项战阵与戒律契约**（满额 80 点热度与 8 阶十点热度赏金，10 热度对标原版进阶 10，20/40/60 热度解锁 0 热度三阶【王权支配】并逐阶破限热度上限，含最高通关热度荣誉铭章与 3 组持久化自定义热度预设），为本代传人择定 **18 大颠覆性双刃传人特质（三选一）**、起始牌组流派与个人行装，并完整支持 **1–4 人单机与多人联机分权锁步同步**。

## 📝 最近更新 (Release Notes)

### 📅 2026-12-28 · 全八款资料片联合深度审计与稳定性大修

- **先古归途** (`TenAncientsMod` **v1.5.2**)
  - 联合审计稳定性大修：修复拗脊地图改造遗物多人认领顺序竞态并尊重节点/任务保护（移除失败安慰奖）；修复红毡托盘改序双领三选一、单座船票/叼信铜环按主牌组实例精确绑定、背面货签联机同步与退房/断线取消防挂起、陪葬付款前消耗目标 RNG、活酒母同名新瓶继承旧发酵进度、BaseLib 配置迁移提前删旧文件及阿摁/白手套零目标赠礼过滤；暴露 TryScheduleParallelActAncient 完整平行章节先古调度接口，修复扣眼牙/跛拍器/鲫鱼饼模与时间线槽位作用域，补全空选取消恢复、BGM 节流冷却与 AssemblyVersion
- **尖塔异闻** (`SpireOdysseyMod` **v2.11.1**)
  - 联合审计稳定性大修：修复《退号泊位》《逆流阶梯》全票共享事件读取 canonical 模板抛异常退回原版随机及断线票残留问题；消除《井中半月》《迁徙路牌》非共享改图联机收益分歧；重写「回途」附魔改用原版 ModifyCardPlayResultLocation 正确洗回抽牌堆并排除 X 费附魔边界；修复《双颈兽栏》后选死亡漏结算、事件选牌擅自清空过滤器、跨幕续篇先收信物后降级及信物冷却未持久化；事件配置改为仅原子写专用 ModEvents.cfg 绝不覆写旧 .cfg，修正双吊篮假货单、鹿角相框、蛾纱、引火蛾、影子当铺、石卒文案、只读铭牌悬停、负对数极小权重抽样及空选取消恢复
- **淬火行者：炉芯相变** (`RepairerMod` **v2.14.1**)
  - 联合审计稳定性大修：修复废料区逃过原版回合末清理导致《焚炉急锻》临时 0 费跨回合保留漏洞；废料真消耗全面接入原版 CardCmd.Exhaust 恢复跨模组消耗遗物联动；修复满驻留废料区被普通牌/煤灰挤出、《不熄锻炉》触发震爆重入吞奖励与中断后续层、《涤渣清炉》《百炼重刃》真可选消耗及超临界三栏牌公共效果重复结算 3 次；修复极境护铠越界触边格挡、绝缘层/敛寒起火/烬火焚渣预览精度、怒焰炉膛出牌前快照、联机《传火接力》升级分层与只读预览、任务牌误判炉渣及《百铁洪流》极简去易伤；支持星轨世录 10 热度通关等价解锁第 6 时间线节点，优化分组退出清理与动画序号防覆写
- **缀骸异客：血肉嵌合** (`TaxidermistMod` **v2.13.1**)
  - 联合审计稳定性大修：脱落器官真消耗全面接入原版 CardCmd.Exhaust 恢复《食腐胃囊》与跨模组消耗联动；修复《双头龙心》单体首领战回退再打原目标、联机《器官转殖》擅自缝合/喂养队友器官、槽位选择器取消回退槽 0 与异步操作后缺原器官复检；重做孢子 HUD 精确区分单体/全体/连续菌爆与延迟控脑，补全多次起搏脱落与《活体克隆》先扩容预览；修复《变色表皮》重放双拿盾、《寄生控脑》死后错转收益、跨玩家技能格挡归属、《百骸缝合怪》改按器官数决定段数消除熟化平方成长与关闭金框不彻底；支持星轨世录 10 热度通关等价解锁第 6 纪元，优化分组退出清理、动画序号、非本角色零静态追踪与 BGM 节流
- **寻碑游士：朱墨活字** (`EpigrapherMod` **v2.2.1**)
  - 联合审计稳定性大修：修复《望月步》+《归宗斩》零费攻防循环（每张实体牌每回合至多通过【月】获一次减费）；历史记录统一为不可变快照彻底修复《传拓千秋》丢失速拓残帖身份；修复活字祖盘【云云影】单次双回能与纯朱母帖绕过每回合一次回能限制；清除只读 GetTrayPower 写战斗状态副作用；修复非寻碑队友首张受赠拓片漏记历史、击杀摹刻通知错目标敌人与【锋】主动/自动转火分裂；增强五象摹刻计入伤害修正、HUD 跨盘连成帖与余墨预览、残帖月字保留标记、《万字锦盒》自动升级、四张卡顺序描述与双鱼铜水滴极简；支持星轨世录 10 热度等价解锁第 6 纪元并优化退出清理与 BGM 节流
- **烬窑遗火** (`CinderkilnsMod` **v0.11.1**)
  - 联合审计稳定性大修：事件占比改为仅原子写入专用 ModEvents.cfg 绝不覆写历史模组 .cfg；修复合卺双盏「合卺红绳」0 层施加被原版跳过导致穿盾惩罚彻底失效；修复《哑钟铸范》在小型社区职业抛异常、47 个能力静态描述触发 AssertMutable 异常与饕书瓮救回牌跨回合减费失效；补齐 BGM 后台失焦静音（MuteInBackground）、安全驱动者释放与音频流 Dispose 解决跨模组静音漂移；接入先古归途完整调度接口与解锁过滤、修复礼让未解锁 Act 2、事件游标回绕与裂隙幂等桥接；修复过堂厘金、盲司灯熄火跌撞、走马冥灯停灯伤害预览、套匣封泥瓮、金漆排 X 费、空鸣钟弱怪减压、2P 倍率预览、空选取消恢复与骨骼回调解绑
- **晦阁浮影** (`PenumbraMod` **v0.8.1**)
  - 联合审计稳定性大修：修复「朱批封印」在出牌入 Play 堆瞬间提前自解封导致惩罚失效；修复镜中歌姬镜像死亡反噬因传入死亡来源被原版拦截归零；修复多人断头台魔术师队友阵亡后换刀数学无解；修正三大首领恐惧支配中英文 ascension.json 说明与实际软惩罚/全队计数一致；修复双人局倍率预览（盗钟鼠/朱批封印）与能力二次叠层取整；补齐 BGM 后台失焦静音、安全驱动者释放与音频流 Dispose，事件配置改为仅原子写专用 ModEvents.cfg 并修复队列回绕读档；优化《试演替身》《蜡筒灌录》、礼让解锁 Act 3、接入先古归途完整调度接口、错开无头模特+副镜开场爆发、【钦定】防重入与空选取消恢复
- **伪穹真渊** (`ApexAbyssMod` **v0.9.2**)
  - 联合审计稳定性大修：修复联机任务同步遗漏 ThirdPartyAct4Policy 且补校验房主身份；将第四幕入幕改造为可回滚事务并修复传送门加载异常吞错与 4.5s 超时提前放行输入；修复时间线第 7/8 章翻页补丁误对静态 StoryModel.NextChapter/PrevChapter 声明 __instance 导致死代码；补齐 BGM 后台失焦静音、安全驱动者释放与音频流 Dispose；持久化暂存烙印/血契与裂隙坐标；修复 4A 薪火死亡爆炸传死亡来源归零、Act4Heart 串联读档去重短路、4B 沉溺/饥饿根系漏滤队友额外回合、涅奥第 2/3 管兼容星轨厚皮与换阶段力量快照、逆向赐福与 4B 工台先古遗赠稳序/禁锻造兼容、结局纹章统一幂等键、锦衣抽丝小数累积、16:10 漫画防拉伸与原型能力安全访问

### 📅 2026-12-23 · 先古归途 v1.5.1 创意工坊规则 3 合规重构（彻底移除动态 IL 发射）

- **先古归途** (`TenAncientsMod` **v1.5.1**)
  - 彻底移除可选 BaseLib 配置桥接中的 System.Reflection.Emit / AssemblyBuilder 动态类型发射（全面符合 Mega Crit Steam 创意工坊 Rule 3 审核规范），改用零硬依赖静态 Harmony 钩子直接复用具体 SimpleModConfig 实例并完整保留 4 项双语设置与恢复默认快照

### 📅 2026-12-23 · 先古归途 v1.5.0 / 尖塔异闻 v2.11.0 全面模块化与社区兼容重构

- **先古归途** (`TenAncientsMod` **v1.5.0**)
  - 对标第二/三/四幕模组完成模块化重构（保留零 BaseLib 硬依赖与跨模组反射门面）：拆分 1,543 行巨石补丁为 8 大职责模块并开放 TenAncientsContentRegistry 及原生 ten_ancients / ancient_share 控制台指令；新增社区第三方先古三种协同策略（等权池共存/按比例保底/优先礼让），支持第三方第 2/3 幕章节、尊重 BaseLib ShouldForceSpawn 并修复 _sharedAncientSubset 与未解锁先古调度缺陷；补齐原版第 6 角色愚者（FOOL）全部 10 位先古三阶双语对白并改为动态扫描全角色对白；修复 BacksidePriceTag 联机翻签硬失步、GuardEmptyDeckCardCancelSelection 软锁、QuickSL 误清状态、PowerModel 参数类型不匹配、可选 BaseLib 配置桥接与后台静音/Timeline/ActionBar/多件遗物附魔 P0/P1 隐患
- **尖塔异闻** (`SpireOdysseyMod` **v2.11.0**)
  - 对标第二/三/四幕模组完成模块化重构（保留 OdysseyEventWeightPatch 跨模组反射门面）：拆分 1,717 行权重调度巨石为兼容/注册表/配置库/调度器/铭牌/安全防护模块并新增 odyssey 诊断指令与烬窑/晦阁双向配置同步；新增第三方奇遇三种协同策略（共享总占比/保护第三方公平权重/礼让外部调度器）与第三方社区第 1–3 幕章节奇遇自动桥接，补齐 ModelDb.AllSharedRelicPools 公共遗物池与可扩展角色选项注册表；修复 UnanimousSharedEventPatch 失效字段与重复事件软锁、TwoNeckedGiraffe 联机 RNG 失步、非共享事件共享地图竞态、跨玩家信物互相覆盖、铭牌误显「鹿角相框」、读档重洗队列、eventsVisited 回绕、配置误刷磁盘、BGM 后台静音与共享 Hub 退出竞态，并补齐 3 张 256×256 药水大图

### 📅 2026-12-23 · 三原创角色资料片对标第四幕架构全面模块化重构与社区兼容性升级

- **淬火行者：炉芯相变** (`RepairerMod` **v2.14.0**)
  - 对标第四幕架构完成全面模块化重构与社区兼容升级：将 RepairerMechanics（2696行）/RepairerScrapHudController（1835行）/RepairerCombatAnimationPatch（1541行）/RepairerMultiplayerCards/Timeline/BGM/HandPreview 拆分为 20 个单一职责模块并开放 RepairerEvents 与 RegisterActPalette 扩展口；根治联机减费能力 CrossDriveSkillDiscountPower/CrossDriveAttackDiscountPower 在只读钩子 TryModifyEnergyCostInCombat 修改状态引发的多人失步与参谋模组污染、RemnantFilter 误拉震爆新抽手牌、StoreAndSmeltJunkInScrap 震爆重入与嵌套自动出牌状态覆盖；补全 FurnaceSingularity/BiphaseDispatch/WasteHeatCannon/药水预览精度并改用零分配震爆金框快路径；非淬火行者对局改为懒加载 HUD 并缓存字体与反射，统一 NGame.Quit/_ExitTree 关闭释放顺序与 IsInstanceValid/TreeExiting 骨骼清理；升级 BaseLib 幂等配置与主菜单兜底注册、Timeline 反射安全初始化/防抖/双大小写故事键/ObtainedNoSlot 修复、BGM 精确类型匹配与 MuteInBackground 响应，并修复 Steam 好友状态漏列原版愚者（FOOL）
- **缀骸异客：血肉嵌合** (`TaxidermistMod` **v2.13.0**)
  - 对标第四幕架构完成全面模块化重构与社区兼容升级：将 TaxidermistMechanics（1921行）/TaxidermistOrganHudController（2023行）/TaxidermistCombatAnimationPatch（1325行）/Timeline/BGM/HandPreview 拆分为 21 个单一职责模块，清理空壳遗留文件并开放 TaxidermistModApi（含自定义奇美拉供体解析）与 RegisterActPalette 扩展口；根治联机器官移植 OrganTransplant 与活体克隆 LiveCloning 未清空 DeckVersion 导致跨玩家污染主牌组的致命缺陷、TriggerSporeburstSingle 先喂奇美拉后减孢子误删新挂菌丝孢子的顺序错误、CompoundEyeNerve 词典与战内数值错位、DebridementConsult 金框误判自身、重入活跃槽位快照未复检与联机复活丢牌；统一全卡池驱逐感知共鸣金框并完整遵循 EnableResonanceHandGlow 配置；非缀骸异客对局改为懒加载 HUD 并缓存字体，统一 NGame.Quit/_ExitTree 关闭释放与 IsInstanceValid/TreeExiting 骨骼清理；升级 BaseLib 幂等配置、Timeline 反射安全初始化/防抖/双大小写故事键/ObtainedNoSlot 与胜利校验、BGM 精确类型匹配与 MuteInBackground 响应，并修复 Steam 好友状态漏列原版愚者（FOOL）
- **寻碑游士：朱墨活字** (`EpigrapherMod` **v2.2.0**)
  - 对标第四幕架构完成全面模块化重构与社区兼容升级：将 EpigrapherMechanics（1671行）/EpigrapherTrayHudController（1869行）/EpigrapherCombatAnimationPatch（1264行）/RubbingCard（1042行）/EpigrapherTrayState/Timeline/BGM/HandPreview 拆分为 20 个单一职责模块并开放 EpigrapherModApi（含自定义敌人意图摹刻解析 RegisterCustomIntentResolver）与 RegisterActPalette 扩展口；根治 TryGetLocalEpigrapherOwner 误判隐藏印盘导致原版及社区角色对局全局刷出敌方摹刻意图徽章与污染 NCombatUi 节点树的严重缺陷，改为非寻碑游士零侵入懒加载；修复 AncientSteleSlash 击杀目标漏摹、PineSootInkstick 速拓残帖后笔力预览错位、TenThousandScrolls/CarrierPigeonScroll/ForgedRemnant 丢失残帖标记、Edge 多段切目标陈旧引用及第三方怪物 AttackIntent.DamageCalc() 未保护崩溃风险；补齐 AncestralTypePlate/OrchidPavilion/SiphonTranscribe/SteleThiefHand 预览精度，统一 NGame.Quit/_ExitTree 确定性释放与 IsInstanceValid/TreeExiting 清理，升级 BaseLib 幂等配置、Timeline 反射安全初始化/防抖/双大小写故事键/胜利校验、BGM 精确类型匹配与 MuteInBackground 响应，并修复 Steam 好友状态漏列原版愚者（FOOL）

### 📅 2026-12-23 · 第二幕《烬窑遗火》与第三幕《晦阁浮影》全面模块化重构与社区章节兼容升级

- **烬窑遗火** (`CinderkilnsMod` **v0.11.0**)
  - 对标第四幕架构完成全面模块化重构与社区第二幕兼容升级：拆分 1218 行巨石补丁为选幕路由、事件调度、先古桥接、战斗钩子与运行期防护五大职责模块；新增 CinderkilnsModCompatibility 跨模组兼容层与三种社区第二幕协同策略（等权池共存 / 保底 50% 权重防稀释 / 优先礼让其他社区第二幕），单人关闭或礼让时改为在原版与其他社区第二幕间公平重抽不饿死其他章节且不扰动下游随机流；零硬编码动态桥接全部面向 Hive 的社区/BaseLib 先古与奇遇；新增 CinderkilnsContentRegistry 可扩展注册表（遭遇/事件/先古/选幕覆写/图鉴评语/BGM 覆写及零依赖桥接第四幕裂隙解析器）与 cinderkilns 诊断/直达控制台指令；升级 BaseLib 配置为幂等防恢复默认污染注册与主菜单兜底挂载，补全全角色（含社区角色）图鉴评语并修复 Steam 好友状态漏列愚者（FOOL）与选牌空取消拦截越界问题
- **晦阁浮影** (`PenumbraMod` **v0.8.0**)
  - 对标第四幕架构完成全面模块化重构与社区第三幕兼容升级：拆分 1169 行巨石补丁为选幕路由、事件调度、先古桥接、战斗钩子与运行期防护五大职责模块；新增 PenumbraModCompatibility 跨模组兼容层与三种社区第三幕协同策略（等权池共存 / 保底 50% 权重防稀释 / 优先礼让其他社区第三幕），单人关闭或礼让时改为在原版与其他社区第三幕间公平重抽且不扰动下游随机流；零硬编码动态桥接全部面向 Glory 的社区/BaseLib 先古与奇遇并修复未按 GetUnlockedAncients 过滤的缺陷；新增 PenumbraContentRegistry 可扩展注册表（遭遇/事件/先古/选幕覆写/图鉴评语/BGM 覆写及零依赖桥接第四幕裂隙解析器）与 penumbra 诊断/直达控制台指令；升级 BaseLib 配置为幂等防恢复默认污染注册与主菜单兜底挂载，补全全角色（含社区角色）图鉴评语、退出图鉴/骨骼缓存释放、无遭遇兜底多人 Boss 倍率，并修复 Steam 好友状态漏列愚者（FOOL）与选牌空取消拦截越界问题

- 查看全部历史版本记录：[CHANGELOG.md](CHANGELOG.md)。

## 🛠️ 安装与无损覆盖指南

### 1. 前置依赖

- **《先古归途》(`TenAncientsMod`)**：免前置原生运行，解压即可启用。
- **其余八部资料片**：请先在 Steam 创意工坊订阅并启用 **`BaseLib`（`v3.4.10` 或更高版本）**。

### 2. 手动解压目录（未使用上方一键安装器时）

将所需独立 `.zip` 内的模组文件夹（如 `TenAncientsMod/`、`RepairerMod/`、`ApexAbyssMod/` 等）完整解压至游戏 `mods` 目录即可：

- **Windows (Steam)**：`Steam\steamapps\common\Slay the Spire 2\mods\`
- **macOS (Steam)**：`~/Library/Application Support/Steam/steamapps/common/Slay the Spire 2/SlayTheSpire2.app/Contents/MacOS/mods/`
- **Linux / Steam Deck (Steam)**：`~/.local/share/Steam/steamapps/common/Slay the Spire 2/mods/`

### 3. 无损覆盖升级

全系列底层模组 ID 保持恒定。日后升级时，直接再次运行上方一键脚本（或下载新版独立 `.zip` 解压覆盖同名文件夹），即可无缝延续全部时间线解锁、图鉴记录与游戏进度。
