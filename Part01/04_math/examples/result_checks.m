%% 【01】尺寸没变的功率表
V = [2 4]; R = [100; 0; 400];
W = V.^2 ./ R
shape = size(W)
middle = W(2,1)

%% 【02】第一次赋值就失败
clear reading
v = [6 8]; k = 3;
wrote = false;
try
    reading = v(k);
    wrote = true;
catch err
    disp(err.identifier)
    clear err
end
wrote
present = exist('reading','var')

%% 【03】工作区里原来就有读数
v = [6 8]; k = 3; reading = 12;
wrote = false;
try
    reading = v(k);
    wrote = true;
catch err
    disp(err.identifier)
    clear err
end
present = exist('reading','var')
afterFail = [wrote reading]
k = 2; wrote = false;
reading = v(k); wrote = true;
afterRetry = [wrote reading]

%% 【04】逐项辨认无穷和非数
x = [0 Inf -Inf NaN];
finite = isfinite(x)
infinite = isinf(x)
notNumber = isnan(x)
equalNaN = (x == NaN)
outside = (abs(x) > 10)

%% 【05】开方成功就能当作长度吗
z = sqrt(-4)
x = [3 z]; u = complex(3,0);
finite = isfinite(x)
storage = [isreal(x) isreal(u) isreal(3)]
zeroImag = (imag(x) == 0)
parts = [real(u) imag(u)]

%% 【06】同一个位置能否有两个标记
z = [2 -Inf NaN complex(Inf,NaN)];
finite = isfinite(z)
infinite = isinf(z)
notNumber = isnan(z)
both = infinite & notNumber

%% 【07】先问单位和方向
ref = [1 2]; raw = [1000; 2000];
x = raw ./ 1000
sameCount = numel(x) == numel(ref)
sameSize = isequal(size(x),size(ref))
tableDiff = x - ref
aligned = [1000 2000] ./ 1000;
delta = aligned - ref

%% 【08】空表里没有失败项
x = []; ref = [];
sameSize = isequal(size(x),size(ref))
allFinite = all(isfinite(x),'all')
empty = isempty(x)
ready = sameSize && ~empty
accept = ready && allFinite

%% 【09】回显相同的两个数
x = 0.1 + 0.2; ref = 0.3;
shown = [x ref]
exact = (x == ref)
d = abs(x - ref)
closeEnough = d <= 1e-12

%% 【10】同样相差两毫伏
ref = [8 -40 200]; x = [10 -38 202];
d = abs(x - ref)
ratio = d ./ abs(ref)
byAbs = d <= 2
byRel = ratio <= 0.1

%% 【11】把两种允许差放在一起
ref = [0 8 -40 80]; x = [2 11 -36 89];
a = 2; r = 0.1;
d = abs(x - ref)
scaled = r .* abs(ref)
limit = max(a,scaled)
pass = d <= limit

%% 【12】哪些位置没有通过
ref = [0 8; -40 Inf]; x = [2 NaN; -35 89];
a = 2; r = 0.1; bad = []; accept = false;
ready = ~isempty(x) && isequal(size(x),size(ref));
ready = ready && isreal(x) && isreal(ref);
if ready
    finite = isfinite(x) & isfinite(ref);
    limit = max(a,r .* abs(ref));
    pass = finite & (abs(x - ref) <= limit);
    bad = ~pass;
    accept = all(pass,'all');
end
ready
bad
accept

%% 【13】换了方向以后还有旧标记吗
x = [2; 11]; ref = [0 8];
bad = [false false]; accept = true;
ready = ~isempty(x) && isequal(size(x),size(ref));
ready = ready && isreal(x) && isreal(ref);
bad = []; accept = false;
if ready
    finite = isfinite(x) & isfinite(ref);
    limit = max(2,0.1 .* abs(ref));
    bad = ~(finite & (abs(x - ref) <= limit));
    accept = ~any(bad,'all');
end
ready
bad
accept
