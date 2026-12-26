% 第 3 章 3.2.4　两道练习，用基础 MATLAB 从头复算。
% 输入采用教学构造的双精度标量，长度单位为毫米，码值 x 无量纲。
format compact
format short

disp('【练习 1　两个根号下的除法】')
% 第一项为零，两个式子会碰巧算出相同的值。
a = 0;
b = 6;
r = sqrt((a^2+b^2)/2)
s = sqrt(a^2+b^2/2)
assert(r == sqrt(18) && s == r)

% 对调两个输入，检查除以 2 的范围。
a = 6;
b = 0;
r = sqrt((a^2+b^2)/2)
s = sqrt(a^2+b^2/2)
assert(r == sqrt(18) && s == 6)

disp('【练习 2　基准点右移后量距离】')
% 此处 a 表示基准点的横坐标。先求带方向的水平差，再算距离。
x = 0;
h = 4;
a = 1.5;
u = (3*x-3)/2
dx = u-a
d = sqrt(dx^2+h^2)
direct = sqrt(((3*x-3)/2-a)^2+h^2)
assert(u == -1.5 && dx == -3 && d == 5 && direct == d)

% 定位销移到另一侧。水平差应变号，距离应保持不变。
x = 4;
h = 4;
a = 1.5;
u = (3*x-3)/2
dx = u-a
d = sqrt(dx^2+h^2)
direct = sqrt(((3*x-3)/2-a)^2+h^2)
assert(u == 4.5 && dx == 3 && d == 5 && direct == d)
disp('PIN_DISTANCE_OK')
