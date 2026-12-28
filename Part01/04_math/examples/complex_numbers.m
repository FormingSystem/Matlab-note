%% 【01】一个复数和两个实数
a = -4; b = 3;
z = a + b*1i
same = complex(a,b)
pair = [a,b]
sizes = [size(z); size(pair)]

%% 【02】当 i 和 j 已经是变量
i = 7; j = 8;
literal = 2i
product = 2*i
unit = 2*1j
other = 2*j
clear i j

%% 【03】虚部为零的三种写法
z = -4 + 3i;
a = real(z)
b = imag(z)
x = 6; u = complex(x); v = complex(x,0);
parts = [imag(x),imag(u),imag(v)]
flags = [isreal(x),isreal(u),isreal(v)]

%% 【04】共轭与取负
z = -4 + 3i;
mirror = conj(z)
opposite = -z
again = conj(mirror)

%% 【05】把两段位移接起来
u = -4 + 3i; v = 2 - 5i;
total = u + v
second = total - u
xy = [real(total),imag(total)]

%% 【06】乘以虚数单位
z = 3 + 4i;
turn = z*1i
half = turn*1i
square = z^2
withConj = z*conj(z)

%% 【07】商与乘回
p = 7 + 1i; q = 2 - 1i;
ratio = p/q
top = p*conj(q)
bottom = q*conj(q)
check = ratio*q

%% 【08】一个点的两种读法
x = -4; y = 3; z = complex(x,y);
m = abs(z)
phi = angle(z)
d = rad2deg(phi)
byParts = [hypot(x,y),atan2d(y,x)]
bySlope = atand(y/x)

%% 【09】实轴与原点
axisRad = [angle(2),angle(-2)]
z = 0;
raw = angle(z)
if z == 0
    phi = NaN;
else
    phi = angle(z);
end
phi

%% 【10】跨过负实轴
z1 = -4 + 0.1i; z2 = -4 - 0.1i;
d1 = rad2deg(angle(z1))
d2 = rad2deg(angle(z2))
delta = d2 - d1
shortTurn = delta + 360

%% 【11】由模和弧度还原
z = -4 + 3i;
m = abs(z); phi = angle(z);
byParts = complex(m*cos(phi),m*sin(phi))
byExp = m*exp(1i*phi)
gap = abs(byExp-z)

%% 【12】九十度怎样进指数
atZero = exp(1i*0)
d = 90;
wrong = exp(1i*d)
converted = exp(1i*deg2rad(d))
direct = complex(cosd(d),sind(d))
difference = abs(converted-direct)

%% 【13】从仪表读数核对阻抗
Z1 = 3 - 4i; Z2 = 3 + 4i;
mags = [abs(Z1),abs(Z2)]
degrees = rad2deg(angle(Z1))
m = 5; d = -53.13;
measured = complex(m*cosd(d),m*sind(d))
errors = [abs(measured-Z1),abs(measured-Z2)]
firstError = errors(1)
