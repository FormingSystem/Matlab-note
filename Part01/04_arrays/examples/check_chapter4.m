%CHECK_CHAPTER4 核对章末各题的输入、回显与变式。
% 在第 4 章 examples 文件夹中运行，每组使用独立的工作区。
% SPDX-License-Identifier: Apache-2.0
format short
format compact
test_start
test_fill
test_pick
test_mask
test_tail
test_mean
test_both
test_counter
test_layout
test_peak
test_single
test_bias
test_run
test_tie
test_delta
test_minus
disp('CHAPTER4_OK')

function test_start
    disp([newline '【第四行的两种来历】'])
    disp(">> A = [1 2;3 4;5 6];")
    A = [1 2;3 4;5 6];
    disp(">> B = A;")
    B = A;
    disp(">> A(4,2) = 9")
    A(4,2) = 9
    disp(">> B(4,:) = [0 9]")
    B(4,:) = [0 9]
    disp(">> same = isequal(A,B)")
    same = isequal(A,B)
    assert(same && ...
        isequal(A(4,:),[0 9]))
end

function test_fill
    disp([newline '【R1　收到几帧】'])
    disp(">> t = 0:2:6")
    t = 0:2:6
    disp(">> D = zeros(4,2);")
    D = zeros(4,2);
    disp(">> D(1,:) = [0 0];")
    D(1,:) = [0 0];
    disp(">> D(2,:) = [2 5]")
    D(2,:) = [2 5]
    disp(">> used = 2;")
    used = 2;
    disp(">> shape = size(D)")
    shape = size(D)
    disp(">> slots = numel(D)")
    slots = numel(D)
    disp(">> records = D(1:used,:)")
    records = D(1:used,:)
    assert(isequal(t,[0 2 4 6]) && ...
        isequal(shape,[4 2]) && ...
        slots == 8 && ...
        isequal(records,[0 0;2 5]))
end

function test_pick
    disp([newline '【R2　行号与减数】'])
    disp(">> A = [1 2;3 4;5 6];")
    A = [1 2;3 4;5 6];
    disp(">> p = A(4)")
    p = A(4)
    disp(">> q = A(2,end)")
    q = A(2,end)
    disp(">> S = A([3 1],:)")
    S = A([3 1],:)
    disp(">> byRow = S - [1;2]")
    byRow = S - [1;2]
    disp(">> byCol = S - [1 2]")
    byCol = S - [1 2]
    assert(p == 2 && ...
        q == 4 && ...
        isequal(byRow,[4 5;-1 0]) && ...
        isequal(byCol,[4 4;0 0]) && ...
        A(1) == 1)
end

function test_mask
    disp([newline '【R3　替换后还可以沿用旧条件吗】'])
    disp(">> v = [0 5 5];")
    v = [0 5 5];
    disp(">> nz = find(v)")
    nz = find(v)
    disp(">> [~,idx] = max(v)")
    [~,idx] = max(v)
    disp(">> ok = v >= 0;")
    ok = v >= 0;
    disp(">> v(2) = -1;")
    v(2) = -1;
    disp(">> old = v(ok)")
    old = v(ok)
    disp(">> ok = v >= 0;")
    ok = v >= 0;
    disp(">> nowValid = v(ok)")
    nowValid = v(ok)
    disp(">> pos = find(ok)")
    pos = find(ok)
    assert(isequal(nz,[2 3]) && ...
        idx == 2 && ...
        isequal(old,[0 -1 5]) && ...
        isequal(nowValid,[0 5]) && ...
        isequal(pos,[1 3]))
end

function test_tail
    disp([newline '【R4　跨过批次的记录】'])
    disp(">> a = [0 2 1]; b = [5 3 7];")
    a = [0 2 1]; b = [5 3 7];
    disp(">> n = 2*floor(numel(a)/2);")
    n = 2*floor(numel(a)/2);
    disp(">> first = reshape(a(1:n),2,[]).'")
    first = reshape(a(1:n),2,[]).'
    disp(">> tail = a(n+1:end)")
    tail = a(n+1:end)
    disp(">> buf = [tail b]")
    buf = [tail b]
    disp(">> rest = reshape(buf,2,[]).'")
    rest = reshape(buf,2,[]).'
    disp(">> D = [first;rest]")
    D = [first;rest]
    assert(n == 2 && ...
        tail == 1 && ...
        isequal(D,[0 2;1 5;3 7]))
end

function test_mean
    disp([newline '【R5　平均值的方向】'])
    disp(">> U = [7 2;3 8;4 5;6 1];")
    U = [7 2;3 8;4 5;6 1];
    disp(">> channel = mean(U,1)")
    channel = mean(U,1)
    disp(">> frame = mean(U,2)")
    frame = mean(U,2)
    disp(">> one = U(1,:);")
    one = U(1,:);
    disp(">> auto = mean(one)")
    auto = mean(one)
    disp(">> fixed = mean(one,1)")
    fixed = mean(one,1)
    assert(isequal(channel,[5 4]) && ...
        isequal(frame,[4.5;5.5;4.5;3.5]) && ...
        auto == 4.5 && ...
        isequal(fixed,[7 2]))
end

function test_both
    disp([newline '【R5　同一帧还是不同帧】'])
    disp(">> U = [7 2;3 8;4 5;6 1];")
    U = [7 2;3 8;4 5;6 1];
    disp(">> above = U >= 7;")
    above = U >= 7;
    disp(">> ever = any(above,1)")
    ever = any(above,1)
    disp(">> sameFrame = all(above,2)")
    sameFrame = all(above,2)
    disp(">> each = all(ever)")
    each = all(ever)
    disp(">> together = any(sameFrame)")
    together = any(sameFrame)
    assert(each && ...
        ~together && ...
        isequal(sameFrame,false(4,1)))
end

function test_counter
    disp([newline '【R5　均值相同的两组数据】'])
    disp(">> U = [4 4;4 4];")
    U = [4 4;4 4];
    disp(">> V = [3 5;5 3];")
    V = [3 5;5 3];
    disp(">> channels = [mean(U,1);mean(V,1)]")
    channels = [mean(U,1);mean(V,1)]
    disp(">> frames = [mean(U,2) mean(V,2)]")
    frames = [mean(U,2) mean(V,2)]
    disp(">> hitU = find(all(U >= 4,2))")
    hitU = find(all(U >= 4,2))
    disp(">> hitV = find(all(V >= 4,2))")
    hitV = find(all(V >= 4,2))
    assert(isequal(channels,4*ones(2)) && ...
        isequal(frames,channels) && ...
        isequal(hitU,[1;2]) && ...
        isempty(hitV))
end

function test_layout
    disp([newline '【P1　两种读法】'])
    disp(">> buf = [0 1 4 8 0 -1 7 7];")
    buf = [0 1 4 8 0 -1 7 7];
    disp(">> D = reshape(buf,[],2)")
    D = reshape(buf,[],2)
    disp(">> alt = reshape(buf,2,[]).'")
    alt = reshape(buf,2,[]).'
    disp(">> dims = [size(D);size(alt)]")
    dims = [size(D);size(alt)]
    assert(isequal(D,[0 0;1 -1;4 7;8 7]) && ...
        isequal(alt,[0 1;4 8;0 -1;7 7]) && ...
        isequal(dims,[4 2;4 2]))
end

function test_peak
    disp([newline '【P1　保留全部峰时】'])
    disp(">> buf = [0 1 4 8 0 -1 7 7];")
    buf = [0 1 4 8 0 -1 7 7];
    disp(">> D = reshape(buf,[],2);")
    D = reshape(buf,[],2);
    disp(">> ok = D(:,2) ~= -1;")
    ok = D(:,2) ~= -1;
    disp(">> id = find(ok);")
    id = find(ok);
    disp(">> v = D(ok,2);")
    v = D(ok,2);
    disp(">> r = id(v == max(v));")
    r = id(v == max(v));
    disp(">> pairs = [id v]")
    pairs = [id v]
    disp(">> answer = [r D(r,1)]")
    answer = [r D(r,1)]
    assert(isequal(pairs,[1 0;3 7;4 7]) && ...
        isequal(answer,[3 4;4 8]))
end

function test_single
    disp([newline '【P1　第七项故障】'])
    disp(">> buf = [0 1 4 8 0 -1 7 7];")
    buf = [0 1 4 8 0 -1 7 7];
    disp(">> buf(7) = -1;")
    buf(7) = -1;
    disp(">> D = reshape(buf,[],2);")
    D = reshape(buf,[],2);
    disp(">> ok = D(:,2) ~= -1;")
    ok = D(:,2) ~= -1;
    disp(">> id = find(ok);")
    id = find(ok);
    disp(">> v = D(ok,2);")
    v = D(ok,2);
    disp(">> r = id(v == max(v));")
    r = id(v == max(v));
    disp(">> pairs = [id v]")
    pairs = [id v]
    disp(">> answer = [r D(r,1)]")
    answer = [r D(r,1)]
    assert(isequal(pairs,[1 0;4 7]) && ...
        isequal(answer,[4 8]))
end

function test_bias
    disp([newline '【P2　保留原帧号和合成值】'])
    disp(">> raw = [0 1 7 1 -1 13 4 6 8 8 7 6];")
    raw = [0 1 7 1 -1 13 4 6 8 8 7 6];
    disp(">> D = reshape(raw,3,[]).'")
    D = reshape(raw,3,[]).'
    disp(">> ok = all(D(:,2:3) ~= -1,2);")
    ok = all(D(:,2:3) ~= -1,2);
    disp(">> id = find(ok);")
    id = find(ok);
    disp(">> U = D(ok,2:3) - [1 2];")
    U = D(ok,2:3) - [1 2];
    disp(">> y = U * [0.5;0.5];")
    y = U * [0.5;0.5];
    disp(">> report = [id U y]")
    report = [id U y]
    assert(isequal(report,[1 0 5 2.5;3 5 6 5.5;4 6 4 5]))
end

function test_run
    disp([newline '【P2　清单 4.14】'])
    id = []; when = []; report = []; peaks = [];
    disp(">> dual_check")
    dual_check
    assert(isequal(id,[1;3;4]) && ...
        when == 4 && ...
        isequal(report,[1 0 5 2.5;3 5 6 5.5;4 6 4 5]) && ...
        isequal(peaks,[3 4]))
end

function test_tie
    disp([newline '【P2　改动第三帧的乙路】'])
    disp(">> raw = [0 1 7 1 -1 13 4 6 8 8 7 6];")
    raw = [0 1 7 1 -1 13 4 6 8 8 7 6];
    disp(">> raw(9) = 7;")
    raw(9) = 7;
    disp(">> D = reshape(raw,3,[]).';")
    D = reshape(raw,3,[]).';
    disp(">> ok = all(D(:,2:3) ~= -1,2);")
    ok = all(D(:,2:3) ~= -1,2);
    disp(">> id = find(ok);")
    id = find(ok);
    disp(">> U = D(ok,2:3) - [1 2];")
    U = D(ok,2:3) - [1 2];
    disp(">> y = U * [0.5;0.5];")
    y = U * [0.5;0.5];
    disp(">> report = [id U y]")
    report = [id U y]
    disp(">> r = id(y == max(y));")
    r = id(y == max(y));
    disp(">> peaks = [r D(r,1)]")
    peaks = [r D(r,1)]
    disp(">> when = D(id(all(U >= 5,2)),1)")
    when = D(id(all(U >= 5,2)),1)
    assert(isequal(id,[1;3;4]) && ...
        when == 4 && ...
        isequal(peaks,[3 4;4 8]) && ...
        isequal(report,[1 0 5 2.5;3 5 5 5;4 6 4 5]))
end

function test_delta
    disp([newline '【P3　同一时刻相减】'])
    disp(">> observed = [3;6;7];")
    observed = [3;6;7];
    disp(">> predicted = [3 5 7];")
    predicted = [3 5 7];
    disp(">> allPairs = observed - predicted")
    allPairs = observed - predicted
    disp(">> delta = observed - predicted.'")
    delta = observed - predicted.'
    disp(">> index = find(abs(delta) >= 1)")
    index = find(abs(delta) >= 1)
    disp(">> strict = find(abs(delta) > 1)")
    strict = find(abs(delta) > 1)
    assert(isequal(allPairs,[0 -2 -4;3 1 -1;4 2 0]) && ...
        isequal(delta,[0;1;0]) && ...
        isequal(index,2) && ...
        isempty(strict))
end

function test_minus
    disp([newline '【P3　把第二次观测改为 4】'])
    disp(">> observed = [3;6;7];")
    observed = [3;6;7];
    disp(">> predicted = [3 5 7];")
    predicted = [3 5 7];
    disp(">> observed(2) = 4;")
    observed(2) = 4;
    disp(">> delta = observed - predicted.'")
    delta = observed - predicted.'
    disp(">> positive = find(delta >= 1)")
    positive = find(delta >= 1)
    disp(">> index = find(abs(delta) >= 1)")
    index = find(abs(delta) >= 1)
    assert(isequal(delta,[0;-1;0]) && ...
        isempty(positive) && ...
        isequal(index,2))
end
