# 第 7 章　文件与结果

[第一篇目录](../README.md)　·　[上一章　数据可视化](../06_graphics/README.md)　·　[综合实验　判断首次报警](../08_model/README.md)

[7.1 读原文](#71-从一行原文开始)　·　[7.2 矩阵与表](#72-同一份文件两种读法)　·　[7.3 单位和时刻](#73-两份记录是否来自同一次采样)　·　[7.4 空字段与故障](#74-第-2-秒发生了什么)　·　[7.5 格式化报告](#75-把结果写成一句话)　·　[7.6 导出与回读](#76-明天还能复算今天的结果吗)　·　[习题](#章末练习)

打开一份记录，某行只有 `2,`。打开另一份，`1,3` 的下一行直接是 `3,5`。还有一份明确写着 `2,-1`。如果把没有电流读数的位置都去掉，这三份记录可能画出相同的图。现在要查第 2 秒的异常，应当从哪一份数据开始？

本章先用三个坐标点认识文件，再把第 6 章的电流实验从手工输入改成从文件读取。我们将得到一份可以画图的有效数据表，同时留下足以解释图中空白的原始证据。

**实验准备**　使用基础 MATLAB R2026b。将本章的 `examples` 文件夹设为当前文件夹，双击其中的 `.m` 文件可在编辑器查看。运行示例时请保留同目录的 CSV 和串口文本。本章用教学构造的记录，演示 Excel 往返的程序会创建一个新工作簿。操作结果见[读写记录](assets/run_log.txt)和[三个文件的对照日志](examples/p07_lab.txt)。

## 7.1 从一行原文开始

### 7.1.1 矩阵怎样变成文件

纸面给出一条直线 $y=2x+1$。代入 $x=0,1,2$，三个点依次为 $(0,1)$、$(1,3)$、$(2,5)$。假如以后还要用这组点测试程序，可以把每个点写成一行，将两项用逗号隔开。这就是最简单的 CSV 文件。

**程序清单 7.1　写三个点，再检验它们**

新建脚本，保存为 `example07.m`。运行前先预测两个输出。写出和读回的是同一个矩阵吗？每个点与直线的纵向差值各是多少？

```matlab
A = [0 1; 1 3; 2 5];
file = [tempname '.csv'];
writematrix(A,file)
type(file)
B = readmatrix(file);
isequal(A,B)
x = B(:,1);
y = B(:,2);
y - (2*x + 1)
```

单击 ① **运行**。对照 ② 的读写语句，在下方命令窗口看写出的原文、③ 的比较结果和 ④ 的三项差值。

![完整窗口中脚本写出 CSV，读回后比较为真，三个点与直线的差值均为 0](assets/csv.png)

```text
0,1
1,3
2,5
ans =
  logical
   1
ans =
     0
     0
     0
```

第一遍顺着数据走。`A` 是内存里的矩阵。`writematrix` 把它写到磁盘，`type` 让你看到文件中的字符，`readmatrix` 从文件重新构造矩阵 `B`。到这一步，源矩阵、文件、读回的矩阵三者分别存在。

第二遍看两种方括号。第 1 行把三个数值行拼成 `3×2` 矩阵，行间的分号在文件里变成换行，列间的空格在文件里变成逗号。第 2 行把两个字符向量首尾相接，`tempname` 提供尚未使用的临时路径，`'.csv'` 提供扩展名。得到名字时还没写文件，真正写入发生在第 3 行。

`type(file)` 先从工作区取 `file` 的值。若写作 `type('file')`，MATLAB 得到的是四个字符组成的名字。遇到文件名明明写对却打不开的情形，先分清自己手里拿的是变量名还是文件名。

### 7.1.2 两种检查能发现同一种错误吗

`isequal(A,B)` 返回逻辑真，说明这组整数经过保存、读取后依旧相同。如果写出文件前就输错了一个点，往返比较仍有可能通过。最后一行利用了另一个依据。`2*x + 1` 生成直线上的预期纵坐标 `[1;3;5]`，拿文件里的实值相减得到三项残差。

```matlab
B(2,2) = 4;
y(2)
y = B(:,2);
y - (2*x + 1)
```

```text
ans =
     3
ans =
     0
     1
     0
```

第 2 个点现在高出一个单位。改完 `B` 的单元格，旧 `y` 仍然保留原值 3，重新取列后才采用 4。这个修改没有执行写文件的语句，磁盘上的第二行仍是 `1,3`。从文件重新读取即可恢复原矩阵。比较实数测量结果时还要考虑允许的误差，本题的整数运算可以直接比较。

**变式　让错误发生在写出之前**

现在回到原来三点的矩阵。先把中间点写错，再用一个新文件完成相同的往返。先猜一猜逻辑值与残差各会怎样。

```matlab
A = [0 1; 1 3; 2 5];
A(2,2) = 4;
trialFile = [tempname '.csv'];
writematrix(A,trialFile)
B = readmatrix(trialFile);
isequal(A,B)
B(:,2) - (2*B(:,1)+1)
```

```text
ans =
  logical
   1
ans =
     0
     1
     0
```

这一次磁盘上的第二行确实是 `1,4`。读回矩阵和写出的错误输入完全相同，逻辑值仍为 1。直线在 $x=1$ 处却给出 3，所以第二项残差仍为 1。文件往返和公式代入各有自己的检查对象。

## 7.2 同一份文件，两种读法

### 7.2.1 先确认第一行是什么

在命令窗口输入 `pwd`，确认当前文件夹是本章 `examples`，再执行 `type frames.csv`。这是命令形式，等价于 `type('frames.csv')`。若找不到文件，输入 `dir` 查看当前目录，再核对顶部地址栏。我们要读的[原始文件](examples/frames.csv)如下。

```text
time_s,code
0,1
1,3
2,-1
3,5
5,7
```

第一行有两个列名，称为 **表头**。其余每一行是一帧。`time_s` 用秒，`code` 为原始码。第 6 章的协议规定从第 0 秒到第 5 秒应每秒一帧，−1 表示收到故障报告，有效码为 1 到 7 的整数。仅凭这一小段文本推不出这些约定，读者需要同时拿到记录格式和采样计划。

**例 7.1　按位置取数和按名称取数**

```matlab
M = readmatrix('frames.csv','NumHeaderLines',1)
T = readtable('frames.csv')
whos M T
T.Properties.VariableNames
```

为了逐行比较，把两个结果排在一起。

```text
M =             T = 5×2 table
                  time_s    code
    0    1          0         1
    1    3          1         3
    2   -1          2        -1
    3    5          3         5
    5    7          5         7
```

`readmatrix` 的文件名后跟一对参数。`'NumHeaderLines'` 说明要指定表头行数，`1` 表示跳过一行。写成 2 就会多略过第 0 秒。`readtable` 在这份 CSV 中把首行识别成列名。`whos` 列出的 `M` 为 `double`，`T` 为 `table`。二者均为五行两列。`T.Properties.VariableNames` 先访问表的属性，再拿到 `time_s` 和 `code` 这两个名称。

### 7.2.2 关键的区别在取出来以后

在工作区双击 `T`，对照第 3 行。回到命令窗口，依次输入下面的四个表达式。

```matlab
T(3,:)
T{3,:}
T.code
isequal(M,[T.time_s T.code])
```

| 表达式 | 本例的输出 | 下一步能做什么 |
| --- | --- | --- |
| `T(3,:)` | `1×2` 子表，仍有列名 | 留存原始记录，继续按名读写 |
| `T{3,:}` | 数值行向量 `[2 -1]` | 与一对数比较 |
| `T.code` | 数值列 `[1;3;-1;5;7]` | 判断整列是否含故障码 |
| 最后一行 | 逻辑值 1 | 核对重排后的表与矩阵 |

圆括号和花括号中的冒号都表示取该行的全部列。外层符号决定取出子表还是变量中的内容。若一列是数字，另一列是文字，两列未必能合成同一种数组。此时可分别用点号取列。

譬如某批 CSV 把列换成 `code,time_s`。原来取 `M(:,1)` 的程序会把码值误当成秒数。表的列名如果仍然可靠，`[T.time_s T.code]` 能按所需次序重新排列。像 `clean_frames` 这样还会核对表头顺序的函数，则应先交给它 `T(:,{'time_s','code'})`。这里的花括号包住两个列名，外层圆括号保留表结构。

## 7.3 两份记录是否来自同一次采样

### 7.3.1 数值相差一千倍

打开同一试验的[串口文本](examples/serial.txt)。它没有表头，用分号隔开字段，第一列按毫秒记时，起点与 CSV 一致。

```text
0;1
1000;3
2000;-1
3000;5
5000;7
```

末行的 5000 ms 等于 5 s。末行对上了，前面四行呢？接着例 7.1 的 `M` 计算。

```matlab
S = readmatrix('serial.txt','Delimiter',';','NumHeaderLines',0);
S(end,:)
serial_s = [S(:,1)/1000 S(:,2)];
isequal(serial_s,M)
```

```text
ans =
        5000           7
ans =
  logical
   1
```

`'Delimiter',';'` 指定分隔符，单引号内的分号属于文本。行尾右括号外的分号才用于抑制回显。`S(:,1)/1000` 把每个时刻换成秒，`S(:,2)` 保持原码。把两列横向拼好后，`isequal` 比较整个矩阵，连行序也一起检查。

这个比较能证明两份记录按上述规则解释后数值和次序一致。两次不同的试验也可能碰巧产生相同的数据。如果存档里没有试验编号、时间起点或设备标识，单凭这些数仍然不能确认记录的来源。

若把两列都除以 1000，码 7 就变成 0.007。若把文件中的 `5000;7` 直接粘到命令窗口，MATLAB 会把它读成两条语句。文件格式与程序语法即使使用同一符号，也各有自己的规则。

### 7.3.2 检查行序、时刻和计划

下表每一行回答不同的问题。请先估计输出，再将左列依次输入命令窗口。

| 命令 | 本次结果 | 含义 |
| --- | --- | --- |
| `t = T.time_s; c = T.code;` | 两个 `5×1` 的列 | 按原始次序取出时刻和码 |
| `planned = (0:5)';` | `[0;1;2;3;4;5]` | 六个计划时刻，含首尾 |
| `diff(t)` | `[1;1;1;2]` | 五个时刻之间的四段间隔 |
| `setdiff(planned,t)` | `4` | 在计划里却没有收到的时刻 |
| `setdiff(t,planned)` | 空列 | 收到的时刻中没有计划外的值 |
| `t(c==-1)` | `2` | 收到故障报告的采样时刻 |

这里的 2 s 是记录中上报故障的采样时刻。故障有可能在前一个采样间隔内就开始，单凭这个报告无法推出它最初发生的时刻。

`diff` 做相邻相减，`setdiff(A,B)` 列出在 A 中却不在 B 中的元素。若有重复项，集合比较不能告诉你它出现几次。看两个独立的改动。

```matlab
T = readtable('frames.csv');
planned = (0:5)';
trial = T;
trial.time_s(4) = 2;
diff(trial.time_s)
setdiff(planned,trial.time_s)

trial = T;
trial.time_s(end) = 5.5;
all(diff(trial.time_s)>0)
setdiff(planned,trial.time_s)
setdiff(trial.time_s,planned)
```

第一次得到 `[1;1;0;3]` 和 `[3;4]`。零间隔说明第 2 秒重复。第二次重新从原表开始，所有间隔都为正，检查结果是 1，可是计划内少了 `[4;5]`，计划外多出 5.5。时间递增只说明先后次序，不能保证时刻属于计划。

## 7.4 第 2 秒发生了什么

### 7.4.1 先在文件中制造差异

另做一个短实验，**这一次只记录第 0 至第 4 秒**。三个文件的表头都是 `time_s,code`，共同的四行是 `0,1`、`1,3`、`3,5`、`4,7`。将它们分别打开，比较 `1,3` 和 `3,5` 之间的原文。

| 文件 | 第 2 秒对应的原文 | 收到了什么 |
| --- | --- | --- |
| [blank.csv](examples/blank.csv) | `2,` | 有时刻，逗号后没有数字 |
| [lost.csv](examples/lost.csv) | 整行缺失 | 没有这一时刻的记录 |
| [fault.csv](examples/fault.csv) | `2,-1` | 有时刻，还有明确的故障值 |

**程序清单 7.2　空单元格与整行缺失**

在本章 `examples` 中双击 [compare_gaps.m](examples/compare_gaps.m)。核对 ② 的两个文件名，单击 ① **运行**，等命令窗口显示三组结果。下一小节还要用 `T`，请注意这里它已经换成了新表。

```matlab
T = readtable('blank.csv');
U = readtable('lost.csv');
rows = [height(T) height(U)]
entry = T{3,:}
missing = setdiff((0:4)',U.time_s)
```

![完整 MATLAB 窗口中运行 compare_gaps，分别查看空字段所在行和另一份文件缺失的秒数](assets/compare_gaps.png)

```text
rows =
     5     4
entry =
     2   NaN
missing =
     2
```

`height` 返回表的行数。两个文件只有一行之差。看 ③ 的 `entry`，第一个表第 3 行的时刻是 2，同一行的第二个值为 `NaN`。本机在这个数值列里把空字段导入成了非数。看 ④ 的 `missing`，第二个文件没有第 2 秒，`U{3,:}` 实际是 `[3 5]`。即使遍历 `U.code` 中的每一项，也找不到属于第 2 秒的单元格。

### 7.4.2 给每个异常留下一个位置

运行 [p07_lab.m](examples/p07_lab.m)。程序读取原始文件，核对列名、类型和时间次序，再对每个计划时刻标明状态。[本机日志](examples/p07_lab.txt)中的 `[]` 表示没有这一类事件。

```text
blank.csv rows=5 type=double blank=2 absent=[] fault=[]
lost.csv rows=4 type=double blank=[] absent=2 fault=[]
fault.csv rows=5 type=double blank=[] absent=[] fault=2
```

![三个文件按五个计划时刻对齐，中间一列依次为空字段、缺帧和故障码](assets/sources.png)

这张图按计划时刻对齐。若直接把三份文件按行号拼接，`lost.csv` 的第 3 行会被画在错误的位置。上图的三行最终留下完全相同的四个有效点。要解释空缺的原因，需要回查筛选之前的记录。

请把 `blank.csv` 的数值列逐项代入下面的表达式。

```matlab
T = readtable('blank.csv');
c = T.code;
normal = isfinite(c) & (c==fix(c)) & (c>=1) & (c<=7);
known = normal | (c==-1);
[c normal known]
```

```text
ans =
     1     1     1
     3     1     1
   NaN     0     0
     5     1     1
     7     1     1
```

`isfinite` 检查每项是不是有限数，`fix` 朝零取整。相等条件排除 2.5 这样的非整数，后两个条件限定码值范围。这里的 `&` 对整列逐项组合结果，不作短路筛选。即使某项在第一列判断中已经为假，`fix(c)` 仍会处理整列，包括 `NaN`。`known` 允许正常码和协议明确承认的故障码。若只判断 `c ~= -1`，`NaN` 也会通过，接下来就可能把未知值当作有效测量。三个文件的数值列在本次导入中都是 `double`。混入文字、改变缺失标记或导入选项时，应重查列类型与原文。

**四种输入的对照**　给同一个判断换一组输入，不再把“能读成数字”和“是合法码”混在一起。

```matlab
c = [NaN;-1;2.5;7];
normal = isfinite(c) & (c==fix(c)) & (c>=1) & (c<=7);
known = normal | (c==-1);
[normal known]
```

```text
ans =
  4×2 logical 数组
   0   0
   0   1
   0   0
   1   1
```

第二行的 0、1 最值得留意。−1 是约定过的故障值，属于已知码，却不能换算电流。第三行的 2.5 没有越界，但它不等于 `fix(2.5)` 的结果 2。

### 7.4.3 换算前，再看一次零

切回第 0 至第 5 秒的主实验。不要把刚才只到第 4 秒的文件误交给这个程序。在文件列表 ① 核对 [import_log.m](examples/import_log.m) 与 `frames.csv` 位于同一目录。双击脚本，确认活动标签，单击 ② **运行**，看命令窗口 ③ 的两个时刻与 ④ 的四行数据。

![完整窗口中的 import_log 脚本，读出故障秒、缺帧秒和带单位的电流表](assets/import.png)

```text
bad_s = 2
missing_s = 4
    time_s    code    current_mA
       0        1          0
       1        3          1
       3        5          2
       5        7          3
```

脚本先用 `mfilename('fullpath')` 取得脚本路径，`fileparts` 留下所在目录，`fullfile` 再把目录和文件名拼起来。这样只要 CSV 和脚本放在一起，脚本就知道去哪里读它。命令窗口没有正在执行的脚本，直接练习时用下面的写法。

```matlab
T = readtable('frames.csv');
ok = T.code ~= -1;
bad_s = T.time_s(~ok);
missing_s = setdiff((0:5)',T.time_s);
valid = T(ok,:);
valid.current_mA = 0.5*(valid.code-1)
```

这个短例已经确认源文件只含两类已知码。`T(ok,:)` 让每个选中的时刻和原始码一起进入新表。`valid.code-1` 先减去码值偏移，乘以 0.5 后得到毫安数。给不存在的变量名 `valid.current_mA` 赋一列同样长的数据，就在表里新增一列。第 0 秒码值 1 恰好代表 0 mA，这个零是可信的读数。

把检查和换算放在一起，可以使用随书函数 [clean_frames.m](examples/clean_frames.m)。它只接受本章主实验的表头、码值范围和 0 至 5 秒计划。先执行下面四行，再单独试最后一行，观察程序为何停下。

```matlab
T = readtable('frames.csv');
[valid,bad_s,missing_s] = clean_frames(T);
trial = T;
trial.code(2) = NaN;
clean_frames(trial)
```

命令窗口会报告输入不合法。下面将错误标识和消息并列摘出，省去因目录和版本而异的调用位置。若想核对这两项，可保留 `trial`，单独执行以下语句。

```matlab
try
    clean_frames(trial)
catch E
    disp(E.identifier)
    disp(E.message)
end
```

```text
frames:Code
只接受故障码 -1 或 1 至 7 的整数码
```

`try` 内的语句抛出错误时，程序转到 `catch`。`E` 保存错误信息，`identifier` 是标识，`message` 是给人阅读的说明。这里捕获错误是为了看清原因，输入仍需回到源记录核实。

函数也拒绝第 7.3 节故意制造的重复输入，报错标识为 `frames:Order`。若把原表所有码都改成 −1，函数能记录五个故障时刻，仍缺第 4 秒，有效表高度为 0。此时没有任何电流可以报告。把空表填成一行 0 mA 会凭空创造一次测量。

## 7.5 把结果写成一句话

### 7.5.1 数值、显示和保存的文字

综合实验会求出首报时刻。这里先假设算出的结果是第 1 秒，想让图标题和命令窗口都出现相同的说明。依次执行下列语句，留意哪一行没有立刻写出文字。

**程序清单 7.3　同一个数的三种输出方法**

```matlab
first_s = 1;
disp(first_s)
fprintf('first = %.2f s\n',first_s)
report = sprintf('first = %.2f s',first_s);
disp(report)
```

```text
     1
first = 1.00 s
first = 1.00 s
```

`disp` 直接显示一个值，再转到新行。`fprintf` 的第一个输入是格式，`%` 在这段引号中引出转换说明，`.2` 指定小数点后两位，`f` 表示定点小数形式，`\n` 指定换行。第二个输入 `first_s` 的值填到格式留出的位置。末尾的 `s` 是写给读者看的单位。

`sprintf` 采用相同的格式规则，生成字符向量后交给 `report`。赋值行有分号，所以这里没有回显。最后一行才显示这段文字。现在既能将 `report` 交给 `title`，也能继续用 `first_s` 做减法。`p07_lab` 末尾在命令窗口打印的正是这段报告。

### 7.5.2 两个占位符怎样配两个数

```matlab
count = 4;
t = 1.236;
fprintf('n = %d, t = %.2f s\n',count,t)
disp(t)
```

```text
n = 4, t = 1.24 s
    1.2360
```

这里采用 `format short`。`%d` 接收有效帧数 4，`%.2f` 接收时刻 1.236，显示为 1.24。按出现次序一一配对，不能靠占位符旁的字母自动找同名变量。若门限判定要用原精度，应直接比较数值变量，避免把报告中舍入过的数字再读回来作判断。

## 7.6 明天还能复算今天的结果吗

### 7.6.1 从变量创建带列名的文件

假如只留下一张图，第 2 秒的异常原因可能丢失。先自己创建一张小表，体验将列名一起写入的过程。下例所有路径都由新临时目录生成。

```matlab
time_s = (0:2)';
code = [1;3;5];
A = table(time_s,code);
folder = tempname;
mkdir(folder)
csv = fullfile(folder,'points.csv');
writetable(A,csv)
type(csv)
back = readtable(csv);
isequal(back,A)
```

```text
time_s,code
0,1
1,3
2,5
ans =
  logical
   1
```

`table` 用两个同高的列构造新表，默认沿用此处传入的变量名。`mkdir` 建立目录，`fullfile` 只负责拼路径。读回的表还能通过 `back.time_s` 取时间。若文件是 Excel 工作簿，还要说明读哪一张工作表。

```matlab
book = fullfile(folder,'points.xlsx');
writetable(A,book,'Sheet','Raw')
again = readtable(book,'Sheet','Raw');
isequal(again,A)
```

同一工作表的读回结果为逻辑真。`'Sheet','Raw'` 固定表名，避免工作簿后来增加封面或调换顺序，使同一段程序改读其他内容。

### 7.6.2 一份原表、一份有效表和一份异常表

打开 [recover_log.m](examples/recover_log.m)，从首行看出它有两个输出。在本章 `examples` 文件夹内，回到命令窗口调用函数。

```matlab
[valid,out] = recover_log();
type(fullfile(out,'issues.csv'))
raw = readtable(fullfile(out,'records.xlsx'),'Sheet','Raw');
back = readtable(fullfile(out,'valid.csv'));
raw.code(raw.time_s==3)
back.current_mA(back.time_s==3)
```

```text
原表 5 行，有效 4 行，无效 1 行，缺帧 1 个。
重读一致。输出目录 （本次临时目录）
time_s,reason
2,invalid
4,missing
ans =
     5
ans =
     2
```

`out` 保存本次创建的目录。运行时输出的是实际路径。[实测记录](assets/run_log.txt)中的目录用说明代替。每次调用都会创建新的结果目录。

| 输出文件 | 能独立回答的问题 |
| --- | --- |
| `records.xlsx` 中的 `Raw` | 第 3 秒的原始码是多少？第 2 秒有没有上报？ |
| `valid.csv` | 哪些秒有依据换算成电流？每个读数是多少 mA？ |
| `issues.csv` | 哪一秒收到故障帧？哪一秒记录缺失？ |

最后两行先按秒定位，再取同一时刻的两种量。第 3 秒的原码为 5，复算 $0.5(5-1)=2$ mA，和有效表里的 2 一致。如果改按第 4 行比较，原表第 4 行是第 3 秒，有效表第 4 行已是第 5 秒。

异常表把故障时刻和缺帧时刻上下拼接，再以相同次序配上 `invalid` 和 `missing`。例如 `repmat("invalid",numel(bad_s),1)` 让每个故障时刻得到一个标签。这里按原因分组，未必按时刻排序。若要查看文字列，可用 `readtable(fullfile(out,'issues.csv'),'TextType','string')`。临时文件用于练习，长期保留时还应把原文件、采样计划、换算规则和处理程序一起归档。

## 本章小结

开头三份文件在第 2 秒留下了三种不同的证据。查行内空字段要看原文及导入后的类型，查缺帧要对照全部时刻与计划，查故障码要读设备约定。先把异常分类再换算，就能在报告中说明每个空白的由来。

| 手中的问题 | 可以从这里开始 | 结果要与什么核对 |
| --- | --- | --- |
| 只有数字和固定列序 | `readmatrix` | 表头行数、分隔符和列单位 |
| 需要按名称取列 | `readtable` | 列名、变量类型和代表性原始行 |
| 时间是否可靠 | `diff` 和双向 `setdiff` | 记录顺序与采样计划 |
| 结果能否复算 | `writetable` 再 `readtable` | 回读内容、时间对应、独立公式 |

## 章末练习

### 复习题

1. 一个文件的列名为 `code,time_s`，首行为 `5,2`。另一个文件首行为 `2000;5`，单位约定与本章串口文件相同。两行能否表示同一帧？应按什么顺序比较？
2. `T{3,2}` 得到 `NaN`，据此能否断定第 2 秒没有收到帧？需要再看什么？
3. 时刻是 `[0;1;1;3;4;5]`。六条记录是否足以证明六个计划时刻都有数据？

### 编程练习

1. 在串口矩阵中只把第 3 行的原码改成 5。先核对末行，再比较完整矩阵，给出不同的时刻。
2. 保持主实验的计划，输入毫秒列 `[0;1000;2000;3000;5000]` 和原码 `[1;4;3;-1;7]`。创建函数能接受的表，给出故障秒、缺帧秒和全部有效电流。然后只把第 3 秒的码换成 1，重新计算这三项结果。

### 参考解答

复习题 1 的 CSV 取 `[T.time_s T.code]`，另一份取 `[S(:,1)/1000 S(:,2)]`，首行均为 `[2 5]`。还需确认两台记录器采用同一起点。题 2 要先看 `T.time_s(3)` 及文件原文。`NaN` 可能来自空字段，第三行也未必是第 2 秒。题 3 的第 1 秒重复，第 2 秒缺失。单看总数两者刚好抵消。

```matlab
M = readmatrix('frames.csv','NumHeaderLines',1);
S = readmatrix('serial.txt','Delimiter',';','NumHeaderLines',0);
trial = [S(:,1)/1000 S(:,2)];
trial(3,2) = 5;
isequal(trial(end,:),M(end,:))
isequal(trial,M)
M(trial(:,2)~=M(:,2),1)

ms = [0;1000;2000;3000;5000];
raw = [1;4;3;-1;7];
newT = table(ms/1000,raw,'VariableNames',{'time_s','code'});
[newValid,newBad,newMissing] = clean_frames(newT)
```

第一题三次回显依次是逻辑真、逻辑假、2。这里时刻已经逐项对齐，所以可以直接按行比较原码。第二题 `'VariableNames'` 为两个输入显式命名。第 3 秒故障，第 4 秒缺帧。四个有效时刻 `[0;1;2;5]` 对应 `[0;1.5;1;3]` mA。两题的初次输出可对照[记录末段](assets/run_log.txt)。

把下面两行接在上段末尾。按时刻选择要改的记录，避免把第 3 秒误读成第 3 行。

```matlab
newT.code(newT.time_s==3) = 1;
[fixed,nowBad,stillMissing] = clean_frames(newT);
fixed.current_mA
nowBad
stillMissing
```

现在有效电流为 `[0;1.5;1;0;3]` mA。第 3 秒原来上报故障，现在是有效的零读数，故障时刻 `nowBad` 为空。没有添加第 4 秒的记录，所以 `stillMissing` 仍为 4。

下一步要用有效时刻和电流判断首次报警。两行在表里紧挨着，时间上也一定连续吗？

[第一篇目录](../README.md)　·　[综合实验　判断首次报警](../08_model/README.md)

<!-- id: book.data -->
