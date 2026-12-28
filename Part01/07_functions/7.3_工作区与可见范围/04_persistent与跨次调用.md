# 7.3.4\_persistent 与跨次调用

[第 7 章目录](../../P07_函数定义作用域与调试.md#7.3_工作区与可见范围) · 上一页　[嵌套函数与共享变量](03_嵌套函数与共享变量.md) · 下一页　[global 与显式传参](05_global与显式传参.md)

**本页目录**

- [(1) persistent 声明和首次赋值](#%281%29_persistent%20声明和首次赋值)
- [(2) 连续调用和定点复位](#%282%29_连续调用和定点复位)
  - [1) 普通局部量](#1%29_普通局部量)
  - [2) 清掉接收变量](#2%29_清掉接收变量)
  - [3) 清掉函数](#3%29_清掉函数)
- [(3) 当空数组也有实际含义](#%283%29_当空数组也有实际含义)

电子计数器每收到一次触发就加一。希望连续调用 `tick73()` 时先得到 1，再得到 2，同时不在命令窗口维护一个计数变量。应当在哪里给计数器置零？

## (1)\_persistent 声明和首次赋值

```matlab
persistent a
persistent b c
```

`persistent` 是关键字。后面写一个或多个变量名，名字间用空格，像 `persistent a b` 这样写。这里每行是一条声明，不能把 `= 0` 接在声明后。把声明放在 **函数体内、首次使用相应名字之前**。不要把同一个名字又列作形参、输出参数或全局量。命令窗口或普通脚本的顶层也不能用这条声明。

**持久变量** 有两个特点。其一，它是函数的局部量，别的普通函数不会因为用了同名变量就读到它。其二，这个函数返回后，它的值仍能留给下一次调用。同一个函数从两个调用处进入，用的仍是该函数的同一份持久量。

```matlab
persistent count
if isempty(count)
    count = 0;
end
count = count + 1;
```

这是放进函数里的常用结构。首次声明时，MATLAB 给 `count` 一个空的双精度数组 `[]`。第一次先置零，再加一。第二次执行声明时已有 1，`isempty(count)` 为假，直接加到 2。**声明决定能否保留，赋值决定保留什么。** 每次都执行 `count = 0;`，即使声明为持久变量，也总从零数起。

## (2)\_连续调用和定点复位

把第 7 章随书的 `examples` 设为 MATLAB 当前文件夹，输入 `scope_lab(17)` 并按 Enter。先看左侧文件和右上方的调用，再单击 **运行本例**，从右下方读结果。在 **选清单** 中换例后，旧结果清空，须重新运行。若在命令行照写，另开空白练习会话，逐段运行，避免覆盖已有变量。

下面会清除指定示例函数的状态。请在它们已经返回、没有同名变量遮挡函数名的空白练习会话中试验。每组持久量试验开头和结尾各清一次，比较的是中间发生了什么。

### 1)\_普通局部量

**文件**　[fresh73.m](../examples/fresh73.m)

```matlab
function n = fresh73()
    count = 0;
    count = count + 1;
    n = count;
end
```

**调用【17】**　普通局部量每次从头开始

```matlab
a = fresh73(); b = fresh73();
disp([a b])
```

![fresh73.m 与调用结果，每次调用都把计数置零，再加一。](../assets/f73_17.png)

[图 7.3-17（图窗导出）　每次调用都把计数置零，再加一。](../assets/f73_17.png)　·　[实测日志【17】](../assets/scope_calls_log.txt)

```text
     1     1
```

两次调用都经过 `count = 0;`。第一次返回后，外面保留 `a`，函数里的普通 `count` 已经随这次调用结束。第二次计算仍是 0 加 1。

### 2)\_清掉接收变量

**文件**　[tick73.m](../examples/tick73.m)

```matlab
function n = tick73()
    persistent count
    if isempty(count)
        count = 0;
    end
    count = count + 1;
    n = count;
end
```

**调用【18】**　清除接收变量

```matlab
clear tick73
a = tick73(); disp(a)
clear a
b = tick73(); disp(b)
clear tick73
```

![tick73.m 与调用结果，清掉接收值以后，下一次调用仍从 1 接着数。最后清理函数。](../assets/f73_18.png)

[图 7.3-18（图窗导出）　清掉接收值以后，下一次调用仍从 1 接着数。最后清理函数。](../assets/f73_18.png)　·　[实测日志【18】](../assets/scope_calls_log.txt)

```text
     1
     2
```

`clear a` 只清掉调用处接收结果的变量。它与 `tick73` 里的 `count` 在两个工作区。第二次调用返回 2，说明函数里的 1 还在。这里没有在外面读取 `count`，读到的是函数交回的 `n`。

### 3)\_清掉函数

`tick73.m` 第 2 行声明 `persistent count`，只在 `isempty(count)` 时置零。第 6、7 行执行 `count = count + 1;` 和 `n = count;`。现在两次调用之间清除的是函数。

**调用【19】**　清除已返回的函数

```matlab
clear tick73
a = tick73();
clear tick73
b = tick73(); disp([a b])
clear tick73
```

![tick73.m 与调用结果，中途清的是函数。第二次调用重新初始化，外面的 a 仍然存在。](../assets/f73_19.png)

[图 7.3-19（图窗导出）　中途清的是函数。第二次调用重新初始化，外面的 a 仍然存在。](../assets/f73_19.png)　·　[实测日志【19】](../assets/scope_calls_log.txt)

```text
     1     1
```

`clear tick73` 写函数基本名，不带圆括号或扩展名。对这里已经返回、未锁定的独立函数，MATLAB 把函数从内存清除，关联的持久量也清掉。磁盘上的 `tick73.m` 没有被删除。再次调用时从空值开始。上次保存的 `a` 与此无关，所以还能和第二次的 `b` 放在一起显示。

| 中间的动作 | 再次调用前 `a` 是否可用 | 第二次从哪里开始 | 第二次返回 |
| --- | --- | --- | --- |
| `clear a` | 否 | 原计数 1 | 2 |
| `clear tick73` | 是 | 重新置零 | 1 |

在命令窗口执行 `clear count` 也不能清掉函数内部的私有量。若有变量恰好与函数同名，`clear 名字` 会先清变量。不要用局部或嵌套函数的名字尝试单独清除它。修改函数文件也可能使持久状态重建。要长期保存测量记录，需另存数据文件。

## (3)\_当空数组也有实际含义

写一个函数，每次交回 **上一批** 数据，再记住本批。约定数据是非负读数，允许空批，只有根本没有上一次调用时才返回标记 `-1`。如果每次发现 `isempty(last)` 就把 `last` 改成 `-1`，输入过一次空批后会怎样？

**文件**　[previous73.m](../examples/previous73.m)

```matlab
function old = previous73(x)
    persistent ready last
    if isempty(ready)
        last = -1;
        ready = true;
    end
    old = last;
    last = x;
end
```

**调用【20】**　空数组也是历史值

```matlab
clear previous73
a = previous73([]);
b = previous73(7); c = previous73(2);
disp([a isempty(b) c])
clear previous73
```

![previous73.m 与调用结果，中间的 1 表示确实取回了上次保存的空数组。末项是第二次存入的 7。](../assets/f73_20.png)

[图 7.3-20（图窗导出）　中间的 1 表示确实取回了上次保存的空数组。末项是第二次存入的 7。](../assets/f73_20.png)　·　[实测日志【20】](../assets/scope_calls_log.txt)

```text
    -1     1     7
```

`ready` 只用来记录初始化是否完成。它第一次为空，随后一直为真。`last` 则允许保存任意一批，包括空数组。先执行 `old = last;`，再执行 `last = x;`。这两行若交换，就会交回本批。

| 次序 | 传入 `x` | 交回 `old` | 调用结束后 `last` |
| --- | --- | --- | --- |
| 1 | `[]` | `-1` | `[]` |
| 2 | `7` | `[]` | `7` |
| 3 | `2` | `7` | `2` |

直接显示 `[a b c]` 会让中间的空数组在拼接时不占列。这里改为 `[a isempty(b) c]`，中间的 1 证实了第二次确实取回空批。错误写法会把它当成尚未初始化，交回 `-1`，中间一项就会变为 0。

选择初值检查时，先问运行中能不能再次出现这个初值。如果空值只表示从未开始，用 `isempty` 即可。如果它也是数据，另设标志，或把状态明确交给调用者保存。

查阅 MathWorks 的 [persistent](https://www.mathworks.com/help/matlab/ref/persistent.html) 和 [clear](https://www.mathworks.com/help/matlab/ref/clear.html)。

[第 7 章目录](../../P07_函数定义作用域与调试.md#7.3_工作区与可见范围) · 上一页　[嵌套函数与共享变量](03_嵌套函数与共享变量.md) · 下一页　[global 与显式传参](05_global与显式传参.md)

<!-- id: book.functions.734 -->
