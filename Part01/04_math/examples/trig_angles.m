%% 【01】用零能分清角度单位吗
atZero = [sin(0), sind(0)]
a = 30;
byRad = sin(a)
byDeg = sind(a)

%% 【02】同一个角的两种写法
d = 30;
r = deg2rad(d)
manual = d*pi/180
back = rad2deg(r)
same = sin(r)
twice = sind(r)

%% 【03】从长度和方向求分量
L = 10; d = 30;
x = L*cosd(d)
y = L*sind(d)
slope = tand(d)
byRatio = y/x

%% 【04】转到竖直位置
d = 90;
horizontal = cosd(d)
byDeg = tand(d)
byRad = tan(pi/2)

%% 【05】输入是圆周率的几倍
residual = sin(pi)
degrees = sind(180)
halfTurn = sinpi(1)
quarterTurn = cospi(0.5)

%% 【06】从三种比值读出角
s = 0.5; c = -0.5; k = -1;
inRad = [asin(s), acos(c), atan(k)]
inDeg = [asind(s), acosd(c), atand(k)]
edge = atand(1e20)
atEnd = (edge == 90)

%% 【07】反正弦能找回原角吗
d = 150;
s = sind(d)
principal = asind(s)
other = 180 - principal
again = sind(other)
reciprocal = 1/s

%% 【08】比值超过一
s = 1.01;
outside = asind(s)
if abs(s) <= 1
    d = asind(s);
else
    d = NaN;
end
d

%% 【09】同一个商的两个方向
x = -4; y = 3;
slopes = [y/x, (-y)/(-x)]
one = atand(y/x)
both = [atan2d(y,x), atan2d(-y,-x)]
r = atan2(y,x)
check = rad2deg(r)

%% 【10】坐标轴上的四个方向
east = atan2d(0,1)
north = atan2d(1,0)
west = atan2d(0,-1)
south = atan2d(-1,0)
below = atan2d(-0,-1)

%% 【11】零位移有没有方向
x = 0; y = 0;
raw = atan2d(y,x)
if x == 0 && y == 0
    d = NaN;
else
    d = atan2d(y,x);
end
d

%% 【12】用长度和方向重建终点
x0 = 6; y0 = 2; x1 = 2; y1 = 5;
dx = x1-x0; dy = y1-y0;
L = hypot(dx,dy)
if dx == 0 && dy == 0
    d = NaN;
    back = [x0,y0];
else
    d = atan2d(dy,dx);
    back = [x0+L*cosd(d), y0+L*sind(d)];
end
d
back

%% 【13】调换两个实参
x = 2; y = 2;
same = [atan2d(y,x), atan2d(x,y)]
x = -4; y = 3;
L = hypot(x,y);
right = atan2d(y,x)
wrong = atan2d(x,y)
test = [L*cosd(wrong), L*sind(wrong)]
