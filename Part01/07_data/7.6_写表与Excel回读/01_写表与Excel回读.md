# 7.6\_明天还能复算今天的结果吗

[第 7 章目录](../README.md) · [上一课　生成报告](../7.5_生成报告/01_生成报告.md) · [下一课　小结与练习](../章末_小结与练习/01_小结与练习.md)

**本页目录**

- [7.6.1 从变量创建带列名的文件](#7.6.1_从变量创建带列名的文件)
- [7.6.2 一份原表、一份有效表和一份异常表](#7.6.2_一份原表、一份有效表和一份异常表)

## 7.6.1\_从变量创建带列名的文件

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

## 7.6.2\_一份原表、一份有效表和一份异常表

打开 [recover_log.m](../examples/recover_log.m)，从首行看出它有两个输出。在本章 `examples` 文件夹内，回到命令窗口调用函数。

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

`out` 保存本次创建的目录。运行时输出的是实际路径。[实测记录](../assets/run_log.txt)中的目录用说明代替。每次调用都会创建新的结果目录。

| 输出文件 | 能独立回答的问题 |
| --- | --- |
| `records.xlsx` 中的 `Raw` | 第 3 秒的原始码是多少？第 2 秒有没有上报？ |
| `valid.csv` | 哪些秒有依据换算成电流？每个读数是多少 mA？ |
| `issues.csv` | 哪一秒收到故障帧？哪一秒记录缺失？ |

最后两行先按秒定位，再取同一时刻的两种量。第 3 秒的原码为 5，复算 $0.5(5-1)=2$ mA，和有效表里的 2 一致。如果改按第 4 行比较，原表第 4 行是第 3 秒，有效表第 4 行已是第 5 秒。

异常表把故障时刻和缺帧时刻上下拼接，再以相同次序配上 `invalid` 和 `missing`。例如 `repmat("invalid",numel(bad_s),1)` 让每个故障时刻得到一个标签。这里按原因分组，未必按时刻排序。若要查看文字列，可用 `readtable(fullfile(out,'issues.csv'),'TextType','string')`。临时文件用于练习，长期保留时还应把原文件、采样计划、换算规则和处理程序一起归档。

[第 7 章目录](../README.md) · [上一课　生成报告](../7.5_生成报告/01_生成报告.md) · [下一课　小结与练习](../章末_小结与练习/01_小结与练习.md)
