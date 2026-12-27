%% 【01】一个返回值和两个解
x = 9;
p = sqrt(x)
q = -p
distance = abs(q)

%% 【02】负数交给谁
x = -9;
root = sqrt(x)
inside = abs(x)
firstAbs = sqrt(inside)
lastAbs = abs(root)

%% 【03】同一个数的两种三次根
x = -8;
r = nthroot(x,3)
z = x^(1/3)
cubeR = r^3
cubeZ = z^3

%% 【04】看清指数的底
n = 2;
decimal = 1e2
natural = exp(n)
binary = 2^n
inverse = exp(-n)

%% 【05】先让时间单位约掉
u0 = 8; t = 8; tau = 4;
exponent = -t/tau
ratio = exp(exponent)
u = u0*ratio
other = u0*exp(-t)/tau

%% 【06】正负两个极端
n = 1000;
large = exp(n)
tiny = exp(-n)

%% 【07】同一个输入换三个底
x = 8;
a = log(x)
b = log10(x)
c = log2(x)
back = [exp(a), 10^b, 2^c]

%% 【08】底数写在哪一边
x = 81; b = 3;
k = log(x)/log(b)
back = b^k
swapped = log(b)/log(x)
halfBase = log(8)/log(0.5)

%% 【09】一个输出还是两个输出
x = 8;
k = log2(x)
[f,e] = log2(x)
back = f*2^e
atZero = log2(0)
[f0,e0] = log2(0)

%% 【10】检查对数的输入
x = -1;
atZero = log(0)
outside = log(x)
masked = log(abs(x))
valid = x > 0;
if valid
    result = log(x);
else
    result = NaN;
end
result

%% 【11】由剩余电压反求时间
u0 = 8; target = 2; tau = 4;
ratio = target/u0
exponent = log(ratio)
t = -tau*exponent
back = u0*exp(-t/tau)

%% 【12】换一个目标再检验
u0 = 8; tau = 4;
start = -tau*log10(u0/u0)
target = 2;
wrong = -tau*log10(target/u0)
back = u0*exp(-wrong/tau)

%% 【13】相同电阻上的两个比
v0 = 250/1000; v = 0.5;
r0 = 100; r = 100;
rv = v/v0
rp = (v^2/r)/(v0^2/r0)
dbV = 20*log10(rv)
dbP = 10*log10(rp)

%% 【14】只换第二只电阻
v0 = 250/1000; v = 0.5;
r0 = 100; r = 400;
dbV = 20*log10(v/v0)
dbP = 10*log10((v^2/r)/(v0^2/r0))
vBack = v0*10^(dbV/20)
pBack = (v0^2/r0)*10^(dbP/10)
