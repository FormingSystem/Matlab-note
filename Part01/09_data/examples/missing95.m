%% 【01】 五帧中少的是哪一格
a = [2;NaN;8;5;9];
b = [5;7;0;NaN;4];
disp(ismissing([a b]))

%% 【02】 删掉第二行再检查
plan = ["0041";"0042";"0043";"0044";"0045"];
tag = ["0041";"0043";"0044";"0045"];
a = [2;8;5;9];
disp(ismissing(a).')
disp(~ismember(plan,tag).')

%% 【03】 实收与计划一样长
plan = ["A";"B";"C";"D"];
tag = ["B";"A";"X";"B"];
raw = [7;0;8;9];
n = sum(plan == tag.',2);
[~,k] = ismember(plan,tag);
one = (n == 1);
k(~one) = 0;
x = NaN(size(plan));
x(one) = raw(k(one));
disp([n k x])
disp(find(~ismember(tag,plan)))

%% 【04】 把两路读数放回计划行
plan = ["A";"B";"C";"D"];
tag = ["D";"A";"B"];
raw = [5 NaN;2 5;NaN 7];
n = sum(plan == tag.',2);
[~,k] = ismember(plan,tag);
one = n == 1;
k(~one) = 0;
x = NaN(numel(plan),2);
x(one,:) = raw(k(one),:);
disp([n k x])

%% 【05】 缺失与无穷大
x = [0 NaN -7 Inf -Inf];
disp([ismissing(x);isnan(x);isinf(x);isfinite(x)])

%% 【06】 空数组与全缺失
a = zeros(0,1);
b = [NaN;NaN];
u = ismissing(a);
v = ismissing(b);
disp([numel(a) isempty(a) any(u) all(u)
      numel(b) isempty(b) any(v) all(v)])

%% 【07】 空字符串、文字和缺失
s = ["" "NA" missing "0"];
t = [datetime(2026,1,1) NaT];
disp(ismissing(s))
disp(ismissing(s,["" "NA"]))
disp(ismissing(t))

%% 【08】 指定标记后再看默认项
x = [0 NaN -9 Inf];
base = ismissing(x);
code = ismissing(x,-9);
both = ismissing(x,[NaN -9]);
disp([base;code;both;base | code])

%% 【09】 只统一指定列的标记
A = ["NA";missing;"0"];
B = ["NA";"on";"off"];
T = table(A,B);
U = standardizeMissing(T,"NA",'DataVariables','A');
disp([ismissing(T.A) ismissing(U.A) ismissing(U.B)])

%% 【10】 有效负值与故障码
raw = int16([-2;0;-99;8]);
fault = raw == -99;
ok = ~fault;
mA = NaN(size(raw));
mA(ok) = double(raw(ok)) * 0.5;
disp([double(raw) fault ok mA])

%% 【11】 把原因留在状态列
raw = [0;NaN;-99;Inf;-3];
state = zeros(size(raw));
state(ismissing(raw)) = 1;
state(raw == -99) = 2;
state(isinf(raw)) = 3;
x = raw;
x(state ~= 0) = NaN;
disp([raw state x])

%% 【12】 两路采用不同协议
A = [-99;0;3];
B = [-99;2;NaN];
T = table(A,B);
U = standardizeMissing(T,-99,'DataVariables','A');
disp([T.A T.B U.A U.B])

%% 【13】 没有一项有效读数
x = [0 NaN;NaN NaN;0 NaN];
n = sum(isfinite(x),1);
s = sum(x,1,'omitnan');
avg = mean(x,1,'omitnan');
disp([n;s;avg])

%% 【14】 删除向量中的缺值
x = [7 NaN 0];
[y,gone] = rmmissing(x);
disp(y)
disp(gone)
disp(find(~gone))

%% 【15】 沿行与沿列检查
x = [NaN 2 3;4 5 6;7 NaN 9];
[r,dr] = rmmissing(x,1);
[c,dc] = rmmissing(x,2);
disp(r)
disp(dr.')
disp(c.')
disp(dc)

%% 【16】 按甲路检查整张表
id = [1;2;3];
A = [2;NaN;8];
B = [5;7;NaN];
T = table(id,A,B);
[~,allGone] = rmmissing(T);
[U,gone] = rmmissing(T,'DataVariables','A');
disp([allGone gone])
disp(U{:,:})

%% 【17】 填常量和沿用前值
x = [NaN;0;NaN;8];
[c,p] = fillmissing(x,'constant',0);
[h,q] = fillmissing(x,'previous');
disp([x c p h q])

%% 【18】 按行号还是按采样时刻
t = [0;2;3];
x = [2;NaN;8];
p = fillmissing(x,'linear');
q = fillmissing(x,'linear','SamplePoints',t);
disp([t x p q])

%% 【19】 让端点保持缺失
x = [NaN;2;NaN;6;NaN];
a = fillmissing(x,'linear');
[b,f] = fillmissing(x,'linear','EndValues','none');
disp([x a b f])

%% 【20】 删掉一帧制造的相邻
x = [6;NaN;8];
[y,gone] = rmmissing(x);
id = find(~gone);
disp([id.';y.'])
disp([all(y >= 5) diff(id) == 1])

%% 【21】 逐窗区分三种证据
x = [0;NaN;7;5];
hi = isfinite(x) & (x >= 5);
lo = isfinite(x) & (x < 5);
yes = hi(1:end-1) & hi(2:end);
no = lo(1:end-1) | lo(2:end);
maybe = ~(yes | no);
disp([(2:4).' yes no maybe])

%% 【22】 五帧甲路的首报候选
x = [2;NaN;8;5;9];
hi = isfinite(x) & (x >= 5);
lo = isfinite(x) & (x < 5);
yes = hi(1:end-1) & hi(2:end);
no = lo(1:end-1) | lo(2:end);
stop = find(yes,1);
j = (1:numel(yes)).';
prior = [false;hi(1:end-2)];
can = ~no & ~prior;
if ~isempty(stop)
    can = can & (j <= stop);
end
disp([j+1 yes no can])

%% 【23】 在估计列中查找首报
t = [0;2;3;6;8];
x = [2;NaN;8;5;9];
[z,f] = fillmissing(x,'linear','SamplePoints',t);
h = z >= 5;
j = find(h(1:end-1) & h(2:end),1);
disp([(1:5).' x z f])
disp(j+1)

%% 【24】 相邻两窗共用一帧
x = [6 0 8;6 5 8];
h = x >= 5;
pairs = h(:,1:2) & h(:,2:3);
disp([x(:,2) pairs])

%% 【25】 哪些位置被标记
x = [0 -8 NaN 2];
p = ismissing(x,-8);
q = ismissing(x,[-8 NaN]);
v = standardizeMissing(x,-8);
[~,f] = fillmissing(v,'constant',0);
disp([p;q;f])

%% 【26】 被删掉的一行
A = [3;NaN;4];
B = [0;9;0];
T = table(A,B);
[U,p] = rmmissing(T,'DataVariables','A');
[V,q] = rmmissing(T);
W = rmmissing(T,'DataVariables','B');
disp([(1:3).' p q])
disp([max(U.B) max(V.B) max(W.B)])

%% 【27】 压力记录中的首次报警
plan = ["P1";"P2";"P3"];
tag = ["P3";"P1";"P2"];
raw = [8;0;-1];
[~,k] = ismember(plan,tag);
p = raw(k);
fault = p == -1;
p(fault) = NaN;
hi = isfinite(p) & (p >= 8);
lo = isfinite(p) & (p < 8);
yes = hi(1:end-1) & hi(2:end);
no = lo(1:end-1) | lo(2:end);
disp([k p fault])
disp([yes no ~(yes | no)])
