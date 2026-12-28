%% 【01】R1 根号和分母各管到哪里
x = 3; y = 4;
a = sqrt(x^2 + y^2)/2 + 3
b = sqrt(x^2 + y^2)/(2 + 3)
c = (sqrt(x^2) + y^2)/(2 + 3)

%% 【02】R2 增长十倍用了几个周期
v = [2 20 200];
r = v ./ 2;
n = log10(r)
m = log(r)
back = 2*10.^n

%% 【03】R3 同一个方向为何有两个读数
z = -3 + 4i;
len = abs(z)
phi = angle(z)
deg = atan2d(imag(z),real(z))
xy = len*[cos(phi) sin(phi)]

%% 【04】R4 负半格落在表中哪一项
x = [-2.49 -2.50 -2.51];
k = round(x)
left = rem(k,4)
slot = mod(k,4)
idx = slot + 1

%% 【05】R5 最近的一笔能证明达标吗
hit = -3*log((6 - 2)/(10 - 2))
dt = 2;
t = dt*[round(hit/dt) ceil(hit/dt)]
v = 2 + 8*exp(-t ./ 3)
met = v <= 6
kept = t <= 2

%% 【06】D1 角度与弧度
a = [0 60 90];
bad = 8*cos(a)
good = 8*cosd(a)
again = 8*cos(a*pi/180)

%% 【07】D2 零点该沿哪一维扣除
raw = [11 14; 23 29];
same = raw - [10 10]
bad = raw - [10 20]
good = raw - [10; 20]

%% 【08】D3 两个限值能相加吗
ref = 8; a = 0.5; r = 0.125;
v = [9 9.25 9.5 9.75];
d = abs(v - ref)
bad = d <= a + r*abs(ref)
good = d <= max(a,r*abs(ref))

%% 【09】P1 把一个码值换成毫伏
raw = 25; zero = 9; gain = 4;
delta = raw - zero
v = delta/gain
back = zero + gain*v
test = (13 - zero)/gain

%% 【10】P2 两路各用一套参数
raw = [9 17 25; 20 36 44];
zero = [9; 20]; gain = [4; 8];
delta = raw - zero
v = delta ./ gain
shape = size(v)
one = (44 - 20)/8

%% 【11】P3 标出超差的格子
v = [0.25 2 4; 0 2 3];
ref = [0 2 4; 0 2 4];
d = abs(v - ref);
tol = max(0.25,0.125*abs(ref))
ok = d <= tol
pass = all(ok,'all')

%% 【12】P4 这次还能比较吗
ref = [0 2]; v = [0; 2];
tol = []; ok = []; pass = false;
ready = ~isempty(v) && isequal(size(v),size(ref));
ready = ready && isreal(v) && isreal(ref);
ready = ready && all(isfinite(v),'all');
ready = ready && all(isfinite(ref),'all');
if ready
    tol = max(0.25,0.125*abs(ref));
    ok = abs(v - ref) <= tol;
    pass = all(ok,'all');
end
ready
ok
pass
