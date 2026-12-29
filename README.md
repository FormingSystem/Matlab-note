# MATLAB 从基础操作到数学计算与工程建模

[认识 MATLAB](Part01/P00_认识MATLAB与第一次计算.md#0.1_MATLAB%20是什么)　·　[看懂桌面](Part01/P00_认识MATLAB与第一次计算.md#0.1.3_在%20MATLAB%20桌面上读一份计算结果)　·　[第一次上机](Part01/P00_认识MATLAB与第一次计算.md#0.2_第一行算式在哪里输入)　·　[全书目录与索引](index/CONTENTS.md)　·　[按问题找例题](index/CASES.md)　·　[复习资料](review/README.md)

MATLAB 是 MathWorks 开发的科学与工程计算软件，也是用来编写计算程序的语言。它的名字来自 **Matrix Laboratory**（矩阵实验室）。把几百次测量按行排好，每列放一种读数，便可以用一条算式处理整列数据，再把结果画成曲线。

一台设备断电后，外壳多久能冷却到室温附近？记录仪可以告诉你过去半小时有多热。要估计接下来半小时的温度，还得提出一条降温规律，用它作预测，再留出几次读数来检验。这本书从这样的计算讲起，先带你熟悉 MATLAB 桌面和语言，再学习数学计算方法，最后用它们建立和检验工程模型。

## 第一篇　MATLAB 基础入门

[从第 0 章读起](Part01/P00_认识MATLAB与第一次计算.md) · [第一篇大纲与实验记录](Part01/大纲.md) · [按节查课文与练习](index/LESSONS.md)

| 学习顺序 | 读完可以做什么 |
| --- | --- |
| [第 0 章　认识 MATLAB 与第一次计算](Part01/P00_认识MATLAB与第一次计算.md) | 看懂桌面上的文件、变量和图表，输入第一条命令并核对结果 |
| [第 1 章　使用桌面](Part01/P01_使用MATLAB桌面.md) | 在命令窗口试算，保存脚本，查看工作区 |
| [第 2 章　变量、表达式与数据类型](Part01/P02_变量表达式与数据类型.md) | 看懂赋值、运算顺序和数据类型对结果的影响 |
| [第 3 章　关系运算、逻辑运算与选择结构](Part01/P03_关系运算逻辑运算与选择结构.md) | 比较读数，组合条件，用 `if` 和 `switch` 选择分支 |
| [第 4 章　数学函数与公式计算](Part01/P04_数学函数与公式计算.md) | 把纸上的公式写成 MATLAB 表达式，核对单位与误差 |
| [第 5 章　数组、索引与矩阵运算](Part01/P05_数组索引与矩阵运算.md) | 按行列取数，分清逐元素计算与矩阵运算 |
| [第 6 章　循环语句与执行控制](Part01/P06_循环语句与执行控制.md) | 用 `for` 和 `while` 逐帧处理记录，检查循环何时结束 |
| [第 7 章　函数定义、作用域与调试](Part01/P07_函数定义作用域与调试.md) | 把多路采样表拆成时间和电流，查出各路第一次越限的时刻 |
| [第 8 章　图形对象与数据可视化](Part01/P08_图形对象与数据可视化.md) | 把三帧电流画在指定的坐标轴上，从曲线读回时刻和电流 |
| [第 9 章　表、文件与数据处理](Part01/P09_表、文件与数据处理.md) | 从文件读表，按编号查缺行和缺值，写回后核对原始读数与估计值 |

[第 7 章末十二题](index/CASES.md#第-7-章末练习) · [第 8 章末十二题](index/CASES.md#第-8-章末练习) · [第 9 章末十二题](index/CASES.md#第-9-章末练习) · [综合实验　首次报警能否确定](Part01/M_首次报警能否确定.md)

## 第二篇与第三篇　从计算到建模

[第二篇 P08.01 三类输入](Part02/P08_数值函数与符号计算.md)从同一条电流公式出发，比较数值、函数句柄与符号式。[P08.02 精确量与化简](Part02/P08_数值函数与符号计算.md#P08.02_精确量与化简)讲展开、分解与化简，检查公式的取值限制。[P08.03 变量替换与精度](Part02/P08_数值函数与符号计算.md#P08.03_变量替换与精度)从代入字母讲到按帧配对和交付误差。[P08.04 解代数方程](Part02/P08_数值函数与符号计算.md#P08.04_解代数方程)从目标值反求输入，检查有没有漏根。[P08.05 公式转数值程序](Part02/P08_数值函数与符号计算.md#P08.05_公式转数值程序)讲怎样指定输入顺序、按组计算，分别接收多个结果并生成函数文件。[P09.01 函数与定义域](Part02/P09_微积分计算.md#P09.01_函数与定义域)从分压电路出发，区分绘图区间和显示范围，检查断点、变换与反函数的分支。[P09.02 极限、连续性与离散变化率](Part02/P09_微积分计算.md#P09.02_极限、连续性与离散变化率)沿用放电曲线，比较区间平均与瞬时变化，按采样间隔求差商。第二篇后续内容和第三篇列出学习计划。

- [第二篇　数学计算](Part02/README.md)　从函数和采样数据到微积分、线性代数、统计、拟合、优化与变换。[按三部数学教材反查](index/BOOKS.md)。
- [第三篇　电路与测量建模](Part03/README.md)　从节点电压、充放电和 ADC 标定到参数辨识与嵌入式 C 验证。

## 按任务和函数查

[语法与符号](index/CONTENTS.md#我想找一个符号) · [任务索引](index/CONTENTS.md#我想让-matlab-做一件事) · [函数名](index/CONTENTS.md#按函数名查) · [早期入门讲义](review/first_edition/README.md) · [旧题复习](review/README.md)

## Windows 批量检查

已经能在命令窗口运行示例的读者可以跳过这一项。下面的 PowerShell 命令会启动 MATLAB，在 `review/P00_start` 调用 [check_environment.m](review/P00_start/check_environment.m)。先读这个文件的第 6～8 行，无须另行输入。

```matlab
    coefficients = [1 2; 3 4];
    weights = [1; 2];
    result = coefficients * weights;
```

第一行的两个数分别乘以 1 和 2，相加得到 `1*1 + 2*2 = 5`。第二行同样算出 `3*1 + 4*2 = 11`。程序检查结果是否恰好是两行一列的 `[5; 11]`。在仓库内打开 PowerShell，执行下面的命令。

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
