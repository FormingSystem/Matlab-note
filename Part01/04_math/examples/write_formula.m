%% 【01】例 4.1　第一次代入
a = 3; b = 1;
c = 2; d = 0;
q = (a+b)/(c+d)
other = (a+b)/c+d

%% 【02】例 4.1　只改分母中的一项
a = 3; b = 1;
c = 2; d = 2;
q = (a+b)/(c+d)
other = (a+b)/c+d
back = [q*(c+d), other*(c+d)]

%% 【03】连除和分母里的商
a = 24; b = 6; c = 2;
chain = a/b/c
product = a/(b*c)
nested = a/(b/c)

%% 【04】负号、底数与连续幂
x = 2;
negative = -x^2
square = (-x)^2
chain = x^3^2
tower = x^(3^2)

%% 【05】整个商作底数，和作指数
u = 8; v = 2;
m = 1; n = 2;
whole = (u/v)^(m+n)
denOnly = u/v^(m+n)
addLast = (u/v)^m+n

%% 【06】根号横线的终点
x = 3; y = 4;
both = sqrt(x^2+y^2)
first = sqrt(x^2)+y^2

%% 【07】乘积、变量名与位置
x = 3; y = 4; xy = 9;
product = x*y
joined = xy
v = [3 11];
second = v(2)
twice = 2*v(1)

%% 【08】把内层结果交给外层
v = [-9 16]; k = 1;
sample = v(k)
magnitude = abs(sample)
root = sqrt(magnitude)
direct = sqrt(abs(v(k)))

%% 【09】两笔电压的均方根
x = 1; y = 7;
xx = x^2; yy = y^2;
squares = [xx, yy]
meanSquare = (xx+yy)/2
level = sqrt(meanSquare)
direct = sqrt((x^2+y^2)/2)

%% 【10】只重算最后一行够吗
x = 1; y = 7;
meanSquare = (x^2+y^2)/2;
level = sqrt(meanSquare);
x = 7;
stale = sqrt(meanSquare)
meanSquare = (x^2+y^2)/2
before = level
level = sqrt(meanSquare)
check = 2*level^2
