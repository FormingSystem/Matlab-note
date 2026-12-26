% 第 3 章　公式、调用和验证。仅需基础 MATLAB。
% 输入为教学构造值，距离单位 mm，时间单位 s，电压单位 V。
format short
disp('【3.1 到 3.2】分子、根号和符号')
x = 3;
u = (3*x-3)/2
d = sqrt(u^2+4^2)
x = 1;
d = sqrt(u^2+4^2)
assert(x == 1 && u == 3 && d == 5)
u = (3*x-3)/2
d = sqrt(u^2+4^2)
assert(u == 0 && d == 4)
x = 3;
u = (3*x-3)/2;
inside = u^2+16
d = sqrt(inside)
outside = sqrt(u^2)+16
assert(u == 3 && d == 5 && outside == 19)
x = [2 4 8]; k = 2;
x(k+1)
x*(k+1)
sqrt(k+2)
assert(x(k+1) == 8 && sqrt(k+2) == 2)
disp('【3.3】角度、相位和指数')
[6*sin(30) 6*sind(30) 6*sin(deg2rad(30))]
Z = complex(3,-4);
[real(Z) imag(Z) abs(Z) rad2deg(angle(Z))]
[exp(-1) log(exp(-1)) log10(100)]
assert(abs(log(exp(-1))+1) < 1e-12)
disp('【3.4 到 3.5】一次算三个点，区别旧值、非有限值和错值')
x = 3;
y = 2*x+1
z = 2*(x+1)
x = [1 2 3];
x
y
size(x)
size(y)
assert(isequal(size(x),[1 3]) && isscalar(y) && y == 7)
y = 2.*x+1
squares = x.^2
u = [0 3 6];
try
    y = sqrt(u^2+16);
    error('没有出现预期的矩阵幂错误')
catch err
    assert(strcmp(err.identifier,'MATLAB:mpower:notScalarAndSquareMatrix'))
    disp(err.identifier)
end
y
assert(isequal(y,[3 5 7]))
y = sqrt(u.^2+16)
assert(abs(y(3)-sqrt(52)) < 1e-12)
x = [-1 0 2];
y = (2.*x-4)./(x+1)
isfinite(y)
assert(isequal(y,[-Inf -4 0]))
u = [-3 0 3];
[sqrt(u.^2+16); sqrt(u.^2)+16]
disp('【3.6】用匿名函数比较输入和已保存的值')
x = 10;
saved = 2*x+1;
f = @(x) 2.*x+1;
[x saved f(3)]
f([1 2 3])
assert(x == 10 && saved == 21 && f(3) == 7)
disp('【3.7】充电电压和时间常数')
V = 3.3;
R = 1e3;
C = 10e-6;
t = 10e-3;
tau = R*C
z = -t/tau
left = exp(z)
v = V*(1-left)
vCheck = V*(1-exp(-t/(R*C)))
zBad = -t/R*C
vBad = V*(1-exp(zBad))
voltage = @(s) V.*(1-exp(-s./tau));
times = [0 10 20]*1e-3;
values = voltage(times)
shape = size(values)
C2 = 20e-6;
tau2 = R*C2;
v2 = V*(1-exp(-t/tau2))
vLater = V*(1-exp(-2*t/tau2))
assert(abs(v-2.08599784413424) < 1e-12 && abs(vCheck-v) < 1e-12)
assert(vBad < 1e-9 && v2 < v && abs(vLater-v) < 1e-12)
assert(isequal(shape,[1 3]) && values(1) == 0 && abs(values(2)-v) < 1e-12)
assert(values(3) > values(2) && values(3) < V)

disp('【3.7】更改时间常数，比较旧函数、重建后的函数和恢复后的函数')
tau = 0.020;
oldCurve = voltage(0.010)
voltage = @(s) V.*(1-exp(-s./tau));
newCurve = voltage(0.010)
tau = R*C;
voltage = @(s) V.*(1-exp(-s./tau));
restored = voltage(0.010)
assert(abs(oldCurve-v) < 1e-12 && abs(newCurve-v2) < 1e-12)
assert(abs(restored-v) < 1e-12)

disp('【章末练习】逐层检查开方与换单位')
x = [-2 0 1];
ratio = (x+2)./(x.^2+1)
answer = sqrt(ratio)
assert(isequal(ratio,[0 2 1.5]))
at_ms = @(m) voltage(m.*1e-3);
[at_ms(10) voltage(10)]
assert(abs(at_ms(10)-v) < 1e-12 && abs(voltage(10)-V) < 1e-12)
disp('【章末练习】末项超出上限和未超出上限时的两种距离')
u = [-2 -1 0 3 6];
shown = min(max(u,-1),3)
distance = @(p) sqrt(p.^2+4^2);
[distance(u(5)) distance(shown(5))]
assert(distance(u(5)) > distance(shown(5)) && distance(shown(5)) == 5)
u = [-2 -1 0 3 2];
shown = min(max(u,-1),3)
[distance(u(5)) distance(shown(5))]
assert(distance(u(5)) == sqrt(20) && distance(shown(5)) == sqrt(20))
disp('P03_LAB_OK')
