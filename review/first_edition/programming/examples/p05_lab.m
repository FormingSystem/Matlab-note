% 第 5 章　从边界选择到逐帧调试，基础 MATLAB R2026b。
% 同一文件夹须有 first_alarm.m 与 last_valid.m。数据均为模拟值。
% SPDX-License-Identifier: Apache-2.0

% 5.1 边界和短路。先用标量写出各段，再与整组计算比较。
delta = [-1 0 0.9 1];
retry = abs(delta) >= 1;
u = [-3 -2 0 4 6];
shown = zeros(size(u));
for k = 1:numel(u)
    if u(k) < -2
        shown(k) = -2;
    elseif u(k) > 4
        shown(k) = 4;
    else
        shown(k) = u(k);
    end
end
assert(isequal(retry,[true false false true]))
assert(isequal(shown,[-2 -2 0 4 4],min(max(u,-2),4)))
fprintf('boundary: retry=%s, shown=%s mm\n',mat2str(retry),mat2str(shown))
v = [];
hasHit = ~isempty(v) && v(1) >= 3;
fault = '';
try
    bad = ~isempty(v) & v(1) >= 3;
catch problem
    fault = problem.identifier;
end
assert(~hasHit && strcmp(fault,'MATLAB:badsubscript'))
fprintf('empty: short=%d, elementwise=%s\n',hasHit,fault)

% 每项独立判断，逻辑下标可以保留原来的位置。
v = [3 1 5];
y = v;
y(v<3) = 0;
assert(isequal(y,[3 0 5]) && isequal(v,[3 1 5]))
fprintf('independent: original=%s, output=%s\n',mat2str(v),mat2str(y))

% 5.2 观察循环变量每一轮拿到的列。
A = [1 2;3 4];
s = 0;
for k = A
    s = s + k;
    fprintf('column: k=%s, s=%s\n',mat2str(k),mat2str(s))
end
assert(isequal(s,[3;7]))

% 三帧的两个目标。第一次只需帧号，第二次要时刻和完整计数。
c = [3 3 3];
count = 0;
firstIndex = NaN;
for k = 1:numel(c)
    if c(k) >= 3
        count = count + 1;
    else
        count = 0;
    end
    if count == 2
        firstIndex = k;
        break
    end
end
assert(k == 2 && firstIndex == 2)
[first,counts] = first_alarm([0;1;2],[3;3;3]);
assert(first == 1 && isequal(counts,[1;2;3]))
fprintf('three: frame=%d, time=%g s, counts=%s\n',firstIndex,first,mat2str(counts))
[firstAgain,history] = first_alarm([0;1;2;3;4],[3;4;-1;5;6]);
assert(firstAgain == 1 && isequal(history,[1;2;0;1;2]))
fprintf('two runs: first=%g s, counts=%s\n',firstAgain,mat2str(history))

% 5.3 比较匿名函数创建时的值和本次传入的值。
V = 3.3;
R = 1e3;
C = 10e-6;
tau = R*C;
voltage = @(s) V.*(1-exp(-s./tau));
C = 20e-6;
tau = R*C;
oldCurve = voltage(10e-3);
atTau = @(s,T) V.*(1-exp(-s./T));
newCurve = atTau(10e-3,tau);
assert(abs(oldCurve-V*(1-exp(-1))) < 1e-12)
assert(abs(newCurve-V*(1-exp(-0.5))) < 1e-12)
fprintf('charge: captured=%.4f V, argument=%.4f V\n',oldCurve,newCurve)

% 先转换码值再拼接，避免把 300 秒降为 uint8 能保存的 255。
seconds = [0;300];
codes = uint8([1;3]);
[mixed,nMixed] = tail_frame(seconds,codes);
[fixed,nFixed] = tail_frame(seconds,double(codes));
assert(isa(mixed,'uint8') && isequal(mixed,uint8([255 3])) && nMixed == 2)
assert(isa(fixed,'double') && isequal(fixed,[300 3]) && nFixed == 2)
assert(isequal(double(mixed),[255 3]))
fprintf('types: %s=%s, %s=%s, counts=[%d %d]\n',class(mixed),mat2str(mixed),class(fixed),mat2str(fixed),nMixed,nFixed)

% 只把首码改为 3，同一包内两次数到 2，仍须保留首次的 1 秒。
t = [0;1;2;3;5];
c = [3;3;-1;5;7];
[first,history] = first_alarm(t,c);
assert(first == 1 && isequal(history,[1;2;0;1;2]))
fprintf('changed: first=%g s, counts=%s\n',first,mat2str(history))

% 5.4 在脚本中复算一次调试位置，与真实函数返回的整列比较。
t = [0;1;2;3;5];
c = [1;3;-1;5;7];
[alarmTime,streak] = first_alarm(t,c);
ok = c ~= -1;
[early,shortHistory] = first_alarm(t(ok),c(ok));
count = 0;
for k = 1:numel(c)
    before = count;
    if c(k) >= 3
        count = count + 1;
    else
        count = 0;
    end
    fprintf('frame=%d, time=%g s, code=%g, before=%d, after=%d\n',k,t(k),c(k),before,count)
    assert(count == streak(k))
end
assert(alarmTime == 5 && isequal(streak,[0;1;0;1;2]))
assert(early == 3 && isequal(shortHistory,[0;1;2;3]))
fprintf('replay: original=%g s, filtered=%g s\n',alarmTime,early)

% 全故障时，初稿取末行会失败。改写后可以区分有效零码和空结果。
[row,n] = tail_frame(0,0);
assert(isequal(row,[0 0]) && n == 1)
failureBoth = '';
try
    [row,n] = tail_frame(0,-1);
catch problem
    failureBoth = problem.identifier;
end
assert(strcmp(failureBoth,'MATLAB:badsubscript') && isequal(row,[0 0]) && n == 1)
fprintf('tail: both outputs=%s, previous n=%d\n',failureBoth,n)
failure = '';
try
    [~,n] = tail_frame(0,-1);
catch problem
    failure = problem.identifier;
end
assert(strcmp(failure,'MATLAB:badsubscript') && n == 1)
assert(strcmp(failure,failureBoth))
fprintf('tail: ignored first output=%s, previous n=%d\n',failure,n)
[row0,n0] = last_valid(zeros(0,2));
[row1,n1] = last_valid([0 -1;1 -1]);
[row2,n2] = last_valid([0 0;1 -1]);
assert(isequal(size(row0),[0 2]) && n0 == 0)
assert(isequal(size(row1),[0 2]) && n1 == 0)
assert(isequal(row2,[0 0]) && n2 == 1)
fprintf('last: empty=%s, faults=%s, valid=%s, n=%d\n',mat2str(size(row0)),mat2str(size(row1)),mat2str(row2),n2)
timeProblem = '';
codeProblem = '';
try
    last_valid([0 3;0 4]);
catch problem
    timeProblem = problem.message;
end
try
    last_valid([0 3;1 3.5]);
catch problem
    codeProblem = problem.message;
end
assert(contains(timeProblem,'时刻必须严格递增'))
assert(contains(codeProblem,'码值必须为 -1 或非负整数'))
assert(isequal(last_valid([0 3;1 4]),[1 4]))
fprintf('time: %s\ncode: %s\n',timeProblem,codeProblem)

% 章末题，核对首次达到两帧时的帧号和跨包连续性。
assert(isequal([alarm_index([5 4 5 5]) alarm_index([5 5 5 5]) alarm_index(5)],[4 2 0]))
[one,carry] = count_packet([1 3],0);
[two,final] = count_packet([5 -1 7],carry);
assert(isequal(one,[0 1]) && isequal(two,[2 0 1]) && final == 1)
fprintf('packets: first=%s, carry=%d, second=%s\n',mat2str(one),carry,mat2str(two))
disp('P05_LAB_OK')

function [row,n] = tail_frame(t,c)
    ok = c ~= -1;
    rows = [t(ok) c(ok)];
    n = size(rows,1);
    row = rows(end,:);
end

function first = alarm_index(code)
    first = 0;
    count = 0;
    for k = 1:numel(code)
        if code(k) >= 5
            count = count+1;
        else
            count = 0;
        end
        if count == 2
            first = k;
            break
        end
    end
end

function [history,count] = count_packet(code,count)
    history = zeros(size(code));
    for k = 1:numel(code)
        if code(k) >= 3
            count = count+1;
        else
            count = 0;
        end
        history(k) = count;
    end
end
