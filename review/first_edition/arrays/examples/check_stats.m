%CHECK_STATS 按课核对 4.6 的输入、结果与反例。
% 在第 4 章 examples 文件夹中运行。各课只用基础 MATLAB。
% SPDX-License-Identifier: Apache-2.0
format short
format compact
lesson1
lesson2
lesson3
lesson4
lesson5
lesson6
disp('STATS46_OK')

function lesson1
    disp([newline '【4.6.1　同一张贡献表的两种求和】'])
    disp(">> U = [1 0;2 1]; w = [0.25;0.75];")
    U = [1 0;2 1]; w = [0.25;0.75];
    disp(">> parts = U .* w.'")
    parts = U .* w.'
    disp(">> byChannel = sum(parts,1)")
    byChannel = sum(parts,1)
    disp(">> byFrame = sum(parts,2)")
    byFrame = sum(parts,2)
    disp(">> U*w")
    U*w
    assert(isequal(parts,[0.25 0;0.5 0.75]) && isequal(byChannel,[0.75 0.75]) && isequal(byFrame,ans,[0.25;1.25]))
    disp([newline '【4.6.1　两次求和与整表求和】'])
    disp(">> parts = [0.25 0;0.50 0.75];")
    parts = [0.25 0;0.50 0.75];
    disp(">> parts(:)")
    parts(:)
    disp(">> sum(parts(:))")
    sum(parts(:))
    disp(">> sum(sum(parts,1),2)")
    sum(sum(parts,1),2)
    disp(">> size(sum(parts,2))")
    size(sum(parts,2))
    assert(isequal(parts(:),[.25;.5;0;.75]) && sum(parts(:))==1.5 && sum(sum(parts,1),2)==1.5 && isequal(ans,[2 1]))
end

function lesson2
    disp([newline '【4.6.2　四帧两路，按通道与按帧求平均】'])
    disp(">> U = [10 12;20 22;30 32;40 42];")
    U = [10 12;20 22;30 32;40 42];
    disp(">> meanChannel = mean(U,1)")
    meanChannel = mean(U,1)
    disp(">> meanFrame = mean(U,2)")
    meanFrame = mean(U,2)
    disp(">> sum(U,2)")
    sum(U,2)
    disp(">> sum(U,1) / size(U,1)")
    sum(U,1) / size(U,1)
    assert(isequal(meanChannel,ans,[25 27]) && isequal(meanFrame,[11;21;31;41]) && isequal(sum(U,2),[22;42;62;82]))
    disp([newline '【4.6.2　最后一批只剩一帧】'])
    disp(">> U = [10 12;20 22;30 32;40 42];")
    U = [10 12;20 22;30 32;40 42];
    disp(">> mean(U)")
    mean(U)
    disp(">> U = U(1,:)")
    U = U(1,:)
    disp(">> mean(U)")
    mean(U)
    disp(">> mean(U,1)")
    mean(U,1)
    disp(">> sum(U)")
    sum(U)
    assert(isequal(U,[10 12],mean(U,1)) && mean(U)==11 && ans==22 && isequal(sum(U,1),U))
    assert(isequal(mean([10 12;20 22;30 32;40 42]),[25 27]))
    disp([newline '【4.6.2　回算恢复后的三帧输入】'])
    disp(">> X = [2 3;4 4;1 4];")
    X = [2 3;4 4;1 4];
    disp(">> mean(X,1)")
    mean(X,1)
    disp(">> mean(X,2)")
    mean(X,2)
    disp(">> mean(X(:))")
    mean(X(:))
    assert(isequal(mean(X,1),[7/3 11/3]) && isequal(mean(X,2),[2.5;4;2.5]) && ans==3)
end

function lesson3
    disp([newline '【4.6.3　下标和采样时刻】'])
    disp(">> t = [0 0.5 2]; v = [2 7 6];")
    t = [0 0.5 2]; v = [2 7 6];
    disp(">> [peak,idx] = max(v)")
    [peak,idx] = max(v)
    disp(">> when = t(idx)")
    when = t(idx)
    disp(">> [~,k] = max(v)")
    [~,k] = max(v)
    assert(peak==7 && idx==2 && when==0.5 && k==idx)
    disp([newline '【4.6.3　指定维度与逐项比较】'])
    disp(">> U = [10 12;20 22;30 32;40 42];")
    U = [10 12;20 22;30 32;40 42];
    disp(">> peakChannel = max(U,[],1)")
    peakChannel = max(U,[],1)
    disp(">> peakFrame = max(U,[],2)")
    peakFrame = max(U,[],2)
    disp(">> max(U,2)")
    max(U,2)
    assert(isequal(peakChannel,[40 42]) && isequal(peakFrame,[12;22;32;42]) && isequal(ans,U) && isequal(max([1 4],2),[2 4]))
    disp([newline '【4.6.3　行号与通道号】'])
    disp(">> U = [2 7;9 4;5 8]; t = [0 0.5 2];")
    U = [2 7;9 4;5 8]; t = [0 0.5 2];
    disp(">> [p,r] = max(U,[],1)")
    [p,r] = max(U,[],1)
    disp(">> t(r)")
    t(r)
    disp(">> [q,c] = max(U,[],2)")
    [q,c] = max(U,[],2)
    assert(isequal(p,[9 8]) && isequal(r,[2 3]) && isequal(t(r),[0.5 2]) && isequal(q,[7;9;8]) && isequal(c,[2;1;2]))
    disp([newline '【4.6.3　把行号错当通道号】'])
    disp(">> U = [2 7;9 4;5 8];")
    U = [2 7;9 4;5 8];
    disp(">> [p,r] = max(U,[],1);")
    [p,r] = max(U,[],1);
    disp(">> U(1,r(2))")
    try
        U(1,r(2))
        error('stats:MissingFailure','此处本应发生列下标越界。')
    catch problem
        assert(strcmp(problem.identifier,'MATLAB:badsubscript'))
        disp(problem.identifier)
        disp(problem.message)
    end
    assert(U(r(2),2)==8 && U(2,c(2))==9 && U(1,r(1))==7)
end

function lesson4
    disp([newline '【4.6.4　首个位置与所有峰时】'])
    disp(">> t = [0 0.5 2]; v = [2 7 7];")
    t = [0 0.5 2]; v = [2 7 7];
    disp(">> [peak,k] = max(v)")
    [peak,k] = max(v)
    disp(">> hit = v == peak")
    hit = v == peak
    disp(">> t(k)")
    t(k)
    disp(">> t(hit)")
    t(hit)
    assert(peak==7 && k==2 && isequal(hit,[false true true]) && isequal(ans,[.5 2]))
    disp([newline '【4.6.4　记录次序改变后查最早峰时】'])
    disp(">> t = [0 2 0.5]; v = [2 7 7];")
    t = [0 2 0.5]; v = [2 7 7];
    disp(">> [p,k] = max(v);")
    [p,k] = max(v);
    disp(">> t(k)")
    t(k)
    disp(">> t(v == p)")
    t(v == p)
    disp(">> min(t(v == p))")
    min(t(v == p))
    assert(t(k)==2 && isequal(t(v==p),[2 .5]) && ans==.5)
    disp([newline '【4.6.4　两处峰值不能拼成一个交点】'])
    disp(">> U = [0 9;9 0];")
    U = [0 9;9 0];
    disp(">> [~,i] = max(max(U,[],2))")
    [~,i] = max(max(U,[],2))
    disp(">> [~,j] = max(max(U,[],1))")
    [~,j] = max(max(U,[],1))
    disp(">> U(i,j)")
    U(i,j)
    disp(">> [r,c] = find(U == max(U(:)));")
    [r,c] = find(U == max(U(:)));
    disp(">> [r c]")
    [r c]
    assert(i==1 && j==1 && U(i,j)==0 && isequal(ans,[2 1;1 2]))
    assert(isequal(U(r,c),[9 0;0 9]))
    disp([newline '【4.6.4　筛选后从有效行回到原帧】'])
    disp(">> D = [0 1;1 3;2 -1;3 5;5 7];")
    D = [0 1;1 3;2 -1;3 5;5 7];
    disp(">> ok = D(:,2) ~= -1; id = find(ok);")
    ok = D(:,2) ~= -1; id = find(ok);
    disp(">> v = D(ok,2);")
    v = D(ok,2);
    disp(">> [p,k] = max(v)")
    [p,k] = max(v)
    disp(">> id(k)")
    id(k)
    disp(">> D(k,:)")
    D(k,:)
    disp(">> D(id(k),:)")
    D(id(k),:)
    assert(p==7 && k==4 && id(k)==5 && isequal(D(k,:),[3 5]) && isequal(ans,[5 7]))
end

function lesson5
    disp([newline '【4.6.5　超限标记按两个方向合并】'])
    disp(">> U = [7 3;4 8;5 2];")
    U = [7 3;4 8;5 2];
    disp(">> hit = U >= 7")
    hit = U >= 7
    disp(">> ever = any(hit,1)")
    ever = any(hit,1)
    disp(">> together = all(hit,2)")
    together = all(hit,2)
    disp(">> [all(ever) any(together)]")
    [all(ever) any(together)]
    assert(isequal(hit,logical([1 0;0 1;0 0])) && all(ever) && ~any(together) && isequal(ans,[true false]))
    disp([newline '【4.6.5　只改一个读数再判断】'])
    disp(">> U = [7 3;4 8;5 2]; t = [0;0.5;2];")
    U = [7 3;4 8;5 2]; t = [0;0.5;2];
    disp(">> U(1,2) = 7;")
    U(1,2) = 7;
    disp(">> hit = U >= 7;")
    hit = U >= 7;
    disp(">> [all(any(hit,1)) any(all(hit,2))]")
    [all(any(hit,1)) any(all(hit,2))]
    disp(">> t(all(hit,2))")
    t(all(hit,2))
    disp(">> [any(hit,2) all(hit,2)]")
    [any(hit,2) all(hit,2)]
    assert(isequal(any(hit,2),[true;true;false]) && all(any(hit,1)) && any(all(hit,2)) && isequal(t(all(hit,2)),0) && isequal(ans,logical([1 1;1 0;0 0])))
    assert(hit(1,1) && hit(1,2))
    assert(isequal(hit(:,1) & hit(:,2),all(hit,2)))
    disp([newline '【4.6.5　保留列数的空表与空数组】'])
    disp(">> U = zeros(0,2); ok = U < 7;")
    U = zeros(0,2); ok = U < 7;
    disp(">> size(U)")
    size(U)
    disp(">> any(ok,1)")
    any(ok,1)
    disp(">> all(ok,1)")
    all(ok,1)
    disp(">> size([])")
    size([])
    disp(">> [all([]) all(ok(:)) ~isempty(U) && all(ok(:))]")
    [all([]) all(ok(:)) ~isempty(U) && all(ok(:))]
    assert(isequal(size(U),[0 2]) && isequal(any(ok,1),[false false]) && isequal(all(ok,1),[true true]) && isequal(ans,[true true false]))
    U = [0 0];
    assert(~isempty(U) && all(U(:) < 7))
end

function lesson6
    avg = []; peaks = []; when = []; D = [];
    disp([newline '【4.6.6　复习题一，改成单通道】'])
    disp(">> U = [4;6;8];")
    U = [4;6;8];
    disp(">> [mean(U,2) max(U,[],2) max(U,2)]")
    [mean(U,2) max(U,[],2) max(U,2)]
    assert(isequal(ans,[4 4 4;6 6 6;8 8 8]))
    disp(">> U(2) = 1;")
    U(2) = 1;
    disp(">> [mean(U,2) max(U,[],2) max(U,2)]")
    [mean(U,2) max(U,[],2) max(U,2)]
    assert(isequal(ans,[4 4 4;1 1 2;8 8 8]))
    disp([newline '【4.6.6　复习题二，每帧都有报警】'])
    disp(">> U = [7 3;4 8];")
    U = [7 3;4 8];
    disp(">> hit = U >= 7;")
    hit = U >= 7;
    disp(">> any(hit,2)")
    any(hit,2)
    disp(">> all(hit,1)")
    all(hit,1)
    disp(">> [all(any(hit,2)) any(all(hit,1))]")
    [all(any(hit,2)) any(all(hit,1))]
    assert(isequal(any(hit,2),[true;true]) && isequal(all(hit,1),[false false]) && isequal(ans,[true false]))
    disp([newline '【4.6.6　编程练习，双通道读数报告】'])
    disp(">> peak_report")
    peak_report
    assert(isequal(avg,[6 5]) && isequal(peaks,[3 3;4 5]) && when==5)
    disp([newline '【4.6.6　变式，第二处峰值所在帧失效】'])
    disp(">> peak_report")
    peak_report
    disp(">> D(4,3) = -1;")
    D(4,3) = -1;
    disp(">> ok = all(D(:,2:3) ~= -1,2);")
    ok = all(D(:,2:3) ~= -1,2);
    disp(">> id = find(ok); U = D(ok,2:3);")
    id = find(ok); U = D(ok,2:3);
    disp(">> avg = mean(U,1)")
    avg = mean(U,1)
    disp(">> rows = id(U(:,1) == max(U(:,1)));")
    rows = id(U(:,1) == max(U(:,1)));
    disp(">> peaks = [rows D(rows,1)]")
    peaks = [rows D(rows,1)]
    disp(">> when = D(id(all(U >= 7,2)),1)")
    when = D(id(all(U >= 7,2)),1)
    assert(isequal(avg,[16/3 13/3]) && isequal(peaks,[3 3]) && isequal(size(when),[0 1]))
end
