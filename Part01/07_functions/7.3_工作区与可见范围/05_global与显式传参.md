# 7.3.5\_global 与显式传参

[第 7 章目录](../../P07_函数定义作用域与调试.md#7.3_工作区与可见范围) · 上一页　[persistent 与跨次调用](04_persistent与跨次调用.md) · 下一页　[分批采样的状态传递](06_分批采样的状态传递.md)

**本页目录**

- [(1) global 声明放在哪里](#%281%29_global%20声明放在哪里)
- [(2) 清除名字与清除全局量](#%282%29_清除名字与清除全局量)
  - [1) 准备两个工作区](#1%29_准备两个工作区)
  - [2) 只解除本处的联系](#2%29_只解除本处的联系)
  - [3) 连全局值一起清除](#3%29_连全局值一起清除)
  - [4) 为什么试验结束后名字都不在了](#4%29_为什么试验结束后名字都不在了)
- [(3) 把隐含的输入移到参数表](#%283%29_把隐含的输入移到参数表)

标定时定下零点 5，换一个函数处理读数，还能用到这个 5 吗？上页的 `persistent` 把状态留给同一个函数。这里要让两个独立工作区读写同一份值。先学会读懂使用全局量的程序，再把零点改成调用时看得见的输入。

## (1)\_global 声明放在哪里

```matlab
global a
global b c
```

`global` 后面跟一个或多个变量名，空格分开。例如 `global a b` 一次声明两个。声明本身不指定初值，赋值另写一条语句。**每个要访问该全局量的工作区都分别声明**，而且要在用这个名字读写之前声明。脚本使用调用者的工作区。在函数里写了声明，命令窗口并不会因此多出一个可直接使用的普通变量。

- 若全局工作区还没有这个名字，首次声明建立一个空的双精度数组 `[]`。赋值后，其他已声明同一名字的工作区就能读到新值。
- 若全局工作区已有值，再作声明就能接上原值。函数返回，其他工作区仍可通过声明访问这份值。
- 普通局部量即使同名也不会自动跟着变。已经用作局部变量的名字再改成全局名会引起冲突，可能出现警告、原值被替换或报错。先选好名字，再作声明。不要把同一个名字同时用作形参和全局量。

下面两段只说明读写位置，`offset` 是占位名。第一段在调用处，第二段存入 `corrected.m`。正式试验用后面有清理保护的文件，避免触及已有数据。

```matlab
global offset
offset = 5;
z = corrected(9);
```

对应的 `corrected.m` 在自己的函数工作区声明同一个全局量。

```matlab
function y = corrected(x)
    global offset
    y = x - offset;
end
```

这两处都声明了 `offset`。调用行只传入 9，得到 4 还要靠另一个输入 5。把函数里的声明删掉，函数就不能照这样从调用处取得 5。要查全局工作区里有些什么名字，用 `who global`。`exist('offset','var')` 只检查本处是否有这个名字的变量。**全局名单上有名，本处也有同名变量，不能据此断定两者相连。**

例如，全局的 `offset` 是 5，另一个函数没有声明它，只给自己的 `offset` 赋了 9。全局名单里有 `offset`，本处的 `exist` 也返回 1，读到的却是 9。要查本处的关联，在该工作区执行 `whos offset`，查看属性栏是否标有 `global`。在命令窗口查属性，查到的是命令窗口所在工作区的变量。[复算日志](../assets/scope_calls_log.txt)的变式【21、22】用试验专名核对了这组数。

## (2)\_清除名字与清除全局量

```matlab
clear a
clear global a
```

两行是两种选择。假设当前已经声明 `global a` 并写入 5。

| 分别从 5 开始 | 本处立刻查 `a` | 另一个函数再声明 `global a` |
| --- | --- | --- |
| `clear a` | 当前不再有这个变量 | 接上原来的 5 |
| `clear global a` | 当前不再有这个变量 | 原来的全局量已清除，重新得到空数组 |

名字直接写在 `clear` 后，不写等号。要指定多个名字，可用空格分隔。**不要省掉要清的名字**。单独的 `clear global` 会波及其他全局数据。若只想把已有共享值改成 0，直接在声明后赋 0 即可。零、空数组、名字不存在是三种不同情况。

### 1)\_准备两个工作区

把第 7 章随书的 `examples` 设为 MATLAB 当前文件夹，输入 `scope_lab(21)` 并按 Enter。先看左侧文件和右上方的调用，再单击 **运行本例**，从右下方读结果。在 **选清单** 中换例后，旧结果清空，须重新运行。若在命令行照写，另开空白练习会话，逐段运行，避免覆盖已有变量。

请保留同目录的 [reserveZero73.m](../examples/reserveZero73.m) 和 [peekZero73.m](../examples/peekZero73.m)。每轮从全局工作区没有 `bookZero73` 开始。若提示 `Book:Busy`，说明已有同名量，改在单独的空白练习会话运行。不要为运行示例清除原量。

**文件**　[globalTrial73.m](../examples/globalTrial73.m)

```matlab
function row = globalTrial73(drop)
    guard = reserveZero73();
    global bookZero73
    blank = isempty(bookZero73);
    bookZero73 = 5;
    if drop
        clear global bookZero73
    else
        clear bookZero73
    end
    left = exist('bookZero73','var');
    row = [blank left peekZero73()];
end
```

`drop` 是一个逻辑标量。先看第二行之后的程序。声明、检查初值、写入 5，然后只根据 `drop` 选择怎样清除。`left` 记录当前是否还能查到这个变量。最后调用下面的函数。

**文件**　[peekZero73.m](../examples/peekZero73.m)

```matlab
function row = peekZero73()
    global bookZero73
    empty = isempty(bookZero73);
    row = [empty bookZero73];
end
```

助手进入自己的工作区，重新声明后，返回 **是否为空、读到的值**。若值是空数组，横向拼接就只贡献前面的标志。主函数再把初次是否为空的 `blank` 和清除后本处的 `left` 放在前两列。

### 2)\_只解除本处的联系

**调用【21】**　只清当前名字

```matlab
r = globalTrial73(false);
disp(r)
disp(ismember( ...
    'bookZero73',who('global')))
```

![globalTrial73.m 与调用结果，首行末项是重读的 5。次行的 0 表示试验结束后已无该全局名。](../assets/f73_21.png)

[图 7.3-21（图窗导出）　首行末项是重读的 5。次行的 0 表示试验结束后已无该全局名。](../assets/f73_21.png)　·　[实测日志【21】](../assets/scope_calls_log.txt)

```text
     1     0     0     5
   0
```

按列读第一行。`1` 表示初次声明时为空，`0` 表示本处清除后已查不到变量，第三列 `0` 表示助手重新声明后读到的值非空，第四列就是 5。**本处找不到变量，仍可能保留着全局值。**

### 3)\_连全局值一起清除

`globalTrial73.m` 第 5 行仍写 `bookZero73 = 5;`。传入 `true` 后，第 7 行执行 `clear global bookZero73`。第 12 行调用 `peekZero73()`，助手重新声明这个名字，交回 `[empty bookZero73]`。若读到的是空数组，拼接后会少一个数。

**调用【22】**　清除指定全局量

```matlab
r = globalTrial73(true);
disp(r)
disp(ismember( ...
    'bookZero73',who('global')))
```

![globalTrial73.m 与调用结果，首行第三项是 1。重新声明时读到空数组，拼接时没有第四项。](../assets/f73_22.png)

[图 7.3-22（图窗导出）　首行第三项是 1。重新声明时读到空数组，拼接时没有第四项。](../assets/f73_22.png)　·　[实测日志【22】](../assets/scope_calls_log.txt)

```text
     1     0     1
   0
```

唯一改变的输入是 `drop`。两次都先写 5，前两列都是 `1 0`。这次助手读到空数组，所以第三列是 1，第四列没有数。比较的是再次声明后是否为空，不能把缺少的那一列当成数值 0。

两幅图的第二行都来自主函数返回后的独立检查。`who('global')` 取全局名字列表。`ismember` 检查指定名字是否在列表中，所得逻辑值 0 表示不在。代码里的 `...` 把同一条语句接到下一行。这个 0 证明本例清理完毕，和助手重读的时刻不同。

### 4)\_为什么试验结束后名字都不在了

**文件**　[reserveZero73.m](../examples/reserveZero73.m)

```matlab
function guard = reserveZero73()
    names = who('global');
    if ismember('bookZero73',names)
        error('Book:Busy','名称已占用')
    end
    guard = onCleanup(@release73);
end
function release73()
    clear global bookZero73
end
```

这是随书试验的准备和收尾。若名字被占用，`error` 先报错退出，没有执行后面创建清理对象的语句。否则 `@release73` 指定将来要调用的函数，`onCleanup` 登记清理动作。主函数接住 `guard`，让它一直存在到本次试验结束。正常返回或因错误退出时，这个对象随局部变量一起释放，清理函数只删除这个专名。因而能在清理 **之前** 观察两种区别，又能在清理 **之后** 重做实验。`@` 的一般用法留到下一节。

## (3)\_把隐含的输入移到参数表

**文件**　[passZero73.m](../examples/passZero73.m)

```matlab
function y = passZero73(x,d)
    y = x - d;
end
```

**调用【23】**　把零点写进输入表

```matlab
x = 9;
a = passZero73(x,5);
b = passZero73(x,2);
disp([a b])
```

![passZero73.m 与调用结果，同一笔读数减去两个不同的零点。调用行标出了各用哪一个。](../assets/f73_23.png)

[图 7.3-23（图窗导出）　同一笔读数减去两个不同的零点。调用行标出了各用哪一个。](../assets/f73_23.png)　·　[实测日志【23】](../assets/scope_calls_log.txt)

```text
     4     7
```

现在读 `passZero73(x,5)` 就能知道 9 减去 5，第二次改为减去 2，结果从 4 变成 7。两个数各来自本次调用，调用先后不会改变任一次的结果。排查测量偏差时，也能直接核对每路用了哪个零点。只需要传一个参数时，优先选这种写法。

查阅 MathWorks 的 [global](https://www.mathworks.com/help/matlab/ref/global.html)、[按名字清除](https://www.mathworks.com/help/matlab/ref/clear.html)、[工作区变量列表](https://www.mathworks.com/help/matlab/ref/who.html)、[变量属性](https://www.mathworks.com/help/matlab/ref/whos.html)和[退出时清理](https://www.mathworks.com/help/matlab/ref/oncleanup.html)。

[第 7 章目录](../../P07_函数定义作用域与调试.md#7.3_工作区与可见范围) · 上一页　[persistent 与跨次调用](04_persistent与跨次调用.md) · 下一页　[分批采样的状态传递](06_分批采样的状态传递.md)

<!-- id: book.functions.735 -->
