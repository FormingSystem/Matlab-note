# 平方、根号与函数

[专题目录](../README.md) · [Q02 根号的范围](Q02_根号的范围/题目.md)

从 `sqrt` 的输入读懂根号的范围。查函数时可以直接跳到[负号和绝对值](#负数平方负号跟着进去吗)、[度与弧度](#同一个-30单位改变了什么)或[对数的底](#纸上写的是哪一种对数)。

先用[分数线和赋值](../P01_scalar/README.md)中的算式求出 `u`。接着把这个数乘以自己，加上 16，再对整个和开平方。先在纸上划出根号横线的范围。

$$
u=\frac{3x-3}{2},\qquad y=\sqrt{u^2+4^2}=\sqrt{u^2+16}
$$

## 根号下的加法放在哪里

当 `x=3` 时，`u=3`。平方就是自己乘自己，`3^2` 得 9。9 加 16 得 25。`sqrt` 取非负数的非负平方根，也就是在这里找一个非负数，自己乘自己等于 25。纸上的答案是 5。

```matlab
x = 3;
u = (3*x-3)/2;
inside = u^2 + 16     % 先看根号下面的总数
y = sqrt(inside)
outside = sqrt(u^2) + 16
```

`sqrt` 是函数名，紧随的括号把要交给它的输入圈起来，函数用返回值参与后续运算。前一种写法把 25 交给 `sqrt`，也可直接写 `sqrt(u^2 + 16)`。后一种只把 9 交给它，开方得到 3，最后才加 16，结果是 19。遇到多层括号时，先给最内层的结果取个名字，就能定位第一处差异。

## 负数平方，负号跟着进去吗

把输入从 3 换成 −1。此时 `u=-3`。先判断下面的 `a`、`b`、`c` 中哪一个会得到负数。

```matlab
x = -1;
u = (3*x-3)/2;
a = -3^2             % 先做幂，再取负
b = (-3)^2
c = u^2
magnitude = abs(u)
y = sqrt(u^2 + 16)
```

`a` 是 −9，`b` 和 `c` 都是 9。`u` 已经存了完整的负数，`u^2` 把这个数当作底数。`abs(u)` 取绝对值，也就是它在数轴上到零的距离 3。对本例这样的实数，`sqrt(u^2)` 在数学上等于 `abs(u)`，所以 `u` 的正负从最后的 `y=5` 看不出来。

**选读　为什么后面把 `y` 叫作距离？** 想象从原点向左或向右走 3 格，再向上走 4 格。按勾股定理，起点到终点的直线距离是 3 的平方加 4 的平方再开方，得 5 格。式子里的 16 就是 4 的平方。左右互换，距离不变。

## 同一个 30，单位改变了什么

有些纸面记号还隐含了输入的单位。已知 30° 的正弦是 0.5。半圈可以写成 180°，也可以写成 π 弧度，因此度数乘 `pi/180` 就是弧度数。`pi` 是 MATLAB 提供的圆周率近似值。先猜哪两行应得到接近 0.5 的数。

```matlab
angleDeg = 30;
fromDegrees = sind(angleDeg)          % 输入为度
fromRadians = sin(angleDeg*pi/180)    % 输入为弧度
other = sin(angleDeg)
```

`fromDegrees` 和 `fromRadians` 都约为 0.5，`other` 约为 −0.9880。`sin(30)` 问的是 30 **弧度**的正弦。没有报错时也要回到原式找单位。

## 纸上写的是哪一种对数

`10^2` 就是 `10*10`，得 100。反过来问“10 的几次幂能得到 100”，求的就是以 10 为底的对数。自然对数用另一个底数，记作 $e$，约 2.71828。在 MATLAB 中用 `exp(1)` 得到它的近似值，用 `exp(t)` 计算它的 `t` 次幂。

```matlab
baseTen = log10(100)    % 10 的几次幂是 100
natural = log(100)
back = log(exp(2))
```

结果依次为 2、约 4.6052、约 2。看到纸上的 `ln` 用 `log`，看到以 10 为底的对数用 `log10`。单写 `log` 而没说明底数时，先查题目的约定。

## 换个输入试试

用原式算 `x=1` 时的 `u` 和 `y`。再写出“整个 `u+2` 的平方根”和“先给 `u` 开方，再加 2”，预测两个结果是否相同。

## 核对

```matlab
x = 1;
u = (3*x-3)/2
y = sqrt(u^2 + 16)
first = sqrt(u+2)
second = sqrt(u)+2
```

`u=0`，`y=4`。第一种写法给根号输入 2，约得 1.4142，第二种输入 0，最后得 2。现在试着把 −1、1、3 一次交给同一条公式。

查阅 MathWorks R2026b [平方根](https://www.mathworks.com/help/matlab/ref/double.sqrt.html)、[弧度正弦](https://www.mathworks.com/help/matlab/ref/double.sin.html)、[角度正弦](https://www.mathworks.com/help/matlab/ref/double.sind.html)、[自然对数](https://www.mathworks.com/help/matlab/ref/double.log.html)和[常用对数](https://www.mathworks.com/help/matlab/ref/double.log10.html)。

**动手练习**　[Q02 根号的范围](Q02_根号的范围/题目.md)

上一个专题　[分数线和赋值](../P01_scalar/README.md)　·　接着学　[一批数逐项计算](../P03_vectors/README.md)

<!-- id: knowledge.formulas.functions -->
