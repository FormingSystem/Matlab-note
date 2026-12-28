%CHECK_LAYOUT 逐课复核 4.4 的教学输入、预期报错与实际输出。
% 在本章 examples 中运行，各课使用独立函数工作区。仅需基础 MATLAB。
% SPDX-License-Identifier: Apache-2.0
format short
format compact
join_records
transpose_records
reshape_records
trace_records
compare_layouts
continue_frames
check_exercises
disp('LAYOUT44_OK')

function join_records
    disp('【4.4.1　两列并排，核对第三帧】')
    disp(">> t = [0;1;2;3;5];")
    t = [0;1;2;3;5];
    disp(">> c = [1;3;-1;5;7];")
    c = [1;3;-1;5;7];
    disp(">> D = [t c]")
    D = [t c]
    disp(">> [size(t) size(c) size(D)]")
    [size(t) size(c) size(D)]
    assert(isequal(ans,[5 1 5 1 5 2]))
    disp(">> D(3,:)")
    D(3,:)
    assert(isequal(D,[0 1;1 3;2 -1;3 5;5 7]) && isequal(ans,[2 -1]))

    disp([newline '【4.4.1　追加一帧与首尾相接】'])
    disp(">> extended = [D; 6 8];")
    extended = [D; 6 8];
    disp(">> size(extended)")
    size(extended)
    disp(">> extended(end,:)")
    extended(end,:)
    disp(">> tall = [t; c];")
    tall = [t; c];
    disp(">> size(tall)")
    size(tall)
    disp(">> [tall(3) tall(8)]")
    [tall(3) tall(8)]
    assert(isequal(size(extended),[6 2]) && isequal(extended(end,:),[6 8]))
    assert(isequal(tall,[0;1;2;3;5;1;3;-1;5;7]) && isequal(ans,[2 -1]))

    disp([newline '【4.4.1　行数不同，不能并排】'])
    disp('>> [t c(1:4)]')
    try
        [t c(1:4)]
        error('arrays:RowCount','五行与四行并排应报错')
    catch problem
        show_failure(problem,'MATLAB:catenate:dimensionMismatch')
    end

    disp([newline '【4.4.1　列数不同，不能追加】'])
    disp(">> D = [t,c];")
    D = [t,c];
    disp('>> [D; 6]')
    try
        [D; 6]
        error('arrays:ColumnCount','两列后追加一列宽的行应报错')
    catch problem
        show_failure(problem,'MATLAB:catenate:dimensionMismatch')
    end

    disp([newline '【4.4.1　只交换码值，尺寸不变】'])
    disp(">> swapped = c;")
    swapped = c;
    disp(">> swapped([3 4]) = swapped([4 3]);")
    swapped([3 4]) = swapped([4 3]);
    disp(">> mixed = [t swapped];")
    mixed = [t swapped];
    disp(">> [size(D) size(mixed)]")
    [size(D) size(mixed)]
    assert(isequal(ans,[5 2 5 2]))
    disp(">> mixed(3:4,:)")
    mixed(3:4,:)
    assert(isequal(ans,[2 5;3 -1]) && isequal(D(3:4,:),[2 -1;3 5]))
end

function transpose_records
    disp([newline '【4.4.2　把两排数转为两列】'])
    disp(">> t = [0 1 2 3 5].';")
    t = [0 1 2 3 5].';
    disp(">> c = [1 3 -1 5 7].';")
    c = [1 3 -1 5 7].';
    disp(">> D = [t c]")
    D = [t c]
    disp(">> [size(t) size(c) size(D)]")
    [size(t) size(c) size(D)]
    assert(isequal(ans,[5 1 5 1 5 2]))
    disp(">> D(3,:)")
    D(3,:)
    assert(isequal(D,[0 1;1 3;2 -1;3 5;5 7]) && isequal(ans,[2 -1]))

    disp([newline '【4.4.2　少写一次转置，拼接失败后旧表仍在】'])
    disp(">> t = [0 1 2 3 5];")
    t = [0 1 2 3 5];
    disp(">> D = [t c]")
    try
        D = [t c]
        error('arrays:MixedOrientation','一行和五行不能横拼')
    catch problem
        show_failure(problem,'MATLAB:catenate:dimensionMismatch')
    end
    disp(">> D(3,:)")
    D(3,:)
    assert(isequal(ans,[2 -1]) && isequal(size(D),[5 2]))

    disp([newline '【4.4.2　少写两次转置，拼接成功但没有第三行】'])
    disp(">> c = [1 3 -1 5 7];")
    c = [1 3 -1 5 7];
    disp(">> D = [t c]")
    D = [t c]
    disp(">> size(D)")
    size(D)
    assert(isequal(ans,[1 10]) && isequal(D,[0 1 2 3 5 1 3 -1 5 7]))
    disp(">> D(3,:)")
    try
        D(3,:)
        error('arrays:NoThirdRow','单行数组不应能取出第三行')
    catch problem
        show_failure(problem,'MATLAB:badsubscript')
    end

    disp([newline '【4.4.2　转置与共轭转置】'])
    disp(">> z = [1+2i 3-4i];")
    z = [1+2i 3-4i];
    disp(">> z.'")
    z.'
    assert(isequal(ans,[1+2i;3-4i]))
    disp(">> z'")
    z'
    assert(isequal(ans,[1-2i;3+4i]))
    disp(">> t = [0 1 2 3 5].';")
    t = [0 1 2 3 5].';
    disp(">> t.'")
    t.'
    assert(isequal(ans,[0 1 2 3 5]))
    disp(">> t'")
    t'
    assert(isequal(ans,[0 1 2 3 5]))
end

function reshape_records
    disp([newline '【4.4.3　先指定两列，第六项落在哪里】'])
    disp(">> raw = [0 1 1 3 2 -1 3 5 5 7];")
    raw = [0 1 1 3 2 -1 3 5 5 7];
    disp(">> numel(raw)")
    numel(raw)
    disp(">> wrong = reshape(raw,[],2)")
    wrong = reshape(raw,[],2)
    disp(">> [raw(6) wrong(1,2)]")
    [raw(6) wrong(1,2)]
    assert(numel(raw)==10 && isequal(wrong,[0 -1;1 3;1 5;3 5;2 7]))
    assert(isequal(ans,[-1 -1]))

    disp([newline '【4.4.3　按列读入、按列填入与转置】'])
    disp(">> M = [11 12 13; 21 22 23];")
    M = [11 12 13; 21 22 23];
    disp(">> M(:)")
    M(:)
    assert(isequal(ans,[11;21;12;22;13;23]))
    disp(">> M(:).'")
    M(:).'
    assert(isequal(ans,[11 21 12 22 13 23]))
    disp(">> reshape(M,3,2)")
    reshape(M,3,2)
    assert(isequal(ans,[11 22;21 13;12 23]))
    disp(">> M.'")
    M.'
    assert(isequal(ans,[11 21;12 22;13 23]))

    disp([newline '【4.4.3　每列两项，再转成每行一帧】'])
    disp(">> pairs = reshape(raw,2,[])")
    pairs = reshape(raw,2,[])
    disp(">> D = pairs.'")
    D = pairs.'
    disp(">> raw(5:6)")
    raw(5:6)
    disp(">> D(3,:)")
    D(3,:)
    assert(isequal(pairs,[0 1 2 3 5;1 3 -1 5 7]))
    assert(isequal(D,[0 1;1 3;2 -1;3 5;5 7]) && isequal(raw(5:6),D(3,:)))
end

function trace_records
    disp([newline '【4.4.4　按帧重排，保留原帧号、时刻和码值】'])
    % 在函数内显式声明脚本写入的变量，避免与同名函数混淆。
    validRows = []; faultRows = []; ok = []; raw = []; D = [];
    disp(">> packet_rows")
    packet_rows
    assert(isequal(D,[0 1;1 3;2 -1;3 5;5 7]) && isequal(ok,logical([1;1;0;1;1])))
    assert(isequal(validRows,[1 0 1;2 1 3;4 3 5;5 5 7]))
    assert(isequal(faultRows,[3 2 -1]))

    disp([newline '【4.4.4　从有效记录回查原帧】'])
    disp(">> id = validRows(3,1)")
    id = validRows(3,1)
    disp(">> raw(2*id-1:2*id)")
    raw(2*id-1:2*id)
    disp(">> D(id,:)")
    D(id,:)
    disp(">> validRows(3,:)")
    validRows(3,:)
    disp(">> D(3,:)")
    D(3,:)
    assert(id==4 && isequal(raw(2*id-1:2*id),[3 5]) && isequal(D(id,:),[3 5]))
    assert(isequal(validRows(3,:),[4 3 5]) && isequal(D(3,:),[2 -1]))

    disp([newline '【4.4.4　只在表内把首码改成零，重新筛选】'])
    disp(">> D(1,2) = 0;")
    D(1,2) = 0;
    disp(">> ok = D(:,2) ~= -1;")
    ok = D(:,2) ~= -1;
    disp(">> validRows = [find(ok) D(ok,:)];")
    validRows = [find(ok) D(ok,:)];
    disp(">> validRows(1,:)")
    validRows(1,:)
    assert(isequal(ans,[1 0 0]) && isequal(find(ok),[1;2;4;5]) && raw(2)==1)
end

function compare_layouts
    disp([newline '【4.4.5　先存时刻再存码值】'])
    disp(">> buf = [0 1 2 3 5 1 3 -1 5 7];")
    buf = [0 1 2 3 5 1 3 -1 5 7];
    disp(">> fromFields = reshape(buf,[],2)")
    fromFields = reshape(buf,[],2)
    disp(">> buf([3 8])")
    buf([3 8])
    disp(">> fromFields(3,:)")
    fromFields(3,:)
    assert(isequal(fromFields,[0 1;1 3;2 -1;3 5;5 7]) && isequal(buf([3 8]),ans))
    disp(">> asFrames = reshape(buf,2,[]).';")
    asFrames = reshape(buf,2,[]).';
    disp(">> [asFrames(2,:); fromFields(2,:)]")
    [asFrames(2,:); fromFields(2,:)]
    assert(isequal(ans,[2 3;1 3]))

    disp([newline '【4.4.5　换回交错串，两张不同的表都能还原输入】'])
    disp(">> raw = [0 1 1 3 2 -1 3 5 5 7];")
    raw = [0 1 1 3 2 -1 3 5 5 7];
    disp(">> byFrame = reshape(raw,2,[]).';")
    byFrame = reshape(raw,2,[]).';
    disp(">> byField = reshape(raw,[],2);")
    byField = reshape(raw,[],2);
    disp(">> r1 = reshape(byFrame.',1,[]);")
    r1 = reshape(byFrame.',1,[]);
    disp(">> r2 = reshape(byField,1,[]);")
    r2 = reshape(byField,1,[]);
    disp(">> isequal(r1,raw)")
    isequal(r1,raw)
    disp(">> isequal(r2,raw)")
    isequal(r2,raw)
    disp(">> isequal(byFrame,byField)")
    isequal(byFrame,byField)
    assert(isequal(r1,raw) && isequal(r2,raw) && ~isequal(byFrame,byField))
    assert(isequal(byFrame,fromFields) && isequal(byField,[0 -1;1 3;1 5;3 5;2 7]))

    disp([newline '【4.4.5　用独立记录核对第三帧】'])
    disp(">> [byFrame(2,:); byField(2,:)]")
    [byFrame(2,:); byField(2,:)]
    assert(isequal(ans,[1 3;1 3]))
    disp(">> [byFrame(3,:); byField(3,:)]")
    [byFrame(3,:); byField(3,:)]
    assert(isequal(ans,[2 -1;1 5]))
    disp(">> known = [2 -1];")
    known = [2 -1];
    disp(">> isequal(byFrame(3,:),known)")
    isequal(byFrame(3,:),known)
    disp(">> isequal(byField(3,:),known)")
    isequal(byField(3,:),known)
    assert(isequal(byFrame(3,:),known) && ~isequal(byField(3,:),known))
end

function continue_frames
    disp([newline '【4.4.6　九项不能均分成两行】'])
    disp(">> part = [0 1 1 3 2 -1 3 5 5];")
    part = [0 1 1 3 2 -1 3 5 5];
    disp(">> numel(part)")
    numel(part)
    assert(ans==9)
    disp('>> reshape(part,2,[])')
    try
        reshape(part,2,[])
        error('arrays:IncompleteFrame','九项不能均分成两行')
    catch problem
        show_failure(problem,'MATLAB:getReshapeDims:notDivisible')
    end

    disp([newline '【4.4.6　先还原四帧，保留余项】'])
    disp(">> part = [0 1 1 3 2 -1 3 5 5];")
    part = [0 1 1 3 2 -1 3 5 5];
    disp(">> n = 2*floor(numel(part)/2)")
    n = 2*floor(numel(part)/2)
    disp(">> first = reshape(part(1:n),2,[]).'")
    first = reshape(part(1:n),2,[]).'
    disp(">> tail = part(n+1:end)")
    tail = part(n+1:end)
    assert(n==8 && isequal(first,[0 1;1 3;2 -1;3 5]) && tail==5)

    disp([newline '【4.4.6　把余项放在新数据之前】'])
    disp(">> more = [7 6 0 8];")
    more = [7 6 0 8];
    disp(">> pending = [tail more]")
    pending = [tail more]
    disp(">> n = 2*floor(numel(pending)/2);")
    n = 2*floor(numel(pending)/2);
    disp(">> later = reshape(pending(1:n),2,[]).'")
    later = reshape(pending(1:n),2,[]).'
    disp(">> tail = pending(n+1:end)")
    tail = pending(n+1:end)
    disp(">> D = [first; later];")
    D = [first; later];
    disp(">> D(5:6,:)")
    D(5:6,:)
    assert(isequal(pending,[5 7 6 0 8]) && n==4 && isequal(later,[5 7;6 0]))
    assert(isequal(D,[0 1;1 3;2 -1;3 5;5 7;6 0]) && tail==8)
    disp(">> offset = size(first,1);")
    offset = size(first,1);
    disp(">> ids = offset + (1:size(later,1)).';")
    ids = offset + (1:size(later,1)).';
    disp(">> [ids later]")
    [ids later]
    assert(isequal(ans,[5 5 7;6 6 0]))

    disp([newline '【4.4.6　逐帧条件与两列数据的非零位置】'])
    disp(">> find(D(:,2) ~= -1)")
    find(D(:,2) ~= -1)
    assert(isequal(ans,[1;2;4;5;6]))
    disp(">> offset + find(later(:,2) ~= -1)")
    offset + find(later(:,2) ~= -1)
    assert(isequal(ans,[5;6]))
    disp(">> offset + find(later)")
    offset + find(later)
    assert(isequal(ans,[5;6;7]) && max(ans)>size(D,1))

    disp([newline '【4.4.6　不足一帧与恰好一帧】'])
    disp(">> part = [5];")
    part = [5];
    disp(">> n = 2*floor(numel(part)/2)")
    n = 2*floor(numel(part)/2)
    disp(">> first = reshape(part(1:n),2,[]).';")
    first = reshape(part(1:n),2,[]).';
    disp(">> size(first)")
    size(first)
    disp(">> tail = part(n+1:end)")
    tail = part(n+1:end)
    assert(n==0 && isequal(size(first),[0 2]) && tail==5)
    disp(">> part = [5 7];")
    part = [5 7];
    disp(">> n = 2*floor(numel(part)/2)")
    n = 2*floor(numel(part)/2)
    disp(">> first = reshape(part(1:n),2,[]).'")
    first = reshape(part(1:n),2,[]).'
    disp(">> tail = part(n+1:end)")
    tail = part(n+1:end)
    assert(n==2 && isequal(first,[5 7]) && isempty(tail))

    disp([newline '【4.4.6　偶数项仍可能错位】'])
    disp(">> stream = [0 1 1 3 2 -1 3 5 5 7 6 0];")
    stream = [0 1 1 3 2 -1 3 5 5 7 6 0];
    disp(">> cut = stream(2:11);")
    cut = stream(2:11);
    disp(">> numel(cut)")
    numel(cut)
    disp(">> shifted = reshape(cut,2,[]).'")
    shifted = reshape(cut,2,[]).'
    disp(">> stream(1:2)")
    stream(1:2)
    disp(">> shifted(1,:)")
    shifted(1,:)
    assert(numel(cut)==10 && isequal(shifted,[1 1;3 2;-1 3;5 5;7 6]))
    assert(isequal(stream(1:2),[0 1]) && isequal(ans,[1 1]))
end

function check_exercises
    disp([newline '【4.4.7　练习一　跟踪重排与转置】'])
    disp(">> A = [4 7; 8 5; 2 9];")
    A = [4 7; 8 5; 2 9];
    disp(">> B = reshape(A,2,[]);")
    B = reshape(A,2,[]);
    disp(">> C = B.';")
    C = B.';
    disp(">> A(:).'")
    A(:).'
    assert(isequal(ans,[4 8 2 7 5 9]))
    disp(">> B")
    B
    disp(">> C")
    C
    assert(isequal(B,[4 2 5;8 7 9]) && isequal(C,[4 8;2 7;5 9]))

    disp([newline '【4.4.7　练习二　两种排列都能往返】'])
    disp(">> b = [1 4 8 0 -1 6];")
    b = [1 4 8 0 -1 6];
    disp(">> F = reshape(b,2,[]).'")
    F = reshape(b,2,[]).'
    disp(">> G = reshape(b,[],2)")
    G = reshape(b,[],2)
    disp(">> isequal(reshape(F.',1,[]),b)")
    isequal(reshape(F.',1,[]),b)
    disp(">> isequal(reshape(G,1,[]),b)")
    isequal(reshape(G,1,[]),b)
    assert(isequal(F,[1 4;8 0;-1 6]) && isequal(G,[1 0;4 -1;8 6]))
    assert(isequal(reshape(F.',1,[]),b) && isequal(reshape(G,1,[]),b))

    disp([newline '【4.4.7　练习三　三项一帧，先留余项再筛选】'])
    good = []; bad = []; n = []; D = []; tail = []; ok = [];
    a = []; b = [];
    disp(">> split_capture")
    split_capture
    assert(n==12 && isequal(D,[1 0 9;3 8 7;5 -1 6;8 4 0]) && isequal(tail,[9 3]))
    assert(isequal(ok,logical([1;1;0;1])))
    assert(isequal(good,[1 1 0 9;2 3 8 7;4 8 4 0]) && isequal(bad,[3 5 -1 6]))

    disp(">> (D(:,2) == -1) | (D(:,3) == -1)")
    (D(:,2) == -1) | (D(:,3) == -1)
    assert(isequal(ans,~ok) && isequal(find(ans),3))
    assert(all((D(:,2) ~= -1) | (D(:,3) ~= -1)))

    disp([newline '【4.4.7　练习三　补齐第五帧】'])
    disp(">> b = [b 2];")
    b = [b 2];
    disp(">> buf = [a b];")
    buf = [a b];
    disp(">> n = 3*floor(numel(buf)/3);")
    n = 3*floor(numel(buf)/3);
    disp(">> D = reshape(buf(1:n),3,[]).';")
    D = reshape(buf(1:n),3,[]).';
    disp(">> tail = buf(n+1:end)")
    tail = buf(n+1:end)
    disp(">> ok = (D(:,2) ~= -1) & (D(:,3) ~= -1);")
    ok = (D(:,2) ~= -1) & (D(:,3) ~= -1);
    disp(">> good = [find(ok) D(ok,:)]")
    good = [find(ok) D(ok,:)]
    disp(">> bad = [find(~ok) D(~ok,:)]")
    bad = [find(~ok) D(~ok,:)]
    assert(n==15 && isempty(tail) && isequal(D(5,:),[9 3 2]))
    assert(isequal(good,[1 1 0 9;2 3 8 7;4 8 4 0;5 9 3 2]) && isequal(bad,[3 5 -1 6]))
end

function show_failure(problem,expected)
    % 只把预定的失败当成教材反例，其他错误保留原始堆栈。
    if ~strcmp(problem.identifier,expected)
        rethrow(problem)
    end
    disp(problem.identifier)
    disp(problem.message)
end
