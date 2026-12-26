# 第一篇　MATLAB 基础入门

[全书目录](../CONTENTS.md)　·　[从导论读起](00_intro/README.md)　·　[按计算任务找方法](../CONTENTS.md#带着问题查例题)　·　[复习区](../review/README.md)

用一块正在冷却的金属认识模型，用电子尺和电容学习读公式，再从设备日志判断一次报警。三组问题各有自己的输入。第一次阅读时沿着章节走，手边有一道题时可以直接从下面的节名进入。

## 怎样使用这一篇

全篇使用基础 MATLAB，操作图来自 Windows 中文版 R2026b。下载并解压本书，保持每章 `examples` 里的程序和数据放在一起。第一次使用软件，先在[导论](00_intro/README.md)里敲一行算式，再按[第 1 章](01_desktop/README.md)学习怎样调出旧命令、核对工作区和运行文件。读到程序清单，可以直接看紧随其后的回显，再沿着符号的作用范围倒回去读。图中的按钮和结果都在完整窗口中，可在阅读器中打开原图查看细节。

导论用命令行逐行复算。学会运行文件后，进入相应的 `examples` 文件夹，打开表中的脚本，单击 **运行**。章内的复算脚本把相关小实验放在一起，附有自动核对语句。正文从短清单讲起，不要求初读时就能解释脚本中的全部检查语句。运行记录保留了中文说明、输入条件或关键数值。图形的输出另在正文列出。

命令窗口记录把输入和结果放在一起。看到 `>>` 或调试时的 `K>>`，只输入提示符右边的命令，下面的数值由 MATLAB 显示。没有提示符的程序清单可以直接复制，随后的回显供核对。

## 一　使用软件

| 阅读 | 章 | 本章问题 | 复算 | 实测 |
| --- | --- | --- | --- | --- |
| 🔴 | [导论　认识 MATLAB，完成第一次计算](00_intro/README.md) | 改了读数，为什么保存的温差还没变？ | [程序](00_intro/examples/first_reading.m) | [日志](00_intro/assets/first_reading.txt) |
| 🔴 | [第 1 章　使用 MATLAB 桌面](01_desktop/README.md) | 明明保存了文件，为什么工作区里的数还没变？ | [程序](01_desktop/examples/p01_lab.m) | [日志](01_desktop/examples/p01_lab.txt) |

### 导论　认识 MATLAB，完成第一次计算

[0.1 MATLAB 是什么](00_intro/README.md#01matlab-是什么) · [0.2 找到提示符并计算](00_intro/README.md#02第一行算式在哪里输入) · [0.3 给读数和温差起名字](00_intro/README.md#03给读数和温差起名字) · [0.4 查值和复算](00_intro/README.md#04读数变了温差会跟着变吗) · [0.5 检查减法的方向和含义](00_intro/README.md#05减法会算问题也答对了吗) · [练习与解答](00_intro/README.md#章末练习)

[选读　从两次读数到降温预测](00_intro/cooling.md) · [降温程序](00_intro/examples/cooling_demo.m) · [预测和检验记录](00_intro/assets/cooling_log.txt)

### 第 1 章　使用 MATLAB 桌面

[1.1 调出旧命令再算一次](01_desktop/README.md#11-调出旧命令再算一次) · [1.2 清屏以后怎样重新计算](01_desktop/README.md#12-清屏以后怎样重新计算) · [1.3 打开程序和确认位置](01_desktop/README.md#13-打开程序和确认位置) · [1.4 编写、保存和运行脚本](01_desktop/README.md#14-编写保存和运行脚本) · [1.5 查帮助和重新开始](01_desktop/README.md#15-查帮助和重新开始) · [复习题与解答](01_desktop/README.md#章末练习)

手头有两份同名程序时，可以从[打开现有文件](01_desktop/README.md#131-打开文件时哪些东西变了)读起，再对照[按名查找的结果](01_desktop/README.md#133-怎样查出一个名字指向哪里)。[读程序练习](01_desktop/README.md#136-看见一个结果能推断出什么)里，五次查看得到同一个数，只有三次做了乘法。

第一次自己写脚本，可以从[新建和保存](01_desktop/README.md#141-从空白编辑页到第一次运行)开始。随后用[三节采样脚本](01_desktop/README.md#145-改了末码为什么最后一行仍是旧值)练习局部重算，再试试[增加一条记录](01_desktop/README.md#146-从第五行到最后一行)。

## 二　用 MATLAB 写出算法

| 阅读 | 章 | 本章问题 | 复算 | 实测 |
| --- | --- | --- | --- | --- |
| 🔴 | [第 2 章　语句、变量与数值](02_statements/README.md) | 电子尺的半毫米在哪一步丢掉了？ | [程序](02_statements/examples/p02_lab.m) | [日志](02_statements/examples/p02_lab.txt) |
| 🔴 | [第 3 章　公式与函数](03_formulas/README.md) | 同一个电路，为什么两条合法的公式算出不同的电压？ | [程序](03_formulas/examples/p03_lab.m) | [日志](03_formulas/examples/p03_lab.txt) |
| 🔴 | [第 4 章　数组、索引与矩阵](04_arrays/README.md) | 峰值所在的行号，怎样换回实际时刻？ | [程序](04_arrays/examples/p04_lab.m) | [日志](04_arrays/examples/p04_lab.txt) |
| 🔴 | [第 5 章　程序设计](05_programming/README.md) | 怎样保留首次报警，又统计完整过程？ | [程序](05_programming/examples/p05_lab.m) | [日志](05_programming/examples/p05_lab.txt) |

### 第 2 章　语句、变量与数值

[2.1 赋值与名字](02_statements/README.md#21-赋值与名字) · [2.2 写出标量算式](02_statements/README.md#22-写出标量算式) · [2.3 调用函数和接收返回值](02_statements/README.md#23-调用函数和接收返回值) · [2.4 类型与精度](02_statements/README.md#24-类型与精度) · [2.5 比较和文本](02_statements/README.md#25-比较和文本) · [2.6 保存和恢复](02_statements/README.md#26-保存和恢复) · [复习题与解答](02_statements/README.md#章末练习)

### 第 3 章　公式与函数

[3.1 怎样读一行表达式](03_formulas/README.md#31-怎样读一行表达式) · [3.2 纸上看得见的分组](03_formulas/README.md#32-纸上看得见的分组) · [3.3 把量交给内置函数](03_formulas/README.md#33-把量交给内置函数) · [3.4 同一条公式计算多个值](03_formulas/README.md#34-同一条公式计算多个值) · [3.5 三种容易混淆的结果](03_formulas/README.md#35-三种容易混淆的结果) · [3.6 把公式保存为函数](03_formulas/README.md#36-把公式保存为函数) · [3.7 综合算例 电容充电](03_formulas/README.md#37-综合算例电容充电) · [应用选读 让公式适应仪器的读法](03_formulas/README.md#应用选读让公式适应仪器的读法) · [复习题与解答](03_formulas/README.md#章末练习)

### 第 4 章　数组、索引与矩阵

[4.1 构造数组](04_arrays/README.md#41-构造数组) · [4.2 按下标读取](04_arrays/README.md#42-按下标读取) · [4.3 修改与筛选](04_arrays/README.md#43-修改与筛选) · [4.4 拼接与重排](04_arrays/README.md#44-拼接与重排) · [4.5 兼容尺寸与矩阵运算](04_arrays/README.md#45-兼容尺寸与矩阵运算) · [4.6 按维统计](04_arrays/README.md#46-按维统计) · [复习题与解答](04_arrays/README.md#章末练习)

### 第 5 章　程序设计

[5.1 选择](05_programming/01_选择.md) · [5.2 循环](05_programming/02_循环.md) · [5.3 函数](05_programming/03_函数.md) · [5.4 调试](05_programming/04_调试.md) · [复习题与解答](05_programming/README.md#章末练习)

## 三　从记录到模型判断

| 阅读 | 章 | 本章问题 | 复算 | 实测 |
| --- | --- | --- | --- | --- |
| 🔴 | [第 6 章　数据可视化](06_graphics/README.md) | 两个测量点之间，图上画出的数是谁算的？ | [程序](06_graphics/examples/p06_lab.m) | [日志](06_graphics/examples/p06_lab.txt) |
| 🔴 | [第 7 章　文件与结果](07_data/README.md) | 文件里少一行和少一个值，会影响哪些计算？ | [程序](07_data/examples/p07_lab.m) | [日志](07_data/examples/p07_lab.txt) |
| 🔴 | [综合实验　怎样从采样记录判断首次报警](08_model/README.md) | 曲线上的有效点相同，报警结论也相同吗？ | [程序](08_model/examples/p08_lab.m) | [日志](08_model/examples/p08_lab.txt) |

### 第 6 章　数据可视化

[6.1 从两个数到一条线](06_graphics/README.md#61-从两个数到一条线) · [6.2 三行两列能画几条线](06_graphics/README.md#62-三行两列能画几条线) · [6.3 只改第二条线](06_graphics/README.md#63-只改第二条线) · [6.4 图上的读数从哪里来](06_graphics/README.md#64-图上的读数从哪里来) · [6.5 提高课 两个输入决定一个高度](06_graphics/README.md#65-提高课两个输入决定一个高度) · [6.6 提高课 把图交给读者](06_graphics/README.md#66-提高课把图交给读者) · [复习题与解答](06_graphics/README.md#章末练习)

### 第 7 章　文件与结果

[7.1 从一行原文开始](07_data/README.md#71-从一行原文开始) · [7.2 同一份文件，两种读法](07_data/README.md#72-同一份文件两种读法) · [7.3 两份记录是否来自同一次采样](07_data/README.md#73-两份记录是否来自同一次采样) · [7.4 第 2 秒发生了什么](07_data/README.md#74-第-2-秒发生了什么) · [7.5 把结果写成一句话](07_data/README.md#75-把结果写成一句话) · [7.6 明天还能复算今天的结果吗](07_data/README.md#76-明天还能复算今天的结果吗) · [复习题与解答](07_data/README.md#章末练习)

### 综合实验　怎样从采样记录判断首次报警

[观察与假设](08_model/README.md#观察与假设) · [先在纸上判断一对读数](08_model/README.md#先在纸上判断一对读数) · [从一个小脚本到三份文件](08_model/README.md#从一个小脚本到三份文件) · [改变一帧，复验首报](08_model/README.md#改变一帧复验首报) · [换成增量判据](08_model/README.md#换成增量判据) · [从判定回到模型](08_model/README.md#从判定回到模型) · [复习题与解答](08_model/README.md#章末练习)

## 延伸阅读

本篇例题采用教学构造的数据。想换一本书对照同一项操作时，可按下表查找。不同版本的菜单和运算规则可能有差异，重做时请同时核对输入尺寸和本机结果。

| 想继续练习 | 可对照的章节 |
| --- | --- |
| 从手算到命令行，区分临时答案与变量 | Chapman 第 6 版第 1 章 1.3–1.4 节，Moore 中文第 5 版 1.4 节与 2.1–2.2 节 |
| 从桌面试算过渡到脚本、数组运算和内置函数 | Stephen J. Chapman，*MATLAB Programming for Engineers*，第 6 版，第 1、2 章。运算顺序见第 62–65 页 |
| 把长公式拆成中间量，再用一组数计算 | Holly Moore，《MATLAB 实用教程》，中文第 5 版，第 2 章第 18–26 页、第 3 章第 54–56 页 |
| 选择、循环、自定义函数与作用域 | Chapman 第 4–7 章。也可对照 Moore 第 6、8、9 章 |
| 绘图与文件输入输出 | Moore 第 5、7、14 章，Chapman 第 3、10 章 |

有 C 或 C++ 基础的读者可以沿用先通读清单、再逐句追踪变量的习惯。这样的读法也见于 Stephen Prata 的《C Primer Plus》和《C++ Primer Plus》中文第 6 版第 2 章。遇到 `^`、`%`、整数混算和数组下标时，先在本书中确认 MATLAB 的语义。

🔴 未校正　🟡 人工评审中　🟢 人工评审完成。标记只记录读者的人工进度。

[回到教材首页](../README.md)　·　[第二篇　数学计算规划](../CONTENTS.md#第二篇数学计算)

<!-- id: book.part01 -->
