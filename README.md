# MATLAB 入门 · 从公式到验算

[第一次打开 MATLAB](P00_start/README.md) · [从一道题开始](P01_scalar/Q01_两个名字/题目.md) · [反序实验](P05_verification/实验.md) · [运行环境排错](P00_start/README.md#怎样判断检查是否通过)

在 MATLAB 命令窗口输入 `(3*3-3)/2`，再试 `3*3-3/2`。去掉一对括号，结果就从 3 变成了 7.5。想知道哪一步变了，从[分数线和赋值](P01_scalar/README.md)开始。只需基础 MATLAB，无需额外工具箱。

## 按问题找专题

第一次学可以从上往下读。复习时点问题查具体用法，想练手就点 Q01 到 Q06 的题名。每题都可以单独运行。

| 进度 | 专题 | 想解决的问题 | 动手试试 |
| --- | --- | --- | --- |
| 🔴 | [P00 起步](P00_start/README.md) | 在哪里输入命令？怎样确认 MATLAB 能运行？ | [环境自检](P00_start/check_environment.m) |
| 🔴 | [P01 分数线和赋值](P01_scalar/README.md) | [改了 `x`，为什么 `u` 还是原来的数？](P01_scalar/README.md#改了输入旧答案会跟着改吗) | [Q01 两个名字](P01_scalar/Q01_两个名字/题目.md) |
| 🔴 | [P02 平方、根号与函数](P02_functions/README.md) | [`sqrt` 算到哪里？](P02_functions/README.md#根号下的加法放在哪里) [`sin` 和 `sind` 怎么选？](P02_functions/README.md#同一个-30单位改变了什么) | [Q02 根号的范围](P02_functions/Q02_根号的范围/题目.md) |
| 🔴 | [P03 一批数逐项计算](P03_vectors/README.md) | [什么时候要写 `.^`、`.*` 和 `./`？](P03_vectors/README.md#点应该写在哪儿) | [Q03 按步长取数](P03_vectors/Q03_按步长取数/题目.md) |
| 🔴 | [P04 行列与配对](P04_shapes/README.md) | [三个数为什么算出九个差？](P04_shapes/README.md#明明只有三项为什么有九个差) | [Q04 两种减法](P04_shapes/Q04_两种减法/题目.md) |
| 🔴 | [P05 验算与误差](P05_verification/README.md) | [尺寸、顺序和误差怎么查？](P05_verification/README.md#怎样给这次计算定一个判据) | [Q05 允许多大的偏差](P05_verification/Q05_允许多大的偏差/题目.md) |
| 🔴 | [实验 · 反序后还能过关吗](P05_verification/实验.md) | 输入顺序反了，为什么距离没变？ | [检查函数](P05_verification/check_formulas.m) |
| 🔴 | [Q06 只剩一次试算机会](P05_verification/Q06_只剩一次试算机会/题目.md) | 怎样用一次试算区分两种错误？ | [核对题解](P05_verification/Q06_只剩一次试算机会/题解.md) |

🔴 未校正　🟡 人工评审中　🟢 评审完成

## 一道题怎么练

以 [Q03 按步长取数](P03_vectors/Q03_按步长取数/题目.md) 为例，先写下你预计取到的数，再在命令窗口试算。做完打开[题解](P03_vectors/Q03_按步长取数/题解.md)，对照每一步。要跑[参考程序](P03_vectors/Q03_按步长取数/Q03.m)，把 MATLAB 当前文件夹切到 `P03_vectors/Q03_按步长取数`，输入 `Q03` 并回车。程序验证的是文件里的固定输入，自己的结果要另行核对。

学完这组题后，可以把多行命令保存为脚本，练习用下标取数，再画出 `x` 和 `y` 的关系。接着学条件、循环、自定义函数和矩阵运算。

## Windows 批量检查

已能在命令窗口运行示例时可以跳过。需要从 PowerShell 检查环境时，在仓库内执行以下命令。

```powershell
$root = git rev-parse --show-toplevel
if ($LASTEXITCODE -ne 0) { throw '请先进入 MATLAB 笔记仓库' }
$matlab = (Get-Command matlab.exe -ErrorAction Stop).Source
& $matlab -wait -sd "$root/P00_start" -batch "check_environment"
if ($LASTEXITCODE -ne 0) { throw "MATLAB 检查失败，退出码 $LASTEXITCODE" }
```

看到 `MATLAB_NOTE_OK result=[5; 11]` 并正常退出，说明本次基础运算通过。其他终端、故障定位和验证范围见 [MATLAB 运行环境](P00_start/README.md)。

## 笔记和代码怎样复用

| 材料 | 适用许可 |
| --- | --- |
| 原创笔记、说明文字和自绘教学图 | [CC BY 4.0 全文](LICENSES/CC-BY-4.0.txt) · [署名与修改说明](https://creativecommons.org/licenses/by/4.0/deed.zh-hans) |
| 原创示例、函数、测试与维护脚本，包括笔记中嵌入的原创代码 | [Apache License 2.0 全文](LICENSE) · [发布者原文](https://www.apache.org/licenses/LICENSE-2.0) |

复用笔记时，请保留作者和来源，附上许可链接并标明改动。可以用文章标题、原作者、[本仓库](https://github.com/FormingSystem/Matlab-note) 中对应版本的文件链接和许可名称标注来源。混合文档按上表分别处理文字与代码。

第三方代码、数据、图表和引文保留各自来源与授权。引用资料时注明版本和出处，未确认再分发权限的原件不入库。本仓库是个人学习记录，与 MathWorks 官方文档和产品授权相互独立。

[维护约定与检查命令](AGENTS.md)

<!-- id: repository.readme -->
<!-- id: atlas.maps.knowledge_review -->
<!-- id: knowledge.formulas.practice -->
