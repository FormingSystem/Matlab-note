# MATLAB 实拍与复验手册

[编写与审稿约定](../AGENTS.md) · [实拍字号与清晰度](../AGENTS.md#保证全窗图的字号和清晰度) · [复验命令与排错](#复验)

## 实拍与导出排错

**长向量显示不全。** Windows 中文 MATLAB R2026b 的命令行使用 19 磅代码字体时，`format short` 下九个数的回显可能只列前七项，行末带省略号。先看 `1×9` 的大小标记，区分窗口折叠与数据缺失。在[字节转换实验](../Part01/02_basics/2.5_数值类型、转换与精度/01_类型与转换.md)中重跑 `decoded = [-1 -0.5 0 0.4 0.5 2.5 255 255.5 300];`，再输入 `decoded`。若折叠，单击 **显示所有 9 列**。核对展开行末尾的 255、255.5 和 300 与日志一致，再拍下链接和完整回显。保留字号，必要时先给命令行腾出宽度。

**长报错在行末缺字**。在 Windows 中文 MATLAB R2026b 中，用 19 磅重跑[短路与的非标量示例](../review/logic_cases/03_短路求值.md#一整排判断能交给短路与吗)。若红字断在竖向滚动条内，下方又出现水平滚动条，说明换行后仍有文字超出可见宽度。保留这次报错，向左拖动命令行窗口与文件面板间的分界。确认水平滚动条消失，“逻辑标量”和第二行的运算符都能与日志逐字对上，再做全窗实拍。

也可以在报错出现后双击 **命令行窗口** 的面板标题，将它展开到整个桌面工作区，再双击还原。以 [3.3 的短路对照](../Part01/03_logic/3.3_逐元素逻辑与短路求值/02_短路与和短路或.md#1%29_只把短路与的左侧改成真)为例，先在普通布局分别运行 `a = true && [0 1]`、`b = false || [0 1]`，每次报错后再展开，逐字对照[错误甲、乙的日志](../Part01/03_logic/assets/evaluation_log.txt)。检查“逻辑标量”跨行处和末尾的 `OR (|)` 是否完整。

若加宽后重新执行又缺字，检查报错时的折行位置。以第 5 章的[矩阵幂](../Part01/05_arrays/5.5_兼容尺寸、隐式扩展与矩阵乘除幂/01_兼容尺寸与隐式扩展.md)和[矩阵乘法](../Part01/05_arrays/5.5_兼容尺寸、隐式扩展与矩阵乘除幂/02_矩阵乘法与逐元素乘法.md)为例，先收窄命令窗，再分别执行 `x = [1 2 3]; x^2` 和 `reading = [2 4]; gain = [3 2]; reading * gain`。看到红字后向左拖分界，加宽约 230 像素，保留本次折行，不再重跑。确认命令窗横滚条消失，两行衔接无缺字，`POWER (.^)`、`TIMES (.*)` 及其后文字都与[实测日志](../review/first_edition/expressions/assets/run_log.txt)一致。

**Windows 上标注后整窗变小或框线错位**。用 System.Drawing 把高 DPI 截图绘入 96 DPI 画布时，`DrawImageUnscaled` 可能按物理尺寸缩放。对照源图与画布的 `HorizontalResolution` 和 `VerticalResolution`。本次 1866 × 1058 的源图为 168 DPI，按坐标绘制后右下角仍为背景色。制作 1920 × 1080 配图时，在空白画布上居中放置原图，明确按像素指定源、目标矩形，再添加标注。不要放大或截掉界面。以下 PowerShell 片段使用已加载的源图 `$src`、画布 `$canvas` 和画布绘图对象 `$g`，在绘制标注之前复验。

```powershell
$w = $src.Width
$h = $src.Height
if ($w -gt $canvas.Width -or $h -gt $canvas.Height) { throw '请调整窗口后重拍' }
$x = [int][Math]::Floor(($canvas.Width - $w) / 2)
$y = [int][Math]::Floor(($canvas.Height - $h) / 2)
$dest = [Drawing.Rectangle]::new($x, $y, $w, $h)
$g.DrawImage($src, $dest, 0, 0, $w, $h, [Drawing.GraphicsUnit]::Pixel)
$u = $w - 6
$v = $h - 18
if ($src.GetPixel($u,$v).ToArgb() -ne $canvas.GetPixel(($x+$u),($y+$v)).ToArgb()) {
    throw '原图与目标画布右下方像素不一致'
}
```

在上述尺寸下偏移量应为横向 27、纵向 11，像素核对不抛错。再检查四边完整、框线与按钮一一对应。截图的物理 DPI 和 MATLAB 代码字号要分别核对。

在独立的 R2026b 会话中，若编辑器文字放大后命令行仍小，检查是否只改了编辑器缩放。要临时调整桌面代码字体，可以在命令窗口执行以下命令。它们仅用于没有预设临时字号的隔离会话。先读取活动值，再核对临时值和恢复结果。

```matlab
s = settings;
fontSize = s.matlab.fonts.codefont.Size;
assert(~hasTemporaryValue(fontSize))
previousSize = fontSize.ActiveValue;
fontSize.TemporaryValue = 16;
assert(fontSize.ActiveValue == 16)
% 在这里查看编辑器与命令行的实际显示，按正文宽度验收后再恢复。
clearTemporaryValue(fontSize)
assert(fontSize.ActiveValue == previousSize)
```

批处理只能验证设置值切换及恢复。拍摄时还要检查实际画面，避免把单独设置编辑器字号或调整系统缩放当成命令行已清晰的证据。

### 图窗导出的尺寸复验

Windows R2026b 下用 [load_surface.m](../review/first_edition/graphics/examples/load_surface.m) 创建图窗，在 `exportgraphics` 中同时指定像素宽高 1920、1080 并启用 `PreserveAspectRatio` 时，本机曾得到 1921 × 1080。保留比例时输出边距与像素取整可能改变最终尺寸。要先用 `imfinfo` 读回文件，不能把参数当成实测值。按 [P06 固定尺寸导出](../review/first_edition/graphics/06_导出与排版.md) 将图窗的纸张和绘图区设为 16 × 9 英寸，使用 `print(F,out,'-dpng','-r120')`。重跑同一输入，`[info.Width info.Height]` 应为 `[1920 1080]`，还须确认图例、刻度和单位完整。这个步骤只用于生成计算图。

图形导出实测中，R2026b 的 1280×720 图窗要求 1920×1080 像素时，保留比例的舍入曾得到 1921×1080。确认源图与目标同为 16∶9 后，按[基本导出](../review/first_edition/graphics/06_导出与排版.md)指定两个尺寸、图窗留白和 `PreserveAspectRatio` 为 `off`，复跑 `export_plot`。`imfinfo` 应返回宽高 1920、1080，`imread` 应得到 1080 行、1920 列。此法只用于等比例的程序图，不能用于拉伸桌面截图。

## 复验

**先核对读者能看到的清单。** 在仓库根目录运行 `python -B -m unittest discover -s tools -p test_lesson_sources.py`。十二项检查核对第 1 章指定的脚本输入、第 2～8 章标注的来源与行号、按 `%% 【编号】` 切出的语句、第 7 章调用前的完整实现，8.1～8.6 与章末清单的图号、日志和回显，以及两幅读图题和双图导出的回显。第 7 章的 `%!` 试错行按去掉标记后读者要输入的内容比较。其余整行注释、空行和行首缩进不参加比较。若失败，按报出的文件和节号核对课文、源码和日志。通过仅表示能找到相符的代码，仍须逐处遮住回显检查初值、工作区、执行范围和报错后保留的旧值。

第一篇从导论至综合实验 M 在隔离环境中以仓库根目录为起点运行 [check_part1.m](check_part1.m)。PowerShell 使用 `matlab.exe -wait -sd "$((git rev-parse --show-toplevel))/tools" -batch "check_part1"`。应看到 `COOLING13_OK`、`FIRST_READING_OK`、`COOLING_OK`、P01 至 P07、`HANDOFF_OK`、`OBJECTS81_OK sections=10`、`PLOT82_OK sections=20`、`LAYERS83_OK sections=19`、`SAMPLES84_OK sections=18`、`GRIDS85_OK sections=18`、`LABELS86_OK sections=23`、`REVIEW87_OK sections=16`、`DELIVERY8_OK`、`RECORDS91_OK sections=19`、`TABLES92_OK sections=24`、`TIMING94_OK sections=25` 和 `IMPORTS93_OK sections=22` 的成功标志，末尾为 `MATLAB_PART1_OK chapters=9 handoff=1` 且退出码为 0。它检查固定输入、反例、文件往返、图像尺寸和跨章报警结果。真实按钮与窗口另做交互验收。

更新实验时，用同一命令将 `-batch` 后的内容换为 `"check_part1('write-logs')"`。全部断言通过后才写入导论、桌面、复习实验与综合实验的十份 `assets/` 实测摘录和八份 `examples/pNN_lab.txt` 脚本回显。另有[第 2 章逐节与整章对照](../Part01/02_basics/assets/values_log.txt)、[3.1 关系运算符与逻辑值](../Part01/03_logic/assets/relations_log.txt)、[3.2 逻辑运算与真值表](../Part01/03_logic/assets/truth_log.txt)、[3.3 逐元素逻辑与短路求值](../Part01/03_logic/assets/evaluation_log.txt)、[3.4 组合条件与运算优先级](../Part01/03_logic/assets/grouping_log.txt)、[3.5 逐项判断与整组判断](../Part01/03_logic/assets/reduction_log.txt)、[3.6 if 语句](../Part01/03_logic/assets/choice_log.txt)、[3.7 分支顺序与嵌套](../Part01/03_logic/assets/order_log.txt)、[3.8 switch 语句](../Part01/03_logic/assets/switch_log.txt)、[第 3 章章末](../Part01/03_logic/assets/chapter3_log.txt)、[4.1 公式转写](../Part01/04_math/assets/formula_log.txt)、[第 5 章的四节复算](../Part01/P05_数组索引与矩阵运算.md)、逐帧判定、[拼接与重排](../review/first_edition/arrays/assets/layout_log.txt)、[兼容尺寸与矩阵运算](../review/first_edition/arrays/assets/operators_log.txt)、[按维统计](../review/first_edition/arrays/assets/stats_log.txt)、[数组综合复习](../review/first_edition/arrays/assets/chapter4_log.txt)和复习区各一份日志。[数组复习实验](../review/first_edition/arrays/examples/check_layout.m)分别核对原始位置、重排、筛选及跨批余项。[运算复算](../review/first_edition/arrays/examples/check_operators.m)核对尺寸、按通道校正、乘回方向、级联和两类预期报错。[统计复算](../review/first_edition/arrays/examples/check_stats.m)核对单帧默认方向、峰值行列配对、原帧回查、按维判断和空表。[章末复算](../review/first_edition/arrays/examples/check_chapter4.m)逐题核对原帧号、合成读数、全部峰时和复测边界。[第 2 章复算](../Part01/02_basics/examples/check_values.m)依次执行随书的 14 节，检查工作区值、类型、形状、失败路径和章末题，再比较连续运行的回显。[3.1 复算](../Part01/03_logic/examples/check_relations.m)将[关系运算程序](../Part01/03_logic/examples/relations.m)的 8 段分别在独立工作区执行，对照整份运行的回显，核对逻辑类型、行列配对、尺寸错误后的旧值、空数组、非数和容差端点。

[3.2 复算](../Part01/03_logic/examples/check_truth.m)先分段执行[逻辑运算程序](../Part01/03_logic/examples/truth_values.m)，再与整份运行的回显对照。检查四种输入组合的标量和逐项真值、标量扩展与横拼行数不符的区别、逻辑与和按位与的类型差别、两条德摩根律和含非数的量程判断。短路实验故意让右项 `probe` 没有定义。左侧条件能决定结果时直接得到逻辑值，必须访问右项时捕获 `MATLAB:UndefinedFunction`。

[3.3 复算](../Part01/03_logic/examples/check_evaluation.m)将[八段程序](../Part01/03_logic/examples/evaluation.m)逐段独立运行，再与整份程序的回显对照。核对同形配对、行列扩展与空数组尺寸。错误甲、乙让短路运算实际求值到向量，错误丙把首项访问放在判空之前。三种错误都在复算脚本里单独捕获，记录错误标识和消息。另用计数函数检查空向量、2、3 和 `NaN` 两种判断各读了几次首项，并核对五道练习。

[3.4 复算](../Part01/03_logic/examples/check_grouping.m)独立运行[组合条件程序](../Part01/03_logic/examples/grouping.m)的 9 段，核对每段变量的类型、尺寸和值，再与连续运行的回显对照。用空数组复现改变分组后的下标错误。分别换成 `v = 1` 和 `v = 0`，先直接读首项，再用 `readFirst` 计数。后者两式同假，两种分组仍分别读取 0 次和 1 次。遍历三项许可标志的 8 种组合，用 `-0.5` 和 `255.5` 检查先取整再查范围的误判，用 `NaN`、`-Inf` 和 `Inf` 核对原值与取整结果的比较，最后复算五道练习。

[3.5 复算](../Part01/03_logic/examples/check_reduction.m)逐段独立运行[整组判断程序](../Part01/03_logic/examples/reduce_flags.m)的 12 段，再与整份运行的回显对照。用 `0×3`、`3×0` 和 `[]` 分别检查默认维度、指定维度和全表归约的值与尺寸。比较 `NaN`、0 和 `[NaN 0]` 的直接判断与比较后的判断，再核对全真、全假和混合输入。例 3.8 改动一个端点，检查同一位置与分别存在的差别。五道练习另有回显与边界断言。

[3.6 复算](../Part01/03_logic/examples/check_choice.m)将 [if 语句程序](../Part01/03_logic/examples/choose_path.m)的 15 段分别在独立工作区执行，核对变量和整份运行的回显。反例 E1、E2 检查读取不存在的变量时的报错，再与假路径保留的旧值对照。E3、E4 把条件中的 `&`、`|` 提前放到赋值语句中，记录访问空数组首项的错误标识和消息。变式用负数、零、正数和 `NaN` 比较分支，换用空数组和非空数组对照 `if v`、首项判断和显式短路，最后复算五道练习。

[3.7 复算](../Part01/03_logic/examples/check_order.m)分别运行[分支顺序与嵌套](../Part01/03_logic/examples/branch_order.m)的 12 段，核对状态和整份回显。对十个分数分别运行原段与加上记录的副本，验证检查顺序、分支内写入次数和结果。对比更新前后的值，用空数组和三组非空读数检验 `else` 归属，最后核对五道练习。

[3.8 复算](../Part01/03_logic/examples/check_switch.m)将[切换量程](../Part01/03_logic/examples/select_range.m)的 12 段分别执行并对照整份回显。检查首次匹配、空分支和多候选，分别复验后项越界、未写入后读取和沿用旧值。对照按值与按区间选择、两层分支、两档换算及五道练习。给清单【12】和 P2 换用 `uint8` 输入，对照先转为 `double` 与直接乘法的结果。

[第 3 章章末复算](../Part01/03_logic/examples/check_chapter3.m)对照[十二段清单](../Part01/03_logic/examples/time_window.m)的独立与整份回显。复算逻辑值、形状、短路和分支选择，检查四个改错反例。用空输入、缺测、左右端点及相邻时刻复验时间窗，核对入窗与达到门限是否发生在同一位置。最后将八节和章末的 9 份脚本依次放在同一工作区复算，对照分开运行的回显和最终变量，日志应出现 `CHAPTER3_SEQUENCE_OK scripts=9 sections=96`。

在 R2026b 上，若回显一致而最终工作区不一致，先比较两边不同的变量名。曾在收集变量时用 `for k = …` 逐项读取，覆盖了 3.6 的 `k`，读到的值随变量总数改变。现在先把清单变量一次读入元胞数组，再构造结构体。重跑 `check_part1`，应看到 `CHAPTER3_OK sections=12` 和第一篇通过标记。

[4.1 复算](../Part01/04_math/examples/check_formula.m)按节读取[公式转写清单](../Part01/04_math/examples/write_formula.m)，在单独的工作区运行 10 段，再核对整份脚本的回显与最终变量。换值后查 `back` 的 4 和 16，比较 `stale`、`before` 和 `level` 的 5、5 和 7。【边界】检查 `x = 1e-200` 时平方下溢为 0，开方也得 0，而 `abs(x)` 仍等于 `x`。末尾核对 R1、R2、P1 和 P2。`FORMULA_OK` 对应第 4 章的第一节，`CHAPTER4_OK` 对应复习区的数组综合实验。

[新 4.2 复算](../Part01/04_math/examples/check_roots.m)独立运行[根式、指数与对数](../Part01/04_math/examples/roots_logs.m)的 14 段清单，再连跑并核对回显和最终工作区。【09】区分 `log2(0)` 的单输出 `-Inf` 和双输出的两个零。【10】的 `NaN` 是无效输入标记，复算用 `isnan` 检查，比较两次工作区用 `isequaln`。【14】固定第一只电阻作参考，还原 0.5 V、0.000625 W。四道练习见[日志](../Part01/04_math/assets/roots_log.txt)末尾，成功标记为 `ROOTS_OK sections=14`。

[新 4.3 复算](../Part01/04_math/examples/check_trig.m)逐段执行[三角函数与方向角](../Part01/04_math/examples/trig_angles.m)的 13 段清单，再连跑核对回显与最终工作区。【06】用相等比较核对大斜率反算时的舍入。【10】向左的两个角为 180° 和 −180°。【11、12】检查零位移的方向标记 `NaN`、轴上方向及起点保留。【13】交换实参后长度不变，代回的两个分量交换了位置。四道练习见[日志](../Part01/04_math/assets/trig_log.txt)末尾。另用 13 mm 的投影和 12 mm 的臂长检查 P1 的越界分支，用零位移检查 P2 的原地指令。成功标记为 `TRIG_OK sections=13`。

[新 4.4 复算](../Part01/04_math/examples/check_complex.m)核对[复数与相角](../Part01/04_math/examples/complex_numbers.m)的 13 段清单，比较独立运行和连续运行的输出与工作区。手动演示【02】和 R1 在独立会话进行，避免覆盖已有的 `i`、`j`。【03】核对三个零虚部与 `isreal` 的三个逻辑值。【09、10】检查零点、负实轴和短弧的符号。【13】的首项距离在行向量里显示为 `0.0000`，取出标量得到约 `8.93e-6` Ω。见[实测及四题回显](../Part01/04_math/assets/complex_log.txt)，成功标记为 `COMPLEX_OK sections=13`。

[新 4.5 复算](../Part01/04_math/examples/check_element.m)逐段运行[逐元素运算](../Part01/04_math/examples/element_ops.m)的 13 段清单，再对照连跑回显和工作区。核对【04】的 `Inf`、`NaN`，【05】两个商和一个公共系数的尺寸与乘回值。【07、09】有意触发矩阵幂和不兼容尺寸错误，清单捕获并打印标识后演示改法。复算另查原式抛出的错误，检查【08】第 2 行第 3 列为 35，【11～13】的结果分别为两项、四格和一个数。见[实测及四题回显](../Part01/04_math/assets/element_log.txt)，成功标记为 `ELEMENT_OK sections=13`。原版数组与矩阵复习的 `OPERATORS45_OK` 是另一项检查。

[新 4.6 复算](../Part01/04_math/examples/check_result.m)逐段运行[结果检查](../Part01/04_math/examples/result_checks.m)，对照连跑回显和最终工作区。【02、03】故意越界，分别核对无旧值、保留旧值和再次成功写入。【05、06】检查复数存储及无穷与非数标记的重叠。【11～13】复验阈值等号、两边非有限值、错向、空表和整组通过路径。对照[实测及四题回显](../Part01/04_math/assets/result_log.txt)，成功标记为 `RESULT_OK sections=13`。原版按维统计另查 `STATS46_OK`。

[新 4.7 复算](../Part01/04_math/examples/check_rounding.m)分别运行[取整与余数](../Part01/04_math/examples/rounding.m)各节，再对照连跑的工作区和回显。用【01～06】复核正负中点、非中点及末次采样的两种规则，用【07～11】核对两种商的符号、零除数、小数输入、负整周期和两侧。用【12、13】检查只扩大上限时，下限仍然有效，原始值与显示值不能互相替代。核对[十三段清单及四题回显](../Part01/04_math/assets/rounding_log.txt)和末行 `ROUNDING_OK sections=13`。

[新 4.8 复算](../Part01/04_math/examples/check_rc_response.m)分别运行[综合计算](../Part01/04_math/examples/rc_response.m)的十三段清单，对照整份运行的回显和最终工作区。用【01～05】核对初压、单位、时间常数和反算方向，用【06～08】区分连续时刻、记录下标、窗口边界与等号。用【09～13】分查显示舍入、指数下溢和小量相消，检查稳态容差及正反算。核对[十三段清单及四题回显](../Part01/04_math/assets/rc_response_log.txt)和末行 `RC_RESPONSE_OK sections=13`。

[第 4 章章末复算](../Part01/04_math/examples/check_math_review.m)独立运行[十二题清单](../Part01/04_math/examples/math_review.m)，再在同一工作区复验 P4 的六轮输入。核对[章末日志](../Part01/04_math/assets/math_review_log.txt)，注意 `ready`、`ok` 和 `pass` 分别表示是否可比较、逐项标记与整批结论。最后把 4.1 至 4.8 和章末共 9 份脚本连跑，与 114 段清单单独运行的回显和最终工作区对照。末尾应出现 `MATH_SEQUENCE_OK scripts=9 sections=114` 和 `MATH_REVIEW_OK sections=12`。

核对 `VALUES_OK sections=14`、`RELATIONS_OK sections=8`、`TRUTH_OK sections=8`、`EVALUATION_OK sections=8`、`GROUPING_OK sections=9`、`REDUCTION_OK sections=12`、`CHOICE_OK sections=15`、`ORDER_OK sections=12`、`SWITCH_OK sections=12`、`CHAPTER3_OK sections=12`、`FORMULA_OK sections=10`、`ROOTS_OK sections=14`、`TRIG_OK sections=13`、`COMPLEX_OK sections=13`、`ELEMENT_OK sections=13`、`RESULT_OK sections=13`、`ROUNDING_OK sections=13`、`RC_RESPONSE_OK sections=13`、`MATH_SEQUENCE_OK scripts=9 sections=114`、`MATH_REVIEW_OK sections=12`、`BUILD_ARRAYS_OK sections=15`、`INDEX_ARRAYS_OK sections=18`、`MASK_ARRAYS_OK sections=22`、`ARRANGE_ARRAYS_OK sections=18`、`COMPUTE_ARRAYS_OK sections=18`、`SUMMARY_ARRAYS_OK sections=20`、`RECORD_ARRAYS_OK sections=24`、`LOGIC27_OK`、`LAYOUT44_OK`、`OPERATORS45_OK`、`STATS46_OK`、`CHAPTER4_OK`、八行 `LAB_OK` 及 `MATLAB_LOGS_WRITTEN count=78`，再逐段检查实际差异和脱敏情况。普通 `check_part1` 不覆盖书中的日志。新编 [5.1 的复算](../Part01/05_arrays/examples/check_build_arrays.m) 先逐节独跑，再连跑 [15 段清单](../Part01/05_arrays/examples/build_arrays.m)，分别比较回显、最终变量名、类型、尺寸和值。核对[日志](../Part01/05_arrays/assets/build_arrays_log.txt)中【02】独立试错的 `MATLAB:catenate:dimensionMismatch`、【10】的 `counts` 和【11】的 `seen`。同一份数值表可有不同的写入记录。截图在命令窗口可用 `format compact` 减少空行，读者按默认格式看到的数值和维度应一致。

**长清单首行不全或分号看成冒号。** 在 Windows 中文 R2026b 的 19 磅命令窗口中运行[结果检查【12、13】](../Part01/04_math/4.6_结果检查/05_组合容差与整组验收.md)。若结果出现时首行滚到窗口标题下面，先给命令窗口腾出高度，也可把短小的初始化语句并排写在一行，同步清单与脚本后重跑。【12】应从 `ref =` 一直看到 `accept` 为 0。若【13】中的 `isreal(ref);` 只在加标注后变得像以冒号结尾，检查下一行文字框的左上角。把标签移到所有相邻行的行尾以外，再检查原图和约 960 像素宽的显示效果，确认分号下尾、括号及下一行赋值完整可辨。

**清屏后保留完整输入。** 在 Windows 中文 R2026b 的独立练习会话中，把 `clearvars; clc` 和[短路或实验](../Part01/03_logic/3.3_逐元素逻辑与短路求值/02_短路与和短路或.md)作为同一块粘贴并执行，可能只剩四项输出。命令窗口先显示整块输入，随后 `clc` 把它清掉。需要空工作区时只在隔离会话中单独执行 `clearvars; clc`，等 `>>` 返回，再粘贴并运行清单。拍摄前核对同一完整窗口中同时可见首行 `temp = 79; amps = 3;`、末行 `[hot high alarm lamp]`、结果 `0 1 1 1` 和下一行提示符。要观察旧值的连续实验，组内不要清空变量。

**先保留报错时的工作区。** 在 Windows 中文 R2026b 中，按[大小写对照实验](../Part01/02_basics/2.1_语句、赋值与变量名/01_语句与赋值.md)建立 `steps = 1` 和 `offset_mm = 1.5`。没有变量或程序 `Steps` 时输入 `offset_mm = 1.5*Steps`，红字后可能出现“是不是想输入”并预填小写版本。建议此时还没执行，直接按 Enter 会重新计算，掩盖失败后的状态。先拍下报错和待执行行，按 End、Shift+Home、退格键清掉本行建议，确认只剩空白提示符再查 `offset_mm`。应读到旧值 1.5。另建 `Steps = 8;` 重试应得 12，改回小写后恢复 1.5。`check_part1` 复核数值与报错，预填建议和按键效果需在命令行另验。

**单独验证语法错误和改正结果。** 在 Windows 中文 R2026b 按[标量算式](../Part01/02_basics/2.2_标量算术与表达式/01_算术运算符.md)先执行 `x = 2;`，再单独输入 `3x`。缺乘号的语句若直接放入脚本，会在解析阶段阻止整份脚本执行。桌面核对红字和可能预填的 `3*x`，确认后按 Enter 应得 6。批处理用 `try` 内的 `eval('3x')` 单独解析这个固定反例，核对 `MATLAB:m_missing_operator`，再执行正常乘法。运行 `check_part1` 应出现 `P02_OK`，桌面另查按键前后的两张实拍，勿把预填建议当成批处理回显。

**验证命令行的删变量示例。** 在 Windows R2026b 的独立练习会话中，执行 `n = 5; y = 2*n; clear y` 后查询 `y`，命令行和脚本会提示“函数或变量 'y' 无法识别”。把相同语句直接写进检查函数时，局部变量已经被清除，捕获的 `E.identifier` 为 `MATLAB:refClearedVar`，与本例脚本的 `MATLAB:UndefinedFunction` 不同。若日志检查因此失败，先分别核对两处的错误标识。用[原脚本](../Part01/01_desktop/examples/command_history.m)重放命令，让检查函数调用它。重跑 `check_part1` 应看到 `P01_OK` 和 `LAB_OK p01_lab`，另核对查询失败、重建结果和删除输入后旧值仍在。命令历史还要在桌面实际按 ↑、Enter，分别核对待执行的整行和执行后的工作区。

**验证编辑器保存和分节运行。** 在 Windows 中文 R2026b 上，空文件夹仍能看到旧变量，保存后查询末行也可能仍是旧值。先核对当前文件夹、活动文件及工作区，按[保存与重开实验](../Part01/01_desktop/1.4_编写、保存和运行脚本/03_保存与运行节.md#1.4.3_文件改了，工作区会自己变吗)在独立练习副本中改 7 为 9，单独保存、关闭标签、重开后查询 `last`，应先看到 `[5 7]`，整份运行后才是 `[5 9]`。不要用一次 F5 同时验证保存与运行。按[分节实验](../Part01/01_desktop/1.4_编写、保存和运行脚本/04_分节重算.md#1.4.5_改了末码，为什么最后一行仍是旧值)核对当前节边界。若末行没变，先查 `c(end)` 和 `D(end,:)`，再依次点第二节、第三节的 **运行节**。批处理 `check_part1` 能复算赋值和中间结果，按钮、保存状态和光标所在的节要在桌面另验。

### 脚本作用域和工程引用的复验

**导论工具手册。** 在独立目录复现[三份文件](../Part01/00_intro/0.1_桌面工具手册/02_查找文件与内容.md)与[比较基线](../Part01/00_intro/0.1_桌面工具手册/03_Git与文件更改.md)。对照[桌面记录](../Part01/00_intro/assets/desk_log.txt)查两次文件名检索和一次正文检索。右击文件行时，在文件名右侧的空白处打开菜单，保留完整名称。图 1.3-9 先用 `two/count_slots.m` 恢复 4 和 8，再确认两条 `dir` 和 `which` 没有改写变量。

**1.3　单文件的查找与运行。** [总检查](check_part1.m)中的 `checkDesktopFiles` 从 `Part01/01_desktop/examples` 开始。另在独立练习会话的命令窗口逐句复验[脚本读写变量](../Part01/01_desktop/1.3_打开已有程序/01_打开与运行.md)和[递归查找](../Part01/01_desktop/1.3_打开已有程序/02_定位同名文件.md)。保持两个子目录都在搜索路径之外。

```matlab
n = 5;
read_pairs
y
n = 7;
y
read_pairs
y
run('two/count_slots.m')
assert(n == 4 && y == 8)
dir('count_slots.m')
dir('**/count_slots.m')
assert(n == 4 && y == 8)
which count_slots
run('three/count_slots.m')
pwd
which count_slots
run('two/count_slots.m')
```

[read_pairs.m](../Part01/01_desktop/examples/read_pairs.m) 只执行 `y = 2*n;`。三次读取 `y` 分别得到 10、10、14。`dir` 应列出两份同名脚本，两次 `which` 都查不到。按相对路径运行 [three](../Part01/01_desktop/examples/three/count_slots.m) 和 [two](../Part01/01_desktop/examples/two/count_slots.m) 依次得到 12 和 8，运行后当前文件夹仍为 `examples`。

**验证脚本名与变量同名的示例。** 在 Windows R2026b 中，若桌面能运行 `two/count_slots.m`，而检查函数在第一次按名运行时已报“变量 'count_slots' 无法识别”，先核对 `pwd` 和 `which count_slots -all`。若位置和文件都正确，检查函数后面是否直接写了 `count_slots = 99;`。函数解析时会把前面的同名引用也当作局部变量。按 [desktop_names](check_part1.m) 的做法，仅在模拟冲突的步骤动态创建这个临时变量，按原顺序逐条查找和执行。不得以添加全局搜索路径代替排查。重跑 `check_part1` 应看到 `P01_OK` 和 `LAB_OK p01_lab`。对照[实测日志](../Part01/01_desktop/assets/run_log.txt)，先得到 8，遇到同名变量时回显 99，移除该变量后又得到 8。另在[桌面实测](../Part01/01_desktop/1.3_打开已有程序/02_定位同名文件.md#1.3.3_文件搜索路径与递归查找)中核对退到父目录后出现的定位提示，批处理仅记录错误标识。

同一规则也适用于 [函数调用实验](../Part01/02_basics/2.4_函数调用与返回值/01_输入和输出.md)。Windows R2026b 的命令行逐条执行 `size = 9;`、`size(1)`、`clear size`、`size(1)`，先得 9，最后得 `[1 1]`。如果整段写进同一个检查函数，清除后的字面调用仍可能按已清除的局部变量解析，报 `MATLAB:refClearedVar`。核对 [shadowed_size_check](check_part1.m)，在独立局部工作区逐次解析固定的实验语句，禁止向 `eval` 传入外来文本。重跑 `check_part1('write-logs')` 应见 `P02_OK`，并在[日志](../review/first_edition/variables/assets/run_log.txt)的 2.3.4 核对 9、越界提示、清除后 `[1 1]` 与 `[1 3]`。

**7.8　多文件程序与批量运行。** [7.8 的清单检查](../Part01/07_functions/examples/check_projects78.m)由 `check_part1` 中的 `checkProjects78` 调用，核对[六段回显](../Part01/07_functions/assets/projects78.txt)和搜索路径恢复。另在隔离副本的 `Part01/07_functions/examples` 运行 [projects78.m](../Part01/07_functions/examples/projects78.m)，观察真实基础工作区。用[临时路径设置](../Part01/07_functions/examples/projects78_path.m)调用第 9 章的[图窗检查器](../Part01/09_data/examples/check_data_lab.m)，复验[清单图窗](../Part01/07_functions/examples/projects78_lab.m)。

```matlab
projects78
assert(a == 18 && z == 6 && isequal(totals,[8 12]))
restore78 = projects78_path();
check_data_lab(@check_projects78,@projects78_lab,'projects78',tempname)
clear restore78
```

核对 `PROJECTS78_OK sections=6`、`PROJECTS78_LAB_OK sections=6`。六段先独跑再整跑，图窗每段连续执行两次。检查六幅 1920 × 1080 完整窗口的首末行与字号。回调在独立函数工作区执行。第 1 段函数返回 18，外部仍为 5 和 10。第 5 段报错后 `n` 已变成 5，`y` 保留旧值 8。第 6 段按指定次序保存 8、12。

再从只含一份同名 `slot_total.m` 的临时目录调用添加到路径的 [count_records13](../Part01/07_functions/examples/count_records13.m)。让同名函数原样返回输入。调用 `count_records13(4)` 时，入口核对文件应报 `MATLAB:assertion:failed`，退出前后 `path` 应相同。非法参数在加路径前就已报错，不能代替这个反例。

**1.6　创建、复制与导入工程。** 工程实验独立于 `check_part1`。在隔离目录中为每个批处理会话分别建临时目录和偏好目录。启动 MATLAB 前将 `TEMP`、`TMP` 指向临时目录，将 `MATLAB_PREFDIR` 指向偏好目录。启动后核实 `tempdir`、`prefdir`、`pwd` 和 `isempty(matlab.project.currentProject)`。练习文件和脚本模板均不要预先加入搜索路径。

先按[打开与新建工程](../Part01/01_desktop/1.6_MATLAB工程/01_打开与新建工程.md)的图 1.6-A 至图 1.6-D 核对空目录新建的 `BlankMeter.prj`、`src` 和 `tests`。随后关闭该工程。

按[从已有源码创建工程](../Part01/01_desktop/1.6_MATLAB工程/02_从已有源码创建工程.md)的图 1.6-E 至图 1.6-J，用已有两个函数和一份笔记的目录新建 XML 工程。设置指引关闭后检查 `p.Files`，按入口、目录、辅助函数、笔记的次序记录四个布尔值。R2026b 本次为 `0 0 0 0`。按实查结果补入入口与目录（包括内容），两次添加路径均选否，重新读取成员后应为 `1 1 1 0`。在工程副本中分别于登记 `models` 路径前后打开 `Meter.prj`，核对[重开记录](../Part01/01_desktop/assets/meter_source16.txt)。入口第二行报错、配置后返回 8、关闭后函数查不到但变量保留，应当分开验证。若工作机有人输入文字，停止操作前台窗口，保留输入，另用隔离副本做批处理。

在 `Part01/01_desktop/examples` 的独立会话按[打开与新建工程](../Part01/01_desktop/1.6_MATLAB工程/01_打开与新建工程.md)执行 `start = pwd; lab = make_meter16;`。确认回到起点且没有打开的工程。打开 `fullfile(lab,'source','Meter.prj')`。检查两个 `which` 指向本次目录，第一次调用前没有 `answer`，两次调用分别返回 8 和 14。关闭并返回起点，复查工作区里的 8 和按名查找失败。重开后再算一次。把 `Meter.mlproj` 提取到另一空目录，两份程序都应来自提取目录，输入 9 得 18，笔记未随归档带入。对照[首次调用日志](../Part01/01_desktop/assets/meter_first16.txt)。测试时令临时目录位于本轮隔离目录中，关闭后只清理由本轮生成的练习副本。

按[复制与导入工程](../Part01/01_desktop/1.6_MATLAB工程/03_复制与导入工程.md)的图 1.6-K 至图 1.6-N 核对归档来源、空的解包目录和导入后的工程根。另从 `Part01/01_desktop/examples` 启动新会话，按[选读中的归档复算程序](../Part01/01_desktop/1.6_MATLAB工程/07_选读_归档复算程序.md)运行 [meter_archive16.m](../Part01/01_desktop/examples/meter_archive16.m)。

```matlab
values = meter_archive16;
assert(isequal(values,[8 14 18]))
assert(isempty(matlab.project.currentProject))
```

逐行对照 [meter_archive16.txt](../Part01/01_desktop/assets/meter_archive16.txt)。收录 `models` 后 `onPath=0`，还需配置工程路径。原工程、目录副本和归档解包目录分别输入 4、7、9，应返回 8、14、18。未收录的 `note.txt` 只在前两处存在。每次关闭后 `models` 均退出路径。程序返回时自动清理临时副本。

**1.6　工程路径、启动文件和工程引用。** 以下三项分别以 `tools/projects16` 为当前文件夹，使用全新的 MATLAB 批处理会话。在基础工作区按表中命令运行。对照[工程路径与启动文件](../Part01/01_desktop/1.6_MATLAB工程/04_工程路径与启动文件.md)、[工程引用与入口调用](../Part01/01_desktop/1.6_MATLAB工程/05_工程引用与入口调用.md)和[启动顺序与同名文件](../Part01/01_desktop/1.6_MATLAB工程/06_启动顺序与同名文件.md)，逐行比较实测与随书日志。工程和日志保留在隔离临时目录，比对后清理。

| 命令 | 对照日志 | 核对要点 |
| --- | --- | --- |
| [`project_scope_test`](projects16/project_scope_test.m) | [project_scope_test.txt](../Part01/01_desktop/assets/project_scope_test.txt) | 实测日志在 `tempdir` 下。分别检查收录、路径、启动登记、重开和关闭。旧值为 5 和 10，配置启动脚本再重开后为 4 和 8。`NaN` 表示变量不存在。 |
| [`check_desktop_refs`](projects16/check_desktop_refs.m) | [project_refs.txt](../Part01/01_desktop/assets/project_refs.txt) | 实测日志在 `scratch13` 所指目录内。只有引用但缺少库路径时，第 2 行调用失败。补齐后核对两个输入，再分别检查启动标记和函数局部变量。 |
| [`check_project_shadow`](projects16/check_project_shadow.m) | [project_shadow.txt](../Part01/01_desktop/assets/project_shadow.txt) | 实测日志在 `tempdir` 下。当前目录和被引用工程各有一份函数，先返回 20。仅移走当前目录中的版本后，下一次直接调用返回 10。 |

另在 `Part01/01_desktop/examples/projects13` 用 [build_pair13](../Part01/01_desktop/examples/projects13/build_pair13.m) 建立一对独立练习工程。第一次打开 App 和关闭后重开各算一遍。两轮都应得到 0.8 V 和 0.25 V。每次关闭后入口与辅助函数都应退出搜索路径。检查完成后清理本次生成的练习副本。

```matlab
appRoot = build_pair13();
for pass = 1:2
    p = openProject(appRoot);
    volts = [desk13_app(400) desk13_app(125)]
    close(p)
    assert(isequal(volts,[0.8 0.25]))
    assert(isempty(which('desk13_app')) && isempty(which('desk13_sensor')))
end
```

**双工程迁移。** 按[练习 T2](../Part01/01_desktop/1.6_MATLAB工程/06_启动顺序与同名文件.md#%286%29_T2%20分别验证双工程和单工程)关闭工程，复制同级 App 和 Sensor 至含空格的中文新目录。在没有旧路径与 `z13` 的新进程中只打开新 App。实际命中的两份文件必须共享新前缀，输入 400、125 应依次得到 0.8、0.25。关闭时核对两个函数名已不可见、`z13` 仍为 0.25。

**核对六幅工程日志图。** 从本章 `examples` 目录运行 [project_paths16](../Part01/01_desktop/examples/project_paths16.m) 导出首例和迁移记录。它与 `meter_report16` 共用[整窗导出函数](../Part01/01_desktop/examples/save_project_window16.m)。图 1.6-1 的最后两行要能看出两次得到 8 所用的命令不同。图 1.6-5 核对新目录前缀及换算单位。

```matlab
startDir = tempname
moveDir = tempname
project_paths16('meter_first16',startDir);
project_paths16('project_move16',moveDir);
```

在 `Part01/01_desktop/examples` 运行 [project13_report](../Part01/01_desktop/examples/project13_report.m) 和 [meter_report16](../Part01/01_desktop/examples/meter_report16.m)。两者分别读取相邻 `assets` 中的三份和一份日志，导出目录须尚不存在。保留两个目录名，便于定位新图。

```matlab
projectDir = tempname
archiveDir = tempname
project13_report(projectDir);
meter_report16(archiveDir);
```

`projectDir` 下的 `project13_01.png` 到 `project13_03.png` 对应图 1.6-2 至图 1.6-4。`archiveDir` 下的 `meter_archive16.png` 对应图 1.6-6，左栏标题应显示 `meter_archive16.txt`。逐图检查 1920 × 1080 整窗、首末行、字号及表中各项是否与新实测一致。图窗只回放已保存的结果。

**脚本独立运行正确，函数内读结果却报错。** 在 Windows MATLAB R2026b 中，[report_frames.m](../review/first_edition/arrays/examples/report_frames.m) 单独运行能生成两行三列的 `report`。若在 [editing_check](check_part1.m) 内直接调用脚本、再用 `isequal(report,...)` 检查，解析器可能将只在脚本内赋值的 `report` 当作同名函数，提示 `varargout{1}` 未赋值。先核对单独运行时 `size(report)` 为 `[2 3]`，再对比函数内的报错位置。调用脚本前在检查函数中显式初始化 `report = [];`，并断言脚本覆盖了初值。重跑 `check_part1('write-logs')`，应看到 `P04_OK` 和全部日志写入完成，[练习三日志](../review/first_edition/arrays/assets/run_log.txt) 中报告应为 `[2 3 0;3 3 9]`。

Windows 环境检查用[首页命令](../README.md#windows-批量检查)。`matlab.exe -wait` 等待进程退出，`-sd` 指向仓库的 `review/P00_start/`。遇到找不到函数，先核对起始目录和 `which check_environment -all`，无需修改全局搜索路径。输出 `MATLAB_NOTE_OK result=[5; 11]` 且退出码为 0 才通过。通用主机检查只验证基础矩阵运算，其他依赖按专题实测。排错见[运行环境](../review/P00_start/README.md#怎样判断检查是否通过)。

修改示例后在对应目录运行受影响的 `.m` 文件，并单独复算正文代码和故意报错的反例。验算专题在 `review/P05_verification/` 运行 [check_formulas](../review/P05_verification/实验.md#运行带断言的检查函数)，应看到 `FORMULAS_OK`。单题在各自目录运行同编号函数，应看到对应的 `Qxx_OK`。这些函数只检验固定输入。

复习区第二组在各自专题目录依次复验 `sample_log`、`plot_log`、`first_alarm([0;1;2;3;5],[1;3;-1;5;7])`、`charge_demo`、`plot_charge`、`fit_current` 和 `verify_current`。分别检查末帧、故障坐标、首报 5 秒、8.5 C、插值 1.5 A、标定残差和两条验收输出。`P11_OK` 行的 `pass=1` 与 `EDGE` 行的 `pass=0` 都要核对。修改函数时同步检查[断点示例](../review/P08_functions/README.md#断点停在清零之前还是之后)的执行行和局部变量。

文档检查使用 Python 3.12。在根目录的 PowerShell 首次准备专用环境时执行前两行。日常运行第三行，修改检查器时再运行第四行。Bash 使用 `.cache/doc_tools/bin/python`。

```powershell
python -m venv .cache/doc_tools
& .\.cache\doc_tools\Scripts\python.exe -m pip install -r tools/requirements.txt
& .\.cache\doc_tools\Scripts\python.exe -B tools/check_repository.py
& .\.cache\doc_tools\Scripts\python.exe -B -m unittest discover -s tools -p 'test_*.py'
```

[检查器](check_repository.py)应报告问题 0，[回归](test_repository.py)应显示 `OK`。检查范围为工作树中的代码块语言标记、表内代码中的竖线、本地链接、常用标题锚点、已有标识、专题进度、配套文件和专题配图尺寸。提交前还要对照暂存内容确认从首页能到达正文、实验、题面、题解和代码。

### 数组下标实验的复验

在隔离的 MATLAB 会话中把 **当前文件夹** 切到 `Part01/05_arrays/examples/`。保留整个目录。[index_sections.m](../Part01/05_arrays/examples/index_sections.m) 按 `%%` 分段，[index_run.m](../Part01/05_arrays/examples/index_run.m) 在独立工作区执行清单。只运行已核对的教材脚本。

| 教材与脚本 | 清单复算 | 练习图窗 | 回调检查 |
| --- | --- | --- | --- |
| [5.2](../Part01/P05_数组索引与矩阵运算.md#5.2_位置下标、线性下标与赋值)　[index_arrays.m](../Part01/05_arrays/examples/index_arrays.m) | [check_index_arrays](../Part01/05_arrays/examples/check_index_arrays.m) | [index_lab](../Part01/05_arrays/examples/index_lab.m) | [check_index_lab](../Part01/05_arrays/examples/check_index_lab.m) |
| [5.3](../Part01/P05_数组索引与矩阵运算.md#5.3_逻辑索引与原位置)　[mask_arrays.m](../Part01/05_arrays/examples/mask_arrays.m) | [check_mask_arrays](../Part01/05_arrays/examples/check_mask_arrays.m) | [mask_lab](../Part01/05_arrays/examples/mask_lab.m) | [check_mask_lab](../Part01/05_arrays/examples/check_mask_lab.m) |
| [5.4](../Part01/P05_数组索引与矩阵运算.md#5.4_拼接、转置与重排)　[arrange_arrays.m](../Part01/05_arrays/examples/arrange_arrays.m) | [check_arrange_arrays](../Part01/05_arrays/examples/check_arrange_arrays.m) | [arrange_lab](../Part01/05_arrays/examples/arrange_lab.m) | [check_arrange_lab](../Part01/05_arrays/examples/check_arrange_lab.m) |
| [5.5](../Part01/P05_数组索引与矩阵运算.md#5.5_兼容尺寸、隐式扩展与矩阵乘除幂)　[compute_arrays.m](../Part01/05_arrays/examples/compute_arrays.m) | [check_compute_arrays](../Part01/05_arrays/examples/check_compute_arrays.m) | [compute_lab](../Part01/05_arrays/examples/compute_lab.m) | [check_compute_lab](../Part01/05_arrays/examples/check_compute_lab.m) |
| [5.6](../Part01/P05_数组索引与矩阵运算.md#5.6_按维统计、峰值与原帧回查)　[summary_arrays.m](../Part01/05_arrays/examples/summary_arrays.m) | [check_summary_arrays](../Part01/05_arrays/examples/check_summary_arrays.m) | [summary_lab](../Part01/05_arrays/examples/summary_lab.m) | [check_summary_lab](../Part01/05_arrays/examples/check_summary_lab.m) |
| [5.7](../Part01/P05_数组索引与矩阵运算.md#5.7_元胞数组和结构体)　[record_arrays.m](../Part01/05_arrays/examples/record_arrays.m) | [check_record_arrays](../Part01/05_arrays/examples/check_record_arrays.m) | [record_lab](../Part01/05_arrays/examples/record_lab.m) | [check_record_lab](../Part01/05_arrays/examples/check_record_lab.m) |
| [章末](../Part01/P05_数组索引与矩阵运算.md#章末复习与编程练习)　[array_review.m](../Part01/05_arrays/examples/array_review.m) | [check_array_review](../Part01/05_arrays/examples/check_array_review.m) | [review_lab](../Part01/05_arrays/examples/review_lab.m) | [check_review_lab](../Part01/05_arrays/examples/check_review_lab.m) |

**清单复算**　5.2～5.7 与章末均已接入第一篇的 `check_part1`。单独检查时按下列顺序运行。

```matlab
check_index_arrays
check_mask_arrays
check_arrange_arrays
check_compute_arrays
check_summary_arrays
check_record_arrays
check_array_review
```

复算程序先逐段比对变量名、类型、尺寸和值，另试 `% 试错：` 后的语句，核对错误标识和失败后的原表。再连跑整份脚本，核对回显和最终工作区。连跑时试错语句仍是注释。

- [5.2 日志](../Part01/05_arrays/assets/index_arrays_log.txt)有 18 段、6 次试错。【18】应看到 `wrong = [33 2 6]` 和 `right = [24 2 8]`，末行应为 `INDEX_ARRAYS_OK sections=18`。
- [5.3 日志](../Part01/05_arrays/assets/mask_arrays_log.txt)有 22 段、8 次试错。【17】绝对误差达到 0.25 仍通过。【18】超差和参考缺失分别落在第 3、4 行，空批次的 `hasData` 为假。【22】失败行是 3。[例 5.1 整批脚本](../Part01/05_arrays/examples/calibrate_frames.m)的初值应通过。[清单复算](../Part01/05_arrays/examples/check_mask_arrays.m)再单独检查参考缺行、帧序错位、超差、参考缺失、非有限读数和空批次。这六次都应失败，前两次不写回。P1 将门槛从 6 提到 8、9，报告行数应为 2、1、0。P2 比较全假时从头运行与沿用旧表，`pass` 同为假，`kept` 分别为真、假。日志末行应为 `MASK_ARRAYS_OK sections=22`。
- [5.4 日志](../Part01/05_arrays/assets/arrange_arrays_log.txt)有 18 段、10 次试错。【09】两种变换都得到 3 × 2，检查 `B(3,1)` 与 `C(2,1)` 均为 12。【12】同形重塑和置换在同一格分别为 9 和 5。日志末尾另查帧号错配后输出为 0 × 3、交织拆分后误按通道装回时两个 2 掩盖换位、短包余项与下一段拼成两帧、只改指定的 8 时该读数从原表到还原表都变成 81。确认 `ARRANGE_ARRAYS_OK sections=18`。
- [5.5 日志](../Part01/05_arrays/assets/compute_arrays_log.txt)有 18 段、7 次试错。【01】与配对图核对 24、26、9。【10】用同一记录关系回代得到 8、70、30。【11】连续两步和逐项平方的第一项分别为 20 和 29。变式检查 `x = [2;0]` 时两种变换难以区分，以及只改 `B(1,2)` 时回代通过但独立校验失败。确认 `COMPUTE_ARRAYS_OK sections=18`。
- [5.6 日志](../Part01/05_arrays/assets/summary_arrays_log.txt)有 20 段、3 次试错。【08】区分逐格比较与指定维。【12】空表的极值和下标均为 0 × 2，全缺测列有下标但无有效值。【14】对照[峰值回查图](../Part01/05_arrays/assets/summary_map.svg)核对首峰 52 帧与最早采样的 63 帧。【15～16】按通道号核对各步的帧号和峰值。【20】在同一工作区先用有效输入，再分别换成全部未写和乙全缺测重跑。若只在非空分支赋值，旧的 `hit` 可能被复用。每次从 `hit = r;` 初始化，再按非空条件筛选。复跑 `check_summary_arrays`，两次 `hit` 均为 0 × 1、`out` 为 0 × 2，末行 `SUMMARY_ARRAYS_OK sections=20`。
- [5.7 日志](../Part01/05_arrays/assets/record_arrays_log.txt)有 24 段，另在【01、05、07、14、16】各试错一次。【04】对照[元胞取值图](../Part01/05_arrays/assets/record_map.svg)，`C(2)` 是 1 × 1 元胞数组，`C{2}` 是 1 × 2 数值向量。【13】拼出的编号相同，结构体数分别为 1 和 2。【19】只交换等长读数，`fits` 仍为真，峰帧却从 31 误报为 21。再查末尾的连续查询。命中空组时，【20】只报告有读数的通道，单位为空字符串。【24】保留已匹配通道的单位 `"mA"`。两例的峰值和帧号都应清空。恢复【24】原输入，`peaks` 为 `[2 9 7]`，末行应为 `RECORD_ARRAYS_OK sections=24`。
- [章末日志](../Part01/05_arrays/assets/array_review_log.txt)有 12 段、小结图示例与 20 组变式。运行 `check_array_review`，它还会调用 [check_array_sequence](../Part01/05_arrays/examples/check_array_sequence.m) 对照独立运行和同一工作区从 5.1 运行到章末的回显、变量类型、尺寸和值。末两行应为 `ARRAY_SEQUENCE_OK scripts=8 sections=147`、`ARRAY_REVIEW_OK sections=12`。对照[最后一题](../Part01/05_arrays/章末_小结与练习/06_编程练习解答.md#4%29_P4%20按编号查峰帧)，误取参数时同样报告第 52、13 帧，却把 1 mV 变成了 20 mV。全未写入再查，报告应为 0 × 3。

**二维输入和单帧报告**　在 Windows 中文 R2026b，按下列方法复查。反例已收入上述复算程序，手动改变输入时请在副本中操作。

- [例 5.1](../Part01/05_arrays/5.3_逻辑索引与原位置/05_例5.1标定前后的复核.md) 在给 `tol` 赋值前追加 `A = cat(3,A,A+100);`。只看第 2 维会让额外一页通过，双下标又只访问原来的列。向量多一页时逐项比较两组不同长度的尺寸还会报错。用 `isequal` 核对完整尺寸后，`check_mask_arrays` 的五组多页输入应全部拒绝配对，`pass` 为假，原表不变。
- [5.3.3](../Part01/05_arrays/5.3_逻辑索引与原位置/03_find与原位置.md) 只留第 21 帧，门槛为 0。若 `find` 的行列坐标沿着输入横排，横拼时可能报 `MATLAB:catenate:dimensionMismatch`。先把两组坐标各排成一列再回查。运行 `check_mask_arrays`，单帧两处命中时要有两行六列。
- [5.6.5](../Part01/05_arrays/5.6_按维统计、峰值与原帧回查/05_并列峰值与原帧回查.md) 的【16】仅写首帧时，帧号只剩标量。下标取出两个帧号再直接转置，可能得到一列，无法与两列的峰值纵拼。先用 `id(:).'` 固定成行。运行 `check_summary_arrays`，单帧和四帧报告均应是 3 × 2，末行分别为 `[41 41]` 和 `[59 52]`。

**图窗回调与导出**　5.2～5.7 与章末共享 [array_lab.m](../Part01/05_arrays/examples/array_lab.m) 和 [check_array_lab.m](../Part01/05_arrays/examples/check_array_lab.m)。修改共享代码后，另行执行七项检查。程序在隐藏图窗中逐项调用选择和运行回调，检查输入全文、换题时清空旧回显和诊断、提示控件显隐、运行结果及试错信息。

```matlab
check_index_lab
check_mask_lab
check_arrange_lab
check_compute_lab
check_summary_lab
check_record_lab
check_review_lab
```

分别确认 `INDEX_LAB_OK sections=18`、`MASK_LAB_OK sections=22`、`ARRANGE_LAB_OK sections=18`、`COMPUTE_LAB_OK sections=18`、`SUMMARY_LAB_OK sections=20`、`RECORD_LAB_OK sections=24` 和 `REVIEW_LAB_OK sections=12`。图窗里的字符串完整，仍可能有一部分在屏幕上看不见。复验版面时，在七个不同的新目录中各导出一次。

```matlab
cacheRoot = fullfile(pwd,'..','..','..','.cache');
if ~isfolder(cacheRoot)
    mkdir(cacheRoot)
end
indexFolder = tempname(cacheRoot);
check_index_lab(indexFolder)
maskFolder = tempname(cacheRoot);
check_mask_lab(maskFolder)
arrangeFolder = tempname(cacheRoot);
check_arrange_lab(arrangeFolder)
computeFolder = tempname(cacheRoot);
check_compute_lab(computeFolder)
summaryFolder = tempname(cacheRoot);
check_summary_lab(summaryFolder)
recordFolder = tempname(cacheRoot);
check_record_lab(recordFolder)
reviewFolder = tempname(cacheRoot);
check_review_lab(reviewFolder)
info = imfinfo(fullfile(maskFolder,'full07.png'));
[info.Width info.Height]
```

带目录参数时，`exportapp` 按清单号从 `full01.png` 开始编号。各目录的末张编号应与该节的 `sections` 数一致，例如 5.7 的末张为 `full24.png`。先核对实际宽高，再按完整图窗等比放入 1920 × 1080 画布。按原图和约 960 像素正文宽度各看一次，核对字号、按钮、输入和输出末行。正文标为图窗导出图。保留正式配图后清理本次临时目录。

**长诊断或输入末行显示不全**　Windows 中文 MATLAB R2026b 上，先把 5.3～5.7 的导出图与脚本和日志逐行比对。遇到以下情况，检查 `array_lab.m` 和清单的显示行数，按上面的命令重新导出到新目录。

- [【07】长诊断](../Part01/05_arrays/assets/a53_07.png)底部若只显示前半句，检查底部标签 `check` 的 `WordWrap`。单行显示时，超出控件宽度的文字被截掉。设置 `check.WordWrap = 'on';` 并留足行高。复验 `full07.png`，应读到最后一句中的 `AND (&)` 和 `OR (|)`，并看到“运算符”后的句号。
- [【10】空结果](../Part01/05_arrays/assets/a53_10.png)末行若被读图提示覆盖，检查运行后 `hint` 的显示条件。提示框占据输入区下部，输入超过九行时即使另有试错也应隐藏。复验 `full10.png`，左侧应看全 `missing = isempty(hit)`，右侧应有对应结果，底部仍有试错诊断。
- [【17】容差边界](../Part01/05_arrays/assets/a53_17.png)和[【22】写回检查](../Part01/05_arrays/assets/a53_22.png)左下角若有空白盖住输入，检查提示标签 `hint`。仅清空 `Text` 时背景仍可能挡住代码。每次选题先设置 `hint.Visible = 'off';`，只有运行后需要另示试错提示时才显示。复验 `full17.png` 和 `full22.png`，两张图都应看全输入末行 `pass = any(W) && isempty(bad) && kept`，右侧的 `pass` 分别为 1、0。
- [5.4【09】同为三行两列](../Part01/05_arrays/assets/a54_09.png)的回显如果只剩半个变量名，先查看 `index_run` 返回的完整文本。在本版图窗的固定字号下，16 行回显会超出右栏。对无需展示的中间结果加句末分号，保留计算和独立断言。例如给 `back = reshape(B,size(A));` 加上末尾分号，回显就从 16 行减到 13 行。`check_array_lab` 对左右栏各检查 13 行上限。重新运行 `check_arrange_lab` 并导出，`full09.png` 右栏应完整显示 `same` 的逻辑值 1，左栏末行仍是 `back` 的赋值。行数通过后仍要检查长行和底栏折行。
- 5.7 的图窗短题为“元胞与结构体”。核对[【16】的长诊断](../Part01/05_arrays/assets/a57_16.png)末尾“必须生成单一值。”和[【24】的第 13 行](../Part01/05_arrays/assets/a57_24.png)末尾 `numel(hit)]`。若试错提示过长，先精简 `record_lab.m` 中对应的读图提示，保留原始诊断。改后用 `check_record_lab(tempname(cacheRoot))` 重新导出，检查标题、下拉框、代码、提示与诊断均完整可见。

**回显第一行向左错位**　在 Windows 中文 R2026b 导出章末[【09】](../Part01/05_arrays/assets/a58_09.png)和[【12】](../Part01/05_arrays/assets/a58_12.png)。若首行数字没有对齐下一行，先比较 `disp` 原始回显和右栏的前导空格。对整段用 `strtrim` 会删掉首行左边的空格，后面几行的缩进还在。图窗和日志只去末尾换行，检查程序从原始输出末端逐个移除换行再逐字符比较。运行 `check_review_lab` 应得到 `REVIEW_LAB_OK sections=12`。按上面的命令重新导出，在【09】核对 12 与 99 的个位，在【12】核对 4 与 5、52 与 13 及末列两个 1 分别上下对齐。

**桌面实点与全窗实拍**　在可交互的桌面分别打开七个图窗，按各自的清单号验证。

```matlab
index_lab(5)
mask_lab(7)
arrange_lab(9)
compute_lab(6)
summary_lab(8)
record_lab(7)
review_lab(9)
```

1. 在 **数组下标实验** 确认选中【05】，右侧为“等待运行”。单击 **运行本例**，核对 `block` 为两行两列，`k` 为 `[6 1]`，`pair` 为 `[31 10]`。
2. 用顶部下拉框换到【11】，先看右侧旧结果是否清空。再单击 **运行本例**，核对 `B` 第 4 行为 `[0 35]`，底部依次显示 `A(4,2)` 和 `A(5) = 35` 的诊断。切回【05】再运行，确认结果一致且旧诊断消失。
3. 在 **逻辑索引实验** 运行【07】，核对 `chosen` 为 `[3 9]`，读到底部长诊断末字。切到【17】和【22】时，分别确认旧提示消失、输入末行可见。各按一次 **运行本例**，对照上述两个 `pass`。再切回【07】运行，确认诊断和提示重新出现。
4. 在 **拼接重排实验** 运行【09】，对照上面的 `same`。切到【10】后检查两条试错，再切到【18】运行，诊断消失，`point` 为 8，`ok` 为真。
5. 在 **矩阵运算实验** 运行【06】，确认底部关于多维乘法的诊断末尾完整。切到【10】，先确认旧诊断和回显清空，运行后核对右栏末行 `8 70 30`。再切到【13】，核对左下角的 `Inf` 及两列还原结果。
6. 在 **按维统计实验** 运行【08】，确认两个输入数组不支持两个输出的诊断。切到【14】，确认旧诊断清空。运行后核对 `early` 为 63，首峰为 52 帧。再运行【20】，核对输出帧号 31 和 38。
7. 在 **元胞与结构体** 运行【07】，核对 `order` 为 `[21 11 22 12]`，底部提示右侧输出数目不足。切到【18】，确认旧回显和诊断已清空。运行后核对 22 号的峰值为 4 mA，对应帧号 31 和 38。再运行【24】，单位应为 `"mV"`，`peaks` 为 `[2 9 7]`，`counts` 为 `[2 1 2]`。
8. 在 **章末练习** 运行【09】，核对五行码值和五个标记。切到【12】确认旧结果消失，再单击 **运行本例**，检查 `disp(out)` 和右侧两行三列的对齐。
9. 实拍时保留完整窗口，标明选单、按钮和回显位置。清单复算、回调检查、图窗导出、鼠标实点和全窗实拍分别记录。桌面锁定时，将未做的实点和实拍列为待验，解锁后再按上述步骤补验。

### 循环清单与图窗回显

从隔离副本的 `Part01/06_loops/examples` 运行 `check_for_loops` 和 `check_for_lab`。[清单复算](../Part01/06_loops/examples/check_for_loops.m)比较逐节与整份运行的回显、变量及变式，[图窗复算](../Part01/06_loops/examples/check_for_lab.m)检查切换后清空、运行后显示和字符对齐。应分别看到 `FOR_LOOPS_OK sections=22` 与 `FOR_LAB_OK sections=22`。第一篇的 `check_part1('write-logs')` 同步写出 [6.1 日志](../Part01/06_loops/assets/for_loops_log.txt)。

6.2 在同一目录运行 [check_while_loops](../Part01/06_loops/examples/check_while_loops.m) 和 [check_while_lab](../Part01/06_loops/examples/check_while_lab.m)，对应 `WHILE_LOOPS_OK sections=24` 和 `WHILE_LAB_OK sections=24`。核对 [6.2 日志](../Part01/06_loops/assets/while_loops_log.txt)中【05】两轮三次检查、【13】空输入不读首项、【15】左右项次数和【19】用满次数时两种达标结果。

6.3 运行 [check_compare_loops](../Part01/06_loops/examples/check_compare_loops.m) 和 [check_compare_lab](../Part01/06_loops/examples/check_compare_lab.m)，对应 `COMPARE_LOOPS_OK sections=24` 和 `COMPARE_LAB_OK sections=24`。在 [6.3 日志](../Part01/06_loops/assets/compare_loops_log.txt) 里对照【01、02】退出后的 5 和 7、【09】清零前后的取列差异、【11、12】小数步长以及【15、16】同和不同轮。抽查[清单 23 的图窗](../Part01/06_loops/assets/c63_23.png)左侧最后一行和右侧两行列和、输出尺寸及下一列号。

6.4 运行 [check_nested_loops](../Part01/06_loops/examples/check_nested_loops.m) 和 [check_nested_lab](../Part01/06_loops/examples/check_nested_lab.m)，分别确认 `NESTED_LOOPS_OK sections=24` 和 `NESTED_LAB_OK sections=24`。对照 [6.4 日志](../Part01/06_loops/assets/nested_loops_log.txt)，查看【11、12】的零次访问与行号状态、【13、14】的实际执行次数与报告笔数、【19、20】的原始读数和写回值。对照[清单 16 图窗](../Part01/06_loops/assets/n64_16.png)，三条 `end` 和末行 `disp(count)` 都应可见。

6.5 运行 [check_jump_loops](../Part01/06_loops/examples/check_jump_loops.m) 和 [check_jump_lab](../Part01/06_loops/examples/check_jump_lab.m)，分别确认 `JUMP_LOOPS_OK sections=25` 和 `JUMP_LAB_OK sections=25`。对照 [6.5 日志](../Part01/06_loops/assets/jump_loops_log.txt)核查【01～04】实际参与加法的下标、【10、11】在 `NaN` 处的差别、【25】逻辑列逐项取反和整体判断的差别、【13～16】两项入口条件各自的检查次数和【17～20】先读到的坐标。打开[清单 13 图窗](../Part01/06_loops/assets/j65_13.png)，前四行的第二列依次为 1、2、2、2，末行是 `2 4 0`。在 `jump_lab(13)` 选【14】并运行，末行应变成 `4 10 1`。

6.6 在同一目录依次运行 [check_state_loops](../Part01/06_loops/examples/check_state_loops.m) 和 [check_state_lab](../Part01/06_loops/examples/check_state_lab.m)，应显示 `STATE_LOOPS_OK sections=25` 和 `STATE_LAB_OK sections=25`。对照 [6.6 日志](../Part01/06_loops/assets/state_loops_log.txt)复查【04】的 `size(h)` 为 `[1 0]`，零轮结束的 `size(k)` 为 `[0 0]`。在 `state_lab(13)` 单击 **运行本例**，故障格的写入标记是 0。改选【14】确认旧值清空，运行后标记应为 1。用输入 `[3 3 2]` 比较【14】与【17】，前者三格全写，后者只写两格。[逐笔计数图](../Part01/06_loops/assets/state_trace.svg)的增量逐列相加应与【18】每一轮的累计值相符。

[第 6 章章末复算](../Part01/06_loops/examples/check_loop_review.m)对照[18 段清单](../Part01/06_loops/examples/loop_review.m)的回显、变量和变式，调用[全章连跑](../Part01/06_loops/examples/check_loop_sequence.m)核对同一工作区从 6.1 到章末的逐字符回显与最终变量。运行 `check_loop_review`，[章末日志](../Part01/06_loops/assets/loop_review_log.txt)末尾应有 `LOOP_SEQUENCE_OK scripts=7 sections=162` 和 `LOOP_REVIEW_OK sections=18`。复验 21 组部分和、126 组停止位置和十张输入表。检查转置前后的报告，以及在各帧之间换批后的逐帧连续长度。

运行 [check_review_loop_lab](../Part01/06_loops/examples/check_review_loop_lab.m)，应显示 `REVIEW_LOOP_LAB_OK sections=18`。另在桌面打开 [review_loop_lab(15)](../Part01/06_loops/examples/review_loop_lab.m)，单击 **运行本例**，查首行 `[2 2]` 和下面五个标记。换到【16】确认旧结果消失，运行后查看三行报告和十五个标记。对照[处理次序图](../Part01/06_loops/assets/review_trace.svg)，只标当前格，回看前一帧不另计。

在 Windows 使用 Calibre 随附的 Qt 6 `QSvgRenderer` 检查[例 6.4 图](../Part01/06_loops/assets/nested_trace.svg)时，若中文比正文细、标题未加粗，先检查 `font-family`。在该渲染器中，逗号分隔的候选字体列表可能无法匹配预期字体。用同一图对照列表和已安装的单一 `Microsoft YaHei`，数字单列 `Consolas`。用下面的 PowerShell 命令在仓库根目录复验。此项只供装有 Calibre 的维护者排查图形显示。教材与例程不依赖 Calibre。

```powershell
New-Item -ItemType Directory -Force .cache/nested-font | Out-Null
$renderSvg = @'
from qt.core import QApplication, QImage, QPainter, QSvgRenderer
app = QApplication.instance() or QApplication([])
svg = QSvgRenderer("Part01/06_loops/assets/nested_trace.svg")
img = QImage(960, 540, QImage.Format.Format_ARGB32)
img.fill(0xffffffff)
painter = QPainter(img)
svg.render(painter)
painter.end()
print(svg.isValid(), img.save(".cache/nested-font/preview.png"))
'@
calibre-debug -c $renderSvg
```

应输出 `True True`。打开 `preview.png`，在 960 像素宽度下应能分辨标题字重、圆圈里的访问序号和旁边的读数，两张表第二次读取分别是 8 和 7。再打开原 SVG 检查完整图幅。

六节和章末共用[练习图窗](../Part01/06_loops/examples/loop_lab.m)和[图窗检查](../Part01/06_loops/examples/check_loop_lab.m)。共享逻辑变更后，重跑六节和章末的十四个入口。桌面分别运行 `for_lab`、`while_lab`、`compare_lab`、`nested_lab`、`jump_lab`、`state_lab` 和 `review_loop_lab`，确认标题、文件名、下拉列表和结果对应同一节。

在 Windows R2026b 上调用 `while_lab(1)` 若遇“请检查清单分节”，查看 [loop_sections](../Part01/06_loops/examples/loop_sections.m) 读到的脚本开头。分节器要求首个标题前只有空白，普通文件注释也会被当成未编号的程序。将说明写在图窗入口文件，让清单从 `%% 【01】` 和清单名开始。重新运行 `check_while_lab` 和 `check_for_lab`，应分别通过 24 和 22 段，首段无多出的程序行。

Windows 中文 R2026b 的 `evalc` 有时会把命令行里的类型帮助链接一同取出。纯文本控件若在 `double` 或 `logical` 旁显示 `<a href=` 或 `</a>`，先对照【05】【13】【21】的命令行与图窗。检查[回显处理](../Part01/06_loops/examples/loop_run.m)，只剥去帮助链接的标记，保留类型名和矩阵第一行的前导空格。不可对整段回显用 `strtrim`。把一个尚不存在的隔离目录传给 `check_for_lab`，重新导出全窗，核对【05】保留空行向量的 `double`，另两张保留 `logical`，三张都没有链接源码。另在桌面运行 `for_lab(5)`，单击 **运行本例**，改选【13】和【21】，每次确认旧结果已清空再运行。程序回调和导出结果不计入桌面实点。

### 函数文件与调用的复验

在隔离副本的 `Part01/07_functions/examples` 运行以下两项。前一项核对[调用清单](../Part01/07_functions/examples/function_calls.m)，后一项逐例触发[图窗](../Part01/07_functions/examples/function_lab.m)的切换与运行回调。

```matlab
check_function_calls
check_function_lab
```

应分别看到 `FUNCTION_CALLS_OK sections=27` 和 `FUNCTION_LAB_OK sections=27`。整份运行保留 `%!` 注释，只执行 23 段正常调用。[分段复算](../Part01/07_functions/examples/check_function_calls.m)还单独执行【06、15、16、20】的试错行，检查诊断标识、出错前的显示和留在调用处的变量。用 `check_part1('write-logs')` 重生成 [7.1 日志](../Part01/07_functions/assets/function_calls_log.txt)，核对变式 12 的内维不符、变式 18 的跨包报警和变式 25 的非方阵乘方。

在 Windows 中文 MATLAB R2026b 中，若【13】的帮助文字超宽，先在命令窗口查 `evalc('help squareReading')` 的内容。捕获的函数名可能带 `<strong>` 和 `</strong>`，纯文本控件会逐字显示标签。[回显处理](../Part01/07_functions/examples/function_run.m)保留中间的名字，仅去掉这对格式标签，保留缩进和空行。再跑 [check_function_lab](../Part01/07_functions/examples/check_function_lab.m)，检查没有残留标签、每行不超 39 个半角字符的宽度。打开 `function_lab(13)`，单击 **运行本例**，与[完整结果图](../Part01/07_functions/assets/f71_13.png)对照，帮助行应完整，空一行后显示 1。自动回调和整窗导出不能代替桌面实点。

7.2 在相同目录运行 [check_argument_calls](../Part01/07_functions/examples/check_argument_calls.m)。应看到 `ARGUMENT_CALLS_OK sections=36`。逐段启用【04、06、07、19、20、25、32、33】的试错行。整份运行跳过这 8 行，保留【04】读第二项之前的赋值。核对 28 段正常回显、两节先后运行的工作区，以及[日志](../Part01/07_functions/assets/argument_calls_log.txt)末尾 1365 行输入的首笔越限对照。共用入口变更后也要复跑 7.1。

7.3 在相同目录运行 [check_scope_calls](../Part01/07_functions/examples/check_scope_calls.m)。应看到 `SCOPE_CALLS_OK sections=33`。[日志](../Part01/07_functions/assets/scope_calls_log.txt)包含 28 组正常回显、【03、06、08、11、15】五处单独启用的试错及三节连跑。复查空历史值的尺寸、同名全局量保护、出错后清理和分路复位。若收到 `Book:Busy`，用 `who global` 查看专名 `bookZero73` 是否已占用，另开空白会话重跑，不能为试验删除已有值。

7.4 在相同目录运行 [check_handle_calls](../Part01/07_functions/examples/check_handle_calls.m)。应看到 `HANDLE_CALLS_OK sections=38`。[日志](../Part01/07_functions/assets/handle_calls_log.txt)含 30 段正常调用、【05、09、10、11、21、24、27、35】试错和四节连跑。【11、21、35】在出错前已有正常回显，整跑也要保留。核对闭包用另一次调用和各路读数，不能只比 `func2str`。在空白目录指定一个尚不存在的路径给 [charge_plot74](../Part01/07_functions/examples/charge_plot74.m)，如 `charge_plot74(fullfile(tempdir,'charge74_check.png'))`。核对[整图](../Part01/07_functions/assets/charge74.png)的两个标注值、单位和曲线，结束清理本次生成物。

7.5 运行 [check_pass_calls](../Part01/07_functions/examples/check_pass_calls.m)，核对 `PASS_CALLS_OK sections=31` 和[实测日志](../Part01/07_functions/assets/pass_calls_log.txt)。逐例有 24 段正常调用和【04、11、13、15、16、21、25】七个预期错误。整跑跳过试错行，仍保留【11、21、25】出错前的显示。五节连跑还要检查早先创建的句柄和各自的工作区。核对【12】两次外层调用接收的项数，核对【21】先显示的三个数和后面的完整错误标识。

图窗和整跑检查使用独立函数工作区。核对基础工作区时另开空白练习会话，在 `examples` 下从命令行依次运行[【01～03】](../Part01/07_functions/7.3_工作区与可见范围/01_脚本与函数工作区.md)，不要把命令放进另一个函数。应先看到 8 和 `[10 20]`，再看到 `[3 5 10]` 与 `[8 40]`。【03】须在脚本第一行报错。回到提示符输入 `disp([level73 twice73])`，仍得到 `[8 40]`。

### 调试记录与断点复验

在独立 MATLAB R2026b 会话的 `Part01/07_functions/examples` 中运行以下命令。先核对 `which route76 -all` 与 `which travel75 -all`。本例的三个函数若有旧断点，保留原会话，另开练习会话复验。

```matlab
before = dbstatus;
check_debug
check_debug_lab
assert(isequaln(before,dbstatus))
```

[记录复算](../Part01/07_functions/examples/check_debug.m)应显示 `DEBUG_OK records=15`，[图窗复验](../Part01/07_functions/examples/check_debug_lab.m)应显示 `DEBUG_LAB_OK records=15`。第一篇的 `check_part1('write-logs')` 会重建[调试日志](../Part01/07_functions/assets/debug_log.txt)。若需全窗导出，把尚未使用的空闲目录名作为参数传给 `check_debug_lab`，会新建目录并写出 `full04.png` 至 `full18.png`。按原比例缩放整窗，保留完整标题、橙色行与读数。

**检查是否留下断点。** 在 Windows 批处理复算后如果看到 `dbclear` 找不到 `first_alarm`，检查 `dbstatus` 是否残留第 13、15、17 行。若搜索路径已经恢复，按文件名清理就找不到临时加入的函数。把采集放在内层函数，先退出该函数并逐行移除断点，再由外层函数恢复路径。不要依赖同一作用域中多个 `onCleanup` 的执行次序。多行清理时每条 `dbclear in 文件 at 行号` 只指定一个行号。命令形式的 `dbstop` 将带空格的表达式拆为多个参数，遇到参数过多时核对条件，复跑 `k==5&&snapshot76()` 并核对第 5 帧只记录一次，`k==3&&snapshot76()` 没有记录。再跑上面三项检查，断点列表须与原来一致。

**分开验收。** 用独立会话预设 `dbstop in travel75 at 4` 后运行 `debug_records`，应拒绝采集。核对 `dbstatus travel75`，第 4 行仍在，再用 `dbclear in travel75 at 4` 清除此测试新增项。回放只显示条件断点采集的行前状态。手动验收另按 [7.6.2](../Part01/07_functions/7.6_断点、单步和调用栈/02_步进、步入与步出.md)分次操作，逐项比对按钮、实际停点、查看层和接收变量。只导出回放不能证明执行过桌面单步、切换工作区或退出调试。

### 函数章末与全章连跑

在独立练习会话中将 `Part01/07_functions/examples` 设为当前文件夹。7.3 的示例会重置自己的持久量。若有同名的全局变量 `bookZero73`，保留现有工作，另开干净会话。

```matlab
check_function_review
check_function_sequence
check_review_function_lab
```

1. [十二题复算](../Part01/07_functions/examples/check_function_review.m)应显示 `FUNCTION_REVIEW_OK sections=22`。对照[日志](../Part01/07_functions/assets/function_review_log.txt)，独跑【10、15、16、18、19、22】保留失败前的输出和错误标识，整份运行只跳过这六条 `%!` 语句。另查【10】原值 7 和 8、【16】只调用两次、【22】原帧号与局部行号。
2. [全章连跑](../Part01/07_functions/examples/check_function_sequence.m)应显示 `FUNCTION_SEQUENCE_OK scripts=7 sections=219`。这七份脚本包括章末，比较各自独跑与共用同一工作区顺序执行的输出。7.6 的 15 段调试记录另验，不计入 219。
3. [图窗检查](../Part01/07_functions/examples/check_review_function_lab.m)应显示 `FUNCTION_REVIEW_LAB_OK sections=22`。另输入 `review_function_lab(10)` 并单击 **运行本例**，核对 0 和错误标识。改选【06】，确认旧值消失，再单击 **运行本例**，两行都应显示 50 和 20。

### 输入检查与故障复现

在独立练习会话中把当前文件夹设为 `Part01/07_functions/examples`。先复算[调用清单](../Part01/07_functions/examples/guard_calls.m)，再测图窗。

```matlab
check_guard_calls
check_guard_lab
```

[清单检查](../Part01/07_functions/examples/check_guard_calls.m)和[图窗检查](../Part01/07_functions/examples/check_guard_lab.m)应分别给出 `GUARD_CALLS_OK sections=32` 和 `GUARD_LAB_OK sections=32`。逐段运行时有 24 处预期失败。整份运行跳过 `%!` 行，仍须保留各段在失败之前显示的值。给 `check_guard_lab` 传入尚不存在的目录可导出 32 张完整图窗。对照[日志](../Part01/07_functions/assets/guard_calls_log.txt)和正文，另用 `guard_lab(14)` 检查选例、运行和换例。

1. 单击 **运行本例**。先看到 3，再看到 `Time:Order`。
2. 在 **选清单** 中改选【06】，旧回显应清空。单击 **运行本例**，依次读到 `single`、`double` 和一行两个数 2、5。
3. 展开列表，若只看到前十二项，在列表内向下滚动至【16】。选中后确认提示 **等待运行**，再单击 **运行本例**。应依次看见 2、`ADC:Range`、第 2 笔码值为 8 的消息和 42。

按钮在函数工作区执行，查命令窗口的 `r` 只能看到基础工作区的值。另按[【14】](../Part01/07_functions/7.7_输入检查与最小复现/04_assert、error与错误标识.md)在命令窗口直接运行，报错后应仍能读到 3。

【19】和【20】均报 `Time:Step`。回到原包核对出错的帧号，改掉第一处再跑，下一对须为第 4、5 帧。复验[例 7.4](../Part01/07_functions/7.7_输入检查与最小复现/06_例7.4_检查位移计算的输入和结果.md)时，逆序端点不调用位置函数，首端返回 `NaN` 时只调用一次。两端有限仍要查差值。最后用半秒内移动 1 米的已知结果核对时间单位。

### 静态工作区的脚本检查

Windows MATLAB R2026b 下，将 [target75](../Part01/07_functions/examples/target75.m) 放在含有嵌套函数的外层测试函数中直接运行，若该工作区未静态声明 `gain`，脚本的首行可能报无法向静态工作区添加该变量。先在本章 `examples` 中用 `which target75 -all` 核对脚本，再在空白命令窗口执行 `target75` 和 `g(3)`，应得到 0。若只在上述外层函数内失败，检查脚本在哪个工作区写入变量。

把脚本调用与求值放进不含嵌套函数的独立局部函数，让记录回调的嵌套函数留在另一个函数中。可对照 [check_pass_calls](../Part01/07_functions/examples/check_pass_calls.m) 的 `check_parameters` 和 `check_exercises`。重跑原测试，确认同一会话能同时得到目标为 18 时的零偏差与 `[1 -4]` 的调用记录。运行 `check_pass_calls` 应见 `PASS_CALLS_OK sections=31`。不必修改用户搜索路径。

### 函数图窗的整窗检查

Windows 高 DPI 下，MATLAB R2026b 在隐藏图窗第一次运行后立即调用 `exportapp`，个别导出图会出现内容缩在左下角、上方和右侧大片空白的现象。即使用 `imfinfo` 读到预期的宽高，也只能确认画布大小。例如 7.2【04】的错误标识和文字都在，却只占了部分画布。检查原始导出图，先排除后续等比缩小的影响。

在隔离副本的 `Part01/07_functions/examples` 中运行以下命令。`tempname` 只给出尚未使用的路径，验证入口创建五份独立目录。测试进程的临时路径应已指向该副本的测试目录。

```matlab
outA = tempname;
outB = tempname;
outC = tempname;
outD = tempname;
outE = tempname;
check_function_lab(outA)
check_argument_lab(outB)
check_scope_lab(outC)
check_handle_lab(outD)
check_pass_lab(outE)
disp(fullfile(outB,'full04.png'))
disp(fullfile(outC,'full21.png'))
disp(fullfile(outD,'full32.png'))
disp(fullfile(outE,'full21.png'))
```

[共用检查](../Part01/07_functions/examples/check_call_lab.m)在刷新控件后导出并读回原始像素。本章深蓝色标题栏在图高 6% 处应覆盖图宽 1% 和 99% 两点。若取到空白背景，保持窗口和输入不变重新绘制并导出，三次仍失败就报告清单号。若修改标题栏颜色和布局，同步调整取样位置与参照色。此检查仅适用于本章的[共用布局](../Part01/07_functions/examples/call_lab.m)。

成功时分别输出 `FUNCTION_LAB_OK sections=27`、`ARGUMENT_LAB_OK sections=36`、`SCOPE_LAB_OK sections=33`、`HANDLE_LAB_OK sections=38`、`PASS_LAB_OK sections=31`。复看 7.3 的 `full21.png` 时核对最长的文件区、右下的两行结果和清理提示。复看 `full04.png` 时确认标题栏横跨整窗、右侧按钮和底注完整，参照[修正后的图 7.2-04](../Part01/07_functions/assets/f72_04.png)。全组按原比例缩到 1920 × 1080，读回尺寸并按正文宽度复看。不要用裁切或拉伸掩盖留白。

**上下行显示错列。** R2026b 的 `format short` 会按每次输入的数组选择显示列宽。若时间行是整数、电压行有小数，分次 `disp` 时 10 ms 可能出现在错误的电压上方。分别运行 `disp(1000*t)` 和 `disp(u(t,T1))` 即可在[【32】](../Part01/07_functions/examples/handle_calls.m)的数据上复现。将尺寸相同的行仅为显示而拼成矩阵，一次 `disp([1000*t; u(t,T1); u(t,T2)])`。重跑 `check_handle_calls` 及 `check_handle_lab`，打开 [31](../Part01/07_functions/assets/f74_31.png) 和 [32](../Part01/07_functions/assets/f74_32.png) 核对相同输入下各列的右边缘。【32】第二列自上而下为 10.0000、2.0860、1.2984，底注须分开标明 ms 与 V。

### 图形对象与教学图窗

[8.1](../Part01/P08_图形对象与数据可视化.md#8.1_图窗、坐标轴和曲线对象)用普通图窗执行[十段原始清单](../Part01/08_graphics/examples/objects81.m)。[教学图窗](../Part01/08_graphics/examples/object_lab.m)从[同一段源码](../Part01/08_graphics/examples/object_case.m)读取程序、原始回显和曲线数据，在右侧放大刻度与圆点，显示实测线宽。右侧的图用于读坐标。对象归属要从原程序的 `Parent` 判断，重画后的有效性看原句柄。

在临时副本的 `Part01/08_graphics/examples` 中运行下面两条命令。第一条逐段验证坐标、归属和线宽，第二条检查切换、运行、回显、标签和重绘。第一篇的 `check_part1` 还逐字符比较[已发布日志](../Part01/08_graphics/assets/objects81.txt)，第 8 章覆盖六节和章末题。

```matlab
logText = check_objects81();
check_object_lab
```

成功标志为 `OBJECTS81_OK sections=10` 和 `OBJECT_LAB_OK sections=10`。另留一张已有曲线的图窗，重复运行，确认原窗口、当前图窗和曲线仍在。验收时运行 `object_lab`，依次选【09】【04】【05】。切换时旧结果应清空，单击 **运行本例** 后，按 `h.Parent == ax` 这一项顺次读到 1、0、1。再选【07】，按图窗、轴、线的顺序核对三个状态。自动回调与桌面实点分别记录。

需要整窗原图时，在隔离目录用 `check_object_lab('render')` 代替上面的第二条。`render` 必须是新目录。本机 Windows 高 DPI 环境下，`exportapp` 对 1590 × 894 的图窗导出 2784 × 1566 像素。按实际像素核对比例，等比缩到 1920 × 1080。若刻度比代码小，先检查 `plot` 是否重置了轴属性，在画完曲线后再设置轴字号。重跑导出，核对标题栏两端、坐标轴是否被盖住、行尾、实测数字和单位，再以 960 像素列宽复看。

### plot 的调用与图窗复验

[8.2](../Part01/P08_图形对象与数据可视化.md#8.2_plot%20的调用形式) 的 [20 段清单](../Part01/08_graphics/examples/plot82.m)分别创建普通图窗。[教学图窗](../Part01/08_graphics/examples/plot_lab.m)与 8.1 共用[按节执行程序](../Part01/08_graphics/examples/graphics_case.m)和[窗口布局](../Part01/08_graphics/examples/graphics_frame.m)。在隔离副本的 `Part01/08_graphics/examples` 中运行下列命令。

```matlab
logText = check_plot82();
check_plot_lab
```

应读到 `PLOT82_OK sections=20` 和 `PLOT_LAB_OK sections=20`。前者核对回显、坐标与样式，另测标量、点画线和矩阵与向量分组。后者逐项切换、执行回调，检查控件、回显、曲线和辅助线。`check_part1` 将 `logText` 与[随书日志](../Part01/08_graphics/assets/plot82.txt)逐字比较。桌面实点另验。运行 `plot_lab`，先选【02】并单击 **运行本例**，再选【03】确认原图与回显消失。运行后应出现 `MATLAB:samelen`，没有残留曲线。改选【19】并运行，在 0.5 处对照虚线的 0.5 与实线采样点的 0.25。

导出时将第二条命令换成 `check_plot_lab('render82')`，目标目录须尚不存在。按上节检查整窗和正文列宽。若【05】【08】浅色曲线在缩图后难辨，核对【01】至【15】与【20】的重绘是否把 0.5 磅线宽改为 1.8 磅、6 磅标记改为 10 磅。不得给原本没有标记或连线的图加上这些对象。【16】至【19】保持清单属性。

Windows 高 DPI 下，若在同一进程先导出 8.2 再导出 8.1，后者个别图形的位置可能有像素偏移。先比较坐标、属性和回显，再分别从新 MATLAB 进程调用 `check_plot_lab('render82')` 与 `check_object_lab('render81')`。本机分开导出后，8.1 的十张图与原图逐张一致。同进程连续导出的偏移原因尚未确定。

### 多曲线与分图的复验

[8.3](../Part01/P08_图形对象与数据可视化.md#8.3_多曲线、图例、布局与修改) 沿用图形章的[分节执行](../Part01/08_graphics/examples/graphics_case.m)和[图窗布局](../Part01/08_graphics/examples/graphics_frame.m)。在隔离副本的 `Part01/08_graphics/examples` 中运行下列命令。

```matlab
logText = check_layers83();
check_layers_lab
```

应显示 `LAYERS83_OK sections=19` 和 `LAYERS_LAB_OK sections=19`。第一条执行[19 段清单](../Part01/08_graphics/examples/layers83.m)，逐例核对回显和原始对象。`check_part1` 比对[发布日志](../Part01/08_graphics/assets/layers83.txt)。第二条运行教学图窗的选择、清空和绘图回调。要导出全部图版，在新进程把第二条换成 `check_layers_lab('render83')`，使用尚不存在的目录，复核像素尺寸和正文列宽。

- 桌面另运行 `layers_lab`。依次选择【06】【07】，每次先看旧结果是否清空，再单击 **运行本例**。图例都写甲、乙，第一项的符号从红方块变为蓝圆圈。对照第二行的名称和第三行的末值。教学图窗在轴外横排图例，清单中的位置用于普通图窗。
- [数据读取程序](../Part01/08_graphics/examples/layers_case.m)根据本组唯一的曲线名称还原图例次序。新例若有同名曲线，要重新设计核对方法。对照【08】【09】还须核对基准线存在与否、图例项数与 `AutoUpdate`。
- 【10】【11】按格号核实每套轴的归属和范围。不能按建立先后排列。对照【16】【17】时两图均有三对数据，手动范围内只能看到两个标记。核对 `XLimMode`、末点及右边界，不给范围外的点补标记。教学图窗保留原图的实际范围，放大默认线宽和标记。

### 观测与插值的复验

在隔离副本的 `Part01/08_graphics/examples` 中运行下列命令。

```matlab
logText = check_samples84();
check_samples_lab
```

核对 `SAMPLES84_OK sections=18` 和 `SAMPLES_LAB_OK sections=18`。第一条逐段运行 [samples84.m](../Part01/08_graphics/examples/samples84.m)，核对预期回显与实际坐标。`check_part1` 另将生成的日志与[随书回显](../Part01/08_graphics/assets/samples84.txt)逐项比对。第二条检查[教学图窗](../Part01/08_graphics/examples/samples_lab.m)的选题、清空和运行回调。要导出 18 张整窗图，在新进程中将第二条改为 `check_samples_lab('render84')`，使用尚不存在的目录。8.3 与 8.4 共用 [graphics_panels.m](../Part01/08_graphics/examples/graphics_panels.m) 和 [check_graphics_frame.m](../Part01/08_graphics/examples/check_graphics_frame.m)。改动共用代码后，按上一节同时复验 8.3。

- 比较【04】至【07】的原始记录、`XData`、`YData` 与可见标记。成对删除会跨过缺口连线，填零会添出一次零读数，只筛一列则可能造成错配。即使横纵坐标长度相等，也要追查零值所在的时刻。
- 【15】的第二组输入含两对坐标，只有一个红菱形。核对 3 ms 得到估计值，8 ms 保留观测，9 ms 超出范围。只数图上的标记，无法发现有人删掉了 9 ms 对应的 `NaN`。在临时副本里把该例 `q(~seen),z(~seen)` 改成 `q(1),z(1)`，确认坐标断言能拦下这个改动。还原后再运行两项检查。

### 网格与等高线的复验

在隔离副本的 `Part01/08_graphics/examples` 中运行下列两项检查。

```matlab
logText = check_grids85();
check_grids_lab
```

应看到 `GRIDS85_OK sections=18` 和 `GRIDS_LAB_OK sections=18`。[grids85.m](../Part01/08_graphics/examples/grids85.m) 前五段只生成数组，后十三段各建一个图窗。[数据检查](../Part01/08_graphics/examples/check_grids85.m)读取原始矩阵、图形对象与回显。`check_part1` 另比对[随书日志](../Part01/08_graphics/assets/grids85.txt)。[图窗检查](../Part01/08_graphics/examples/check_grids_lab.m)切换清单并执行回调。将第二行换成 `check_grids_lab('render85')`，用一个未占用的目录导出 18 张完整图窗。

- 【09】默认纵坐标存为列向量。只在临时副本中把 `surf(ax,Z)` 换成 `surf(ax,1:4,1:3,Z)`，回显不变，坐标属性形状改变，数据检查应在第 9 段拦截。还原后重跑。
- 【13】对照网格边上的插值和原公式。按段头逐段检查【14】的开线、闭合线及重复顶点，先后次序不能用来判定左右。核对【15】指定高度仍在列表中，等高线矩阵为空。
- **曲面遮住半个标记。** 在 Windows MATLAB R2026b 中，若红点与面片共用顶点，按深度排序会使红点只剩一部分。先查原对象坐标，再看【06～09、17】在 1920 × 1080 导出图和 960 像素列宽下的标记。[教学图窗](../Part01/08_graphics/examples/grids_lab.m)先画曲面再叠加定位点，只对这层教学标记使用的坐标轴设置 `SortMethod = 'childorder'`。不要移动读数位置来避开遮挡。在临时副本中把它改回 `'depth'`，执行 `check_grids_lab('reject')` 应在【06】检出遮挡。恢复后换空目录名重导，确认 18 张通过。

### 标注与导出的复验

在 Windows MATLAB R2026b 的隔离副本内，切到 `Part01/08_graphics/examples`。直接运行整份 [labels86.m](../Part01/08_graphics/examples/labels86.m) 会创建多个图窗和临时文件，练习时选一节，批量复验用下列入口。

```matlab
check_labels86
check_labels_lab
```

依次核对 `LABELS86_OK sections=23` 和 `LABELS_LAB_OK sections=23`。[数据检查](../Part01/08_graphics/examples/check_labels86.m) 复算各段，核对实际对象和文件。`check_part1` 还会比较[日志](../Part01/08_graphics/assets/labels86.txt)。[图窗检查](../Part01/08_graphics/examples/check_labels_lab.m) 选择每个例子并调用按钮回调。把第二行换为 `check_labels_lab('render86')`，指定尚不存在的目录，可导出 23 张 1920 × 1080 教学整窗。另在桌面运行 `labels_lab(3)`，选【03】单击 **运行本例**，再换【04】复验。按钮回调通过只说明回调可用。

- 【03】与【04】末点都标成 0.6 s。只改刻度文字时 `XData` 末项仍为 600，标线错位应先查数据和 `Value`。核对【08～10】的 600、400 ms 和 0.4、0.6 s 各指哪一处。
- 【11～15】【20～22】右栏等比预览实际文件。缩到 960 像素列宽时，双图小字另开清单旁的 PNG 核对。读磁盘宽高，另查颜色、分图位置和关键点。只传错误的轴也可能得到 1920 × 1080。隔离副本把【14】的 `b` 换成 `a`，应被数据检查拒绝。恢复后重跑。【12】降分辨率实验的文件应为 960 × 540，仅在整窗中预览。
- 【17】复用会读到尚未写回的 8。【18】按路径新开两份文件，应分别读到 7 和 8。更改读数时还须核对其余各项。检查【23】两个标签是否分别命中一条曲线，只有乙路末项改变。

教学图窗从脚本读取语句，PNG 使用文件实图，其他按对象数据重绘。超过九行时分隔线下移，检查【18】【22】【23】末行、回显和下方说明是否留在各自区域。修改共用布局后重跑前面各节的图窗检查。

### 第 8 章末读图与回查

在 Windows MATLAB R2026b 的隔离副本内切到 `Part01/08_graphics/examples`。三个入口分别验短例、教学图窗、实际写出的 PNG。

```matlab
check_review87
check_graphics_review_lab
check_delivery8
```

核对 `REVIEW87_OK sections=16`、`GRAPHICS_REVIEW_LAB_OK sections=16`、`DELIVERY8_OK`。第一篇检查重建并比较[短例日志](../Part01/08_graphics/assets/review87.txt)和[读图与双图日志](../Part01/08_graphics/assets/delivery8.txt)。另用 `check_graphics_review_lab('render8r')` 导出 16 张整窗，目录名须未占用。交互复查输入 `graphics_review_lab(1)`，在顶部选择清单并单击 **运行本例**，核对左栏、右图和底部说明。改动共用代码后同时跑 `check_layers_lab`、`check_samples_lab`。

- [短例](../Part01/08_graphics/examples/review87.m)【01】两路的第二个有效点分属第 33、32 帧。对照【05～06】上格从空轴到甲路，【11～12】轴名从秒改回毫秒。教学图按数据重画，不能一律把横轴写成毫秒。错标的秒在【11】应保留。缩到 960 像素宽确认【01】交叠的圆圈和叉号、【15】的首报叉号可分辨。
- [综合题](../Part01/08_graphics/examples/delivery8.m)两次输出尺寸和甲路首报电流相同，若只看这两项，错用第一张图也能过关。对照[原表](../Part01/08_graphics/assets/trial8_1.png)与[移动缺口后](../Part01/08_graphics/assets/trial8_2.png)，核对甲路首报第 43、42 帧及估计 6、7.25 mA，乙路第 43 帧零值不动。在独立副本中把 `L = 5;` 换成 `L = 9;`，直接运行修改后的脚本，第一张图应与[无越限记录](../Part01/08_graphics/assets/limit8.png)一致。还原后重跑原检查。
- [读图程序](../Part01/08_graphics/examples/readings8.m)在【01】和【02】分别导出 R1、R4 题图。分节运行后及时保存 `pic` 所指文件。整跑后 `pic` 只指向第二张。用 [check_delivery8.m](../Part01/08_graphics/examples/check_delivery8.m) 检查原始对象和实际导出文件。在隔离副本将综合题的 `exportgraphics(tl,png,` 改为 `exportgraphics(ax,png,`，只剩下轴，即使像素相同也应拒绝。还原后应再次通过。

### 清单图窗的分数缩放

Windows 下 MATLAB R2026b 的 `exportapp` 有时将横纵边长分别取整。1590 × 894 的图窗在约 125% 缩放下实测为 1988 × 1118，若硬性要求 `9*w==16*h`，第一张图就会在[共享清单检查](../Part01/09_data/examples/check_data_lab.m)报“请先检查屏幕缩放比例”。先核对标题栏、按钮、源码和回显是否充满原窗。两边都达到交付尺寸，且按高度推算的宽度与实宽最多差一个像素时，`fitFrame` 复制最外沿像素，居中补到最小的 16∶9 画布，再等比缩小。上例左右各补 6 像素，上补 3、下补 4，得到 2000 × 1125。不能用这条规则修复内容缺失、低分辨率或显著变形的截图。

在独立练习副本的 `Part02/01_models/examples` 运行以下复验，目标目录须尚未使用。旧课和新课使用同一图窗检查。

```matlab
check_representation101('scaled101')
files = dir(fullfile('scaled101','forms','*.png'));
assert(numel(files)==18)
for j = 1:numel(files)
    info = imfinfo(fullfile(files(j).folder,files(j).name));
    assert(info.Width==1920 && info.Height==1080)
end
```

应出现 `REPRESENTATION101_OK`。在原图和半宽下检查四边与按钮。单独检查像素时，用 1920 × 1080 和 2400 × 1350 对照原路径，应与原图或直接等比缩小的结果逐像素一致。1988 × 1118 对照上述补边后的缩小结果。1919 × 1080、1989 × 1118 和 2000 × 1100 都应拒绝。

### 结构体与 MAT 文件的复验

在隔离副本的 `Part01/09_data/examples` 下运行下面两行。使用基础 MATLAB R2026b，导出目录须尚不存在。

```matlab
check_records91
check_storage_lab('render91')
```

[清单检查](../Part01/09_data/examples/check_records91.m)读取 [records91.m](../Part01/09_data/examples/records91.m)，在[独立工作区](../Part01/09_data/examples/run_record_block.m)逐段执行，再连跑整份脚本。应出现 `RECORDS91_OK sections=19`。检查 `load` 的落点、选择读取、同名覆盖、顶层字段和记录完整性。只接一个输出时仅解析清单，供图窗在运行前显示。清单执行器只用于已核对的随书源码。

[图窗检查](../Part01/09_data/examples/check_storage_lab.m)先逐次切换，再各运行两遍，比较清单、回显、提示与状态。应见 `STORAGE_LAB_OK sections=19` 和十九张 `rec91_01.png` 至 `rec91_19.png`。省略目录只检查回调。另在桌面输入 `storage_lab(1)`，按[第 9 章](../Part01/P09_表、文件与数据处理.md)选择清单并单击 **运行本例**。重点读【02】的尺寸、【12】消失的字段、【15】的真零和【19】的末行。确认短清单与长清单的文字都完整。

**第 5 章日志混入第 9 章内容。** 若在 Windows R2026b 的隔离副本重建时两个检查共用 `recordLog`，后一次赋值会让 5.7 的日志也写入 9.1 的回显。核对日志开头及全部文件差异。5.7 使用 `recordLog`，9.1 单独使用 `matRecordLog`，入口分为 `record_lab` 和 `storage_lab`。若仅多出空行，核对清单运行前的 `format compact` 或 `format loose`。9.1 临时使用 `format short` 与 `format loose`，退出时恢复。重跑 `check_part1('write-logs')` 和 `check_part1`，逐文件核对[5.7 清单](../Part01/05_arrays/assets/record_arrays_log.txt)、[9.1 清单](../Part01/09_data/assets/records91.txt)及其余日志，确认内容无意外变化且输出 `MATLAB_PART1_OK chapters=9 handoff=1`。重建后检查不能代替与原件比较。

### 表的创建与索引复验

在独立副本的 `Part01/09_data/examples` 下运行。导出的两个目录须事先不存在。

```matlab
[blocks,outputs,logText] = check_tables92();
assert(numel(blocks) == 24 && numel(outputs) == 24)
disp(logText)
check_storage_lab('../check91')
check_table_lab('../check92')
```

[9.2 复算](../Part01/09_data/examples/check_tables92.m)与 9.1 共用[分节和整跑检查](../Part01/09_data/examples/check_data_sections.m)。把回显与[日志](../Part01/09_data/assets/tables92.txt)核对。【11】按行名连续索引和先取出数值列再索引要分开跑。在 R2026b 中，`T.A("r",:)` 得到 8，`v = T.A; v("r",:)` 报错，核对四个 8 和末行的 1。【12】选一个含两列的变量，子表宽为 1。【13】拼接后得到字符串，【14】不兼容。【16】第一次写入得到 7、3，换序后为 3、7。【18】两个位置为 2 和 3。【20】最早命中的是 `0042` 的 B 路。【24】两次功率为 0 和 20 mW。

[9.2 图窗检查](../Part01/09_data/examples/check_table_lab.m)和 9.1 入口共用[教学图窗](../Part01/09_data/examples/data_lab.m)与[回调检查](../Part01/09_data/examples/check_data_lab.m)。核对 `STORAGE_LAB_OK sections=19`、`TABLE_LAB_OK sections=24`。后者导出 `tab92_01.png` 至 `tab92_24.png`，每张 1920 × 1080。省略目录可只复验回调。原生桌面验收另按[首课](../Part01/09_data/9.2_表的创建与索引/01_从记录建表.md)手动切换并运行【01】【19】【24】，核对表头、长清单末行与功率单位。

**第 9 章回显首行左移。** Windows R2026b 下若【17】第一行的 2 没有对准第二行的 8，先比对[日志](../Part01/09_data/assets/tables92.txt)和[图 9.2-17](../Part01/09_data/assets/tab92_17.png)。对整段 `evalc` 输出调用 `strtrim` 会单独移除首行的前导空格。分节执行器只清理每行末尾的空白和首尾空行。重跑本节检查与 `check_part1('write-logs')`，同步受影响的图和正文。检查器以两行等宽数字的字符位置检验矩阵对齐，正文与日志另按原始缩进逐段比较。

### CSV 与工作簿导入复验

在独立副本保留整个 `Part01/09_data/examples` 目录。将起始目录设到该副本的 `tools`，在新会话执行。导出路径需尚不存在。

```matlab
here = pwd;
p = fullfile(fileparts(here),'Part01','09_data','examples');
addpath(p)
check_imports93
check_import_lab('proof93')
assert(strcmp(pwd,here))
rmpath(p)
```

[清单复算](../Part01/09_data/examples/check_imports93.m)独跑和连跑 [22 段脚本](../Part01/09_data/examples/imports93.m)。[图窗复验](../Part01/09_data/examples/check_import_lab.m)检查切换和连续运行。成功标志为 `IMPORTS93_OK sections=22` 和 `IMPORT_LAB_OK sections=22`，另查 [实测日志](../Part01/09_data/assets/imports93.txt)与 22 幅完整图窗。桌面操作另按[9.3.1](../Part01/09_data/9.3_CSV、Excel与导入选项/01_读取CSV文件.md)打开 `import_lab(1)`，检查【05】【12】【16】【22】。

**在别的目录复验。** 在 Windows R2026b 中若相对文件名找不到，先用 `pwd` 和 `which id93.csv -all` 查当前目录、重名文件及样本是否齐全。直接运行脚本前进入示例目录。图窗与自动检查只在执行导入清单时临时切到脚本目录，离开或报错后恢复。以上命令从另一目录验证这一点。确认【12】遇到 `8x` 正确捕获转换错误，不能靠全局加路径或把错误行删掉来通过。

**输入与回显分开查。** [清单测试](test_lesson_sources.py)比对 CSV 原文字段和工作簿中 Meter 的共享字符串、数值、数字格式。若【14】两列都变成数值，核对工作簿中 A2 的源类型与 B2 的 `0000` 格式。不要用转存后的文件替换原始样本。若自动检测随版本改变，先检查列名、行号、类型和缺测规则，再核对该版本下显式导入能否达到预期。

### 时间与采样计划复验

使用基础 MATLAB R2026b，在独立副本的 `tools` 目录启动。保留整个 `Part01/09_data/examples` 目录，选一个尚不存在的输出目录。

```matlab
here = pwd;
p = fullfile(fileparts(here),'Part01','09_data','examples');
addpath(p)
check_timing94
check_time_lab('proof94')
assert(strcmp(pwd,here))
rmpath(p)
```

[清单检查](../Part01/09_data/examples/check_timing94.m)按节和整份复算 [timing94.m](../Part01/09_data/examples/timing94.m)，应看到 `TIMING94_OK sections=25`。[图窗检查](../Part01/09_data/examples/check_time_lab.m)切换后两次执行同一段，输出 `TIME_LAB_OK sections=25`。把导出的 25 张完整图窗与[实测日志](../Part01/09_data/assets/timing94.txt)逐一对照。桌面另从[第一课](../Part01/09_data/9.4_时间与采样计划/01_时刻、时长与单位.md)进入图窗，核对【03】跨日、【05】显示精度、【14】重时回查和【21】偏差符号，切换后先确认旧回显消失再按运行。

- 【06】与【07】比较第一次指定时区和已有时区的换算。固定日期和设备来源，不读取本机当前时区。两次应分别得到 0 小时与 8 小时。
- 【12】的左端保留两行，右端只有闭区间才选入。另试左右端都不含，此例应无行。按原行号核对，不能只数去重后的时刻。
- 【18】的 B 匹配到首个位置但出现两次，C 返回 0。只为 A 计算偏差。【19】的无效时刻须回指原行 1。【22】两个等间隔批次分别缺首、尾，空差分的 `all` 仍返回真。
- 【25】把末时刻从 32 改为 31，原序仍有倒退，超差项应清空。再改成 `ms = [19;12;31];`，超差项应为 K1。用计划顺序的掩码直接选原列会误报 K2。

### 缺失与首报复验

在隔离副本的 `tools` 目录启动基础 MATLAB R2026b。保留整个 `Part01/09_data/examples` 目录。指定一个尚未使用的导出目录。

```matlab
here = pwd;
p = fullfile(fileparts(here),'Part01','09_data','examples');
addpath(p)
check_missing95
check_missing_lab('proof95')
assert(strcmp(pwd,here))
rmpath(p)
```

[清单检查](../Part01/09_data/examples/check_missing95.m)逐段和整份复算 [missing95.m](../Part01/09_data/examples/missing95.m)，应看到 `MISSING95_OK sections=27`。另把【22】的输入换成四组边界数据，检查确认、否决和首报候选。[图窗检查](../Part01/09_data/examples/check_missing_lab.m)逐段切换，核对源码和两次运行的结果，输出 `MISSING_LAB_OK sections=27`，导出 27 幅 1920 × 1080 图窗。逐一对照[实测日志](../Part01/09_data/assets/missing95.txt)。桌面另从[第一课](../Part01/09_data/9.5_缺行、缺值与故障码/01_缺行与缺值.md)打开图窗，在【02】【16】【18】【22】【24】之间切换，确认旧回显清空后单击 **运行本例**。

- 【02】删去第二帧后，剩下的甲路没有缺值。计划仍有五项，第二项未收到。【16】只查 A 也会删掉同一行的 B。
- 【18】实录坐标为 0、2、3 ms。按行号估为 5，按采样时刻估为 6。检查两端缺值时再对照【19】的实际填补标记。
- 【22】甲路首报可能为 0043 或 0044。把输入换成 `[6;NaN;8]`，两窗都未否决，但第 3 帧无法首次报警。对照【24】，中间读数若高则第 2 帧已报，若低则全程未报。若只排除更早的确认窗，会把第三帧也误列为候选，须另查本窗之前的一帧是否已知高。

### 写回与回读复验

在隔离副本的 `tools` 中启动基础 MATLAB R2026b，保留整个 `Part01/09_data/examples`。先确认 `proof96` 尚不存在。

```matlab
here = pwd;
p = fullfile(fileparts(here),'Part01','09_data','examples');
addpath(p)
check_exports96
check_export_lab('proof96')
assert(strcmp(pwd,here))
rmpath(p)
```

[清单检查](../Part01/09_data/examples/check_exports96.m)逐段和整份复算 [exports96.m](../Part01/09_data/examples/exports96.m)，逐字符核对【02】【08】【25】的空格与换行。对【11】【12】在临时文件打开后模拟写入异常，确认错误继续向外报告，打开的文件集合恢复原状。用 [five96.m](../Part01/09_data/examples/five96.m) 核对随书 [CSV](../Part01/09_data/examples/frames96.csv) 和 [MAT](../Part01/09_data/examples/frames96.mat)，另检验错列。应见 `EXPORTS96_OK sections=27`。

[图窗检查](../Part01/09_data/examples/check_export_lab.m)逐段切换并复跑，输出 `EXPORT_LAB_OK sections=27`，导出 27 幅 1920 × 1080 图窗。对照[实测日志](../Part01/09_data/assets/exports96.txt)，留心【08】的 `END` 是否紧接等号，【23】的第二项是否为 0。另从[第一课](../Part01/09_data/9.6_格式化输出、写回与回读/01_fprintf与sprintf.md)打开桌面图窗，切换【08】【12】【15】【20】【23】【27】，确认旧结果清空后单击 **运行本例**。保留文件的附加示例只在没有 `run96` 的练习目录试，第二次应在写入之前停止。

### 第 9 章章末复验

从隔离副本的 `tools` 目录启动基础 MATLAB R2026b。保留整个 `Part01/09_data/examples`，确认没有同名的 `proof97` 文件或文件夹。

```matlab
here = pwd;
p = fullfile(fileparts(here),'Part01','09_data','examples');
addpath(p)
check_review97
check_review_data_lab('proof97')
assert(strcmp(pwd,here))
rmpath(p)
check_part1
```

[清单复算](../Part01/09_data/examples/check_review97.m)和[图窗复验](../Part01/09_data/examples/check_review_data_lab.m)应分别给出 `REVIEW97_OK sections=18` 和 `REVIEW_DATA_LAB_OK sections=18`，导出 18 幅 1920 × 1080 完整图窗。`check_part1` 对照[随书日志](../Part01/09_data/assets/review97.txt)。另从当前文件夹 `Part01/09_data/examples` 输入 `review_data_lab(9)`，切换【09】【10】【15】【18】，先看上次输出是否清空，再单击 **运行本例**。保持【09】两份文件的全部内容和【18】两个窗口的结果可见。

- Windows MATLAB R2026b 的 `readlines` 不接受 `TrailingEmptyLineRule`。若出现无效参数名，检查 `help readlines`。本例只核对非空行，按[改错题 D4](../Part01/09_data/章末_小结与练习/05_改错题解答.md#%284%29_D4%20两批数据的表头)使用 `'EmptyLineRule','skip'`。重跑【10】应见一个表头、三条记录和 `1 1`。在两个批次之间另加空行，确认仍读出四条非空行。禁止空行的任务须单独检查原文。
- [P4](../Part01/09_data/章末_小结与练习/06_编程练习解答.md#%284%29_P4%20两种判据下的首报)的【17】应得 `NaN NaN 1 NaN`。【18】假定设备内部每秒有效，分别代入中间码 4 和 5，首报只能是未报或第 1 秒。检查题面和答案是否都交代这一假定。
- [题目索引](../index/CASES.md#第-9-章末练习)逐题验证两种入口。运行下文回归命令，核对 24 个目标、正文中两份 CSV 和 `pair97.m` 全文、清单行号、回显及图片引用。

### 综合实验复验

使用完整仓库的隔离副本。从 `tools` 目录启动基础 MATLAB R2026b。保留第 9 章的 `examples`，[alarm_helpers.m](../Part01/M_alarm/examples/alarm_helpers.m) 会临时调用其中的清单与图窗工具，退出后恢复搜索路径。导出前确认 `proofM` 和 `result_m` 都是新目录名。

```matlab
here = pwd;
p = fullfile(fileparts(here),'Part01','M_alarm','examples');
addpath(p)
check_alarm_cases
check_alarm_steps
check_alarm_lab('proofM')
plot_alarm_results('result_m')
mark_first
assert(strcmp(pwd,here))
rmpath(p)
check_part1
```

- [文件与边界](../Part01/M_alarm/examples/check_alarm_cases.m)应给出 `ALARM_CASES_OK frames=625 runs=1016`。检查乱序、故障和未收帧的区别。缺口两侧的点不能拼成相邻一对。
- [清单复算](../Part01/M_alarm/examples/check_alarm_steps.m)和[回调复验](../Part01/M_alarm/examples/check_alarm_lab.m)应给出 `ALARM_STEPS_OK sections=20` 和 `ALARM_LAB_OK sections=20`。核对 `proofM` 下 20 幅整窗与[逐段回显](../Part01/M_alarm/assets/alarm_steps.txt)。在空会话的实验 `examples` 中打开 `alarm_lab(3)`，单击 **运行本例** 后用 `whos R t` 确认基础工作区没有这两个变量。仅执行清单【03】的五行后，`t+1` 和 `R(:,1)+1` 应分别得到 `[1;2;3;4]` 和 `[3;1;2]`。另打开 `alarm_lab(7)`，单击 **运行本例**，换到【09】确认旧结果消失，再运行核对实收与假设两组结果。
- [两幅结果图](../Part01/M_alarm/examples/plot_alarm_results.m)导出到 `result_m`。[双图脚本](../Part01/M_alarm/examples/mark_first.m)在屏幕上绘图。对照[运行记录](../Part01/M_alarm/assets/mark_first.txt)，左图只在第 1 秒、2.5 mA 处圈出首报，右图中间断开，无首报圈。
- 从[篇目录](../Part01/大纲.md)和第 9 章 P4 解答进入[实验首页](../Part01/M_首次报警能否确定.md)。从[例题索引](../index/CASES.md#综合实验)逐题验证五道题的题面与解答定位，再由末页进入第 10 章，完成分压计算后进入第二篇。

### 第10章三类输入的复验

第一篇第 10 章的数值与符号清单分路复验。`check_part1` 检查到综合实验 M，以下各节单独运行。

在 Windows 中文 MATLAB R2026b 的隔离副本中，把当前文件夹设为 `Part01/10_functions/examples`。须保留第一篇第 9 章的清单工具，[路径助手](../Part01/10_functions/examples/inputs801_path.m)会暂时载入它们。`proofN` 和 `proofS` 需为尚不存在的目录。不接收输出调用[数值清单检查](../Part01/10_functions/examples/check_values801.m)和[符号清单检查](../Part01/10_functions/examples/check_symbols801.m)，分别复算单节和整份程序。使用[图窗复验入口](../Part01/10_functions/examples/check_inputs801.m)还会比较实测日志与随书日志，验证切换清单、重复执行和旧输出清除。

基础路线用独立会话执行下列命令。

```matlab
before = path;
check_inputs801('numeric','proofN')
assert(strcmp(before,path))
F = compare801();
a = findobj(F,'Tag','curveA');
b = findobj(F,'Tag','curveB');
assert(isequal(a.XData([1 101 201]),[0 1 2]))
assert(isequal(a.YData([1 101 201]),[0 1/3 4/3]))
assert(isequal(b.YData([1 101 201]),[0 2/3 4/3]))
delete(F)
```

应见 `VALUES801_LAB_OK sections=10`。对照[结果图](../Part01/10_functions/assets/compare801.png)，检查两个端点、1 s 处的两个值、箭头和单位。图 N03 前三行分别是三个时刻，三列才是时刻、甲、乙。图 N10 必须区分电压、电阻和功率单位。

具备 Symbolic Math Toolbox 时，另在新会话运行以下命令。

```matlab
before = path;
check_inputs801('symbolic','proofS')
assert(strcmp(before,path))
```

应见 `SYMBOLS801_LAB_OK sections=6`。图 S04 先保留未定的系数，捕获转换错误后只显示标识末段，再给定系数重算。图 S05 的两行分数相同，末两次判断分别为 0 和 1。核对两条路线各自的脚本、图窗、日志，基础检验不调用符号清单。两组导出图都应为 1920 × 1080。桌面操作另从[第一篇第 10 章](../Part01/P10_数值函数与符号计算.md)的两种入口逐项选择，确认左侧文件名与图号一致后单击 **运行本例**。

### 精确量与化简的复验

沿用上一节的隔离副本和示例目录，在装有 Symbolic Math Toolbox 的独立会话中，不接收输出地运行[清单检查](../Part01/10_functions/examples/check_algebra802.m)。下面的[图窗检查](../Part01/10_functions/examples/check_algebra802_lab.m)也会调用清单检查。`proof802` 应为尚不存在的目录。省略该参数可只核验而不导出。

```matlab
before = path;
assert(isempty(assumptions))
check_algebra802_lab('proof802')
assert(isempty(assumptions) && strcmp(before,path))
F = hole802();
left = findobj(F,'Tag','slopeLeft');
right = findobj(F,'Tag','slopeRight');
p = findobj(F,'Tag','checks');
gap = findobj(F,'Tag','hole');
assert(all(left.XData < 1) && all(right.XData > 1))
assert(isequal(p.XData,[0 2]) && isequal(p.YData,[1 3]))
assert(isequal([gap.XData gap.YData],[1 2]))
delete(F)
```

应见 `ALGEBRA802_LAB_OK sections=19` 和 `ALGEBRA802_CASES_OK`。逐段复算和整份运行都须与[日志](../Part01/10_functions/assets/algebra802.txt)一致。跨版本若因打印顺序而失败，先核对多项式乘回差、常数和重数，不能只改预期文本。A01 列的是输入和原分子、原分母。A11 输出第三列才是斜率。核对[两点斜率图](../Part01/10_functions/assets/hole802.png)的空心圆和实心点。A14 负输入分别得到 −2 和 2，末行应为 1。共 19 幅完整教学图窗和一幅结果图，每幅 1920 × 1080。

图窗回调检查和桌面实点分开记录。桌面运行 `algebra802_lab(1)`，选编号、单击 **运行本例**，确认换题时旧回显消失，重复运行结果一致。若符号假设不为空，先核对 `assumptions`，换独立会话再测，不要替读者清除已有条件。

### 变量替换与精度的复验

在带 Symbolic Math Toolbox 的 Windows MATLAB R2026b 独立会话中，使用隔离副本的 `Part01/10_functions/examples`。保留第一篇第 9 章清单工具。运行[单节与整份检查](../Part01/10_functions/examples/check_precision803.m)或以下[图窗检查](../Part01/10_functions/examples/check_precision803_lab.m)。导出目录 `proof803` 需要尚不存在。V11 依赖 R2026a 增加的 `BoostPrecision` 选项。

```matlab
before = path;
initial = digits;
assert(isempty(assumptions))
check_precision803_lab('proof803')
assert(strcmp(path,before) && digits == initial)
assert(isempty(assumptions))
F = pairs803();
p = findobj(F,'Tag','power');
assert(isequal(p.XData,1:3) && isequal(p.YData,[8 6 20]))
assert(strcmp(p.LineStyle,'none'))
delete(F)
```

应见 `PRECISION803_LAB_OK sections=19` 和 `PRECISION803_CASES_OK`。复算 V03 的值序、V04 的中间式和 V07 的帧号重排。另从六种帧序逐一复算三帧，核对列向量和逐项数值。对照[实测日志](../Part01/10_functions/assets/precision803.txt)及[配对结果图](../Part01/10_functions/assets/pairs803.png)，正确第 2 帧为 6 mW，跨帧误配为 12 mW。19 幅教学图窗与结果图均须为 1920 × 1080。V09、V18 最后的 1 只能证明正常返回时恢复。图窗检查还在内存副本的 `try` 中主动抛出测试错误，外层捕获并检查错误标识与原精度。V17 检查清单实际留下的 `D`，必须是取值为 `[1;2;2]` 的 3 × 1 符号列向量。桌面另用 `precision803_lab(7)`，单击 **运行本例**，再切换 V09，检查旧回显清空后重新运行。

**同一行在命令窗口成功、进入函数却失败。** 在 R2026b 的干净会话中，命令窗口执行 `syms u i` 能建立字母。将该句放入单独的函数中调用，会报 `symbolic:sym:SymsCannotOvershadow`。`i` 与内置函数同名，函数工作区里的 `syms` 不能覆盖它。保留数值数组 `I`，将电流符号和对应的替换目标一同改成 `c`。用 [pairs803.m](../Part01/10_functions/examples/pairs803.m) 和上面的图窗入口复验，须得到三帧功率且没有异常。清除工作区数值不能消除内置名称冲突。

### 一元方程的复验

在隔离副本的 `Part01/10_functions/examples` 下使用独立 MATLAB R2026b 会话，保留[共用图窗程序](../Part01/09_data/examples/data_lab.m)。[复验入口](../Part01/10_functions/examples/check_equations804.m)分为[基础清单复算](../Part01/10_functions/examples/check_numeric804.m)和[符号清单复算](../Part01/10_functions/examples/check_symbolic804.m)。第一段只需基础 MATLAB。若要同时导出教学图窗，将尚不存在的文件夹名作为第二个实参传入，例如 `check_equations804('numeric','proofF')`。输出应有 `EQUATIONS804_OK numeric`，共 11 段。另查[交点图](../Part01/10_functions/assets/crossings804.png)的原始数据。

```matlab
before = path;
check_equations804('numeric')
F = crossings804();
p = findobj(F,'Tag','crossings');
q = findobj(F,'Tag','checks');
assert(isequal(p.XData,[1 3]) && isequal(p.YData,[1 1]))
assert(isequal(q.XData,[0 2 4]) && isequal(q.YData-1,[3 -1 3]))
delete(F)
assert(strcmp(path,before))
```

以下 8 段另需 Symbolic Math Toolbox，使用默认 32 位有效数字且无旧假设的会话。应有 `EQUATIONS804_OK symbolic`。S04 分开检查正根、无区间的两个根和负区间的解。S06、S08 复核交付列和已知角。桌面分别打开 `numeric804_lab(5)` 与 `symbolic804_lab(4)`，单击 **运行本例**，对照 [F 日志](../Part01/10_functions/assets/numeric804.txt)和 [S 日志](../Part01/10_functions/assets/symbolic804.txt)。切换编号后旧结果应清空。19 张教学整窗和 1 张交点图均为 1920 × 1080。

```matlab
before = path;
assert(digits==32 && isempty(assumptions))
check_equations804('symbolic')
assert(strcmp(path,before) && digits==32 && isempty(assumptions))
```

**显示合格却漏掉端点。** 本机 F05 的 `roots([1 0 -4])` 返回正根约 2。用 17 位有效数字读得 `2.0000000000000004`，直接比较上界会排除它。另代入端点验算，再判断是否登记。F10 用同一根附近的两项复验，只查升序和残差会误收，检查分支后应拒绝。再换成 `[1+1e-12i;3]`，两项残差都合格，实数检查应让末行两个标志都为 0。不同版本的根序、末位和搜索得到的第一个解可能不同。若原始回显与归档不符，先核对这些差别和完整精度下的原式误差，再判断是否需要重采。

**改动句柄的定义位置。** 把 F07 中定义 `r` 的语句移到循环前。若 `goal` 未定义，创建句柄时未报错，第一次调用才失败，`fzero` 报 `MATLAB:fzero:InvalidFunctionSupplied`。若先置 `goal = 3;`，第二轮调到 0 V 仍会算出 1500 Ω。复验程序在单独的工作区分别试这两条路径，再按原清单在循环内重建句柄。

**复验程序中的变量被覆盖。** 若 F04 运行后访问第 6 段时报下标越界，检查清单数组的名字。第 4 段将右段根写入 `b`，在同一工作区用 `b` 存清单会把结构体数组改写为标量。用独立名称 `blocks` 保存清单，再从入口重跑两路检查。

### 公式转换的复验

使用隔离副本，当前目录为 `Part01/10_functions/examples`，保留第一篇 [data_lab.m](../Part01/09_data/examples/data_lab.m) 及同目录的共用程序。[复验入口](../Part01/10_functions/examples/check_conversion805.m)校对两路的分节、整份清单、回调、日志和关键值。若要导出完整图窗，第二个实参用尚不存在的文件夹名，如 `check_conversion805('numeric','proofF')`。不要在书稿目录里直接生成校样。

先在基础 MATLAB 路径下运行 [F 路的 8 段](../Part01/10_functions/examples/check_manual805.m)，应有 `CONVERSION805_OK numeric`。另核对[配对图](../Part01/10_functions/examples/pairing805.m)。转置后对角线完全相同，故要逐格验算。

```matlab
before = path;
check_conversion805('numeric')
F = pairing805();
d = F.UserData;
ref = [1 5/3 10/3; 15/7 3 30/7; 5/3 5/2 4];
assert(isequal(d.paired,[1;3;4]) && isequal(d.gridV,ref))
delete(F)
assert(strcmp(path,before))
```

[S 路的 12 段](../Part01/10_functions/examples/check_convert805.m)用 R2026b 和 Symbolic Math Toolbox，独立练习会话，无旧假设。S09 每次运行都会在新临时目录写一个 `divider805.m`，将本轮的临时目录隔离。应有 `CONVERSION805_OK symbolic`。另在命令窗口执行[第 5 页](../Part01/10_functions/10.5_公式转数值程序/05_多个输出与函数文件.md)整段 S09，核对 `fp9` 指向的文件。仅复制此文件，另开进程去除符号工具箱路径，确认 `which('syms')`、`which('vpasolve')` 均为空，再按第 5 页第 4 小节核对文件和三项回显。仅这一份文件通过，不能据此判断其他生成文件的依赖。

```matlab
before = path;
startFolder = pwd;
assert(digits==32 && isempty(assumptions))
check_conversion805('symbolic')
assert(strcmp(path,before) && strcmp(pwd,startFolder))
assert(digits==32 && isempty(assumptions))
```

**清单能运行，函数内核对路径时却出错。** R2026b 在安装同名函数的环境中，若 S09 通过 `evalc` 创建变量 `dst`，复验函数在源代码中直接读取 `dst` 时可能调用同名函数并报输入不足。用 `which dst -all` 核对同名项，改成专名 `fp9`，同时核对定义、生成、`which` 和断言处的实际拼写。整条符号路线须重跑到结束。桌面实点分别用 `manual805_lab(3)` 和 `convert805_lab(9)`，单击 **运行本例**，核对所选编号、程序、状态、[F 日志](../Part01/10_functions/assets/manual805.txt)及 [S 日志](../Part01/10_functions/assets/convert805.txt)。双输出句柄只接收一项时的报错与文件单接收成功应分别保留。

### 微积分第 1 章复习的复验

在独立练习会话里进入 `Part02/01_models/examples`，保留 `style901.m` 和第一篇第 9 章的共用清单工具。运行[复习检查程序](../Part02/01_models/examples/check_revision101.m)。第一种调用只做复验，第二种还会写入尚不存在的目录。

```matlab
check_revision101()
check_revision101('proof1review')
```

核对[数值检查](../Part02/01_models/examples/check_review101.m)与[数值实测](../Part02/01_models/assets/review101.txt)、[图形检查](../Part02/01_models/examples/check_graph1rev.m)与[图形实测](../Part02/01_models/assets/graph1rev.txt)。应见 `REVIEW101_LAB_OK sections=20`、`GRAPH1REV_OK sections=5` 和 `REVISION101_OK`。导出时 `numbers` 和 `graphs` 下分别为 20、5 张 1920 × 1080 全图。

- 分别从新会话和整份 `inverse105.m` 运行后的状态执行 N01。目标 4 V 仍能反求 4000 Ω，但超出器件范围。目标 5 V 不存在有限解。N04 核对 `-1 1 1 0 1` 对应同一个输入，按输出行读四种条件。
- 在编辑器单独运行 N13，然后在数值图窗选择【13】并单击 **运行本例**。原折线在两处交于高度 2，改后的第三段应得到 `0 NaN 1 3`。若仍沿用前两段下标，就无法检验水平段。对照 G02 与 G03，查清顶点如何移动。
- N17 的最后一笔只用于检验。核对 G04 中原图和放大图的同一笔读数，再用 N19、N20 和 G05 区分 3 秒到界、3.5 秒首超、12 V 不可达。图窗的回调和导出另验，不能代替原生点击。
- 从题面 E5 进入解答，确认落在复习 7 的第（1）题。由函数索引、题面和解答各走一次，再从复习末页走到章末实验和第 2 章。

**复算函数如何读取 `j`。** 若清单通过 `evalc` 给 `j` 赋值，外层检查函数却只在静态语句中读取它，MATLAB R2026b 可能按虚数单位解析该名字。症状是 N20 回显的两个下标正确，函数内的 `isequal(j,[7 8])` 却失败。先在检查函数里显式声明 `j = [];`，再执行清单并核对下标、时刻与门限。用同一入口重跑，须看到 `REVISION101_OK`。

### 函数极限复验

在独立 MATLAB 会话中将当前文件夹切到 `Part02/02_limits/examples`。运行[本节检查](../Part02/02_limits/examples/check_limits202.m)。只复算用第一行，同时导出全部整图改用第二行，指定的文件夹须尚未存在。

```matlab
check_limits202()
check_limits202('proof202')
```

[数值复验](../Part02/02_limits/examples/check_approach202.m)与[图形复验](../Part02/02_limits/examples/check_graph202.m)分别检查 46 和 29 段，核对[数值日志](../Part02/02_limits/assets/approach202.txt)和[绘图日志](../Part02/02_limits/assets/graph202.txt)。应见 `APPROACH202_LAB_OK sections=46`、`GRAPH202_OK sections=29`、`LIMITS202_OK`。`numbers` 和 `graphs` 下的 PNG 应为 1920 × 1080。依次查标题、输入、回显、单位与行列说明，不能用图幅尺寸代替目检。

- 连跑上一节 N22 和本节 N01，对照前五行。再从独立工作区运行 N01，检查末行 `NaN`。N02～N05 先查点的位置，再沿运算顺序核对舍入，N07 只改显示精度。G01 的三图共用去心数据。G02、G28 放大后检查原点附近是否误连、横轴倍率和空圈说明。
- N08～N10 分开检验切换前后、点值和两列振荡样本。N11～N15 核对无穷方向与实际输入，确认非零分母的溢出、平方下溢和特殊角的有限回显。用同名变量连跑时避免在复验函数内误用同名内置函数。
- 从[题号索引](../index/CASES.md#第二篇-22-函数的极限)逐题核对 L01～L51 的题面、解答与回查。L04～L10 独立读图，先查题面给定的画幅外条件，再查解答的 G07～G13。L34 核对实数定义域及边界。L48 改变横轴尺度复查，L49 逐个核对区间内的极点并验证未跨支连线。

### 极限的严格定义复验

在独立的 MATLAB 练习会话中，将当前文件夹设为 `Part02/02_limits/examples`。第一行只复算。要同时导出完整图窗和函数图，另用第二行，指定一个不存在的目录。

```matlab
check_limits204()
check_limits204('proof204')
```

[总检查](../Part02/02_limits/examples/check_limits204.m)先调用[数值检查](../Part02/02_limits/examples/check_strict204.m)，按段核对数值，再两次触发每个图窗的运行回调，最后调用[绘图检查](../Part02/02_limits/examples/check_graph204.m)。分段与整份的回显应相同，并匹配[数值日志](../Part02/02_limits/assets/strict204.txt)和[绘图日志](../Part02/02_limits/assets/graph204.txt)。依次查看 `STRICT204_OK sections=34`、`STRICT204_LAB_OK sections=34`、`GRAPH204_OK sections=20`、`LIMITS204_OK`。图窗和绘图分别输出到 `numbers`、`graphs`。

- N01～N02 在同样四笔数据末尾加 0.3，核对 0.4 在边界、0.3 在内部。N06 分开看空样本、误收中心和误收端点。N11 先看存入的值。N12 换用 `[-0.375 0 eps(1)/4 -0.125]`，确认负向超界、中心和舍回中心的三点均未入选，末列依次为 `0 0 0 1`。N14 的中心比较为真却不入选。N28 验证错误写法在原表碰巧不报警，再加一个反例。
- D19 取 `tol = 1e-300`、`m = 1e30`，核对商下溢为零。D42 取 `M = 1e-308`，核对 `9./M` 溢出，再分别开四次根相除，与 $10^{77}\sqrt{3}$ 比较。
- 外层复算程序若用 `d` 保存目录，执行 D02 题面脚本时，`d = 0.75` 会把目录改为数值，下一次 `fullfile` 得到错误路径。让检查与练习各用一个工作区，或直接像上面一样传目录字面量。重新执行 D02 原稿后，先检查 `isequal(find(keep),1) && passed`，再运行总检查并复核输出位置。
- 数值图窗回显上限为 7 行，每行 32 个半角字符。N01 先用原始双精度数复验正误差，再缩短 `fprintf` 的显示精度。N11 同时保留中心、左右舍入重合、入选与边界，勿截去结果行。
- 检查 54 幅图均为 1920 × 1080，另在约 960 像素宽度查看。G03、G04、G06、G07、G20 让辅助线在纵轴刻度处断开，核对负号和数字。G14、G15 的图例不能盖住轴名。G18 区分瓦、毫瓦和摄氏度。G19 核对两个方向的正负号，G20 核对圆点和带边的间隙。D01～D04 题图与解答首图应一致。
- 仓库根运行 `.cache/doc_tools/Scripts/python.exe -B -m unittest discover -s tools -p test_lesson_sources.py`。用章页核对 24 页相邻链接、44 题题答与索引、代码行号和公式转义。D02 的题面必须保留待修程序，图题的解法、回显留在解答中。

### 早期求切线的方法复验

在独立会话中将当前文件夹设为 `Part02/02_limits/examples`。直接运行 `check_barrow_topic()` 可核对清单、图线、教学图窗回调和两份日志。若要同时导出图片，选一个还不存在的目录，一次调用如下。

```matlab
check_barrow_topic('barrow_proof')
```

- [总检查](../Part02/02_limits/examples/check_barrow_topic.m)应打印 `BARROW_OK sections=8`、`BARROW_LAB_OK sections=8`、`BARROW_GRAPH_OK sections=3` 和 `BARROW_TOPIC_OK`。可分别用[数值检查](../Part02/02_limits/examples/check_barrow.m)和[绘图检查](../Part02/02_limits/examples/check_barrow_graph.m)定位失败的清单。在 `numbers` 查 8 张整窗，在 `graphs` 查 3 张函数图，均为 1920 × 1080。核对 G01 的两个实心标记、G02 的 N 和 S、G03 黑点旁的两个数。
- N02 先核对水平长度 0.6 和横截距 0.4，再核对截点和切点高度。N03 左移 0.25 时两个降幅不同。N04 同时比较两条过点直线的归一化误差。N05 与 G03 核对正负 40 微米的误差和 4.8 毫伏的限值。T02 原稿在清单 N07 第一笔重现，保留负零。
- R2026b 中用 `evalc` 执行外部绘图清单后，若检查语句出现 `p.XData(j)` 的非法下标错误，注意未在函数源码声明的 `j` 可能被解析为虚数单位。清单和检查端都用 `idx`，重跑分节和整份，分别检查 G01 横坐标为 −2、0、1，G03 为 −40、40。
- 在仓库根运行 `.cache/doc_tools/Scripts/python.exe -B -m unittest discover -s tools -p test_lesson_sources.py`，查清单、源码行号及回显，复核 2.7 末页、专题五页、2.8 正课与章末实验的连接。

### 导数及变化率复验

在独立 MATLAB 会话中将当前文件夹设为 `Part02/02_limits/examples`。只检查可运行 `check_limits207()`。如需导图，改用下列调用，目录须尚未使用。

```matlab
check_limits207('proof207')
```

[总检查](../Part02/02_limits/examples/check_limits207.m)复算[数值清单](../Part02/02_limits/examples/check_rates207.m)、图窗回调和[图线对象](../Part02/02_limits/examples/check_graph207.m)。应见 `RATES207_OK sections=35`、`RATES207_LAB_OK sections=35`、`GRAPH207_OK sections=34`、`LIMITS207_OK`。核对 `numbers` 下 35 幅和 `graphs` 下 34 幅 1920 × 1080 图及两份日志。

- R2026b 中，G01 若直接以 `-0.8:0.01:3.4` 取点，整数位置的图线高度可能在 `%g` 下显示正确，精确相等检查却失败。用 `format long g` 查第 281、381 项，先构造整数下标对应的分子再除以 100。核对两行分别为 `2 5 5 5` 和 `3 10 10 9`。V60 还要检查三条割线的端点。
- N04 和 N09 的每一组分两行读。N09 左右两笔分别为 −0.0625012 和 −0.0624988。两份清单都要核对最后一组实际偏移为零，直接差商留 `NaN`。N10 检查相减误差碰巧为零的行和继续缩小步长的结果。改读数精度或格式串后，重跑回调并逐行查宽度。数值回显最多七行，每行按半角计不超过 32 列。N09 若取四个步长，每组两行，`check_data_lab` 会报回显超过七行。保留左右各一点和重合点，重跑总检查，核对六行回显。
- 在编辑器只运行 N33，随后输入 `fprintf('%.8f %.8f\n',u(end),v(end))`，应见 `0.00254140 0.00253129`。整份运行后 N35 会改写这两个变量。图窗回调在另一工作区执行。
- N13～N16 保留原时刻。等距先核对两种估计都为 −54 mV/s，再删掉一笔，分清 −51.5 与 −48 的来源。G06 核对中心实点高度 160 mV 与跨点线段中点高度 168 mV。量化例分开核对负斜率和下降速率。
- 运行 `python -m unittest discover -s tools -p test_lesson_sources.py`。核对 34 页顺序和每段清单，V01～V60 题答往返，七道读图题单独检查题图和解答中的第一幅图。

### 设计过山车复验

[第二篇第 3 章应用专题](../Part02/P03_求导法则.md#应用专题_设计过山车)紧接 3.1。用独立练习会话，保留教材目录，把当前文件夹设为 `Part02/03_derivatives/examples`。下面三行分别核对数值、图窗与函数图。

```matlab
check_ride()
check_ride_lab()
check_ride_graph()
```

- [数值检查](../Part02/03_derivatives/examples/check_ride.m)对照[十段回显](../Part02/03_derivatives/assets/ride.txt)。检查左右各段的端点值、斜率、二阶导数和独立分数解。对称时十二项均满足。右内接点改成 25 后，核实其余十一行仍成立，右端高度残差为 $-74/65$ m。内点相同、逆序或碰上外端点须拒绝。应见 `RIDE_OK sections=10`。
- [数值图窗检查](../Part02/03_derivatives/examples/check_ride_lab.m)对比随书日志，切换编号并重复执行回调，末行是 `RIDE_LAB_OK sections=10`。传入不存在的目录名可导出十张整窗。实点时另从 `ride_lab(5)` 进入，单击 **运行本例**，检查 `h` 最后一个系数。切到【06】须先清空旧结果，再执行，核对四行末列。到【07】分别查求解内的通过标志和留出的高度。
- [函数图检查](../Part02/03_derivatives/examples/check_ride_graph.m)逐节与整份核对真实坐标和回显，应见 `RIDE_GRAPH_OK sections=3`。与[绘图日志](../Part02/03_derivatives/assets/ride_graph.txt)比较时用 `raw = check_ride_graph();` 取出全文。指定新目录可导出三张图。查 G02 的圆圈和菱形、G03 上图的四个空圈和下图的四个实点。原方案的空圈不能被竖线连起来。每张图均为 1920 × 1080。

### 积与商的求导复验

[第二篇 3.2](../Part02/P03_求导法则.md#3.2_函数积与商的求导法则) 使用基础 MATLAB。在独立练习会话中，将当前文件夹设为 `Part02/03_derivatives/examples`，保留前两章和第一篇的共用绘图、图窗函数。先运行

```matlab
check_product302_lab()
```

检查程序独立复算 N01～54、G01～05、B01～06，再分别整份运行，核对三份随书日志。教学图窗切换后清掉旧回显，每节连续触发两次按钮回调。输出包含 `PRODUCT302_OK sections=54`、`GRAPH302_OK sections=5`、`GRAPH302B_OK sections=6` 和 `PRODUCT302_LAB_OK sections=54`。按钮回调不计作桌面鼠标验收。导图时给三个入口分别指定尚不存在的目录。

```matlab
check_product302_lab(tempname)
check_graph302(tempname)
check_graph302b(tempname)
```

- N01 用 0 和 $2/3$ 不能区分两个公式。追加 1 和 2。N08 检查错配表的第 1 行第 3 列及修正后的尺寸。N09 和 N12 用单输出、双输出分别求导，把积先展开，把商写成一次式加余项，再独立验算。两种写法的浮点求值顺序不同，逐位比较可能失败。这里各测试点离分母零点至少 0.5，检查最大绝对差小于 $10^{-13}$。原式的禁点、数据尺寸与系数顺序仍单独精确检查。
- G01 逐块核对矩形位置与面积。G03 和 G05 检查线数据中的 `NaN`，即使曲线采样没有取到奇点，也要断笔。G04 对照切点左右数值。B05、B06 在题面显示题图，解答中给出制图程序，换读另一段的斜率检验读图条件。
- N35 核对撇号，N43、N44、N49、N51、N54 逐列对照表头、末行和负号。只比较去掉空白后的日志不能检出表头错位。保留完整回显与 1920 × 1080 整窗图比对。对照 K46 中未写入的旧变量和 K66 中的负零、主动跳过项。

### 双曲函数复验

在隔离的 MATLAB R2026b 会话中，将当前文件夹设为 `Part02/03_derivatives/examples`。下列检查分别执行 18、14、8、8 段数值清单，核对整份运行和图窗切换，再运行 6、2、4 段绘图程序并比对日志。

```matlab
for stem = ["hyp311","hyp311a","hyp311b","hyp311c"]
    feval("check_"+stem+"_lab")
end
for stem = ["graph311","graph311a","graph311c"]
    rec = feval("check_"+stem);
    txt = fileread(fullfile("..","assets",stem+".txt"),'Encoding','UTF-8');
    assert(strcmp(strrep(txt,sprintf('\r\n'),newline),rec))
end
disp('HYP311_ALL_OK')
```

应读到四组 `LAB_OK` 和三组绘图检查通过，最后是 `HYP311_ALL_OK`。各检查入口可以单独接收一个尚不存在的导出目录，导出时每组另取目录。逐张核对 60 张 1920 × 1080 完整图窗，重点看下拉标题、图注负号、最后一行和缩至正文宽度时的断口。若导出报标题栏、按钮或内容不完整，保留原图，在新建的临时首选项目录和新输出目录下复跑。分开记录回调、程序导出与原生鼠标操作。

- N01～08 先逐行算半和与半差，在 20 和 800 处分别检查舍入与溢出。把三笔波速筛选结果与未舍入的连续边界回代比较。G01～04 核对零点、渐近线和同一参数对应的两个横坐标。
- N09～16 用非单位内层导数、零端右差商、正负同读数、负输入差商和邻近禁点的不同输入复查。N13 单独检查 `x=-1e10` 时 `x^2+1==x^2` 和 `sqrt(x^2+1)==-x`。G05 检查 1 处的实点，G06 核对第 301、901 项和两处断线。
- N17 原读数第一笔由 1.98 改为 1.97，校正后仍无解。N18 检查 20 处的两种斜率与 800 处的非有限值标志。不要把数值饱和、数学极限与测量分辨率混为一谈。
- A05 单独核第 4 行。A06 将第二组输入改成列，先验三行三列，再验拼接失败。A09 另用一个独立标量比较四位小数和六位有效数字。A14 只对 H34 验负输入。B04 把基点改为 −1，H45 斜率约为 0.02091。C01 把 9 m 改为 7 m，两点都越界。GC01 仍是 9 m 的原例。核对 H01～H67、T1、T2 的题面、答案、回课和题号索引。

### 多项式近似复验

在隔离的 MATLAB R2026b 会话中，把当前文件夹设为 `Part02/03_derivatives/examples`。下面一段先检查 16 份教学清单、整份脚本、日志及图窗选段和重跑，再逐节和整份运行四幅函数图。

```matlab
cwd0 = pwd;
path0 = path;
v0 = get(groot,'DefaultFigureVisible');
fig0 = findall(groot,'Type','figure');
check_approx310_lab()
g = check_approxgraph310();
file = fullfile('..','assets','approxgraph310.txt');
saved = fileread(file,'Encoding','UTF-8');
assert(strcmp(strrep(saved,sprintf('\r\n'),newline),g))
assert(strcmp(cwd0,pwd) && strcmp(path0,path))
assert(isequal(v0,get(groot,'DefaultFigureVisible')))
assert(isequal(fig0,findall(groot,'Type','figure')))
disp('APPROX310_ALL_OK')
```

应读到 `APPROX310_LAB_OK sections=16`、`APPROXGRAPH310_OK sections=4`、`APPROX310_ALL_OK`。需要导出时分别把未使用的新目录名传给两个检查函数。核对 20 张 1920 × 1080 图及正文宽度下的字号。教学图窗回调与桌面鼠标验收分开记录。

- N01～04 用整段导数验系数，比较图 G01 右端三点。用两个未舍入的数值根各向内、外移 $10^{-6}$ rad，检验 G02 菱形所标边界。先确认第一笔是零，再核对第 127、128 笔。控制端点的数学条件不能从浮点残差的符号读出。
- N05～08 同时验局部坐标、原坐标展开式和无符号先减的结果。令中心为 `uint8(6)`，只转换读数 5 仍得到 0。再查混合拼表后第二行第一列为 0，原偏移量仍为 −1。图 G03 核对根式在左端点的原值与右侧三个读数。N09～10 对比升幂、降幂与遗漏零的三份系数，用输入 2 揭开输入 1 处碰巧相等的结果。
- N11～13 在 $x=5$ 读取 G04 视窗外的全部估值。分别检查 21 个样点的列最大值与 9 个样点的首个超限位置。N14～16 变更 99 码和首个命中条件，分别核对电压、样本下标、无命中标记和角度。
- 浏览器预览列宽为 970 像素时，长的前后页链接可能折成两行。若自动点击后标题未变，先看是否点在两行文字之间。单击实际文字，或选中链接按 Enter，随后核对页名及目标题号。另在 Typora 检查公式和跳转。

### 线性近似与微分复验

进入 `Part02/03_derivatives/examples`，在独立的 MATLAB R2026b 会话运行。先检查 70 个数值清单的独立结果、整份执行结果、实测日志和教学图窗切换，再核对 13 幅函数图。数值图窗测试调用按钮回调，桌面点击须单独验收。

```matlab
cwd0 = pwd;
path0 = path;
v0 = get(groot,'DefaultFigureVisible');
check_linear310_lab()
check_bounds310_lab()
check_linear310a_lab()
check_linear310b_lab()
check_linear310c_lab()
g = check_plot310();
ga = check_plot310a();
check_plot310b()
gc = check_plot310c();
logs = {g,ga,gc};
names = {'plot310','plot310a','plot310c'};
for k = 1:3
    file = fullfile('..','assets',[names{k} '.txt']);
    saved = fileread(file,'Encoding','UTF-8');
    assert(strcmp(strrep(saved,sprintf('\r\n'),newline),logs{k}))
end
assert(strcmp(cwd0,pwd) && strcmp(path0,path))
assert(isequal(v0,get(groot,'DefaultFigureVisible')))
assert(isempty(findall(groot,'Type','figure')))
disp('LINEAR310_ALL_OK')
```

要导出新图，分别把未使用的目录名作为唯一参数传给上面九个 `check_` 入口，每个入口用不同的目录。复算[主课和编程题](../Part02/03_derivatives/assets/linear310.txt)、[三个对照实验](../Part02/03_derivatives/assets/bounds310.txt)、[U01～18](../Part02/03_derivatives/assets/linear310a.txt)、[U19～40](../Part02/03_derivatives/assets/linear310b.txt)和[U41～52](../Part02/03_derivatives/assets/linear310c.txt)时，另换以下输入。

1. N05 的两档误差限都分别求左右根。另把限值改为 2，此时左端点已合格，原来的左区间不再异号。先查 $x=-5$ 再判断要调用几次 `fzero`。G03 的横轴偏移量加回 4 才对应打印的输入值。N06 四个整数位置与两处等号分别核对。
2. N09 取负步长，N10 检验舍入使输入重合的情形。将 N14 的误差限改成 0.04 V，比较 0.016 W 的估计和 0.01616 W 的实际正端偏差。N15 验证两根的内侧、外侧及代数解。
3. A03 同时检验 `isreal` 和 `imag`，用 `complex(1,0)` 作对照。A08 保留极点左侧的另一段解，A09 区分基点和函数值为零的位置。A18 另试 400，区分次正规数与舍入成零。
4. [有向线段图](../Part02/03_derivatives/examples/plot310b.m)从同一高度读出实际增量和微分。U24 检查途中是否反向，U25 改为 −0.6，U40 改变比较位置。U50 以非零正弦的绝对值作分母，U51 分开检查全段斜率递减和仅给三个斜率值的情况。

### 相关变化率复验

在独立 MATLAB R2026b 会话中进入 `Part02/03_derivatives/examples`，按下面顺序检查 [3.9 相关变化率](../Part02/P03_求导法则.md#3.9_相关变化率)。分别复算整份与分节程序、实测日志、重复运行按钮回调和示意图对象。

```matlab
cwd0 = pwd;
path0 = path;
v0 = get(groot,'DefaultFigureVisible');
check_rates309_lab()
check_rates309a_lab()
check_rates309b_lab()
check_rates309c_lab()
check_sketch309()
assert(strcmp(cwd0,pwd) && strcmp(path0,path))
assert(isequal(v0,get(groot,'DefaultFigureVisible')))
assert(isempty(findall(groot,'Type','figure')))
disp('RATE309_ALL_OK')
```

五个入口均可传入单独的全新输出目录。依次核对[主课与 T 题 14 段](../Part02/03_derivatives/assets/rates309.txt)、[R01～16](../Part02/03_derivatives/assets/rates309a.txt)、[R17～32](../Part02/03_derivatives/assets/rates309b.txt)、[R33～53](../Part02/03_derivatives/assets/rates309c.txt)和[十幅示意图](../Part02/03_derivatives/examples/sketch309.m)。导出共 77 张 1920 × 1080 整图。按原图及约 970 像素栏宽看读数、箭头和标注。仓库根执行 `python -B -m unittest tools.test_lesson_sources -k related_rates`，检查清单、跳转、原图与读数。

1. N01 的 `area` 与 MATLAB 绘图函数同名。在校验函数中通过 `evalc` 赋值后直接引用，可能仍调用绘图函数并报告输入不足。按 [check_rates309.m](../Part02/03_derivatives/examples/check_rates309.m) 先声明接收变量，再运行首段和整份。检查图窗可见性的返回值若为枚举量，用 `isequal` 比较同类型的前后值，勿直接对两个枚举量做字符串比较。
2. N06 只交换两帧速度，回代仍取原记录。N10 比较两种零距离轨迹。N13 复查第二、三帧的几何标志。N14 在两个根附近分别用高度函数取差商，检查一升一降。
3. R30 把 `h = 1;` 换成 `h = 0.5;`。原来写死在 `fprintf` 中的水深标签不会随计算结果改变。改用变量后复查第三行应为 `h=0.5 m: 0.033333 m/min`，另一分段的读数保持不变。R39 只交换两路阻值变化率，等效阻值仍为 75 Ω，变化率应从 0.475 变到 0.275 Ω/s。

### 手术中控制红细胞流失复验

在干净的 MATLAB R2026b 会话中进入 `Part02/03_derivatives/examples`，复算[第 3 章应用专题](../Part02/P03_求导法则.md#应用专题_手术中控制红细胞流失)。只检验书中的理想混合模型。

```matlab
cwd0 = pwd;
path0 = path;
check_mix308_lab()
assert(strcmp(cwd0,pwd) && strcmp(path0,path))
assert(isempty(findall(groot,'Type','figure')))
disp('MIX_ALL_OK')
```

[图窗检查](../Part02/03_derivatives/examples/check_mix308_lab.m)调用[数值检查](../Part02/03_derivatives/examples/check_mix308.m)和[图形检查](../Part02/03_derivatives/examples/check_mixgraph308.m)，将逐节运行的结果与[数值日志 N01～N13](../Part02/03_derivatives/assets/mix308.txt)、[图形日志 G01～G03](../Part02/03_derivatives/assets/mixgraph308.txt)比对。它还会复查整份程序及教学图窗的重复运行。要重出图，在两个不同的全新目录分别调用 `check_mix308_lab(folderN)` 和 `check_mixgraph308(folderG)`，核对 13 张教学图窗和 3 张曲线图的原图与正文宽度。每张须为 1920 × 1080，保留标题、轴名、刻度、图例或回显底栏。

- N01～N05 和 G01 先核对单位，再检验相同总量、不同逐时流量的两种安排。只看终点发现不了中途的差异。做分批试验时，每批按排出前的比例计算。复验函数中用 `spanH` 表示时长，避免 `evalc` 动态赋值后，后续表达式把 `hours` 解析为同名函数。
- N06～N08 和 G02 用未舍入值回代，分别检验存在正上界、仅零可行、无解。检查同样显示 0.250 的两行，确认一行通过、一行未通过。横轴读混合液体积，纵轴读体积分数。
- N09～N10 和 G03 分开记录预留、余下及流失的成分体积。另用流出速率随时间的曲线独立求积，检查加密后误差是否缩小。
- N11～N13 用染料槽复算 T1～T3。改用毫升后比例应不变。用排出前的两次读数分批累计，核对两种情况下各自的守恒残差。可在仓库根运行 `python -B -m unittest tools.test_lesson_sources -k mix` 对照正文、源码与回显。

### 指数级增长与衰减复验

在独立 MATLAB R2026b 会话中将 **当前文件夹** 设为 `Part02/03_derivatives/examples`。先复算[第二篇 3.8](../Part02/P03_求导法则.md#3.8_指数级增长与衰减)的程序、日志、图形对象与教学图窗。清单中若用 `j` 表示下标，复验函数应显式声明该变量，或使用不与虚数单位冲突的名字。否则 `evalc` 动态写入之后，函数内的 `t(j)` 仍可能把 `j` 当成虚数，报数组索引必须为正整数或逻辑值。

```matlab
cwd0 = pwd;
path0 = path;
check_growth308_lab()
check_growth308a_lab()
check_growth308b_lab()
assert(strcmp(cwd0,pwd) && strcmp(path0,path))
assert(isempty(findall(groot,'Type','figure')))
disp('CALC308_ALL_OK')
```

| 范围 | 教学图窗与回显 | 曲线与回显 |
| --- | --- | --- |
| 主讲与两道编程题 | [N01～14](../Part02/03_derivatives/assets/growth308.txt) | [G01～03](../Part02/03_derivatives/assets/graph308.txt) |
| Z01～13 | [A01～13](../Part02/03_derivatives/assets/growth308a.txt) | [GA01～02](../Part02/03_derivatives/assets/graph308a.txt) |
| Z14～22 | [B01～09](../Part02/03_derivatives/assets/growth308b.txt) | [GB01～02](../Part02/03_derivatives/assets/graph308b.txt) |

1. 在 [半衰期](../Part02/03_derivatives/3.8_指数级增长与衰减/03_放射性衰变与半衰期.md)中，分别查第 12 小时等于 20 mg、第 15 小时才低于门限。A07 两次回代应有 81.6 和 14.4 mg/L。A10 中已知的 0.72 用于定参，核验的是 1/2 和 1/3。用 A12 和 A13 区分下溢、未检出和实际剩余量。
2. 用 [T1、T2](../Part02/03_derivatives/3.8_指数级增长与衰减/06_小结与编程练习.md) 反查偏差分母和三种可达性。预测 180，记录 171，偏差按读数减预测。N14 区分连续的 48.30 分钟和首笔达标的 49 分钟。另试起点以下、恰在起点和整点到达的目标。N14 用 `4+eps(4)` 验证原差值舍入为 16 时仍判第 1 分钟才达标。N01 单独改用列向量核对排表。G01、G02 将网格步长换成 0.7，标记及指定时刻的回显仍须不变。N10 同时查温差和温度比较结果。A08、B02 改变目标后，复核相邻两笔是否随之更新。
3. 另取不同的新目录，分别执行 `folder = tempname` 后的 `check_growth308_lab(folder)` 和 `check_graph308(folder)`。练习用同样方法在编号后加 `a`、`b`。检查 36 张教学图窗和 7 张曲线，尺寸均为 1920×1080。源码不得超过 15 行，每行最多 52 个半角字符。回显上限为 7 行、每行 32 个半角字符。遇到超宽应改写程序再运行，保留字号。底栏要按最终回显核对列序、末行和倒数第二行，G01 图例要避开纵轴。
4. 在仓库根目录运行 `python -X utf8 -B -m unittest tools.test_lesson_sources -k growth`，复查 20 页、22 道题和两道编程题的题答跳转、清单与日志。

### 自然科学和社会科学中的变化率复验

在独立的 MATLAB R2026b 会话中将当前文件夹设为 `Part02/03_derivatives/examples`。按[第二篇 3.7](../Part02/P03_求导法则.md#3.7_自然科学和社会科学中的变化率)的三组清单分别检查数值程序、图窗回调、绘图对象与随书回显。连跑时另查目录、搜索路径和残留图窗。

```matlab
cwd0 = pwd;
path0 = path;
check_rate307_lab()
check_rate307a_lab()
check_rate307b_lab()
assert(strcmp(cwd0,pwd) && strcmp(path0,path))
assert(isempty(findall(groot,'Type','figure')))
disp('CALC307_ALL_OK')
```

| 范围 | 数值与回显 | 图形与回显 |
| --- | --- | --- |
| 主讲与 T1、T2 | [N01～27](../Part02/03_derivatives/assets/rate307.txt) | [G01～09](../Part02/03_derivatives/assets/graph307.txt) |
| V01～22 | [A01～22](../Part02/03_derivatives/assets/rate307a.txt) | [GA01～08](../Part02/03_derivatives/assets/graph307a.txt) |
| V23～43 | [B01～23](../Part02/03_derivatives/assets/rate307b.txt) | [GB01～03](../Part02/03_derivatives/assets/graph307b.txt) |

1. N01 和 N02 同时试同行、同列和一行一列，核对结果形状和区间配对。另验时刻重复。N05 用折返点分段复算 44 米，再用稀疏记录对照 36 米。N08 区别秒末的电流和两端电荷相同时的平均值。
2. N18～20 [按分钟验算](../Part02/03_derivatives/3.7_自然科学和社会科学中的变化率/08_从数据拟合变化率与灵敏度.md)。复算拟合平方和 0.4、三处斜率 3、4、5 和独立温度偏差 −0.15。漏除 `mu(2)` 应与原时间差商不符。V29～30 另查拟合数据、模型范围和舍入。N24 要求同一行两个量都不变。
3. [T1 和 T2](../Part02/03_derivatives/3.7_自然科学和社会科学中的变化率/10_小结与编程练习.md)先按时长加权，再核对两种过程保留的四个端点及两条不同的中间记录。电压逐项验符号，用展开式复算曲线。两节的 V 题号分别按 [2.7](../index/CASES.md#第二篇-27-导数及变化率) 和 [3.7](../index/CASES.md#第二篇-37-自然科学和社会科学中的变化率) 定位。
4. 在 [check_rate307.m](../Part02/03_derivatives/examples/check_rate307.m) 中，若数值清单单跑成功，`evalc` 后直接用 `beta`、`second` 却报函数输入不足，先查调用处的名称解析。复验函数静态可见的代码里缺少这些变量的赋值。先用 `deal([])` 声明本组同名变量，再执行原清单和断言，重跑至 `RATE307_OK sections=27`。仅排版日志不能检查这个故障。
5. 需重导时在隔离会话先用 `folder = tempname` 记住一个新目录，再执行 `check_rate307_lab(folder)`。另取一个新目录执行 `check_graph307(folder)`。练习组在编号后加 `a` 或 `b`。复验 1920 × 1080 整窗和缩至正文宽度的效果。G01、G05、G07、G08 检查纵轴和短刻线，G07 检查实际增量 ΔC，G09 检查右端点 (3,5)。核对 A16 用未舍入值乘 25，B03、B08、B12、B18、B23 的打印列和表头逐列对齐。

### 对数与反三角函数的导数复验

在独立的 MATLAB R2026b 会话中，把当前文件夹设为 `Part02/03_derivatives/examples`。按[第二篇 3.6](../Part02/P03_求导法则.md#3.6_对数函数与反三角函数的导数)的次序运行。检查按节和整份的回显，逐项切换清单并连续调用两次运行按钮，另查图线对象、坐标及图例。各组可单独执行。

```matlab
check_loginv306_lab()
check_loginv306a_lab()
check_loginv306b_lab()
```

| 范围 | 数值与回显 | 图形与回显 |
| --- | --- | --- |
| 主讲与 T1、T2 | [N01～29](../Part02/03_derivatives/assets/loginv306.txt) | [G01～08](../Part02/03_derivatives/assets/graph306.txt) |
| L01～44 | [A01～22](../Part02/03_derivatives/assets/loginv306a.txt) | [GA01～02](../Part02/03_derivatives/assets/graph306a.txt) |
| L45～88 | [B01～30](../Part02/03_derivatives/assets/loginv306b.txt) | [GB01～03](../Part02/03_derivatives/assets/graph306b.txt) |

1. 验[复合对数](../Part02/03_derivatives/3.6_对数函数与反三角函数的导数/02_复合对数与链式法则.md)时，N04 的第二行漏乘内层导数仍能通过，首尾两行可检出。N06 分列根式端点和域外输入。N09 跳过的是输入 0，函数的两个零点在横坐标正负 1 处。N11 的函数值为零时另用展开式求导。
2. [负输入的主值](../Part02/03_derivatives/3.6_对数函数与反三角函数的导数/08_六种反三角函数的主值与导数.md)先对照 N18、G06 与 B24、GB03 在 −2 处的角和斜率，再试正数。G07 分开查 `acot` 的左极限、右极限与字面量 0 的返回值，连续取法的曲线不应跟着断开。N17 用度数差商检查弧度数换为度数的比例。
3. [两道编程练习](../Part02/03_derivatives/3.6_对数函数与反三角函数的导数/09_小结与编程练习.md)按方向和次数复算 T1 的 36 行。两向第 16 行的增量均已改变，第 17 行首次完全丢失。对照 `log1p` 的结果和未格式化的输入。T2 先看中心差商，再用单侧符号、角差和原式共同核对。步长为十的负五次方、指数为 4 时，直接相减丢失了增量。
4. [L61 与 L62](../Part02/03_derivatives/3.6_对数函数与反三角函数的导数/45_解答_L59～L62.md)的 `one` 列分别应为 `0 0 1 1` 和 `0 0 0 1`。在 [L70](../Part02/03_derivatives/3.6_对数函数与反三角函数的导数/47_解答_L69～L74.md#%282%29_L70%20对反正切的结果取对数) 把 `x` 改为负数，旧 `q` 仍在创建时保存的正数附近取样。重建后再比较末行，`old` 与 `new` 应分别为 `4.916516` 和 `-4.916516`。
5. 按 `LOGINV306_LAB_OK`、`LOGINV306A_LAB_OK`、`LOGINV306B_LAB_OK` 核对 29、22、30 段，另按三条 `GRAPH` 检查结果核对 8、2、3 幅。重导某一组可给对应的图窗检查和绘图检查各传一个尚不存在的导出目录。例如 `check_loginv306_lab(tempname)` 与 `check_graph306(tempname)`。逐张检查 1920 × 1080 整窗和缩至正文宽度时的首尾、负号、列标题、箭头与图例。
6. B26、B30 先按原精度核对倒数和求和，再对照舍入后的各列。不要用单独舍入过的数相加要求逐位吻合。检查 L01～88 的题解跳转时同时核对节号，排除误跳到第 2 章的同号题面。

### 隐式曲线族复验

在 MATLAB R2026b 独立会话中，把当前文件夹设为 `Part02/03_derivatives/examples`。运行 [check_family305_lab](../Part02/03_derivatives/examples/check_family305_lab.m)，核对[数值回显](../Part02/03_derivatives/assets/family305.txt)、[图形回显](../Part02/03_derivatives/assets/familygraph305.txt)和按钮回调。应看到 `FAMILY305_OK sections=12`、`FAMILYGRAPH305_OK sections=9` 及 `FAMILY305_LAB_OK sections=12`。版本号属于日志首部。

```matlab
check_family305_lab()
```

需要另存整组图时，用下面的调用替代上面一行。两个目标目录都由检查程序新建。逐张核对 1920 × 1080 全图和缩至正文宽度后的标注。教学图窗右边的回显须与左边正在显示的程序相符。

```matlab
folder = tempname;
check_family305_lab(folder)
check_familygraph305(fullfile(folder,'plots'))
```

1. [叠画与加密](../Part02/03_derivatives/专题_隐式曲线族/01_叠画曲线与局部加密.md)先查 N01 同一列的两行。G01 和 G03 的范围均为 −10 到 4，网格均为 701 × 701。分别核对两条、四条曲线与图例。G02 重算框内的 361 × 801 个网格点，G04 再看右下交点，检查两图都实际重算了残差。把 G01 的 `X.^2` 换成 `X^2` 时，第一格会从 100 变为 21030，尺寸却不变。
2. [公共点](../Part02/03_derivatives/专题_隐式曲线族/02_找全九个公共点.md)按 N02 重新数一遍变号区间，三次分别为 5、7、9 个。N03 在 −1.100、−1.097、−1.090 的符号应为正、负、正。另查九次多项式的次数上限和每个根对应的横坐标。按编号合并 N04、N05 再按纵坐标核对九点。N06 的两行显示相同，原值与舍入值在同一容差下只有前者通过。
3. [参数与分支](../Part02/03_derivatives/专题_隐式曲线族/03_参数怎样改变分支.md)核对 G05 四格的参数次序与 N07 的四行。[交点处的切向](../Part02/03_derivatives/专题_隐式曲线族/04_四条直线与交点处的切向.md)对比 G06 左图在交叉处的斜线与右图两横两竖。N08 在横坐标 2 处跳过除法并保留初值 `NaN`，N09 在横坐标 1 处实际算出 `0/0`。N10 末两行的两个系数都为零，只有倒数第二行的点满足方程。
4. [练习解答](../Part02/03_derivatives/专题_隐式曲线族/06_练习解答.md)核对 G07 的两枚标记与 N11 的 `left`、`right` 列。`test` 列仅第一行通过。G08、G09 都以 0.01 为步长，每轴的点数从 601 增至 1201。对照 N12 在横坐标 6 处的正根，按右端为 4 的方程回代。左图扩大后四角出现外支。

### 隐函数求导法复验

[第二篇 3.5](../Part02/P03_求导法则.md#3.5_隐函数求导法) 使用基础 MATLAB。打开独立练习会话，保留仓库的相对目录。把 **当前文件夹** 设为 `Part02/03_derivatives/examples`，在命令窗口执行下列检查。

```matlab
check_implicit305_lab()
check_implicit305a_lab()
check_implicit305b_lab()
```

| 核对范围 | 数值清单 | 绘图清单 |
| --- | --- | --- |
| 正课与 T1、T2 | [N01～17](../Part02/03_derivatives/examples/implicit305.m) | [G01～07](../Part02/03_derivatives/examples/graph305.m) |
| I01～I36，前后两题共一段数值程序 | [A01～18](../Part02/03_derivatives/examples/implicit305a.m) | [GA01～04](../Part02/03_derivatives/examples/graph305a.m) |
| I37～I67，每题一段 | [B01～31](../Part02/03_derivatives/examples/implicit305b.m) | [GB01～11](../Part02/03_derivatives/examples/graph305b.m) |

各入口核对原清单分节执行、全文件执行、随书日志及图窗选择与运行回调。需要把图版另存到新目录时，用下面的调用代替上面三行。正课几何图由单独入口导出，两组习题的几何图各在 `plots` 子目录。逐一核对 66 张数值整窗和 22 张曲线图的尺寸、可读性、标题及图例。

```matlab
out = tempname;
mkdir(out)
check_implicit305_lab(fullfile(out,'main'))
check_graph305(fullfile(out,'curves'))
check_implicit305a_lab(fullfile(out,'first'))
check_implicit305b_lab(fullfile(out,'last'))
```

1. 核对 N01～06 的两个同横坐标点、竖直切点及不在圆上的点。T1 先验证错配矩阵的非对角元素，再查修正后形状和两笔斜率。只比较对角元素检不出原错。
2. N07～09 的叶形线用 $y=tx$ 代回独立核对。水平点先由代数条件确定，浮点回代允许有舍入偏差。N10～11 选两个点，原点的漏项恰好为零。G03、G04 还须检查图上交叉点、水平点及两条直线的方向。
3. N12～13 取非方网格，复算指定格的坐标，再查切线与法线点积。G06 比较粗网格四个角与格内小圆。GB09 的零层为空则另由配方证明无实点。检查正交性时用同一交点，并试一条竖直切线。
4. N14～15 和 T2 另验同支、混支、过小步长三种情况。GB11 的切点须在线段上。B16 指明零除零来自斜率公式。B30 中 `x = 0` 对应函数值 1，勿写成函数的零点。改清单或图窗说明后要重跑对应入口，核对正文、图、行号和索引。

### 飞行员专题复验

在独立 MATLAB 会话中把 **当前文件夹** 设为 `Part02/03_derivatives/examples`，保留相对目录。[下降路径专题](../Part02/P03_求导法则.md#应用专题_飞行员应该从哪里开始下降)只用基础 MATLAB。运行[复验入口](../Part02/03_derivatives/examples/check_pilot304_lab.m)，检查 11 段数值清单、3 段绘图清单、两份日志与数值图窗回调。

```matlab
check_pilot304_lab()
```

需要另存整图时，用下列代码替代上面的调用。`folder` 指向新目录，`numbers` 和 `graphs` 由各自的导出程序创建。

```matlab
folder = tempname;
mkdir(folder)
check_pilot304_lab(fullfile(folder,'numbers'))
check_pilotgraph304(fullfile(folder,'graphs'))
```

- 对照上册第 209 页四问。先核对两端的高度和水平切线，再查四分之一时刻的剩余距离。G01 从右向左读，G02 从左向右读。中点对称，单查中点发现不了方向写反。
- N03～04 对照匀速、变速和内部采样。T1 用同一位置、同一水平速度和两个水平加速度，竖直加速度应为 0 和 36 km/h²。下降段两端取段内单侧值，另和外接水平段作比较。
- N05～08 保留原印 1385 km/h 的单位疑问。仅在另设上限 1385 km/h² 时复算连续下界。104.78 km 回代仍超限，105 km 通过。由米和秒重算并检查 G01、G02 采用的是哪一个距离。
- N10 按升序打印七档，每档一行，最后一个标记表示是否为首个共同合格档。不要另外挤入两行结论，须在整窗中看清最后一档。G03 的 60 km 处第二组恰好达到上限。只改数值清单的上限为 1199 和 600，分别验证首档变成 65 km 和全部标记清零。
- N11 先照题面运行，确认内部判断为真。用三次式复算峰值 2025 km/h²。去掉轨迹约束后，用另一条五次曲线核对五笔高度相同而全段峰值只有 1743.75 km/h²。

### 链式法则复验

在独立 MATLAB 会话中把 **当前文件夹** 设为 `Part02/03_derivatives/examples`，保留仓库的相对目录。执行[第二篇 3.4](../Part02/P03_求导法则.md#3.4_链式法则) 的四个入口，只需基础 MATLAB。

```matlab
check_chain304_lab()
check_chain304a_lab()
check_chain304b_lab()
check_chain304c_lab()
```

| 入口 | 随书题号 | 教学图窗 | 曲线图 |
| --- | --- | --- | --- |
| [正课](../Part02/03_derivatives/examples/check_chain304_lab.m) | 例 1～10、T1 和 T2 | N01～21 | G01～05 |
| [辨认与求导](../Part02/03_derivatives/examples/check_chain304a_lab.m) | C01～52，偶数题有清单 | A01～26 | 无 |
| [切线、图表和多层求导](../Part02/03_derivatives/examples/check_chain304b_lab.m) | C53～80 | B01～21 | GB01～07 |
| [模型、性质和证明](../Part02/03_derivatives/examples/check_chain304c_lab.m) | C81～102 | D01～22 | GC01～06 |

逐项比对分节与整份运行、图窗选择与运行回调、七份日志和正文。检查 `_OK sections=` 后的段数。要复查图版，可为每个入口传入一个尚不存在的目录，保留各次输出位置。正课的五幅曲线图单独导出，末两组在各自的 `plots` 子目录导出。按钮回调与原生桌面实点分开记录。

```matlab
out = tempname;
check_chain304_lab(fullfile(out,'main'))
check_graph304(fullfile(out,'graphs'))
check_chain304a_lab(fullfile(out,'a'))
check_chain304b_lab(fullfile(out,'b'))
check_chain304c_lab(fullfile(out,'c'))
```

- N01～02、G01 在相同过零点比较 −6 和 −18。N21 先用相位算位移，再用相位对时间的导数辨别方向。中心差商独立调用两次原函数。N03～05 检查每对输入和结果尺寸，N09、N14 核对原式禁点、负被开方数与半整数角标。
- N18 的两次负步长都应保留原差商。N19～20 和 G05 在同一原点检查两条曲线的单侧斜率。N17 与 G04 分开查前四秒的割线和第 4 秒末的切线。D15 用对称点上两个导数都为零的例子核对奇偶性表述。
- B08 验乘积法则的两项。B09 限定水平切线，B17 对照随参数改变的斜率和不变的截距。GB 图分清给定斜率、估读值与角点，GC 图检查空圈、刻度、单位及拟合数据的用途。选参前固定候选和误差准则，留出值只在选择后使用。
- C44 分开核对左右两支的增量和分母。C51 取 `x = 5e-6` 和 `h = 1e-5`，未检查范围时两列同显 `-3.14158`，但左侧根式已越过实数范围。复跑 A26 要在计算差商前停下。还原 `x = 0.1` 后再查两行。GB04 在绘图网格上查六个斜率恰好相等的位置，不能只查水平切点。
- GC02 用绘图网格插值标出门限，先估读，另用 D10 比对方程解和首笔记录。GC05 核对空圈的两个纵坐标。T2 用 $b=2$ 区分瞬时速度 −6 mm/s 和随后一秒净位移约 +5.551 mm。
- 逐一核对 T1、T2 和 C01～C102 的题面、解答与索引，检查源文件行号、回显以及 90 幅数值图窗和 18 幅曲线图的对应关系。逐图核对 1920 × 1080 整窗边缘、图例、坐标和负号。

### 三角函数的导数复验

[第二篇 3.3](../Part02/P03_求导法则.md#3.3_三角函数的导数) 的清单只用基础 MATLAB。保持仓库原来的相对目录，在独立 MATLAB 会话中把 **当前文件夹** 设为 `Part02/03_derivatives/examples`，执行下列三行。每个入口核对自己的数值清单、绘图程序及两份随书日志。

```matlab
check_trig303_lab()
check_trig303a_lab()
check_trig303b_lab()
```

| 入口 | 教学图窗 | 绘图 | 核对范围 |
| --- | --- | --- | --- |
| [正课](../Part02/03_derivatives/examples/check_trig303_lab.m) | N01～18 | G01～06 | 01～07 页，含 T1、T2 |
| [前半练习](../Part02/03_derivatives/examples/check_trig303a_lab.m) | A01～21 | GA01～04 | S01～40 |
| [后半练习](../Part02/03_derivatives/examples/check_trig303b_lab.m) | B01～28 | GB01～07 | S41～68 |

数值和绘图清单分别单节执行和整份执行。观察各组 `_OK sections=` 后的数量与表内是否一致。教学图窗切换编号后应清除上一例的回显，再触发两次按钮回调。回调检查与桌面鼠标实点分别记录。复查原图时给各入口传入尚不存在的目录。最后一行同时在其 `plots` 子目录导出 GB 图。

```matlab
check_trig303_lab(tempname)
check_graph303(tempname)
check_trig303a_lab(tempname)
check_graph303a(tempname)
check_trig303b_lab(tempname)
```

- N01、N04 同行检查角、原值、斜率和差商。不能只拿 90° 核对每度与每弧度的斜率。用 N16 在 0° 和 60° 检查一次换算，再用 N17 的半角式检查换算因子是否平方。零值统计用 12 项，排印只用 5 项。
- N09、B01、B02 读出正方向，用相同位置和相反速度检验。N10 检查第 0、3、4 阶与 MATLAB 下标的对应，A17 区分正割和两倍正割。在 $\pi/3$ 处两项二阶导数分别为 14 和 28。
- G03、G06 比对端点、孔、极点及所有水平切点。GB07 核对 $x=0$ 两侧的线数据及两个空圈。导出的 67 张数值图窗和 17 张图形均为 1920 × 1080，另查负号、图题、坐标轴和图例。N12、N15 分查真实小量、相消和带符号零。N13 用 0.1 区分同极限的两个表达式，再混入 0 确认逐项判定能发现无效的差。S11 的函数值与差商分开查。S49 取 `1e-8`，逐项核对题面原式、先提取公因子和半角式的计算顺序，三列分别约为 `3.31e-8`、`4.44e-8` 和 `4.00e-8`。
- 按题号核对 68 对题答。第 07 页先回答 T2 再回答 T1，按标题核对往返落点，不能只按出现位置配对。

### 幂与指数的复验

在独立的 MATLAB 练习会话中将 **当前文件夹** 设为 `Part02/03_derivatives/examples`。保留原仓库相对路径。第一条命令执行[整节检查](../Part02/03_derivatives/examples/check_derivatives301.m)，第二条还将整窗和函数图导出到此前不存在的目录。

```matlab
check_derivatives301()
check_derivatives301('proof301')
```

1. [数值检查](../Part02/03_derivatives/examples/check_rules301.m)逐段与整份运行，核对 [49 段回显](../Part02/03_derivatives/assets/rules301.txt)。[图窗](../Part02/03_derivatives/examples/rules301_lab.m)每段切换后清空，按钮回调运行两次。N05 在零点分别检查四次方与平方的差商。N11、N40 回代近似根会出现很小的非零数或 `-0.0`。先用因式验证理论根，再核对未舍入残差。N16 的两个近似根须用重因式判定，N17 另验截距。N39 用全部原始记录核对残差方向。
2. [画图检查](../Part02/03_derivatives/examples/check_graph301.m)逐节与整份核对图窗数量、实数坐标、轴名、箭头及[回显](../Part02/03_derivatives/assets/graph301.txt)。旧的居中图例在横轴范围跨零时可能盖住纵轴。检查 G01、G02、G05、G09、G11、G12、G13 的完整导出，平移图例后同时看轴线、顶端刻度和图例下方的曲线。图和数值窗均为 1920 × 1080。最后应显示 `GRAPH301_OK sections=28` 和 `DERIVATIVES301_OK`。

### 第 2 章附加题复验

将独立练习会话的当前文件夹设为 `Part02/02_limits/examples`。只需基础 MATLAB。第一行[复算全部清单和日志](../Part02/02_limits/examples/check_chapter2_extra.m)，第二行另导出 15 幅数值教学图窗与 8 幅数学图。导出目录须尚未使用。

```matlab
check_chapter2_extra()
check_chapter2_extra('proof2extra')
```

- [数值复算](../Part02/02_limits/examples/check_extra2.m)逐段核对[数值清单](../Part02/02_limits/examples/extra2.m)，N02 检查舍入发生在加法时。N07 用负增量和仍小于 1 的正增量分查平移与取整的次序。N12 在放大后的整数误差上检查两个并列档，同时核对它们在数组中的位置。复算函数用 `evalc` 在当前工作区读入清单。若 `k(j)` 提示下标无效，检查 `j` 是否被解释为虚数单位。在复算函数中先声明下标变量，再运行同一清单，须同时取得 127、128。
- [图形复算](../Part02/02_limits/examples/check_graph2ex.m)同时检查[绘图清单](../Part02/02_limits/examples/graph2ex.m)的坐标和回显。作图时，G02、G05 的坐标轴与部分格边重合。R2026b 将 `XColor`、`YColor` 设为 `'none'` 后，轴名对象即便仍有非空文字，导出的轴名也可能消失。沿原位置另画轴名，在两幅导出图同时核对箭头、轴名、虚线、空心点与原点。G03 无须隐藏轴线。G07 对照正根分支和两个极限位置，G08 对照角度与下标。成功末行是 `CHAPTER2_EXTRA_OK`。

### 第 2 章复习复验

在独立的 MATLAB 练习会话中，将当前文件夹设为 `Part02/02_limits/examples`，保留仓库的相对目录。用 [check_chapter2_review](../Part02/02_limits/examples/check_chapter2_review.m) 核对[第 2 章复习](../Part02/P02_极限与导数.md#第2章复习)，只需基础 MATLAB。第一行只核对，第二行另存整窗，导出目录必须尚未使用。

```matlab
check_chapter2_review()
check_chapter2_review('proof2rev')
```

- [数值复算](../Part02/02_limits/examples/check_review2.m)先独跑 33 段再整份运行。总入口还检查每段的实际变量，再用[图窗](../Part02/02_limits/examples/review2_lab.m)切换、重跑和导出。判断读数能否确定速度时，分别查原采样区间和新选的动点。N31 把三个下标换回时刻，单独核对 5、15 ms 两段，等权平均不能代替总变化量除以总时长。N32 要检查中间项为何没有违规。
- [图线复算](../Part02/02_limits/examples/check_graph2rev.m)核对 31 节与整份的实际回显、轴端和线对象，检查导出尺寸。G08、G15、G17、G19、G24、G25、G29 在题面只放图，源码与读数在解答。核对不连接的分支、开闭端点和辅助线是否盖住数据。成功末行是 `CHAPTER2_REVIEW_OK`。
- 图窗右栏每行最多容纳 32 个半角字符。若出现“回显第 1 行超过 32 个显示字符”，先查 `fprintf` 的列宽。N15 真数用 `%7.4g` 显示，N30 六个时刻和对应斜率两行同用 `%5g`，在 30 像素原字号下保留列对齐。改后重新生成实际回显、日志及完整图窗，再执行以上入口。不要截掉末列。

### 导函数复验

在独立练习会话里，将当前文件夹设为 `Part02/02_limits/examples`。入口 [check_limits208](../Part02/02_limits/examples/check_limits208.m) 默认只用基础 MATLAB。第一次调用只核对。需要保存校样时，另选一个从未用过的目录名。

```matlab
check_limits208()
check_limits208('proof208')
```

需要同时复算符号选读时，在有 Symbolic Math Toolbox 且没有旧符号假设的会话中单独执行下面这一行。

```matlab
check_limits208('proof208sym',true)
```

- [数值检查](../Part02/02_limits/examples/check_derivative208.m)和[图线检查](../Part02/02_limits/examples/check_graph208.m)分别对照分节和整份执行。检查图窗切换编号后旧回显清空，同一段重跑两次，核对 29 份数值输出和 59 份图线数据。应见 `DERIVATIVE208_OK sections=29`、`DERIVATIVE208_LAB_OK sections=29`、`GRAPH208_OK sections=59`、`LIMITS208_OK`。符号路线另检查[符号日志](../Part02/02_limits/examples/check_symbol208.m)和[符号图窗](../Part02/02_limits/examples/symbol208_lab.m)，应见 `SYMBOL208_OK sections=1`、`SYMBOL208_LAB_OK sections=1`。
- 用 R2026b 在复算函数中动态执行 N12 和 N26，若打印 6 和 3 却在检查 `j` 时失败，核对该名称是否已被解释为虚数单位。执行前显式声明接收量，再读实际结果。N12 的加加速度是与时间同形的常数行，N26 由第 2、4 秒的加速度差得到第 3 秒的估计 3。重新执行同一入口核对两项。N13、N14 另查 100、200、300 ms 的位置配对及步长平方。
- 整图为 1920 × 1080。以半宽复查 G03 右侧圆点与菱形重合，G06 缩放的横纵比例，G38、G39 在同一组坐标中的差别，G51 三个黑点盖在辅助线上方。图例居中可能挡住穿过原点的竖轴，按图线分布改到空白位置，重验原点、正负刻度和单位。读图题先核对题图不带答案，再核对解答中的完整程序和回显。
- 在仓库根执行 `.cache/doc_tools/Scripts/python.exe -B -m unittest discover -s tools -p test_lesson_sources.py`，检查 55 页顺序、三套脚本的行号与回显、68 题往返、写作专题与章末实验的相邻入口。2.4 的 D02 保留待改程序，2.8 的 D02 只给题图。

### 无穷远处的极限复验

在独立 MATLAB 会话中将当前文件夹设为 `Part02/02_limits/examples`。只复算时执行 `check_limits206()`。复算并导出整窗时，指定一个尚未使用的目录。

```matlab
check_limits206('proof206')
```

[总检查](../Part02/02_limits/examples/check_limits206.m)逐段与整份执行[数值清单](../Part02/02_limits/examples/check_infinity206.m)，核对图窗回调、[绘图对象](../Part02/02_limits/examples/check_graph206.m)和两份日志。应见 `INFINITY206_OK sections=40`、`INFINITY206_LAB_OK sections=40`、`GRAPH206_OK sections=41` 和 `LIMITS206_OK`。核对 `numbers` 下 40 幅、`graphs` 下 41 幅整图均为 1920 × 1080。

- N05 对照 `Inf/Inf` 与先缩放再除。N07 在 `1e10` 处直接相减会丢失差值，在 `1e200` 处还须防平方溢出，在 `-1e10` 处盲目使用共轭式反而会把分母算成零。N11 再换一组取样起点。N15 检查首次入带后是否又越界。
- 在 R2026b 中，若单独运行绘图清单成功，检查函数却报告下标无效，检查动态执行清单后读取 `l.YData(j)` 的位置。函数可能将 `j` 解析为虚数单位。先在同一函数工作区声明清单要写入的 `x`、`y` 和 `j`，再执行清单，核对实际索引与坐标。数值图窗若在 N18 超出七行，将输入缩到七个有代表性的点，同一行并列两种格式的结果，重验全部回调。
- 在正文宽度下沿网格核对外置刻度与负号。G30 的纵轴名须避开两条倒数幂曲线。G39 先核对原电压，再画与 2.7 V 之差，纵轴范围为 −150～150 mV。核对 9、10 ms 的标记分居零线两侧，偏差分别约为 −16.20、53.75 mV。不能把视窗外的曲线当作缺测。
- 运行 `python -m unittest discover -s tools -p test_lesson_sources.py`，复核 36 页的清单行号、前后导航、公式和 W01～W81 的题答及索引落点。

### 连续性复验

在独立会话中将当前文件夹设为 `Part02/02_limits/examples`。单独复算用 `check_limits205()`，需要导图时改为下列调用，目录名须尚未使用。

```matlab
check_limits205('proof205')
```

[总检查](../Part02/02_limits/examples/check_limits205.m)核对[数值清单及回显](../Part02/02_limits/examples/check_continuous205.m)、逐段图窗回调与[绘图对象](../Part02/02_limits/examples/check_graph205.m)。应见 `CONTINUOUS205_OK sections=47`、`CONTINUOUS205_LAB_OK sections=47`、`GRAPH205_OK sections=31`、`LIMITS205_OK`。检查 `numbers` 和 `graphs` 下共 78 张 1920 × 1080 图，并在正文宽度核对标注。

- 先复现 2.4 的 N03，再比对本节 N01 的前三列。N02 将样本数由四改五。N03 两个重复位置都要补，N09 按输入角判禁点。G01 样点与空圈不能同形同色。改刻度时检查 G03～G05、G08、G18～G19 与 G30。添加短线前检查 `hold`，否则 `plot` 会把已有曲线替换掉。
- N16 分清旧中点与新端点，检查每轮更新后的宽度。N17～N19 把求解器状态、原模型残差和位置精度分开。复验 J61、J62 的两条舍入边界，用原式或可靠界判号，不从图上放大的近似值断言精度。
- 运行后才由清单建立的 `flag` 和 `j` 在检查函数里可能被解析为同名配色函数和虚数单位。显式声明数值变量，或在断言中使用已知样本位置，分别复查 N17、J59 和 G31。清单中的 `assert` 检查图形对象和开闭点，正常通过不打印文字。
- [练习索引](../index/CASES.md#第二篇-25-连续性)逐题核对 J01～J76 及回查。J03～J06 题图与解答首图同源，题面不预先显示解题程序。

### 极限运算法则复验

在独立练习会话中切到 `Part02/02_limits/examples`。选择下面一个入口。第一行只复算，第二行还向尚不存在的目录导出整图。

```matlab
check_limits203()
check_limits203('proof203')
```

[总检查](../Part02/02_limits/examples/check_limits203.m)比较逐段和整份回显，并对照[数值日志](../Part02/02_limits/assets/laws203.txt)与[绘图日志](../Part02/02_limits/assets/graph203.txt)。[数值清单检查](../Part02/02_limits/examples/check_laws203.m)和[图形检查](../Part02/02_limits/examples/check_graph203.m)应有 `LAWS203_OK sections=41`、`LAWS203_LAB_OK sections=41`、`GRAPH203_OK sections=18` 及 `LIMITS203_OK`。在 `numbers` 与 `graphs` 中分别核对 41 个教学图窗和 18 幅函数图，逐一检查 1920 × 1080 和缩至正文宽度时的刻度。

- 同一清单在两个独立会话中用 `exportapp` 导出时，教学窗的像素可能有差异。先核对回显和尺寸，再逐张对照送审原图与完整重导图，检查字形、行列对齐及窗口四边。保留通过审阅的版本，复验时另选输出目录。
- N01、N06～N10 同时核对 $x=-2,2$ 的原式限制、延拓值和相消。N15 中显示为 1 的两个数取整后不同，N16 中 `sin(pi)` 和 `sinpi(1)` 的符号不同。N38 每行都减固定的 1.8 伏，换成中心点值后重新比较两侧。N41 比较原式无穷大回显和有理化结果。
- 图形改版先查 G01、G03、G05、G12～G14 的负号，G06、G10、G11 将横刻度文字移到图底。G09 放大横坐标让两点分居纵轴两侧，G18 对照两轴单位长度与交点。自动检查坐标和文件尺寸不能发现刻度被线遮住，复查重导图片。K02、K68 须核对题面与解答的同一张图。
- 在仓库根执行 `.cache/doc_tools/Scripts/python.exe -B -m unittest discover -s tools -p test_lesson_sources.py`。核对清单编号及行号、68 题的往返链接和题目索引。多层文本转换会将 `\to` 的开头误作制表符。用原始字符串保留反斜杠，重查控制字符、数学分隔符与命令名称，再核对分段行尾和渲染。

### 切线与速度复验

在独立 MATLAB 会话中将当前文件夹切到 `Part02/02_limits/examples`。运行[总检查](../Part02/02_limits/examples/check_secants201.m)。只核对时用第一行。要同时导出整窗图时，改用第二行，目录名须尚未使用。

```matlab
check_secants201()
check_secants201('proof201')
```

[数值检查](../Part02/02_limits/examples/check_tangent201.m)复算 22 段并对照[数值日志](../Part02/02_limits/assets/tangent201.txt)。[图形检查](../Part02/02_limits/examples/check_graph201.m)核对 8 幅图的对象和[绘图日志](../Part02/02_limits/assets/graph201.txt)。应见 `TANGENT201_LAB_OK sections=22`、`GRAPH201_OK sections=8` 和 `SECANTS201_OK`。导出目录下的 `numbers` 和 `graphs` 各自从 01 编号，逐图核对 1920 × 1080、字号、符号及标注位置。

- 从[第 2 章导读](../Part02/P02_极限与导数.md)算得六秒的平均变化率，再按 N01、N05、N06 找到每个商的起止时刻。换成单独执行 N06，核对第 3 秒末附近的斜率。N07 分开看纵差消失与两点重合。N08 先跨过尖角取点，再分别固定尖角从两侧逼近。
- N09 和 N10 比较删去一笔前后的结果。剩余电荷的变化率取负后才是向外电流。用 1.9 mA 与约 1.7333 mA 检查两种估计各用了多长的区间。G03 核对辅助点与原数据的区别。
- 从[题号索引](../index/CASES.md#第二篇-21-切线问题与速度问题)逐题往返。T1 排在小结之后，解答从第一项起。T9 比较 N21 与 N22，换取样点再看 G08 的两个横轴范围。把同样的步骤用在另一个周期上，检查几个近零的商能否代表所在邻域。

### 解题的基本原则复验

用独立 MATLAB 会话，把当前文件夹切到 `Part02/01_models/examples`。保留 `style901.m` 和第一篇第 9 章共用的清单工具。运行[专题检查](../Part02/01_models/examples/check_strategy107.m)，仅核对用第一行，同时导出用第二行。目录名须尚未使用。

```matlab
check_strategy107()
check_strategy107('proofStrategy')
```

[数值检查](../Part02/01_models/examples/check_solve107.m)复算 20 段，核对[数值日志](../Part02/01_models/assets/solve107.txt)和图窗回调。[图形检查](../Part02/01_models/examples/check_graph107.m)复核六幅图的对象与[绘图日志](../Part02/01_models/assets/graph107.txt)。应见 `SOLVE107_LAB_OK sections=20`、`GRAPH107_OK sections=6` 和 `STRATEGY107_OK`。导出时核对 `numbers` 和 `graphs` 下 26 幅整窗的 1920 × 1080 尺寸、文字、边缘、图例与点线位置。

- 先跑[复习末题](../Part02/01_models/复习_函数与模型/07_建模与反求解答.md)，再跑[专题 N01](../Part02/01_models/专题_解题的基本原则/01_从问题到计划.md)，与独跑的第七、第八笔核对。N03 核对两端异号、区间宽和 `fzero` 结果。另改门限让首轮命中，不能把浮点差为零当作误差证明。
- N07 把中段改成含右端，检查重合的掩码。G03 区分函数的交点与解集空心端点。G04 单独标记原点，不能把零添进初始阻值数组。N10 核对两轮中先后被排除的输入。
- N11 先测只有一组可行，再把对角线改成 `[13 15 17]`。若将四个向量分别传给 `fprintf`，按列读数会把两块板的边长排在同一行。将四个量纵向拼成一张表，每列一块板，逐行核对回显中的周长、对角线和边长乘积。N20 另算到第十次，核对初值已越限、始终未越限和窗口外首次越限。
- 从[题号索引](../index/CASES.md#第二篇-解题的基本原则)查 A1～C3，逐题往返。B1 在题面是第四项，在对应解答是第一项。再从 C3 进入第 2 章导读，另走选读实验并返回。

### 反函数与对数函数的复验

在独立练习副本中将当前文件夹设为 `Part02/01_models/examples`。保留第一篇第 9 章的清单工具和 `style901.m`。用基础 MATLAB 运行[第二篇 1.5 的检查程序](../Part02/01_models/examples/check_inversion105.m)。第一行只复验。需要导出时运行第二行，参数应指向尚不存在的目录。

```matlab
check_inversion105()
check_inversion105('proof105')
```

分别用[数值检查程序](../Part02/01_models/examples/check_inverse105.m)对照[数值日志](../Part02/01_models/assets/inverse105.txt)，用[图线检查程序](../Part02/01_models/examples/check_graph105.m)对照[绘图日志](../Part02/01_models/assets/graph105.txt)，应见 `INVERSE105_LAB_OK sections=36`、`GRAPH105_OK sections=8` 和 `INVERSION105_OK`。导出目录的 `numbers` 和 `graphs` 应分别有 36、8 张 1920 × 1080 的 PNG。单独核对原生实点，区分图窗回调、图像导出与手动操作。

**原生窗口的复核。** Windows 能列出 Typora 或 MATLAB 窗口，但请求切到前台时若返回 `failed to activate captured window`，重新取得目标窗口再试。仍失败时，记录该入口未验，单独完成浏览器跳转和图窗复算。这个提示只说明未取得可操作的前台窗口，不能据此推断锁屏或软件故障。能操作时，在 Typora 从 P3 题面进入解答再返回，核实两处标题都是“充电达到九成”。在 MATLAB 运行 `inverse105_lab(13)`，单击 **运行本例**，检查末行虚部为 6.28319。切到【16】重跑，零输入的最后两列应为 1 和 0。

- 从 [1.4 的数值清单](../Part02/01_models/examples/exponent104.m)整份运行后的状态和新会话分别执行 [N01](../Part02/01_models/examples/inverse105.m)。【01】应自行重建表，复查第四行。再看【02】，三行只对应两个不同时刻。只取首项会漏解。平方两支分别查两次复合，不能只看平方还原。
- 【08】同一负数单输出有虚部，双输出得到有符号的二进制分数和指数。另试 `2^1023`，先求 `2^1024` 会溢出。【13】在负一处漏写 `abs`，实部仍是零，虚部为两倍圆周率。【16】递减对数要加入零，只验正数检不出漏限正域。
- 【17】和【18】先扣稳态值，核对单位、连续到达时刻以及每半秒一次的样号。第 5 笔等于 4 V，第 6 笔才低于 4 V。另查【33】的上升过程，九成目标落在两笔之间。
- 【23】用相反方向和原点检查两个分量。【24】在 R2026b 对照正零与负零的 `acotd`。【25】按原书限定的角度区间重选分支，每个结果同时验范围和回代差。另查【34】一周内的两个角和【35】与题设区间相符的余切反查结果。

### 指数函数的复验

在独立练习副本中将当前文件夹设为 `Part02/01_models/examples`。保留第一篇第 9 章的清单工具和 `style901.m`。用基础 MATLAB 运行[第二篇 1.4 的检查程序](../Part02/01_models/examples/check_exponential104.m)。第一行只复验。需要导出时运行第二行，参数应指向尚不存在的目录。

```matlab
check_exponential104()
check_exponential104('proof104')
```

分别用[数值检查程序](../Part02/01_models/examples/check_exponent104.m)对照[数值日志](../Part02/01_models/assets/exponent104.txt)，用[图线检查程序](../Part02/01_models/examples/check_graph104.m)对照[绘图日志](../Part02/01_models/assets/graph104.txt)，应见 `EXPONENT104_LAB_OK sections=30`、`GRAPH104_OK sections=8` 和 `EXPONENTIAL104_OK`。导出目录的 `numbers` 和 `graphs` 应分别有 30、8 张 1920 × 1080 的 PNG。单独核对原生实点，区分图窗回调、图像导出与手动操作。

- 从 [1.3 的数值清单](../Part02/01_models/examples/transform103.m) 整份运行后再执行 [1.4 的 N01](../Part02/01_models/1.4_指数函数/01_底数与指数.md)。与独立执行比较，前两项相等，后两项的指数函数值应为 1、0.5。N03 比较复数主值和实根。N05 在换底数后检查上下界是否反向。N08 同时核对渐近线的方向和位置。
- N11 比较从 0 数批次和从 1 编样号，用 0.3 秒与 300 毫秒检查向下取整的边界。N28 同一组半秒端点需分别按连续单指数和整批更新计算。首笔编号为 1，首次严格低于 1.5 V 的样号应分别是 6 和 7。
- N13、N14 和 N29 用每个候选底数构成的单列做左除，复验系数和原量的偏差平方和。G05 区分检验点与外推点，G06 区分零时预测与首笔。N15 末行另测稳态 2 V。N21 用一个半衰期复算临界点，比较先取每毫秒比例与直接用时长之比。双精度中前者在该机略小于 0.5，不能把这点舍入当作真实的提前超限。
- 在 R2026b 中，若 N10 运行正常而 `checkNumbers` 在 `step(n>=4)` 报错，先检查是否把 `step` 解析成同名工具箱函数。`evalc` 动态写入前先在检查函数中显式声明 `step` 和 `batch`，再执行清单，核对相邻整数的增长倍数。复跑上面的整节检查，确认数值断言和图窗都通过。

### 变换与复合的复验

在独立练习副本中将当前文件夹设为 `Part02/01_models/examples`。保留第一篇第 9 章的清单工具和 `style901.m`。用基础 MATLAB 运行[第二篇 1.3 的检查程序](../Part02/01_models/examples/check_transformations103.m)。第一行只复验。需要导出时运行第二行，参数应指向尚不存在的目录。

```matlab
check_transformations103()
check_transformations103('proof103')
```

分别用[数值检查程序](../Part02/01_models/examples/check_transform103.m)对照[数值日志](../Part02/01_models/assets/transform103.txt)，用[图线检查程序](../Part02/01_models/examples/check_graph103.m)对照[绘图日志](../Part02/01_models/assets/graph103.txt)，应见 `TRANSFORM103_LAB_OK sections=28`、`GRAPH103_OK sections=8` 和 `TRANSFORMATIONS103_OK`。导出目录的 `numbers` 和 `graphs` 应分别有 28、8 张 1920 × 1080 的 PNG。单独核对原生实点，区分图窗回调、图像导出与手动操作。

- 从 1.2 的数值清单整份运行后进入 [N01](../Part02/01_models/1.3_从基本函数衍生新的函数/01_平移与时间起点.md)，与独立执行比较。N02 和 G01 都应标清每条线从哪里计时。查 0、0.25、0.50 秒，不能只看后两条线高度相同的时刻。
- N13 在输入 1 时函数调用和索引结果相同，再查 2 和 3。N15 区分第一层拒绝和第二层拒绝。N16 负输入会经过复数，核对原允许范围。N25 比较两条折线的两次取值，先后交换时不仅查终值，还要核对中间值。
- R2026b 中若 N18 分节回显和整份运行都正确，`checkNumbers` 的电流断言却失败，先在检查函数中核对 `evalc` 所在工作区。仅在执行文本中赋值的 `i` 可能在外面的表达式里被解析成虚数单位。在 `evalc(blocks(18).code)` 前显式声明 `i = [];`，再让清单写入电流。复跑两种入口，确认读到 `[0 1 2 3]` A，最后一项不应给出温升预测。
- 图窗诊断写清列号、时间参照和单位。核对实际送到审稿页的清单号和首末读数，附件数相同仍可能重复。重排时把图内编号、程序分节、日志、正文引用和检查一起复核。

### 数学模型与基本函数的复验

[第二篇 1.2](../Part02/P01_函数与模型.md#1.2_数学模型：基本函数导引)在独立练习副本的 `Part02/01_models/examples` 中执行。只需基础 MATLAB，保留第一篇第 9 章的清单显示工具。用[统一入口](../Part02/01_models/examples/check_modeling102.m)核对[数值清单](../Part02/01_models/examples/check_models102.m)、[绘图清单](../Part02/01_models/examples/check_chart102.m)、对象与已发布的两份日志。

```matlab
check_modeling102()
check_modeling102('proof102')
```

无参仅复验。第二行要求新目录，`models` 应有 24 张教学图窗，`chart` 应有 9 张函数图，均为 1920 × 1080。应见 `MODELS102_LAB_OK sections=24`、`CHART102_OK sections=9` 和 `MODELING102_OK`。标题栏、按钮和清单区域按[分数缩放](#清单图窗的分数缩放)检查，程序回调与原生实点分开记。

- 按 `models102_lab(3)` 的顺序读回斜率、截距和残差。第 4 段分开检查阈值两侧，不能用连续边界代替第一项。R2026b 中若 `checkNumbers` 调用同名函数 `edge` 而报缺少输入，先确认分节清单能给出正确边界，再核对检查函数中通过 `evalc` 建立的变量。读取前显式声明 `edge`，与清单在同一工作区赋值，按上面两种方式各复跑一次。
- 第 6 段将候选根代回原系数。第 9、10、24 段查留出输入未用于估计系数。第 23 段要同时看 3 行 3 列和 3 行 1 列的结果，不能只核对平方和。
- 在第 6 幅函数图上对照菱形与模型值，不能据像素重合断言两数相等。第 5、8 幅检查断点两侧有数据且没有跨越禁点的连线。第 9 幅只有正输入能交给实对数。

### 四种表示的复验

[第二篇 1.1 正课](../Part02/P01_函数与模型.md#1.1_表示函数的四种方法)和第 1 章章末实验各有自己的清单编号。在独立练习副本的 `Part02/01_models/examples` 运行[正课复验程序](../Part02/01_models/examples/check_representation101.m)，保留仓库中第一篇的清单工具和本目录的 `style901.m`。只需基础 MATLAB。无参时只检查，给出尚不存在的目录才另存图窗。

```matlab
check_representation101()
check_representation101('proof101')
```

应看到 `REPRESENTATION101_OK`。[数值复算](../Part02/01_models/examples/check_forms101.m)和[绘图复算](../Part02/01_models/examples/check_view101.m)分别执行清单并核对回显。正课入口同时检查两份发布日志。检查 `proof101/forms` 中 18 个教学图窗和 `proof101/view` 中 6 张图，逐张核对 1920 × 1080、按钮与回显、空实点和标注。把图缩至半宽后再检查可读性。若要试错，在临时副本中分别改动一份日志的一处数字，两次都应报错。不得覆盖已有目录。

另用 `forms101_lab(15)` 核对选单切换会清空旧结果，单击 **运行本例** 后输入 0 只命中右段。切到【17】检查从 0 到 3 和从 2 到 3 的增量。对照 G01 的孤立点与 G02 的采样点、折线和模型，核实 G05 整数处只有一个实心点。程序调用控件回调、实际鼠标操作与 Typora 链接实点分别记录。

### 函数与定义域的复验

[第二篇第 1 章](../Part02/P01_函数与模型.md)使用 `Part02/01_models`，导航脚本按篇和章一起识别，第一篇 P09 仍指向表与文件处理。在隔离副本的 `Part02/01_models/examples` 打开基础 MATLAB R2026b 独立练习会话，不与其他绘图任务共用。保留 [domain901_path.m](../Part02/01_models/examples/domain901_path.m) 指向的第一篇第 9 章清单工具。[总入口](../Part02/01_models/examples/check_domain901.m)分别调用[数值清单复算](../Part02/01_models/examples/check_values901.m)和[绘图清单复算](../Part02/01_models/examples/check_curves901.m)，分节、整份运行并核对已发布的日志。绘图复算结束会清理复算期间新建的图窗。

```matlab
before = path;
here = pwd;
opened = findall(groot,'Type','figure');
check_domain901('proof901')
assert(strcmp(path,before) && strcmp(pwd,here))
assert(numel(opened)==numel(findall(groot,'Type','figure')))
assert(all(isgraphics(opened,'figure')))
```

`proof901` 必须是新目录。应显示 `VALUES901_LAB_OK sections=17`、`CURVES901_OK sections=7` 和 `DOMAIN901_OK`。不导出时用 `check_domain901()`。检查 `values` 和 `curves` 内 17 幅教学图窗和 7 幅实际函数图，均为 1920 × 1080。另在桌面用 `values901_lab(3)` 切换【03】与【07】，单击 **运行本例**，核对选择、状态与[回显](../Part02/01_models/assets/values901.txt)。在编辑器运行 [curves901.m](../Part02/01_models/examples/curves901.m) 的【03】，对照[图 G03](../Part02/01_models/assets/curves901_03.png)和[日志](../Part02/01_models/assets/curves901.txt)。

- 图 G01 分开核对 `h.XRange`、`xlim(ax)` 和 `V(4000)`。图 G02 的密度参数不等于指定采样点数，不能跨版本断言 `numel(h.XData)`。图 G05 横纵每单位等长。图 G06 在 2 V 处的辅助线由反求时刻定位。
- 若图例压住纵轴名，检查实际导出图，改变图例位置再按正文宽度复看。若排除点的白色填充遮住了删点后跨越缺口的线，应使用透明标记并注明标的是原式。创建标记句末漏写分号时，R2026b 在 `evalc` 回显中可能夹带对象属性和帮助链接。补分号后重跑绘图清单，检查正文行号、回显和图号同步。保留没有绘图辅助线的原始数值证据。

### 极限、连续性与离散变化率的复验

在隔离副本的 `Part02/02_limits/examples` 操作。保留[第 1 章绘图样式](../Part02/01_models/examples/style901.m)及[本章的调用入口](../Part02/02_limits/examples/style902.m)。两章分别运行后核对 MATLAB 搜索路径已恢复。用函数批量执行清单时，`jump` 在安装了 Financial Toolbox 的 R2026b 中也可能解析为同名构造函数。若原本能运行的阶跃函数句柄在 `evalc` 后读出错，先用 `which jump` 核对。此处使用 `stepAt0`，同时复查【10】的两侧值和点值。在批量检查的函数工作区先声明 `same` 等动态写入的名称，避免把【13】的逻辑数组解释为同名函数调用。保留 `Part01/09_data/examples`、[图窗路径设置](../Part02/01_models/examples/domain901_path.m)和[绘图样式](../Part02/01_models/examples/style901.m)。每次选用不存在的输出目录。省略第二个参数时只复算，不导出。

基础 MATLAB 会话先执行下句。可在去掉符号工具箱路径的测试会话中确认 `which('syms')` 为空再试。

```matlab
check_change902('numeric','base902')
```

[复验入口](../Part02/02_limits/examples/check_change902.m)核对[数值清单](../Part02/02_limits/examples/check_rates902.m)和[绘图对象](../Part02/02_limits/examples/check_plots902.m)的分段、整份与日志，另从图窗切换和重复执行。应看到 `RATES902_LAB_OK sections=20`、`PLOTS902_OK sections=4` 和 `CHANGE902_OK numeric`。检查 `base902/rates` 与 `base902/plots`。所有整窗及函数图均为 1920 × 1080。G03 的空心圆遮盖辅助直线上的点，实际改写的值另在回显中检查。

另开有 Symbolic Math Toolbox 且没有旧假设的会话，再执行下句。

```matlab
check_change902('symbolic','smart902')
```

独立核对[符号清单](../Part02/02_limits/examples/check_limits902.m)的左右极限、变量、原分母和点值。预期 `LIMITS902_LAB_OK sections=5` 与 `CHANGE902_OK symbolic`，另查 `smart902/limits`。运行前后比较 `digits`、`assumptions`、工作目录、搜索路径及现有图窗。

原生桌面另试 `rates902_lab(5)`。先按 **运行本例**，末四行依次为 `0×2`、`1×0`、`0×1` 和 `0×2`。对照单个时刻的默认差分 `0×0`，确认直接相除会报 `MATLAB:sizeDimensionsMustMatch`。切到【07】检查旧结果消失，运行后末行 0 表示时间序列检查失败。切到【13】检查时刻重合一行。符号会话另试 `limits902_lab(3)`，核对两行中趋近的是自变量。程序回调通过不能替代以上实点。

### 章节目录与标题

“查看解答”误指同号题面时，链接检查仍可能通过。对照题面、解答的完整标题调整目标，运行 [test_lesson_sources.py](test_lesson_sources.py) 中的 `test_labeled_answer_links`，再从题面进入解答并返回。落点应为同号的两处不同标题。

从仓库根目录执行。首条命令只列出需要同步的文档，存在差异时以非零状态退出。修改标题后先查看这份清单，确认范围再执行第二条。第三条命令也会检查章目录能否直达每页课文。

```powershell
$python = '.\.cache\doc_tools\Scripts\python.exe'
& $python -B tools/chapter_navigation.py --check
& $python -B tools/chapter_navigation.py --write
& $python -B tools/check_repository.py
git diff --check
```

第一篇的[大纲](../Part01/大纲.md)和 `PXX_中文题名.md` 位于同一层。章文件承载正文和章目录。短章在一页内读完，长章把独立课文分到对应节的子目录。每个章号只能有一个配套资料目录。迁移时逐个核对大纲、读者进度、相对链接和程序拼接的路径。复用的实验见[实验目录](../review/first_edition/README.md)。新增正文章时，在[目录脚本](chapter_navigation.py)的 `BOOK_FOLDERS` 中按篇目录路径登记配套资料目录。三篇分别使用 `Part01/大纲.md`、`Part02/大纲.md`、`Part03/大纲.md` 作为登记键。第一篇第 10 章用 10.1～10.5，微积分与线性代数各自从 1.1 开始。检查跨篇同号章、章末实验与正课的边界、相邻章的往返和返回各自大纲的链接。检查器会报告篇根散稿、章号与题名不符、同号错链和遗漏的入口。

**章目录有 1.1，文件夹却从 1.2 开始。** 第一节曾夹在章文件里，单查链接不会报错。运行 `python -B tools/check_repository.py`，若提示“缺少 1.1 分节目录”，把第一节课文移到对应的 `1.1_命令窗口和历史记录`，章文件改为直达各课。同步图和日志的相对路径、前后课与索引，保留后续节号。按上面的命令复查，确认目录待更新和仓库问题均为 0。检查按课文所在目录计数，同一节的多页合计一节，不计章末和配套资源。

**链接都能打开，第一课却接不上。** 由第 0 章最后一问进入[第 1 章](../Part01/P01_使用MATLAB桌面.md)，再打开[找回温差公式](../Part01/01_desktop/1.1_命令窗口和历史记录/01_找回温差公式.md)。若读者只学到了温差，却直接跳到加法，说明校对时没有沿着同一个例子验收。按第 0 章原顺序、跳过选读、做完换值练习和新会话四种起点分别复算。逐行与整段执行三行初值，在工作区确认 80、20、60，另把 `temp` 改为 50。只选中减法时 `delta` 仍是 60，按 Enter 后才为 30。若连初值一起重放，`temp` 会退回 80。[桌面实录](../Part01/01_desktop/assets/temperature_history.txt)只含已提交的命令及回显。选中时的状态看[图 1.1-1](../Part01/01_desktop/assets/recall_block.png)，提交后看[图 1.1-2](../Part01/01_desktop/assets/recall_after.png)。用上面的三条命令复查目录和链接，再实点双向导航。静态检查无法证明取值和叙述一致。

[目录脚本](chapter_navigation.py)按实际标题层次维护篇内各章的 Markdown，保留题号、手写的章内导读和既有跨页节号。新增课文时，先按教学次序加入章目录，并接好前后页。已有“本章目录”二级标题的章沿用手写目录。其余章首页按节、课文按小标题生成列表。只有一个目标时不另增列表。自动列表从独立的粗体“本章目录”或“本页目录”开始，到链接列表后的空行为止。

在 `4.1.1` 这一页新增 `## 怎样确定分数线的范围`，运行后可得到 `## (2)\_怎样确定分数线的范围`。生成的链接使用显示标题，空格、右括号和竖线在目标中编码。Typora 中按住 Ctrl 单击，或右击选择“打开链接”。用[分式](../Part01/04_math/4.1_公式转写/01_乘积与分式.md)、[逻辑式](../Part01/03_logic/3.6_if语句/04_条件取值与求值语境.md)和[章末题面](../Part01/04_math/章末_小结与练习/02_复习与改错.md)分别检查目录、运算符和题答往返。

旧链接若只按短标题生成，大小写、全角空格和标点可能令目标不同。单个标题改名时保留旧目录供脚本比对。多个标题同时改名、同名或文件移动时，核对报错行及目标全文，手动明确有歧义的入链后再运行。已显示“待更新 0”且仓库问题为 0 时，无需再次写入。

### 中文实测日志

**表格多出操作链接。** Windows 中文 MATLAB R2026b 的 `evalc` 有时会把表格后的“使用 Copilot 获取洞察”一起返回。用 `txt = evalc('T=table([1;2],[3;4])'); disp(txt)` 核对原始文本。若链接目标含 `edMsgPublish`，先在[第一篇复验程序](check_part1.m)中只去掉这一整行操作链接，再清理类型名的帮助标记。不要按关键词删除普通数据。重跑 `check_part1('write-logs')`，逐行比较[表格日志](../review/first_edition/data/assets/run_log.txt)，表头、单元格与诊断应保持原样，日志中没有按钮行。

Windows 中文 MATLAB R2026b 批处理的数值和英文标记正常，但通过 PowerShell 捕获的中文可能出现乱码。先对照命令行窗口和 UTF-8 文件中的同一段输出，区分控制台解码与脚本本身的问题。试算时在隔离目录内用 `evalc` 收集固定清单的回显，再按 [write_log](check_part1.m) 的写法用 `fopen` 指定 `UTF-8`，通过 `fprintf` 写入并关闭文件。不要从乱码文本反推原字。

复验时在临时副本中运行上面的 `check_part1('write-logs')`，再用 PowerShell 的 `Get-Content -Encoding utf8` 读取 [formula_log.txt](../Part01/04_math/assets/formula_log.txt)。检查首行“4.1　公式转写”、【02】的 4 和 16、末行 `FORMULA_OK sections=10`，并确认 `MATLAB_LOGS_WRITTEN count=78`。计数按本次成功写入的日志累加，核对时逐文件比较副本和书中记录。

### 表格中的运算符

Windows 上的 TyporaCode 编辑视图可能把 Markdown 表格行内代码中用于转义的反斜杠也显示出来。直接去掉它，Markdown 表格解析器又可能把或运算符当成列界，导致表头失效、行末被截断或链接错列。

检查[分组与求值的两次读取对照](../Part01/03_logic/3.4_组合条件与运算优先级/02_分组与求值.md#2%29_结果相同就表示执行过程相同吗)。将两条赋值写在表前的代码块中，结果表按 `plain` 和 `grouped` 分行。重跑上面的文档检查与单元测试。前者应报告问题 0，后者覆盖单竖线、双竖线、链接、破损表头和左除。再在阅读窗口核对两行代码都只含一个 `|`，复制后字符不变，结果表保留四列，最右列依次是 0 和 1。

### 本地验收目录

本地复用资料放在根目录 `.cache/`，临时验收另建独立目录。隔离 `TEMP`、`TMP` 和 `MATLAB_PREFDIR`，用 `prefdir` 核对。只关闭本次进程并清理本次临时文件，保留真实工程、用户工作和约定的验收成果。

**独立复验暂存副本。** 在 `.cache/` 下导出的文件若没有自己的 Git 根，检查器按上级仓库的忽略规则枚举文件，可能报告 0 篇并提示缺少首页。先核对两边的 `git rev-parse --show-toplevel`。在无 `GIT_DIR`、`GIT_WORK_TREE` 和 `GIT_INDEX_FILE` 覆盖的进程中，只对新导出的临时副本运行 `git init -q <副本目录>`。回归用例本身会创建仓库，继承指向主仓库的变量可能改写主仓库的 `core.worktree`。若定位异常，先核对原配置与实际路径，再恢复本次引入的覆盖。分别在副本和原目录重跑上面的两个检查，确认有文档、问题 0、回归 `OK`，且两边的 Git 根各自正确。

## 降温脚本与表图复验

从[一排数与其中的一项](../Part01/01_desktop/1.3_打开已有程序/03_表格与图窗.md)顺读三页。按原文件行号核对第一项与第四项、转置前后的行数、图例顺序以及数据点与文字标注的高度。清单 1.2j 是原文件中连续的标注循环，单独复制没有前面建立的坐标区和曲线。`test_desktop_lookup` 逐段核对源文件、两个表格的实测回显和顺读顺序。

在仓库根目录的独立 MATLAB 会话运行下列两行。

```matlab
addpath('tools')
check_cooling13;
```

[复验程序](check_cooling13.m)分别执行随书脚本和只在内存中将末笔改为 27 的版本。看到 `COOLING13_OK` 表示两次表格、图形对象、文字位置和[日志](../Part01/01_desktop/assets/cooling_read.txt)一致。另比较省去四个转置后表的行数。若要重新导图，给程序传入一个尚不存在的输出目录，如 `check_cooling13('.cache/cooling13-export');`，人工核对生成的整图再替换。批量校验不能证明桌面按钮可用，操作图另按第 1 章桌面步骤复核。

若 R2026b 中单独运行通过，接在 `check_part1` 后运行却在日志比对处报错，先比较表头与数据之间的空行。`format compact` 会省略空行，`format longG` 还会改变数字的显示。复验程序暂用 `short` 和 `loose`，返回时恢复原来的格式。以下操作在独立练习会话中进行，第二次检查也应输出 `COOLING13_OK`，两次断言均通过。

```matlab
before = format;
format compact
format longG
requested = format;
check_cooling13;
assert(isequal(format,requested))
format(before)
check_cooling13;
assert(isequal(format,before))
```

`check_part1` 从 `tools` 目录启动时，会在导论检查切换到 `00_intro/examples` **之前** 复验降温脚本。若调换顺序后提示找不到 `check_cooling13`，先查当前位置，避免为了这一项把整套示例目录加入搜索路径。

## 求导法则复习复验

| 范围 | 整份与单段复算 | 教学图窗与日志 |
| --- | --- | --- |
| 开篇、概念与判断 | [check_review3](../Part02/03_derivatives/examples/check_review3.m) | [check_review3_lab](../Part02/03_derivatives/examples/check_review3_lab.m) |
| E01～E36 | [check_review3a](../Part02/03_derivatives/examples/check_review3a.m) | [check_review3a_lab](../Part02/03_derivatives/examples/check_review3a_lab.m) |
| E37～E72 | [check_review3b](../Part02/03_derivatives/examples/check_review3b.m) | [check_review3b_lab](../Part02/03_derivatives/examples/check_review3b_lab.m) |
| E73～E105 | [check_review3c](../Part02/03_derivatives/examples/check_review3c.m) | [check_review3c_lab](../Part02/03_derivatives/examples/check_review3c_lab.m) |
| E106～E116、T1 和 T2 | [check_review3d](../Part02/03_derivatives/examples/check_review3d.m) | [check_review3d_lab](../Part02/03_derivatives/examples/check_review3d_lab.m) |
| 绘图 | [check_graph3rev](../Part02/03_derivatives/examples/check_graph3rev.m) | [十一幅图的回显](../Part02/03_derivatives/assets/graph3rev.txt) |

在独立 MATLAB 会话进入 `Part02/03_derivatives/examples`，执行下列命令。每个数值检查都核对分节、整份程序和教学图窗的回显，最后一项核对绘图与日志。

```matlab
check_review3_lab
check_review3a_lab
check_review3b_lab
check_review3c_lab
check_review3d_lab
out = check_graph3rev();
logText = fileread('../assets/graph3rev.txt','Encoding','UTF-8');
assert(strcmp(strrep(logText,sprintf('\r\n'),newline),out))
```

应见五组 `LAB_OK`，段数依次为 7、19、18、21、7，另见 `GRAPH3REV_OK sections=11`，末行没有断言错误。清单脚本中的变量应在检查函数里有明确含义。R2026b 下仅在 `evalc` 中赋值的 `gap` 可能与同名函数冲突，检查函数先声明要读取的变量。D07 给回显补 Ω 时，若窗口检查报源码超过 52 个等宽字符，把单位与表头分两行打印，重跑 `check_review3d_lab`，不可只缩小字号。

1. A05 将两个有效位置改成 1.1 和 1.75。回显的位置应为 3 和 4，对应的斜率约为 8.427124 和 −2.978891。只有一项时看不出按列打印错位。
2. B09 单独试 `x = 200;`，实数范围符合而中间量平方溢出。按题解改写，斜率从错误的 0 恢复到约 2。G08 另用 `0:0.3:3` 复查路程，漏掉折返时刻少算 0.062 mm。
3. C15 检查 10 s 对应 2.5 个半衰期。D06 对照 1 ms 与 5 ms 的电压和两侧斜率。D07 用 3299 mV 作允许的真值，检查其阻值远超中心估计，并单独论证上界。
4. 检查 G09 的速度标注与斜线间距、G11 的零刻度。按题号逐项从[问题索引](../index/CASES.md#第二篇-第3章复习)回到本章题面、解答和原课，留意题号、清单号和导出图号各自独立。

## 求导法则附加题复验

在独立 MATLAB 会话中将当前文件夹设为 `Part02/03_derivatives/examples`。逐组检查分节、整份执行、教学窗口的编号与回显。比较实测文本时只统一换行格式。

```matlab
check_extra3_lab
check_extra3a_lab
check_extra3b_lab
check_extra3c_lab
check_extra3t_lab
logText = check_graph3extra();
saved = fileread('../assets/graph3extra.txt','Encoding','UTF-8');
assert(strcmp(strrep(saved,sprintf('\r\n'),newline),logText))
```

| 组别 | 独立清单与回显 | 图窗复验 |
| --- | --- | --- |
| 两例 | [check_extra3.m](../Part02/03_derivatives/examples/check_extra3.m) | [check_extra3_lab.m](../Part02/03_derivatives/examples/check_extra3_lab.m) |
| X01～X11 | [check_extra3a.m](../Part02/03_derivatives/examples/check_extra3a.m) | [check_extra3a_lab.m](../Part02/03_derivatives/examples/check_extra3a_lab.m) |
| X12～X22 | [check_extra3b.m](../Part02/03_derivatives/examples/check_extra3b.m) | [check_extra3b_lab.m](../Part02/03_derivatives/examples/check_extra3b_lab.m) |
| X23～X35 | [check_extra3c.m](../Part02/03_derivatives/examples/check_extra3c.m) | [check_extra3c_lab.m](../Part02/03_derivatives/examples/check_extra3c_lab.m) |
| T1 与 T2 | [check_extra3t.m](../Part02/03_derivatives/examples/check_extra3t.m) | [check_extra3t_lab.m](../Part02/03_derivatives/examples/check_extra3t_lab.m) |
| 计算图 | [check_graph3extra.m](../Part02/03_derivatives/examples/check_graph3extra.m) | 同时核对 14 张图的坐标、对象与图例 |

1. 比较斜率相同而截距差 3.75 的候选和两条公切线，用两处高度复查。检查 G03、G06～G12 中的等比例坐标和 G05 的方向。检查 X13 的水平切线只有一个接触点，X23 的近轴交点在图上重叠时按实测值判别。
2. X26 先在基础 MATLAB 下核对第三个根，符号段另在无旧假设的 Symbolic Math Toolbox 会话执行。X27 把 `kc` 换成显示值 4.039 再验中点，残差变负。
3. T1 对比连续时刻和整秒采样，单列刚好达到 73 的情况。T2 对照 98、99、100 和 101，检查哪些位置应留下有效数值。另验直接在 `uint8` 中平方导致的饱和。
4. 从[题目索引](../index/CASES.md#第二篇-第3章附加题)逐题核对题面、解答和主讲页。复习与附加题各自有 T1、T2，检查同号题不会互串。

## 导数的应用章首复验

在基础 MATLAB R2026b 的独立练习会话里，将当前文件夹设为 `Part02/04_applications/examples`。保留仓库的相对目录，封装函数用 [applications4_path.m](../Part02/04_applications/examples/applications4_path.m) 临时接入已有的图形和清单工具。

```matlab
check_intro4_lab
logText = check_graph4start();
saved = fileread('../assets/graph4start.txt','Encoding','UTF-8');
assert(strcmp(strrep(saved,sprintf('\r\n'),newline),logText))
```

[数值复验](../Part02/04_applications/examples/check_intro4.m)按清单和整份脚本分别核对输出。[教学图窗复验](../Part02/04_applications/examples/check_intro4_lab.m)另核对随书日志、清单选择和运行回调。确认出现 `INTRO4_OK sections=12` 和 `INTRO4_LAB_OK sections=12`。[绘图复验](../Part02/04_applications/examples/check_graph4start.m)须显示 `GRAPH4START_OK sections=4`，回显与日志相同。向图窗和绘图复验函数分别传入两个尚不存在的导出目录，可重查 16 张 1920 × 1080 整窗图。打开图像检查俯视图的字母、截面的横纵比例、刻度与图例，缩到半宽再读一次。

- 在 N03 中更换区间开闭，检查位置表、首个局部下标和原时刻。把 N09 的下界改为严格大于 23 ms，核对原下标 4、6。G01 的四个方框是整秒记录，1.5 秒处是模型顶点。
- G02 的 OA 是俯视投影，长度为 2 mm。G03 从竖直向下量角，60° 时高差约为 1.154701 mm。N07 将 `./` 改成 `/`，先检查面积变成标量，再检查拼接时的 `MATLAB:catenate:dimensionMismatch`。N08 删去 50°，仍应完整打印一个并列项和单位。
- 把 16 调到 N10 的表头，核对原值和舍入值选中相同的分频数，但并列个数不同。N11、N12 核对等号和全超限，2.5 MHz 时不再取旧的 `k`。从[题目索引](../index/CASES.md#第二篇-第4章导入)逐题往返，检查两题落在不同的小标题。
- 若 `verifyCase` 中循环下标 `j` 读成虚数单位，先核对清单已在同一函数内执行，再检查调用 `evalc` 的函数是否预先声明了全部要读取的名字，包括循环变量和多输出变量。先用 `deal([])` 在该函数内初始化，重新执行上述命令。另在独立工作区无预设变量运行原清单，避免把缺少初始化的错误掩盖过去。
