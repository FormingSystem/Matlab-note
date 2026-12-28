# 7.2.4\_return 与提前返回

[第 7 章目录](../../P07_函数定义作用域与调试.md#7.2_形参与实参、输出列表与提前返回) · 上一页　[输出列表与 nargout](03_输出列表与nargout.md) · 下一页　[varargin 与 varargout](05_varargin与varargout.md)

**本页目录**

- [(1) return 的格式与控制去向](#%281%29_return%20的格式与控制去向)
- [(2) return 和 break 的下一步](#%282%29_return%20和%20break%20的下一步)
  - [1) 离开整个函数](#1%29_离开整个函数)
  - [2) 只离开循环](#2%29_只离开循环)
- [(3) 提前返回前，哪些输出已经有值](#%283%29_提前返回前，哪些输出已经有值)
  - [1) 一个输出通过的测试](#1%29_一个输出通过的测试)
  - [2) 把请求数从一改为二](#2%29_把请求数从一改为二)
  - [3) 把每个出口要交的值列全](#3%29_把每个出口要交的值列全)

在一行读数中寻找第一笔负数。读到它就知道答案了，接下来是跳出循环，还是把答案交回调用者？把两个程序并排比较，答案的数值可以相同，执行到的最后一行却不同。

## (1)\_return 的格式与控制去向

```matlab
function y = halfOrZero(x)
    y = 0;
    if x < 0
        return
    end
    y = x / 2;
end
```

拿这个格式作一次手算。`halfOrZero(-2)` 先写好 0，判断为真，立即交回 0。`halfOrZero(6)` 跳过条件体，把 `y` 改为 3，到函数末尾才交回。

- **写法**　`return` 独占一条语句，可写成 `return;`。它不接返回表达式。熟悉 C 的读者可把“为输出变量赋值”和“结束本次调用”看成两个动作。要交出 `x/2`，先写 `y = x/2;`，不能写成 `return x/2;`。
- **到哪里去**　遇到它时立刻离开当前函数。若本次调用处在一个表达式中，调用者还要用交回的值完成那个表达式。直接在命令窗口调用时，完成整条命令后回到提示符。
- **哪些地方不用写**　正常走到函数末尾也会返回。末尾再写一次通常多余。`return` 是执行动作，不能代替用来配对的 `end`。在脚本中，它结束当前脚本，控制权交还调用它的程序或命令窗口，脚本没有函数式输出列表。

## (2)\_return 和 break 的下一步

把第 7 章随书的 `examples` 设为 MATLAB 当前文件夹，输入 `argument_lab(16)` 并按 Enter。先看左侧文件和右上方的调用，再单击 **运行本例**，从右下方读结果。在 **选清单** 中换例后，旧结果清空，须重新运行。也可在命令行逐段输入下文的调用。

### 1)\_离开整个函数

输入是一行实数。返回值 `k` 是首个负数的下标，没找到给 0。先猜一猜，两句文字会出现几句？

**文件**　[leaveNow.m](../examples/leaveNow.m)

```matlab
function k = leaveNow(x)
    k = 0;
    for j = 1:numel(x)
        if x(j) < 0
            k = j;
            return
        end
    end
    disp("走到循环后")
end
```

**调用【16】**　遇到负数就返回

```matlab
k = leaveNow([4 -2 7]);
disp(k)
disp("已回到调用处")
```

![leaveNow.m 与调用结果，第 2 项触发返回。循环后的文字没有出现，调用处的下一条语句照常执行。](../assets/f72_16.png)

[图 7.2-16（图窗导出）　第 2 项触发返回。循环后的文字没有出现，调用处的下一条语句照常执行。](../assets/f72_16.png)　·　[实测日志【16】](../assets/argument_calls_log.txt)

```text
     2
已回到调用处
```

第一轮读取 4，继续。第二轮读取 −2，先写 `k = 2`，然后 `return`。此时调用者的赋值语句取得 2，接着打印下标和“已回到调用处”。函数里面循环后的 `disp` 没有执行。

### 2)\_只离开循环

保留相同的初值、判断和循环后语句，另存一份函数，把跳转语句改成 `break`。

**文件**　[leaveLoop.m](../examples/leaveLoop.m)

```matlab
function k = leaveLoop(x)
    k = 0;
    for j = 1:numel(x)
        if x(j) < 0
            k = j;
            break
        end
    end
    disp("走到循环后")
end
```

**调用【17】**　改用 break

```matlab
k = leaveLoop([4 -2 7]);
disp(k)
disp("已回到调用处")
```

![leaveLoop.m 与调用结果，下标仍是 2。循环结束后的文字出现了，说明程序先留在函数里。](../assets/f72_17.png)

[图 7.2-17（图窗导出）　下标仍是 2。循环结束后的文字出现了，说明程序先留在函数里。](../assets/f72_17.png)　·　[实测日志【17】](../assets/argument_calls_log.txt)

```text
走到循环后
     2
已回到调用处
```

第二轮写入 2 以后，执行位置移到 `for` 所配的 `end` 后面。函数还有一句话要显示。直到走到最后的 `end`，调用者才取得 2。这就是两组回显相差一行的原因。

若改用 `[4 0]`，没有哪一轮会触发跳转。两份程序都显示“走到循环后”，都交回 0，见[变式 16、17](../assets/argument_calls_log.txt)。用这组数单独测试，检验不出两种跳转的差异。

| 要做的事 | 语句 | 下一步 |
| --- | --- | --- |
| 放弃本轮余下工作 | `continue` | 到当前循环的下一次迭代检查 |
| 结束最内层循环 | `break` | 到该循环结束之后 |
| 到此结束本次函数调用 | `return` | 回调用者，跳过函数中尚未执行的语句 |

如果循环后还要做单位换算或统一填写报告，提前返回会连这些语句一起跳过。选哪个词之前，先在程序里指出 **还必须执行的下一句**。

## (3)\_提前返回前，哪些输出已经有值

### 1)\_一个输出通过的测试

输入 `x` 和 `d` 都是有限的实数 `double` 标量。分母为 0 时用 0 暂占结果位置。第二个输出 `ok` 只表示分母非零且程序执行了除法。先用不会溢出的几组小数值核对这两条路径。下面这份试写文件有一条路径少写了一个结果。

**文件**　[ratioTrial.m](../examples/ratioTrial.m)

```matlab
function [r,ok] = ratioTrial(x,d)
    r = 0;
    if d == 0
        return
    end
    r = x / d;
    ok = true;
end
```

**调用【18】**　只要第一项

```matlab
r = ratioTrial(6,0);
disp(r)
```

![ratioTrial.m 与调用结果，只请求 r 时能得到 0。这次成功无法检验 ok 是否已赋值。](../assets/f72_18.png)

[图 7.2-18（图窗导出）　只请求 r 时能得到 0。这次成功无法检验 ok 是否已赋值。](../assets/f72_18.png)　·　[实测日志【18】](../assets/argument_calls_log.txt)

```text
     0
```

这里 `d` 是 0。程序先给 `r` 写了 0，接着返回。调用者只要第一位，所以看上去运算成功。但这个 0 是占位数，单凭它不能认定比值就是 0。

### 2)\_把请求数从一改为二

`ratioTrial.m` 的输出表是 `[r,ok]`。第 2 行先写 `r = 0;`，第 3、4 行在 `d == 0` 时直接 `return`。给 `ok` 赋值的 `ok = true;` 排在第 7 行。

**调用【19】**　再要一项

```matlab
[r,ok] = ratioTrial(6,0);
```

![ratioTrial.m 与调用结果，到达 return 时只写了 r，第二项 ok 没有值可交。](../assets/f72_19.png)

[图 7.2-19（图窗导出）　到达 return 时只写了 r，第二项 ok 没有值可交。](../assets/f72_19.png)　·　[实测日志【19】](../assets/argument_calls_log.txt)

```text
MATLAB:unassignedOutputs
```

分母没有变，路径也没有变。调用者现在还要第二位 `ok`。它只在除法之后赋值，而那两行都被跳过了。定义行承诺可以有第二项，实际到达出口时却没有这个值。对照 7.1 的“输出过多”，本例没有超过声明数。

**调用【20】**　丢弃也占位

```matlab
[r,~] = ratioTrial(6,0);
```

![ratioTrial.m 与调用结果，第二位仍计入请求数。写波浪号不能补上函数里漏掉的赋值。](../assets/f72_20.png)

[图 7.2-20（图窗导出）　第二位仍计入请求数。写波浪号不能补上函数里漏掉的赋值。](../assets/f72_20.png)　·　[实测日志【20】](../assets/argument_calls_log.txt)

```text
MATLAB:unassignedOutputs
```

写上 `~` 只改变调用者保存什么，没有把左侧的两个位置缩成一个。`MATLAB:unassignedOutputs` 仍会出现。在空会话里，这两次失败都没有把新结果交给 `r`。若运行前已有 `r = 8` 和 `ok = true`，失败后还能看到这两个旧值，见[变式 19](../assets/argument_calls_log.txt)。

### 3)\_把每个出口要交的值列全

先按不能计算的情形填好两项。分母非零时再用浮点除法的结果和真值覆盖它们。

**文件**　[ratioFlag.m](../examples/ratioFlag.m)

```matlab
function [r,ok] = ratioFlag(x,d)
    r = 0;
    ok = false;
    if d == 0
        return
    end
    r = x / d;
    ok = true;
end
```

**调用【21】**　让每条路径都有结果

```matlab
[r,ok] = ratioFlag(6,0);
disp([r ok])
[r,ok] = ratioFlag(0,3);
disp([r ok])
```

![ratioFlag.m 与调用结果，第一列都是 0。第二列才说明这一行的商能不能使用。](../assets/f72_21.png)

[图 7.2-21（图窗导出）　第一列都是 0。第二列才说明这一行的商能不能使用。](../assets/f72_21.png)　·　[实测日志【21】](../assets/argument_calls_log.txt)

```text
     0     0
     0     1
```

| 路径 | 到达的出口 | `r` | `ok` | 调用者可以做什么 |
| --- | --- | --- | --- | --- |
| `6/0` 这一请求 | `return` | 0 | 假 | 不采用占位数 |
| `0/3` 这一请求 | 函数末尾 | 0 | 真 | 可以用 0 继续计算 |

`[r ok]` 把逻辑值与普通数拼在一起显示，第二列用 0 和 1 表示假和真。两个输入特意让第一列相同，迫使我们检查第二项。

**分母非零就一定得到有限的商吗？** [变式 21](../assets/argument_calls_log.txt) 用 `[r,ok] = ratioFlag(1e308,0.1);` 检验。两项输入都是有限数，分母非零，`ok` 为真。数学上的商约为 $10^{309}$，超过 `double` 能表示的最大有限值，实测 `r` 为 `Inf`。若下一步只能接收有限数，还得在调用处检查 `ok && isfinite(r)`。即使这项检查通过，精度是否够用仍要另行判断。

[查阅 MathWorks 的 return 说明](https://www.mathworks.com/help/matlab/ref/return.html)

[第 7 章目录](../../P07_函数定义作用域与调试.md#7.2_形参与实参、输出列表与提前返回) · 上一页　[输出列表与 nargout](03_输出列表与nargout.md) · 下一页　[varargin 与 varargout](05_varargin与varargout.md)

<!-- id: book.functions.724 -->
