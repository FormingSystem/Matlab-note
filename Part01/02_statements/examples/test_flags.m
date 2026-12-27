% SPDX-License-Identifier: Apache-2.0
% 第 2.7 节独立回归。仅需基础 MATLAB，直接运行本文件。
% 先运行完整读者清单，再独立检查教学反例和相邻条件。
run(fullfile(fileparts(mfilename('fullpath')),'frame_flags.m'))
assert(isequal(firstHit,true))
assert(isequal(alarm,logical([0;1;1;1])) && islogical(alarm))
assert(isequal(exactlyOne,logical([0;1;1;0])) && islogical(exactlyOne))
assert(isequal(both,logical([0;0;0;1])) && islogical(both))
assert(isequal(pairs,logical([1 0;1 1])))
assert(isequal(matched,true(2,1)))
assert(isequal(valid,logical([0;1;0;1;0])))
assert(isequal(invalid,logical([1;0;1;0;1])) && islogical(invalid))
assert(islogical(packetOK) && packetOK)
assert(~lamp && alarmLamp)
assert(~hit && retry)
disp('FRAME_FLAGS_OK')

% 两元素的比较结果不能直接用作短路或的左项。
v = [3 1];
assert(isequal(v >= 3,logical([1 0])) && isequal(size(v >= 3),[1 2]))
try
    bad = (v >= 3) || (v < 0);
    error('logic:ExpectedScalarError','短路或接受了非标量左项')
catch e
    assert(contains(e.message,'&&') && contains(e.message,'||'))
    disp(e.identifier)
    disp(e.message)
end
assert(any(v >= 3) && ~all(v >= 3))
assert(all((v >= 0) & (v <= 255) & (v == fix(v))))
disp('VECTOR_OK')

% 仅改变形状或真假组合，核对德摩根律和非零转换。
code = [-1; 0; 2.5; 255; 256];
inRange = (code >= 0) & (code <= 255);
whole = code == fix(code);
assert(isa(code,'double'))
assert(isequal(inRange,logical([0;1;1;1;0])))
assert(isequal(whole,logical([1;1;0;1;1])))
assert(isequal(inRange & whole,valid))
assert(isequal(~code,logical([0;1;0;0;0])))
assert(isequal(code ~= -1,logical([0;1;1;1;1])))
assert(isequal(code ~= -1,~(code == -1)))
assert(isequal(~valid,(~inRange) | (~whole)))
assert(isequal(~(inRange | whole),(~inRange) & (~whole)))
assert(isequal(~allGood,allBad))
assert(isequal(~allBad,allGood))
assert(isequal(size(~valid),size(code)))
assert(any(~valid) && any(valid))
assert(~any(allBad) && ~all(allBad))
assert(all(allGood) && any(allGood))
disp('NEGATION_OK')

% 同一个位置同时满足范围和整数条件。
for code = [-1 0 2.5; 256 256 256]
    lo = code >= 0;
    hi = code <= 255;
    inRange = lo & hi;
    whole = code == fix(code);
    assert(any(lo) && any(hi))
    assert(any(inRange) == (code(1) >= 0))
    assert(any(inRange & whole) == (code(1) == 0))
    assert((any(inRange) && any(whole)) == (code(1) >= 0))
end
disp('SAME_FRAME_OK')

% 分别测试空包、一项合法零、上下端点、混合、全坏以及只有一个小数的输入。
packets = {[],0,[0 255],[-1 0],[-1 256],2.5,[2.5 256],[3 1],[255 256]};
wantSome = logical([0 1 1 1 0 0 0 1 1]);
wantAll  = logical([0 1 1 0 0 0 0 1 0]);
for k = 1:numel(packets)
    v = packets{k};
    ok = (v >= 0) & (v <= 255) & (v == fix(v));
    assert(islogical(ok) && isequal(size(ok),size(v)))
    assert(any(ok) == wantSome(k))
    assert((~isempty(v) && all(ok)) == wantAll(k))
    direct = false;
    if ok
        direct = true;
    end
    assert(direct == wantAll(k))
end
assert(isequal([any([]) all([]) isempty([])],logical([0 1 1])))
assert(isequal([any(0) all(0) isempty(0)],logical([0 0 0])))
disp('REDUCTION_OK')

% 每组用恰能区分两种分组的输入检测默认优先级。
temp = 79;
assert(isequal([~temp >= 80, ~(temp >= 80)],logical([0 1])))
assert(isequal([false & 2 < 3, (false & 2) < 3],logical([0 1])))
assert(isequal([true | false & false, (true | false) & false],logical([1 0])))
assert(isequal([true | false && false, true | (false && false)],logical([0 1])))
assert(isequal([true || false && false, (true || false) && false],logical([1 0])))
disp('PRECEDENCE_OK')

% 普通赋值中单个运算符不会跳过首项，赋值失败保留旧值。
v = [];
hit = true;
retry = false;
try
    hit = ~isempty(v) & (v(1) >= 3);
    error('logic:UnsafeAnd','单个与号没有触发越界')
catch e
    assert(strcmp(e.identifier,'MATLAB:badsubscript'))
    disp(e.identifier)
    disp(e.message)
end
assert(hit)
try
    retry = isempty(v) | (v(1) < 3);
    error('logic:UnsafeOr','单个或号没有触发越界')
catch e
    assert(strcmp(e.identifier,'MATLAB:badsubscript'))
    disp(e.identifier)
    disp(e.message)
end
assert(~retry)
disp('ASSIGNMENT_ERRORS_OK')

% 只改变使用位置。空包、首码恰好达标、第二码才达标。
for example = {[],[3 1],[1 3]}
    v = example{1};
    hit = false;
    if ~isempty(v) & (v(1) >= 3)
        hit = true;
    end
    retry = false;
    if isempty(v) | (v(1) < 3)
        retry = true;
    end
    explicitHit = ~isempty(v) && (v(1) >= 3);
    explicitRetry = isempty(v) || (v(1) < 3);
    assert(hit == explicitHit && retry == explicitRetry)
    assert(hit == isequal(v,[3 1]) && retry == ~hit)
    [hit retry explicitHit explicitRetry]
end
disp('IF_SHORT_CIRCUIT_OK')
disp('【2.7.5　练习一、二】')
A = [false;true]; B = [true false];
disp(A | B)
B = [true;false]; disp(A | B)
x = [0 1 255]; disp((x > 0) & (x < 255)); disp((x >= 0) & (x <= 255))
disp('【2.7.5　练习三】')
for sample = {[],0,[-1 0 2.5]}
    v = sample{1};
    valid = (v >= 0) & (v <= 255) & (v == fix(v))
    hasGood = any(valid)
    packetOK = ~isempty(v) && all(valid)
end
disp('【2.7.5　练习四】')
for sample = {[],[3 1],[1 3]}
    v = sample{1};
    retry = isempty(v) || v(1)<3
end
disp('LOGIC27_OK')
