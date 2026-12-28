# 9.6.4\_writetable 与 readtable

[第 9 章目录](../../P09_表、文件与数据处理.md#9.6_格式化输出、写回与回读) · 上一页　[文本文件的打开与关闭](03_文本文件的打开与关闭.md) · 下一页　[例 9.6 五帧记录的往返核对](05_例9.6五帧记录的往返核对.md)

**本页目录**

- [(1) writetable 的调用形式](#%281%29_writetable%20的调用形式)
  - [1) 一张表、一个路径和若干选项](#1%29_一张表、一个路径和若干选项)
  - [2) 分隔符出现在字段内部](#2%29_分隔符出现在字段内部)
- [(2) 追加数据与表头](#%282%29_追加数据与表头)
- [(3) readtable 的两种读法](#%283%29_readtable%20的两种读法)
  - [1) 按内容推断，还是按列指定类型](#1%29_按内容推断，还是按列指定类型)
  - [2) 保留原文，再单独解释缺测](#2%29_保留原文，再单独解释缺测)

已经有一张 `table`，每一行是一帧，每一列的名字也都起好了。用 `fprintf` 可以逐项排列，但还得自己写出表头，处理字段中的逗号和引号。MATLAB 的 `writetable` 可以直接从表生成文件。先看它写了什么，再决定用什么规则读。

## (1)\_writetable 的调用形式

### 1)\_一张表、一个路径和若干选项

```matlab
writetable(T)
writetable(T,filename)
writetable(T,filename,'Name',value)
```

`T` 是要写出的表。只给表变量时，MATLAB 通常用变量名加 `.txt` 在当前文件夹生成文件。为了知道每次写到哪里，本课始终显式给出 `filename`。扩展名帮助选择文件类型，`.csv` 表示逗号分隔文本，`.xlsx` 表示电子表格。本课以下选项都按 **分隔文本文件** 讲解。

第三行的 `'Name'` 是选项名的占位符，实际换成 `'Encoding'` 等名字，后面紧跟它的值。可以接着追加多对选项。`writetable` 不返回写好的表或成功标记，无需给它赋值。写入失败时先看 MATLAB 的错误信息，核对目录、文件占用和选项。写完还要比较文件原文及回读结果。

| 选项 | 本课常用值 | 影响的内容 |
| --- | --- | --- |
| `'WriteVariableNames'` | `true` 或 `false` | 是否写变量名作为表头，默认写 |
| `'WriteRowNames'` | `true` 或 `false` | 是否另写表的行名，默认不写 |
| `'Delimiter'` | `','` 或 `';'` | 同一行的字段如何分隔 |
| `'QuoteStrings'` | `true` | 对文本数据加双引号 |
| `'Encoding'` | `'UTF-8'` | 把字符编码成文件字节 |
| `'WriteMode'` | `'overwrite'` 或 `'append'` | 覆盖或追加，文本文件默认覆盖 |

在 `Part01/09_data/examples` 输入 `export_lab(14)`，从【14】开始，每次选好清单再单击 **运行本例**。这些清单在自行创建的临时文件上演示，显示原文后清除临时文件。

**清单 9.6-14　表头从哪里来**　[exports96.m 第 112～118 行](../examples/exports96.m)【14】

```matlab
tag = ["0041";"0042"];
ms = [0;2];
T = table(tag,ms);
p = [tempname '.csv'];
writetable(T,p,'Encoding','UTF-8')
fprintf('%s',fileread(p))
delete(p)
```

![第一行是变量名。编号在文件里保留了前导零，列名注明了时间单位。](../assets/io96_14.png)

[图 9.6-14（教学图窗导出）　第一行是变量名。编号在文件里保留了前导零，列名注明了时间单位。](../assets/io96_14.png) · [实测日志【14】](../assets/exports96.txt)

```text
tag,ms
0041,0
0042,2
```

`table(tag,ms)` 沿用两个变量名。文件第一行的 `tag,ms` 就是表头，后两行的编号各有四位。`writetable` 不会把 `table` 的类型信息嵌进这两列文本。再读一次，读入程序仍须决定 `0041` 表示编号还是整数。

### 2)\_分隔符出现在字段内部

第一条记录的标签是 `A;1`。若把分号也用作分隔符，单看 `R1;A;1;2` 就会分出四段。想把中间的 `A;1` 保留为一个字段，可用双引号圈住它。下面再给两行起名 `R1`、`R2`。

**清单 9.6-15　分隔符、行名与引号**　[exports96.m 第 121～128 行](../examples/exports96.m)【15】

```matlab
T = table(["A;1";"B"],[2;3], ...
    'VariableNames',{'tag','V'});
T.Properties.RowNames = {'R1','R2'};
p = [tempname '.csv'];
writetable(T,p,'Delimiter',';', ...
    'WriteRowNames',true,'QuoteStrings',true)
fprintf('%s',fileread(p))
delete(p)
```

![第一列是写出的行名。双引号让标签中的分号留在同一格内。](../assets/io96_15.png)

[图 9.6-15（教学图窗导出）　第一列是写出的行名。双引号让标签中的分号留在同一格内。](../assets/io96_15.png) · [实测日志【15】](../assets/exports96.txt)

```text
Row;tag;V
"R1";"A;1";2
"R2";"B";3
```

`T.Properties.RowNames` 保存的是行名。要求写出行名后，文件在表变量左边多了一列，本例表头为 `Row`。第二行依次是行名 `R1`、标签 `A;1`、电压 2，仍为三个字段。双引号里面的分号属于标签内容。这也是为什么不能对这样的文件逐行盲目按分号拆分。

回读时要使用同一个分隔符。若希望恢复行名，用 `readtable(p,'Delimiter',';','ReadRowNames',true)`。这条调用应放在清单的 `delete(p)` **之前**。若把编号放在表的行名中却忘了写出行名，别人收不到这些编号。本章把需要交换的帧号固定作为普通变量 `tag`。

## (2)\_追加数据与表头

把 `[0;1;3]` ms 和 `[2;4;8]` V 分成两批。第一批只有第 1 行，需要列名。第二批从第 2 行开始，只接数据。

```matlab
writetable(first,p)
writetable(next,p,'WriteMode','append','WriteVariableNames',false)
```

`first`、`next` 分别代表首批和追加的表，两次都用同一路径 `p`。追加前应检查同一套列名、列序、单位、编码、分隔符及数据含义，确认前一批最后一条记录已经结束。下面直接从一张表拆出两批，列的定义天然相同。

**清单 9.6-16　第二批只追加数据**　[exports96.m 第 131～139 行](../examples/exports96.m)【16】

```matlab
ms = [0;1;3];
V = [2;4;8];
T = table(ms,V);
p = [tempname '.csv'];
writetable(T(1,:),p)
writetable(T(2:end,:),p,'WriteMode','append', ...
    'WriteVariableNames',false)
fprintf('%s',fileread(p))
delete(p)
```

![先写一帧，再追加两帧。文件只有一个表头，末行仍是第三帧。](../assets/io96_16.png)

[图 9.6-16（教学图窗导出）　先写一帧，再追加两帧。文件只有一个表头，末行仍是第三帧。](../assets/io96_16.png) · [实测日志【16】](../assets/exports96.txt)

```text
ms,V
0,2
1,4
3,8
```

`T(1,:)` 和 `T(2:end,:)` 用圆括号，结果仍是表。第一次写出 `ms,V` 和 `0,2`，第二次追加 `1,4`、`3,8`。若把第二次调用换成普通的 `writetable(T(2:end,:),p)`，默认覆盖会使第一帧消失。若文件尚不存在就按无表头模式追加，数据里也没有列名可以恢复。

追加成功本身没有去重的含义。对同一文件重复追加同一批，数据可能出现两次。清单每次先取新路径，避免上一轮的末尾混到本轮。真正续写长期记录时，还应按 [9.4 的编号检查](../9.4_时间与采样计划/05_例9.4按编号核对采样计划.md) 核实上一批写到了哪一帧。

## (3)\_readtable 的两种读法

### 1)\_按内容推断，还是按列指定类型

```matlab
U = readtable(filename)
opts = detectImportOptions(filename)
opts = setvartype(opts,vars,kind)
V = readtable(filename,opts)
```

第一行让 MATLAB 推断列名与类型。接下来的三行是另一种读法。先取得导入选项，再为选中的变量指定类型，最后把修改过的选项传给 `readtable`。`vars` 可以是列名或列号，`kind` 可以是 `'string'`、`'double'` 等类型名。选项函数返回新设置，要用左侧变量接住。两种读法都返回表，表中的值和类型未必相同。

看一个不能靠补零挽回的例子。设备确实给了两个不同的文本编号 `"0042"` 和 `"42"`。写出后先看文件，再比较两张表中的编号是否相等。

**清单 9.6-17　编号相同还是读法相同**　[exports96.m 第 142～154 行](../examples/exports96.m)【17】

```matlab
tag = ["0042";"42"];
ms = [0;1];
p = [tempname '.csv'];
writetable(table(tag,ms),p)
fprintf('%s',fileread(p))
U = readtable(p);
o = detectImportOptions(p);
o = setvartype(o,'tag','string');
V = readtable(p,o);
disp(class(U.tag))
disp(class(V.tag))
disp([U.tag(1)==U.tag(2) V.tag(1)==V.tag(2)])
delete(p)
```

![文件中的两个编号不同。自动推断成数值后都变为 42，指定文本后重新分开。](../assets/io96_17.png)

[图 9.6-17（教学图窗导出）　文件中的两个编号不同。自动推断成数值后都变为 42，指定文本后重新分开。](../assets/io96_17.png) · [实测日志【17】](../assets/exports96.txt)

```text
tag,ms
0042,0
42,1
double
string
   1   0
```

文件中的两个编号不同。这里第一次回读把编号推断成 `double`，两个值都成了 42。第二次先把 `tag` 指定为 `string`，才保住了区别。末行左边的 1 和右边的 0 都在回答“读回的两项相同吗”。把已经读成数值的 42 用 `%04d` 补成四位，会把两笔都印成 `0042`，从中找不回谁原来只有两位。

### 2)\_保留原文，再单独解释缺测

有时同一格要读两遍。一次保留文字证据，一次为数值计算作准备。下面的文件用 `NA` 表示缺值，其余格子应是有限的毫安数。

**清单 9.6-18　一格原文，两种读法**　[exports96.m 第 157～170 行](../examples/exports96.m)【18】

```matlab
ms = [0;2;3];
A = ["2";"NA";"0"];
p = [tempname '.csv'];
writetable(table(ms,A),p)
fprintf('%s',fileread(p))
o = detectImportOptions(p);
o = setvartype(o,'A','string');
U = readtable(p,o);
o = setvartype(o,'A','double');
o = setvaropts(o,'A','TreatAsMissing','NA');
V = readtable(p,o);
disp(U.A(2))
disp([isnan(V.A(2)) V.A(3)])
delete(p)
```

![第 2 帧原文为 NA，按缺测约定读成 NaN。第 3 帧的零仍是数值零。](../assets/io96_18.png)

[图 9.6-18（教学图窗导出）　第 2 帧原文为 NA，按缺测约定读成 NaN。第 3 帧的零仍是数值零。](../assets/io96_18.png) · [实测日志【18】](../assets/exports96.txt)

```text
ms,A
0,2
2,NA
3,0
NA
     1     0
```

读 `U` 之前，`o` 中 A 的类型是 `string`。读 `V` 之前，先把它改成 `double`，再用 `setvaropts` 告诉导入器，`'NA'` 是这一列约定的缺测标记。后来的修改不会回头改变已经建好的 `U`。输出里先看到原文 `NA`，然后看到 `isnan(V.A(2))` 为真，第三项仍为 0。

在这份文件中，只有 `NA` 获准表示缺测。若把它错写成 `N4`，转换失败也可能留下 `NaN`。仅凭数值列发现了 `NaN` 就记作正常缺测，会掩盖错误。可以把 `U.A == "NA"` 得到的位置与 `isnan(V.A)` 对照，再查其他值的有限性。需要定位原文转换失败的详细做法见 [同一个 NaN 可能来自哪些字符](../9.3_CSV、Excel与导入选项/03_表头、单位与缺测标记.md#%282%29_同一个%20NaN%20可能来自哪些字符)和[检验缺测标记](../9.3_CSV、Excel与导入选项/03_表头、单位与缺测标记.md#%283%29_怎样检验只有%20NA%20可以缺测)。

一张表能读回，并不自动保证每一列的读法都对。下一课把五帧的字段约定写在文件前面，让它成为核对结果时的依据。

查阅 MathWorks 说明　[writetable](https://www.mathworks.com/help/matlab/ref/writetable.html) · [readtable](https://www.mathworks.com/help/matlab/ref/readtable.html)

[第 9 章目录](../../P09_表、文件与数据处理.md#9.6_格式化输出、写回与回读) · 上一页　[文本文件的打开与关闭](03_文本文件的打开与关闭.md) · 下一页　[例 9.6 五帧记录的往返核对](05_例9.6五帧记录的往返核对.md)

<!-- id: book.data.exports4 -->
