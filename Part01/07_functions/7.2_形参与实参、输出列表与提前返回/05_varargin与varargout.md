# 7.2.5\_varargin 与 varargout

[第 7 章目录](../../P07_函数定义作用域与调试.md#7.2_形参与实参、输出列表与提前返回) · 上一页　[return 与提前返回](04_return与提前返回.md) · 下一页　[找出第一次越限](06_找出第一次越限.md)

**本页目录**

- [(1) varargin 收进余下的实参](#%281%29_varargin%20收进余下的实参)
  - [1) 固定部分和可变部分](#1%29_固定部分和可变部分)
  - [2) 从函数里给每一组数点名](#2%29_从函数里给每一组数点名)
- [(2) C、C{:} 和 [C{:}] 是几组](#%282%29_C、C%7B%3A%7D%20和%20%5BC%7B%3A%7D%5D%20是几组)
- [(3) varargout 交出余下的输出](#%283%29_varargout%20交出余下的输出)
  - [1) 输出位置怎样换成格号](#1%29_输出位置怎样换成格号)
  - [2) 可变输出也要逐项准备](#2%29_可变输出也要逐项准备)
- [(4) 怎样读负的声明数](#%284%29_怎样读负的声明数)

前几页允许少给几个输入，但定义行仍留了固定数目的位置。假如一次送来一组读数，下一次送来三组，每组的长度还各不相同，定义行怎样写？先把“一个数组有几项”和“这次调用传了几项”分开。

## (1)\_varargin 收进余下的实参

### 1)\_固定部分和可变部分

以下是定义行的参考格式。每行表示一种独立写法，实际文件还要写函数体和 `end`。

```matlab
function y = f(varargin)
function y = f(id,varargin)
function y = f(id,unit,varargin)
```

`varargin` 全用小写，放在输入表最后。第一行把所有实参都交给可变列表。第二行给 `id` 留出第一个位置，余下的交给 `varargin`。第三行先取编号和单位，再收其余各项。

在函数体里，`varargin` 是 **元胞数组**。一项实参放进一格，放进去的可以是一个标量，也可以是整个数组。先假定固定的前几项都已给全，若它们占 `p` 位，那么

- 实参总数是 `nargin`，额外项数是 `nargin - p`，也就是 `numel(varargin)`。
- 第 `j` 个额外实参在 `varargin{j}`，对应整个调用的第 `p+j` 位。`varargin(j)` 取到的是包着这个值的元胞。
- 没有额外实参时，可变列表为空。循环 `for j = 1:numel(varargin)` 不执行。若额外给一个 `[]`，列表里就有一格，这一格的内容为空。

不熟悉花括号时先看[元胞的取法](../../05_arrays/5.7_元胞数组和结构体/02_圆括号与花括号.md)。后面只用到取内容、写一格和展开列表。

### 2)\_从函数里给每一组数点名

把第 7 章随书的 `examples` 设为 MATLAB 当前文件夹，输入 `argument_lab(22)` 并按 Enter。先看左侧文件和右上方的调用，再单击 **运行本例**，从右下方读结果。在 **选清单** 中换例后，旧结果清空，须重新运行。也可在命令行逐段输入下文的调用。

约定第一项必须是一个数值编号。其余各项分别是一组数据。输出行的第一格存编号，以后每格存对应组的元素个数。先看只给编号的情况，再增加两组。

**文件**　[countGroup.m](../examples/countGroup.m)

```matlab
function n = countGroup(id,varargin)
    n = zeros(1,nargin);
    n(1) = id;
    for k = 1:nargin-1
        n(k+1) = numel(varargin{k});
    end
end
```

**调用【22】**　固定输入和尾部输入

```matlab
disp(countGroup(7))
disp(countGroup(7,[2 4],9))
disp(nargin('countGroup'))
```

![countGroup.m 与调用结果，第一列始终是编号 7。第二行多出两组长度。负数来自查询定义。](../assets/f72_22.png)

[图 7.2-22（图窗导出）　第一列始终是编号 7。第二行多出两组长度。负数来自查询定义。](../assets/f72_22.png)　·　[实测日志【22】](../assets/argument_calls_log.txt)

```text
     7
     7     2     1
    -2
```

第二次传入三项，所以预留三个格子。第一格存 7。循环中的 `k` 是额外组的编号，`k+1` 才是写入结果的位置。

| `k` | 读出的内容 | `numel` | 写到哪里 |
| --- | --- | --- | --- |
| 1 | `[2 4]` | 2 | `n(2)` |
| 2 | `9` | 1 | `n(3)` |

若误写成 `numel(varargin(k))`，每次都只会数到一个元胞，第一组明明有两个读数也会被记成 1。最后显示的 −2 来自查定义，稍后再读它。

## (2)\_C、C{:} 和 [C{:}] 是几组

手边已经有元胞数组 `C`。同一份数据，分别按一个整体、逐格展开、拼成行向量三种方式传入。

在 `countGroup.m` 里，第 2 行 `n = zeros(1,nargin);` 决定结果长度。第 3 行先放编号，循环中第 5 行 `n(k+1) = numel(varargin{k});` 再数每一组的元素个数。

**调用【23】**　元胞整体和展开

```matlab
C = {[2 5],4};
disp(countGroup(7,C))
disp(countGroup(7,C{:}))
disp(countGroup(7,[C{:}]))
```

![countGroup.m 与调用结果，比较同一个 C。整盒有两个格子，拆开后是两组，横向拼起来是一组三个数。](../assets/f72_23.png)

[图 7.2-23（图窗导出）　比较同一个 C。整盒有两个格子，拆开后是两组，横向拼起来是一组三个数。](../assets/f72_23.png)　·　[实测日志【23】](../assets/argument_calls_log.txt)

```text
     7     2
     7     2     1
     7     3
```

| 编号 7 后的写法 | 等效的实参 | 本次 `nargin` | 输出里编号以后的数 |
| --- | --- | --- | --- |
| `C` | 一个含两格的元胞数组 | 2 | 2 |
| `C{:}` | `[2 5]` 和 `4` 两个位置 | 3 | 2、1 |
| `[C{:}]` | 一个行向量 `[2 5 4]` | 2 | 3 |

`C{:}` 产生[逗号分隔列表](../../05_arrays/5.7_元胞数组和结构体/03_逗号分隔列表.md)。直接用在调用的圆括号内，两个内容分别交给两个位置。再套一对方括号，先做横向拼接，拼好的数组只占一个位置。拼接需要各块尺寸相容。即使能拼起来，原来在哪一笔分组也可能看不出来。

## (3)\_varargout 交出余下的输出

### 1)\_输出位置怎样换成格号

```matlab
function varargout = f(x)
function [a,varargout] = f(x)
function [a,b,varargout] = f(x)
```

`varargout` 也要小写，放在输出表最后。在函数体中用 `varargout{j} = value;` 写入第 `j` 个可变输出。若前面固定列出 `q` 项，这一格就是调用者左边第 `q+j` 位。需要补的格数是 `max(0,nargout-q)`。第一项可变输出总从格号 1 起算。

**文件**　[stepList.m](../examples/stepList.m)

```matlab
function [a,varargout] = stepList(x)
    a = x;
    for k = 1:nargout-1
        varargout{k} = x + k;
    end
end
```

**调用【24】**　可变输出从哪一项起

```matlab
a = stepList(5);
[b,~,d] = stepList(5);
disp([a b d])
disp(nargout('stepList'))
```

![stepList.m 与调用结果，固定输出都是 5。第三位来自可变输出的第二格，声明数为负 2。](../assets/f72_24.png)

[图 7.2-24（图窗导出）　固定输出都是 5。第三位来自可变输出的第二格，声明数为负 2。](../assets/f72_24.png)　·　[实测日志【24】](../assets/argument_calls_log.txt)

```text
     5     5     7
    -2
```

这次固定输出只有 `a`。`a = stepList(5)` 时，`nargout` 为 1，循环范围 `1:0` 为空。再看请求三位的调用。

| 调用处的位置 | 函数体准备的值 | 调用处如何处理 |
| --- | --- | --- |
| 1 | `a = 5` | `b` 接收 5 |
| 2 | `varargout{1} = 6` | `~` 不保存 |
| 3 | `varargout{2} = 7` | `d` 接收 7 |

不要把 `varargout` 当成会自动分拆的数值向量。若给 `varargout{1}` 放进去一整行，那一整行也只是一个输出。

### 2)\_可变输出也要逐项准备

**文件**　[shortList.m](../examples/shortList.m)

```matlab
function [a,varargout] = shortList(x)
    a = x;
    varargout{1} = x + 1;
end
```

**调用【25】**　已填的输出不够

```matlab
[a,b,c] = shortList(5);
```

![shortList.m 与调用结果，请求第三项时，需要第二个可变输出。函数只给第一格赋了值。](../assets/f72_25.png)

[图 7.2-25（图窗导出）　请求第三项时，需要第二个可变输出。函数只给第一格赋了值。](../assets/f72_25.png)　·　[实测日志【25】](../assets/argument_calls_log.txt)

```text
MATLAB:unassignedOutputs
```

调用者要三项，减去固定的一项，还要两格。程序只写了 `varargout{1}`，缺 `varargout{2}`，所以不能交付。改成只接两项可得到 5 和 6，见[变式 25](../assets/argument_calls_log.txt)。若函数本意是可以再多要一项，应在函数体里写好那一格。若本意只许取两项，直接定义两个固定输出更清楚。

## (4)\_怎样读负的声明数

对本页这种普通 `.m` 函数，按名字查询定义时，可变列表本身也按 **一个位置** 计，再给总数加负号。固定部分有几个，取绝对值再减 1 就知道。

| 定义里的输入或输出表 | 查哪一侧 | 查询结果 |
| --- | --- | --- |
| `(varargin)` | 输入 | −1 |
| `(id,varargin)` | 输入 | −2 |
| `[a,varargout]` | 输出 | −2 |
| `[a,b,varargout]` | 输出 | −3 |

【22】的 `nargin('countGroup')` 与【24】的 `nargout('stepList')` 都得到 −2。前者表示一项固定输入后还有可变输入，后者表示一项固定输出后还有可变输出。两者都没有给出某一次调用的数量。进入函数以后，`nargin` 和 `nargout` 数的是这一次的实际位置，都是非负整数。

看到可变列表，不代表任意数量和类型都能用于那段计算。比如 `countGroup` 仍要一个编号。这里的负数读法限定在没有 `arguments` 验证块的这类定义，不能据此猜任意内置函数的合法写法。

[查阅 varargin](https://www.mathworks.com/help/matlab/ref/varargin.html) · [查阅 varargout](https://www.mathworks.com/help/matlab/ref/varargout.html)

[第 7 章目录](../../P07_函数定义作用域与调试.md#7.2_形参与实参、输出列表与提前返回) · 上一页　[return 与提前返回](04_return与提前返回.md) · 下一页　[找出第一次越限](06_找出第一次越限.md)

<!-- id: book.functions.725 -->
