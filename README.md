# MATLAB 从基础操作到数学计算与工程建模

[开始阅读](Part01/00_intro/README.md)　·　[第一篇分节目录与进度](Part01/README.md)　·　[全书目录](CONTENTS.md)　·　[按任务和函数查](#按任务和函数查)　·　[复习资料](review/README.md)

MATLAB 是 MathWorks 开发的数学计算与编程环境。本书从一行算式开始，学习怎样把纸面公式写成程序，把仪器记录变成可核对的数据，再用留出的观测检验一个工程模型。

## 第一篇 MATLAB 基础入门

如果已经会用 C 编写采集程序，最值得留意的是 MATLAB 中一条语句可以处理一整组数。若第一次接触编程，可以先看完整窗口中输入和结果的位置。第一篇只用基础 MATLAB，模拟数据随书提供，无需开发板。每章的清单、操作实拍、运行记录和练习解答都可独立阅读。

| 学习阶段 | 正文 | 做完能解释什么 |
| --- | --- | --- |
| 认识工具 | [导论](Part01/00_intro/README.md) · [1 使用桌面](Part01/01_desktop/README.md) | 改了读数怎样重算，程序和结果分别存在哪里 |
| 读写公式 | [2 语句与数值](Part01/02_statements/README.md) · [3 公式与函数](Part01/03_formulas/README.md) | 为什么计算顺序、类型和括号都会改变结果 |
| 写出算法 | [4 数组与矩阵](Part01/04_arrays/README.md) · [5 程序设计四课](Part01/05_programming/README.md) | 怎样按时间追踪样本、写成函数并调试 |
| 检验数据 | [6 数据可视化](Part01/06_graphics/README.md) · [7 文件与结果](Part01/07_data/README.md) | 图上哪些点来自测量，怎样从原文件发现缺帧 |
| 综合实验 | [从采样记录判断首次报警](Part01/08_model/README.md) | 改动一个样本或一条规则，报警结论怎样改变 |

[阅读进度和配套实验](Part01/README.md)　·　[第一版入门讲义](review/first_edition/README.md)　·　[旧版 12 个专题与 19 道题](review/README.md)

## 后续两篇　数学计算与工程建模

下表为后续两篇的写作路线。第一篇只用简单公式练语法。第二篇再从数学题的已知条件出发选 MATLAB 方法，第三篇把方法组合成可以独立验证的模型。

| 规划范围 | 从哪里查 | 计算任务 |
| --- | --- | --- |
| 第二篇 P08–P09 | [符号与数值](CONTENTS.md#p08符号计算与数值计算) · [斯图尔特上册](CONTENTS.md#p09微积分计算--函数到微分方程) · [下册](CONTENTS.md#p09微积分计算--级数到向量场) | 极限、求导、积分、微分方程、级数与向量场 |
| 第二篇 P10 | [利昂主线](CONTENTS.md#p10线性代数计算--利昂主线) · [雷等章节对照](CONTENTS.md#从雷等的章节反查) | 线性方程组、特征值、矩阵分解与可靠性 |
| 第二篇 P11–P15 | [数值、统计与变换](CONTENTS.md#第二篇数学计算) | 误差、概率、插值、拟合、优化与频域分析 |
| 第三篇 P16–P27 | [电路与工程建模](CONTENTS.md#第三篇电路与测量建模) | 从节点电压、RC、ADC 和辨识走到嵌入式 C 对照 |

## 按任务和函数查

[全部问题索引](CONTENTS.md#带着问题查例题)　·　[`size`](Part01/01_desktop/11_查帮助与调用函数.md#151-传名字还是传数据)　·　[`double`](Part01/02_statements/08_类型与精度.md)　·　[`exp`](Part01/03_formulas/21_电容充电与仪器读数.md#37-综合算例电容充电)　·　[`max`](Part01/04_arrays/04_按维统计.md)　·　[`break`](Part01/05_programming/02_循环.md)　·　[`plot`](Part01/06_graphics/01_折线与多列数据.md#62-三行两列能画几条线)　·　[`readtable`](Part01/07_data/01_读写矩阵与表.md#72-同一份文件两种读法)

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
