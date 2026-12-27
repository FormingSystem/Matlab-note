%CHECK_OPERATORS 复算 4.5 各课的独立输入、边界与练习。
% 在第 4 章 examples 文件夹中运行。使用基础 MATLAB。
% SPDX-License-Identifier: Apache-2.0
format short
format compact
lesson1
lesson2
lesson3
lesson4
lesson5
lesson6
disp('OPERATORS45_OK')

function lesson1
    disp([newline '【4.5.1　九个零与原始尺寸】'])
    disp(">> actual = [5;5;5]; expected = [5 5 5]; diffs = actual - expected")
    actual = [5;5;5]; expected = [5 5 5]; diffs = actual - expected
    disp(">> isequal(size(actual),size(expected))")
    isequal(size(actual),size(expected))
    assert(isequal(diffs,zeros(3)) && ~ans && isequal(size(actual),[3 1]))
    disp([newline '【4.5.1　用递增的数辨认行和列】'])
    disp(">> actual = [5;6;7]; expected = [5 6 7];")
    actual = [5;6;7]; expected = [5 6 7];
    disp(">> diffs = actual - expected")
    diffs = actual - expected
    disp(">> diffs(2,3)")
    diffs(2,3)
    assert(isequal(diffs,[0 -1 -2;1 0 -1;2 1 0]) && ans==-1)
    disp([newline '【4.5.1　按记录配对后再相减】'])
    disp(">> observed = [3;6;7]; y = [3 5 7];")
    observed = [3;6;7]; y = [3 5 7];
    disp(">> allPairs = observed - y")
    allPairs = observed - y
    disp(">> err = observed - y.'")
    err = observed - y.'
    disp(">> [size(allPairs) size(err)]")
    [size(allPairs) size(err)]
    assert(isequal(allPairs,[0 -2 -4;3 1 -1;4 2 0]) && isequal(err,[0;1;0]) && isequal(ans,[3 3 3 1]))
    disp([newline '【4.5.1　交换两笔预测，方向不变】'])
    disp(">> observed = [3;6;7]; y = [3 5 7];")
    observed = [3;6;7]; y = [3 5 7];
    disp(">> outOfOrder = y([2 1 3]).';")
    outOfOrder = y([2 1 3]).';
    disp(">> isequal(size(observed),size(outOfOrder))")
    isequal(size(observed),size(outOfOrder))
    disp(">> observed - outOfOrder")
    observed - outOfOrder
    assert(isequal(ans,[-2;3;0]) && isequal(size(observed),size(outOfOrder)))
end

function lesson2
    disp([newline '【4.5.2　同一张方表，两种校正】'])
    disp(">> U = [1 0;2 1]; bias = [3;2];")
    U = [1 0;2 1]; bias = [3;2];
    disp(">> byTime = U + bias")
    byTime = U + bias
    disp(">> byChannel = U + bias.'")
    byChannel = U + bias.'
    disp(">> size(bias)")
    size(bias)
    assert(isequal(byTime,[4 3;4 3]) && isequal(byChannel,[4 2;5 3]) && isequal(ans,[2 1]))
    disp([newline '【4.5.2　行数 2 与 3 不兼容】'])
    disp(">> U = [1 0;2 1];")
    U = [1 0;2 1];
    disp(">> U + [3;2;1]")
    try
        U + [3;2;1]
        error('book:ExpectedFailure','此处应拒绝不合要求的尺寸。')
    catch problem
        if ~strcmp(problem.identifier,'MATLAB:sizeDimensionsMustMatch')
            rethrow(problem)
        end
        disp(problem.identifier)
        disp(problem.message)
    end
    disp([newline '【4.5.2　添加第三帧后，按帧与按通道校正】'])
    disp(">> U = [1 0;2 1;4 3];")
    U = [1 0;2 1;4 3];
    disp(">> U + [3;2;1]")
    U + [3;2;1]
    disp(">> U + [3 2]")
    U + [3 2]
    assert(isequal(U+[3;2;1],[4 3;4 3;5 4]) && isequal(ans,[4 2;5 3;7 5]))
end

function lesson3
    disp([newline '【4.5.3　两路读数的四个乘积、两个乘积与一个和】'])
    disp(">> reading = [2 4]; gain = [3;2];")
    reading = [2 4]; gain = [3;2];
    disp(">> reading .* gain")
    reading .* gain
    disp(">> reading .* gain.'")
    reading .* gain.'
    disp(">> reading * gain")
    reading * gain
    assert(isequal(reading.*gain,[6 12;4 8]) && isequal(reading.*gain.',[6 8]) && ans==14)
    disp([newline '【4.5.3　每路的贡献和每帧的合成值】'])
    disp(">> U = [1 0;2 1]; w = [0.25;0.75];")
    U = [1 0;2 1]; w = [0.25;0.75];
    disp(">> parts = U .* w.'")
    parts = U .* w.'
    disp(">> combined = U * w")
    combined = U * w
    disp(">> U .* w")
    U .* w
    assert(isequal(parts,[.25 0;.5 .75]) && isequal(combined,[.25;1.25]) && isequal(ans,[.25 0;1.5 .75]))
    assert(isequal(sum(parts,2),combined) && isequal(sum(parts,1),[.75 .75]))
    disp([newline '【4.5.3　矩阵乘积的内侧尺寸不相等】'])
    disp(">> U = [1 0;2 1]; w = [0.25;0.75];")
    U = [1 0;2 1]; w = [0.25;0.75];
    disp(">> U * w.'")
    try
        U * w.'
        error('book:ExpectedFailure','此处应拒绝不合要求的尺寸。')
    catch problem
        if ~strcmp(problem.identifier,'MATLAB:innerdim')
            rethrow(problem)
        end
        disp(problem.identifier)
        disp(problem.message)
    end
    disp([newline '【4.5.3　一列输入与两列输入】'])
    disp(">> A = [1 1;0 2]; x = [2;3];")
    A = [1 1;0 2]; x = [2;3];
    disp(">> b = A*x")
    b = A*x
    disp(">> X = [x [4;1]]")
    X = [x [4;1]]
    disp(">> B = A*X")
    B = A*X
    disp(">> X*A")
    X*A
    assert(isequal(b,[5;6]) && isequal(X,[2 4;3 1]) && isequal(B,[5 5;6 2]) && isequal(ans,[2 10;3 5]))
    disp([newline '【4.5.3　复算环境检查】'])
    disp(">> [1 2;3 4]*[1;2]")
    [1 2;3 4]*[1;2]
    assert(isequal(ans,[5;11]))
end

function lesson4
    disp([newline '【4.5.4　逐项除法与公共系数】'])
    disp(">> scaled = [6 8]; scale = [2 4];")
    scaled = [6 8]; scale = [2 4];
    disp(">> scaled ./ scale")
    scaled ./ scale
    disp(">> scale .\ scaled")
    scale .\ scaled
    disp(">> common = scaled / scale")
    common = scaled / scale
    disp(">> scaled - common*scale")
    scaled - common*scale
    assert(isequal(scaled./scale,[3 2]) && isequal(scale.\scaled,[3 2]) && abs(common-2.2)<1e-12 && all(abs(ans-[1.6 -.8])<1e-12))
    disp([newline '【4.5.4　从两路输出反求输入】'])
    disp(">> A = [1 1;0 2]; b = [5;6];")
    A = [1 1;0 2]; b = [5;6];
    disp(">> x = A\b")
    x = A\b
    disp(">> A*x")
    A*x
    disp(">> A*x - b")
    A*x - b
    assert(isequal(x,[2;3]) && isequal(ans,[0;0]))
    disp([newline '【4.5.4　右除乘回时系数在哪一侧】'])
    disp(">> A = [1 1;0 2]; b = [5;6];")
    A = [1 1;0 2]; b = [5;6];
    disp(">> r = b.' / A")
    r = b.' / A
    disp(">> r*A")
    r*A
    disp(">> A*r.'")
    A*r.'
    disp(">> s = b.' / A.'")
    s = b.' / A.'
    disp(">> s*A.'")
    s*A.'
    assert(isequal(r,[5 .5]) && isequal(r*A,b.') && isequal(A*r.',[5.5;1]) && isequal(s,[2 3]) && isequal(ans,b.'))
    disp([newline '【4.5.4　按帧解两次，再把结果放回表中】'])
    disp(">> A = [1 1;0 2]; B = [5 6;5 2];")
    A = [1 1;0 2]; B = [5 6;5 2];
    disp(">> x1 = A \ B(1,:).'")
    x1 = A \ B(1,:).'
    disp(">> x2 = A \ B(2,:).'")
    x2 = A \ B(2,:).'
    disp(">> X = [x1.';x2.']")
    X = [x1.';x2.']
    disp(">> X*A.' - B")
    X*A.' - B
    assert(isequal(x1,[2;3]) && isequal(x2,[4;1]) && isequal(X,[2 3;4 1]) && isequal(ans,zeros(2)) && isequal(B/A.',X))
    assert(~isequal((B/A)*A.',B))
end

function lesson5
    disp([newline '【4.5.5　每项平方与连续两级】'])
    disp(">> A = [1 1;0 2]; x = [2;3];")
    A = [1 1;0 2]; x = [2;3];
    disp(">> A.^2")
    A.^2
    disp(">> A^2")
    A^2
    disp(">> [A*(A*x) (A^2)*x (A.^2)*x]")
    [A*(A*x) (A^2)*x (A.^2)*x]
    assert(isequal(A.^2,[1 1;0 4]) && isequal(A^2,[1 3;0 4]) && isequal(ans,[11 11 5;12 12 12]))
    % 单独给第二路 1 mV，核对右上角的系数。
    assert(isequal(A*[0;1],[1;2]) && isequal(A^2*[0;1],[3;4]))
    disp([newline '【4.5.5　两种零次幂】'])
    disp(">> G = [2 1;1 3]; x = [2;3];")
    G = [2 1;1 3]; x = [2;3];
    disp(">> G.^0")
    G.^0
    disp(">> G^0")
    G^0
    disp(">> [(G.^0)*x (G^0)*x]")
    [(G.^0)*x (G^0)*x]
    assert(isequal(G.^0,ones(2)) && isequal(G^0,eye(2)) && isequal(ans,[5 2;5 3]))
end

function lesson6
    X = []; gap = []; estimate = []; raw = []; A = [];
    disp([newline '【4.5.6　复习题一　逐项除法按哪一维配对】'])
    disp(">> V = [8 12;6 9];")
    V = [8 12;6 9];
    disp(">> [2;3] .\ V")
    [2;3] .\ V
    disp(">> V ./ [2 3]")
    V ./ [2 3]
    assert(isequal([2;3].\V,[4 6;2 3]) && isequal(ans,[4 4;3 3]))
    disp([newline '【4.5.6　复习题二　两次相同能否证明写法正确】'])
    disp(">> M = [1 1;0 2];")
    M = [1 1;0 2];
    disp(">> x = [3;0];")
    x = [3;0];
    disp(">> [(M^2)*x (M.^2)*x]")
    [(M^2)*x (M.^2)*x]
    disp(">> x(2) = 1;")
    x(2) = 1;
    disp(">> [(M^2)*x (M.^2)*x]")
    [(M^2)*x (M.^2)*x]
    assert(isequal(M^2*[3;0],(M.^2)*[3;0]) && isequal(ans,[6 4;4 4]))
    disp([newline '【4.5.6　编程练习　从两路输出恢复输入并合成】'])
    disp(">> recover_channels")
    recover_channels
    assert(isequal(X,[2 3;4 4;1 4]) && isequal(estimate,[2.5;4;2.5]) && isequal(gap,zeros(3,2)))
    assert(isequal(A*X.',B.') && isequal(A\B.',X.'))
    disp([newline '【4.5.6　编程变式　对调两列偏置，原式能看出来吗】'])
    disp(">> recover_channels")
    recover_channels
    disp(">> B = raw - [2 1];")
    B = raw - [2 1];
    disp(">> X = B / A.';")
    X = B / A.';
    disp(">> X(1,:)")
    X(1,:)
    disp(">> X*A.' - B")
    X*A.' - B
    assert(isequal(X(1,:),[1.5 4.5]) && isequal(ans,zeros(3,2)))
end
