% 第 3 章 3.3.6　内置函数练习。只需基础 MATLAB。
% 以下都是教学构造的双精度标量。按完整精度核验，屏幕只显示短格式。
format compact
format short
tol = 1e-10;

disp('【练习 1　复数信号的相位在哪个象限】')
% 复平面上先向左 4，再向上 3。a、b、c 都以度为单位。
z = complex(-4,3);
amp = abs(z)
a = atand(imag(z)/real(z))
b = rad2deg(angle(z))
c = atan2d(imag(z),real(z))
assert(amp == 5 && abs(a+36.869897645844) < tol)
assert(abs(b-143.130102354156) < tol && abs(c-b) < tol)

% 实部、虚部一起变号。商不变，方向转过 180°。
z = complex(4,-3);
amp = abs(z)
a = atand(imag(z)/real(z))
b = rad2deg(angle(z))
c = atan2d(imag(z),real(z))
assert(amp == 5 && abs(a+36.869897645844) < tol)
assert(abs(b-a) < tol && abs(c-b) < tol)

disp('【练习 2　连杆释放后多久降到指定高度】')
% L 为杆长（mm），a 改指初始仰角（度）。时间和时间常数都用 ms。
% 假定端点高度满足 h(t) = h0*exp(-t/tau)，先算降到初始高度一半的时刻。
L = 8;
a = 30;
tau_ms = 5;
target_mm = 2;
initial_mm = L*sind(a)
t_ms = -tau_ms*log(target_mm/initial_mm)
back_mm = initial_mm*exp(-t_ms/tau_ms)
assert(abs(initial_mm-4) < tol && abs(t_ms-3.465735902800) < tol)
assert(abs(back_mm-target_mm) < tol)
half_ms = t_ms;

% 目标高度再减半。两次减半各用同样长的时间。
L = 8;
a = 30;
tau_ms = 5;
target_mm = 1;
initial_mm = L*sind(a)
t_ms = -tau_ms*log(target_mm/initial_mm)
back_mm = initial_mm*exp(-t_ms/tau_ms)
assert(abs(initial_mm-4) < tol && abs(t_ms-2*half_ms) < tol)
assert(abs(back_mm-target_mm) < tol)
disp('FUNCTION_CHECKS_OK')
