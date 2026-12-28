% 第 3 章章末主线练习。时间以秒或毫秒计，电压单位为 V。
format short
format compact

disp('【章末 P1　先求分子和分母】')
x = [-2 0 1];
top = x+2
bottom = x.^2+1
ratio = top./bottom
byStep = sqrt(ratio)
assert(isequal(top,[0 2 3]))
assert(isequal(bottom,[5 1 2]))
assert(isequal(ratio,[0 2 1.5]))

disp('【章末 P1　把一行换成一列】')
f = @(x) sqrt((x+2)./(x.^2+1));
value = f(x)
size(value)
f([-2;0;1])
size(f([-2;0;1]))
assert(isequal(value,byStep))
assert(isequal(size(value),[1 3]))
assert(isequal(f([-2;0;1]),sqrt([0;2;1.5])))

disp('【章末 P2　输入毫秒和输入秒】')
V = 3.3;
R = 1000;
C = 10e-6;
tau = R*C;
voltage = @(s) V.*(1-exp(-s./tau));
at_ms = @(m) voltage(m.*1e-3);
at_ms([0 10 20])
[at_ms(10) voltage(10)]
exp(-10/tau)
assert(abs(at_ms(10)-2.0860)<5e-5)
assert(voltage(10)==V)
assert(exp(-10/tau)==0)

disp('【章末 P2　更换电容后再算一次】')
C = 20e-6;
tau = R*C
voltage = @(s) V.*(1-exp(-s./tau));
[voltage(0.010) at_ms(10)]
assert(abs(ans(1)-1.2984)<5e-5)
assert(abs(ans(2)-2.0860)<5e-5)
at_ms = @(m) voltage(m.*1e-3);
at_ms([0 10 20])
assert(abs(at_ms(10)-1.2984)<5e-5)
assert(abs(at_ms(20)-2.0860)<5e-5)

disp('【章末 P2　同样过了十秒，指数项相同吗】')
tau_s = [0.010 0.020];
z = -10./tau_s
left = exp(z)
left(2)
left == 0
(1-left) == 1
assert(left(1)==0)
assert(left(2)>0)
assert(all((1-left)==1))
disp('P03_PRACTICE_OK')
