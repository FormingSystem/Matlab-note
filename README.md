# MATLAB 从基础操作到数学计算与工程建模

[认识 MATLAB](Part01/P00_认识MATLAB与第一次计算.md#0.1_MATLAB%20是什么)　·　[看懂桌面](Part01/P00_认识MATLAB与第一次计算.md#0.1.3_在%20MATLAB%20桌面上读一份计算结果)　·　[第一次上机](Part01/P00_认识MATLAB与第一次计算.md#0.2_第一行算式在哪里输入)　·　[全书目录与索引](index/CONTENTS.md)　·　[按问题找例题](index/CASES.md)　·　[复习资料](review/README.md)

MATLAB 是 MathWorks 开发的科学与工程计算软件，也是用来编写计算程序的语言。它的名字来自 **Matrix Laboratory**（矩阵实验室）。把几百次测量按行排好，每列放一种读数，便可以用一条算式处理整列数据，再把结果画成曲线。

一台设备断电后，外壳多久能冷却到室温附近？记录仪可以告诉你过去半小时有多热。要估计接下来半小时的温度，还得提出一条降温规律，用它作预测，再留出几次读数来检验。这本书从这样的计算讲起，先带你熟悉 MATLAB 桌面和语言，再按微积分和线性代数各自的顺序学习计算。每遇到一种新方法，就用它分析读数、建立模型或检验预测。

## 第一篇　MATLAB 语法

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

接着读[第 10 章　数值函数与符号计算](Part01/P10_数值函数与符号计算.md)。从同一个电流公式出发，区分数值、函数句柄与符号式，再练习化简、代换、解方程和生成数值程序。

## 第二篇　微积分

[上、下册 16 章 116 节](Part02/大纲.md)依《斯图尔特微积分》第 9 版排列。从函数的四种表示读到极限、导数和积分，再学微分方程、级数、多元函数与向量微积分。大纲逐节列出原书页码、练习起页和 MATLAB 任务。

现在可读两组章末实验，正课待写。

- [第 1 章　函数与模型](Part02/P01_函数与模型.md)　电阻只能调到 2000 Ω，为什么公式在 4000 Ω 处仍能算出电压？从分压公式查定义域、图像与反函数。
- [第 2 章　极限与导数](Part02/P02_极限与导数.md)　区间平均变化率能代替某一刻的变化率吗？比较放电记录、两侧取点与符号极限。

## 第三篇　线性代数

[7 章 40 节学习计划](Part03/大纲.md)依利昂《线性代数》原书第 9 版排列。从线性方程组出发，依次学习行列式、向量空间、线性变换、正交性、特征值和数值线性代数。使用雷等第 5 版时，可[按原书节号查对应内容](index/BOOKS.md#从雷等的章节反查)。本篇正课待写。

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
