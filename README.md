# MATLAB 从基础操作到数学计算与工程建模

[第一次计算](Part01/00_intro/README.md)　·　[全书目录与索引](CONTENTS.md)　·　[按问题找例题](CASES.md)　·　[复习资料](review/README.md)

MATLAB 是 MathWorks 开发的数学计算与编程环境。在同一个窗口里，你可以先算一个温差，把连续的读数画成曲线，再用没参加计算的另一笔测量检验预测。本书从命令行的一次计算开始，逐步把问题写成可以复算的程序。

## 第一篇　MATLAB 基础入门

[从导论读起](Part01/00_intro/README.md) · [全部节次、阅读进度与实验记录](Part01/README.md)

按逻辑符号查　[非 `~`](Part01/03_logic/3.2_逻辑运算与真值表/01_逻辑非.md) · [与 `&`](Part01/03_logic/3.2_逻辑运算与真值表/02_与或异或.md#四种输入一张真值表) · [短路与 `&&`](Part01/03_logic/3.2_逻辑运算与真值表/02_与或异或.md#短路与和短路或) · [或 `|`](Part01/03_logic/3.2_逻辑运算与真值表/02_与或异或.md#四种输入一张真值表) · [短路或 `||`](Part01/03_logic/3.2_逻辑运算与真值表/02_与或异或.md#短路与和短路或) · [异或 `xor`](Part01/03_logic/3.2_逻辑运算与真值表/02_与或异或.md#四种输入一张真值表)

| 学习顺序 | 从哪里开始 | 要回答的问题 |
| --- | --- | --- |
| 认识 MATLAB | [导论](Part01/00_intro/README.md) · [1 使用桌面](Part01/01_desktop/README.md) | 工作区还留着旧值，怎样重新计算？ |
| 学会写语句 | [2 变量、表达式与数据类型](Part01/02_basics/README.md) | 怎样从算式读出值、尺寸和类型，再从位置查回原始读数？ |
| 比较数值 | [3 关系运算、逻辑运算与选择结构](Part01/03_logic/README.md) · [3.1 关系运算符与逻辑值](Part01/03_logic/3.1_关系运算符与逻辑值/01_关系表达式.md) | “达到上限”和“超过上限”在什么情况下会给出不同的答案？ |
| 3.2 与、或、非、异或 | [一张表查四种输入](Part01/03_logic/3.2_逻辑运算与真值表/02_与或异或.md#四种输入一张真值表) · [否定组合条件](Part01/03_logic/3.2_逻辑运算与真值表/03_否定组合条件.md) | 两个条件都成立时，“或”和“异或”为什么给出不同的结果？ |
| 3.3 逐元素逻辑与短路求值 | [逐项判断](Part01/03_logic/3.3_逐元素逻辑与短路求值/01_逐元素逻辑.md) · [短路求值](Part01/03_logic/3.3_逐元素逻辑与短路求值/02_短路与和短路或.md) · [用 `isempty` 保护首项访问](Part01/03_logic/3.3_逐元素逻辑与短路求值/03_访问首项前的保护.md) | 同一帧的两个条件怎样配对？没有读数时，怎样避免访问 `v(1)`？ |
| 3.4 组合条件与运算优先级 | [括号与优先级](Part01/03_logic/3.4_组合条件与运算优先级/01_运算符与分组.md) · [短路与和逐元素或混用时怎样求值](Part01/03_logic/3.4_组合条件与运算优先级/02_分组与求值.md) · [区间条件与 `fix`](Part01/03_logic/3.4_组合条件与运算优先级/03_区间条件.md) | 为什么 `0 <= x <= 255` 连 256 也能放过？ |
| 3.5 逐项判断与整组判断 | [`any`、`all` 与空输入](Part01/03_logic/3.5_逐项判断与整组判断/01_any、all与空输入.md) · [按行、按列与整表判断](Part01/03_logic/3.5_逐项判断与整组判断/02_按维判断.md) · [同一个位置](Part01/03_logic/3.5_逐项判断与整组判断/03_同一个位置.md) | 两个条件各有一笔满足，能保证有一笔同时满足吗？ |
| 3.6 `if` 语句 | [三种格式与单路 `if … end`](Part01/03_logic/3.6_if语句/01_单路选择.md) · [双路 `else`](Part01/03_logic/3.6_if语句/02_双路选择.md) · [多路 `elseif`](Part01/03_logic/3.6_if语句/03_多路选择.md) · [数组条件与短路求值](Part01/03_logic/3.6_if语句/04_条件取值与求值语境.md) | 条件为假时，哪些语句会跳过？哪些变量会保留旧值？ |
| 3.7 分支顺序与嵌套 | [多个独立的 `if`](Part01/03_logic/3.7_分支顺序与嵌套/01_多个独立的if.md) · [一条 `elseif` 链](Part01/03_logic/3.7_分支顺序与嵌套/02_一条elseif链.md) · [嵌套选择与 `else` 的归属](Part01/03_logic/3.7_分支顺序与嵌套/03_嵌套选择.md) | 两个条件都成立时，要执行两次操作，还是只选一项？ |
| 3.8 `switch` 语句 | [`switch` 与 `case`](Part01/03_logic/3.8_switch语句/01_按值匹配.md) · [可选的 `otherwise`](Part01/03_logic/3.8_switch语句/02_未匹配路径.md) · [`switch` 与 `if` 的取舍](Part01/03_logic/3.8_switch语句/03_选择语句的取舍.md) | 怎样按量程名选取满量程电压，再检查读数是否越界？ |
| 第 3 章复习与练习 | [本章小结](Part01/03_logic/章末_小结与练习/01_本章小结.md) · [复习与改错](Part01/03_logic/章末_小结与练习/02_复习与改错.md) · [编程练习](Part01/03_logic/章末_小结与练习/03_编程练习.md) | 时间窗内有记录，电压也曾达到 3 V，能断定窗内有读数达到 3 V 吗？ |
| 把公式交给程序 | [原第 3 章　表达式与函数](Part01/03_formulas/README.md) · [4 数组与矩阵](Part01/04_arrays/README.md) | 一次代入多组数据，哪些量应当一一对应？ |
| 写程序处理记录 | [5 分支、循环、函数与调试](Part01/05_programming/README.md) · [6 数据可视化](Part01/06_graphics/README.md) · [7 文件与复核](Part01/07_data/README.md) | 能在图上找到异常，再查回原始记录吗？ |
| 用记录检验结论 | [M 首次报警能否确定](Part01/M_alarm/README.md) | 若缺一帧，首次报警的时间还可信吗？ |

比较数值可查[六种比较](Part01/03_logic/3.1_关系运算符与逻辑值/02_六种比较.md)、[数组怎样配对](Part01/03_logic/3.1_关系运算符与逻辑值/03_输入怎样配对.md)和[绝对容差与 `NaN`](Part01/03_logic/3.1_关系运算符与逻辑值/04_比较的适用条件.md)。逻辑运算可查[C/C++ 的 `!` 在 MATLAB 中怎样写](Part01/03_logic/3.2_逻辑运算与真值表/01_逻辑非.md)、[真值表](Part01/03_logic/3.2_逻辑运算与真值表/02_与或异或.md#四种输入一张真值表)、[逻辑与和按位与](Part01/03_logic/3.2_逻辑运算与真值表/02_与或异或.md#逻辑与和按位与)、[“并非都成立”和“都不成立”](Part01/03_logic/3.2_逻辑运算与真值表/03_否定组合条件.md)。

[3.6 小结与练习](Part01/03_logic/3.6_if语句/05_小结与练习.md) · [3.7 小结与练习](Part01/03_logic/3.7_分支顺序与嵌套/04_小结与练习.md) · [3.8 小结与练习](Part01/03_logic/3.8_switch语句/04_小结与练习.md) · [章末复习与编程练习](Part01/03_logic/README.md#章末复习与编程练习)。原第 2 章的[标量逻辑与短路求值](Part01/02_statements/2.6_标量逻辑与短路求值/01_短路或.md)和[逐项与整组判断](Part01/02_statements/2.7_逐项逻辑与整组判断/01_逐项或.md)保留作复习。

## 第二篇与第三篇　从计算到建模

后两篇列出详细学习计划。先按手里的输入查 MATLAB 方法，再按需要验证的工程判断选项目。

- [第二篇　数学计算](Part02/README.md)　从函数和采样数据到微积分、线性代数、统计、拟合、优化与变换。[按三部数学教材反查](BOOKS.md)。
- [第三篇　电路与测量建模](Part03/README.md)　从节点电压、充放电和 ADC 标定到参数辨识与嵌入式 C 验证。

## 按任务和函数查

[语法与符号](CONTENTS.md#我想找一个符号) · [任务索引](CONTENTS.md#我想让-matlab-做一件事) · [函数名](CONTENTS.md#按函数名查) · [早期入门讲义](review/first_edition/README.md) · [旧题复习](review/README.md)

## Windows 批量检查

已能在命令窗口运行示例时可以跳过。需要从 PowerShell 检查环境时，在仓库内执行以下命令。

```powershell
$root = git rev-parse --show-toplevel
if ($LASTEXITCODE -ne 0) { throw '请先进入 MATLAB 笔记仓库' }
$matlab = (Get-Command matlab.exe -ErrorAction Stop).Source
& $matlab -wait -sd "$root/review/P00_start" -batch "check_environment"
if ($LASTEXITCODE -ne 0) { throw "MATLAB 检查失败，退出码 $LASTEXITCODE" }
```

看到 `MATLAB_NOTE_OK result=[5; 11]` 并正常退出，说明本次基础运算通过。其他终端、故障定位和验证范围见 [MATLAB 运行环境](review/P00_start/README.md)。

## 笔记和代码怎样复用

| 材料 | 适用许可 |
| --- | --- |
| 原创笔记、说明文字和自绘教学图 | [CC BY 4.0 全文](LICENSES/CC-BY-4.0.txt) · [署名与修改说明](https://creativecommons.org/licenses/by/4.0/deed.zh-hans) |
| 原创示例、函数、测试与维护脚本，包括笔记中嵌入的原创代码 | [Apache License 2.0 全文](LICENSE) · [发布者原文](https://www.apache.org/licenses/LICENSE-2.0) |

复用笔记时，请保留作者和来源，附上许可链接并标明改动。可以用文章标题、原作者、[本仓库](https://github.com/FormingSystem/Matlab-note) 中对应版本的文件链接和许可名称标注来源。混合文档按上表分别处理文字与代码。

教学操作图取自 Windows 上的 MATLAB R2026b 中文桌面。图中隐去了账号和本机路径，框线与箭头用于定位操作。MATLAB 界面与商标归其权利人所有，原界面不在自绘教学图的许可范围内。

第三方代码、数据、图表和引文保留各自来源与授权。引用资料时注明版本和出处，未确认再分发权限的原件不入库。本仓库是个人学习记录，与 MathWorks 官方文档和产品授权相互独立。

[维护约定与检查命令](AGENTS.md)

<!-- id: repository.readme -->
<!-- id: atlas.maps.knowledge_review -->
