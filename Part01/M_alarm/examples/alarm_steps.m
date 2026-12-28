%% 【01】 按列名读回三份文件
A = readtable('raw.csv');
B = readtable('missing.xlsx','Sheet','Raw');
C = readtable('changed.csv');
cols = ["time_s","code"];
logs = {A,B,C};
for k = 1:3
    T = logs{k};
    R = T{:,cols};
    fprintf('%d',height(T))
    fprintf('  %d %d',R.')
    fprintf('\n')
end

%% 【02】 列的位置与列名
B = readtable('missing.xlsx','Sheet','Raw');
U = B(:,["code","time_s"]);
disp(U{2,:})
disp(U{2,["time_s","code"]})
plan = (0:2).';
disp(setdiff(plan,U.time_s))

%% 【03】 乱序与末尾缺帧
R = [2 6;0 5;1 -1];
[c,x] = placeFrames(R,4);
t = (0:3).';
Y = [t c x ~isnan(c)];
fprintf('%d %g %g %d\n',Y.')

%% 【04】 检查时刻唯一性与码值范围
cases = {[0 5;1 8],[0 5;0 6],[0 5;1 -1]};
for k = 1:3
    R = cases{k};
    t = R(:,1);
    v = R(:,2);
    once = numel(unique(t)) == numel(t);
    legal = all(ismember(v,[-1 1:7]));
    disp([once legal])
end

%% 【05】 从窗口到右端
t = (0:2).';
tActual = t + 10;
x = [2;2.5;3];
hi = x >= 2.5;
w = hi(1:end-1) & hi(2:end);
Y = [x(1:end-1) x(2:end) t(2:end) w];
fprintf('%g %g %g %d\n',Y.')
j = find(w,1);
first = NaN;
actual = NaN;
if ~isempty(j)
    first = t(j+1);
    actual = tActual(j+1);
end
disp([first actual])

%% 【06】 只给函数一列电流
cases = {[2.5;2.5;3],[2.5;NaN;3], ...
    [2;2.5;3],3};
for k = 1:numel(cases)
    [first,w] = firstLevel(cases{k});
    disp([numel(w) nnz(w) first])
end

%% 【07】 从文件查实收首报
A = readtable('raw.csv');
B = readtable('missing.xlsx','Sheet','Raw');
C = readtable('changed.csv');
D = C;
D.code(D.time_s == 1) = 4;
logs = {A,B,C,D};
for k = 1:4
    T = logs{k};
    R = T{:,["time_s","code"]};
    [c,x] = placeFrames(R,3);
    first = firstLevel(x);
    disp([nnz(c == -1) nnz(isnan(c)) first])
end

%% 【08】 分别收紧两个端点
t = (0:2).';
x = [2.5;2.5;3];
a = x(1:end-1);
b = x(2:end);
W = [a>=2.5 & b>=2.5, a>=2.5 & b>2.5, ...
    a>2.5 & b>=2.5];
first = NaN(1,3);
for k = 1:3
    j = find(W(:,k),1);
    if ~isempty(j)
        first(k) = t(j+1);
    end
end
disp(double(W))
disp(first)

%% 【09】 实收首报与内部首报
R = [0 5;2 5;3 6];
[~,x] = placeFrames(R,4);
disp(firstLevel(x))
fprintf('---\n')
for mid = [4 5]
    y = x;
    y(2) = 0.5*mid;
    disp([mid firstLevel(y)])
end

%% 【10】 保留每一个计划位置
t = (0:4).';
R = [t [1;-1;3;5;7]];
[~,x] = placeFrames(R,5);
d = diff(x);
hit = d >= 1;
disp([t(2:end) d hit])

%% 【11】 删掉故障行以后
t = [0;2;3;4];
x = [0.5;1.5;2.5;3.5];
dt = diff(t);
enough = diff(x) >= 1;
hit = dt == 1 & enough;
disp([dt enough hit])

%% 【12】 每段结束都保留计数
t = (0:4).';
x = [0.5;NaN;1.5;2.5;3.5];
hit = diff(x) >= 1;
[j,count] = firstRun(hit,2);
disp([t(2:end) hit count])
first = NaN;
if ~isnan(j)
    first = t(j+1);
end
disp([j first])

%% 【13】 首报留在原位
x = [0.5;1.5;2.5;0.5;1.5;2.5];
hit = diff(x) >= 1;
[j,count] = firstRun(hit,2);
last = NaN;
for k = 1:numel(count)
    if count(k) == 2
        last = k;
    end
end
disp(count.')
disp([j last])

%% 【14】 同一段电流换采样周期
for h = [1 0.5]
    t = (0:h:2).';
    x = 0.5+t;
    d = diff(x);
    rate = d./diff(t);
    j = firstRun(rate >= 1,2);
    fprintf('%g %g %g %g\n',h,d(1),rate(1),t(j+1))
end

%% 【15】 保持两秒要求不变
h = 0.5;
t = (0:h:2).';
x = 0.5+t;
d = diff(x);
rate = d./diff(t);
need = ceil(2/h);
j = firstRun(rate >= 1,need);
fprintf('%g %g %g %g\n',d)
fprintf('%g %g %g %g\n',rate)
disp([need j t(j+1)])

%% 【16】 R1 乱序的三行
R = [3 7;1 6;0 5];
[c,x] = placeFrames(R,4);
[first,w] = firstLevel(x);
fprintf('%g %g %g %g\n',c)
disp([nnz(w) first])

%% 【17】 D1 断点两边的增量
x = [0.5;1.5;NaN;2.5;3.5];
bad = diff(x(~isnan(x))) >= 1;
good = diff(x) >= 1;
disp(double(bad.'))
disp(double(good.'))
disp([firstRun(bad,2) firstRun(good,2)])

%% 【18】 P1 改动一帧后的连续次数
t = (0:4).';
for v = [5 7]
    x = 0.5*[1;3;5;v;7];
    [j,count] = firstRun(diff(x) >= 1,2);
    disp(count.')
    disp([j t(j+1)])
end

%% 【19】 P2 中间一次下降
h = 0.5;
t = (0:h:3.5).';
x = 0.5*[1;2;3;2;3;4;5;6];
rate = diff(x)./diff(t);
hit = rate >= 1;
[a,count] = firstRun(hit,2);
b = firstRun(hit,ceil(2/h));
fprintf('%g ',rate)
fprintf('\n')
fprintf('%g ',count*h)
fprintf('\n')
fprintf('%g %g\n',t(a+1),t(b+1))

%% 【20】 P3 全是故障与根本没收到
logs = {[0 -1;1 -1;2 -1],zeros(0,2)};
for k = 1:2
    [c,x] = placeFrames(logs{k},3);
    first = firstLevel(x);
    row = [nnz(~isnan(c)) nnz(c == -1) ...
        nnz(~isnan(x)) first];
    fprintf('%d %d %d %g\n',row)
end
