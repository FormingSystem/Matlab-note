% 分段复算 reduce_flags.m，对照整份回显，另查空组、缺测和同位判断。
% SPDX-License-Identifier: Apache-2.0
check_book_reduction

function check_book_reduction
    source = fullfile(fileparts(mfilename('fullpath')),'reduce_flags.m');
    code = fileread(source,'Encoding','UTF-8');
    [labels,parts] = regexp(code,'(?m)^%% [^\r\n]*\r?\n','match','split');
    assert(numel(labels)==12)
    trace = '';
    for k = 1:numel(labels)
        title = strtrim(labels{k}(4:end));
        assert(startsWith(title,sprintf('【%02d】',k)))
        [out,vars] = run_section(parts{k+1});
        check_section(k,vars)
        fprintf('%s\n%s\n\n',title,strtrim(out))
        trace = [trace out]; %#ok<AGROW>
    end
    assert(strcmp(regexprep(trace,'\s+',''),regexprep(run_whole(source),'\s+','')))
    test_empty_groups
    test_values
    test_position
    disp('【练习】')
    test_practice
    disp('REDUCTION_OK sections=12')
end

function out = run_whole(source)
    format short
    format compact
    out = evalc('run(source)');
end

function [out,vars] = run_section(code)
    % 每段从独立工作区开始，特别防止同名的 M、v、lo 和 hi 沿用旧值。
    format short
    format compact
    out = evalc(code);
    names = setdiff(who,{'out','code'});
    vars = struct();
    for index = 1:numel(names)
        vars.(names{index}) = eval(names{index});
    end
end

function check_value(actual,expected)
    % isequaln 核对尺寸和数值，允许同一位置出现 NaN。另查类型以区分 1 和 true。
    assert(strcmp(class(actual),class(expected)) && isequaln(actual,expected))
end

function check_section(k,s)
    if k >= 4 && k <= 6
        check_value(s.M,logical([1 0 0; 1 1 0]))
    end
    switch k
        case 1
            check_value(s.t,[19 20 21 24 25 NaN])
            check_value(s.high,logical([0 0 1 1 0 0]))
            check_value(s.some,true)
            check_value(s.every,false)
        case 2
            check_value(s.direct,[true true])
            check_value(s.positive,[true false])
            check_value(s.x,NaN)
            check_value(s.raw,[false true false])
            check_value(s.tested,[false false])
        case 3
            check_value(s.x,[])
            check_value(s.empty,true)
            check_value(s.some,false)
            check_value(s.every,true)
            check_value(s.accepted,false)
        case 4
            check_value(s.byDefault,[true true false])
            check_value(s.someFrame,[true true false])
            check_value(s.everyFrame,[true false false])
        case 5
            check_value(s.someChannel,[true;true])
            check_value(s.everyChannel,[false;false])
            check_value(s.shape,[2 1])
        case 6
            check_value(s.v,logical([1;1;0;1;0;0]))
            check_value(s.one,true(1,3))
            check_value(s.each,false(1,3))
        case 7
            check_value(s.M,[true false false])
            check_value(s.byDefault,true)
            check_value(s.byChannel,s.M)
            check_value(s.byFrame,true)
        case 8
            check_value(s.A,zeros(0,3))
            check_value(s.B,zeros(3,0))
            check_value(s.one,false(1,3))
            check_value(s.each,true(1,3))
            check_value(s.noGroups,[1 0])
            check_value(s.whole,[false true])
        case {9,10}
            % 两次只有第二个码不同。两种输入都能让两个单独的 any 成立。
            if k == 9
                check_value(s.v,[-1;256])
                check_value(s.pairs,logical([0 1 0;1 0 0]))
            else
                check_value(s.v,[-1;255])
                check_value(s.pairs,logical([0 1 0;1 1 1]))
            end
            check_value(s.lo,s.pairs(:,1))
            check_value(s.hi,s.pairs(:,2))
            check_value(s.same,k==10)
            check_value(s.apart,true)
        case 11
            check_value(s.lo,[false;true])
            check_value(s.hi,[true false])
            check_value(s.pairMap,logical([0 0;1 0]))
            check_value(s.crossed,true)
            check_value(s.aligned,false)
        case 12
            check_value(s.M,logical([1 0 0;0 1 1]))
            check_value(s.perFrame,true(2,1))
            check_value(s.perChannel,false(1,3))
            check_value(s.covered,true)
            check_value(s.fixed,false)
    end
end

function test_empty_groups
    disp('【空输入】各栏给出 any 和 all 共同的输出尺寸')
    disp('输入 → 默认，第 1 维，第 2 维，全部元素')
    for shape = [0 3;3 0;0 0].'
        m = shape(1);
        n = shape(2);
        x = zeros(m,n);
        % [] 的默认调用返回标量，显式指定维度时仍保留另一维。
        if m == 0 && n == 0
            width = 1;
        else
            width = n;
        end
        check_value(isempty(x),true)
        check_value(any(x),false(1,width))
        check_value(all(x),true(1,width))
        check_value(any(x,1),false(1,n))
        check_value(all(x,1),true(1,n))
        check_value(any(x,2),false(m,1))
        check_value(all(x,2),true(m,1))
        check_value(any(x,'all'),false)
        check_value(all(x,'all'),true)
        fprintf('%d×%d → %s，%s，%s，%s\n',m,n,mat2str(size(any(x))), ...
            mat2str(size(any(x,1))),mat2str(size(any(x,2))),mat2str(size(any(x,'all'))))
    end
end

function test_values
    disp('【数值】x → [any(x) all(x) isempty(x) all(x > 0)]')
    inputs = {NaN,0,[NaN 0],[NaN 3],[-2 3],[2 3]};
    expected = logical([0 1 0 0;0 0 0 0;0 0 0 0;1 1 0 0;1 1 0 0;1 1 0 1]);
    for k = 1:numel(inputs)
        x = inputs{k};
        row = [any(x) all(x) isempty(x) all(x > 0)];
        check_value(row,expected(k,:))
        fprintf('%s → [%d %d %d %d]\n',mat2str(x),row)
    end

    % 逐行遍历二元逻辑向量的四种真假组合。
    masks = logical([0 0;0 1;1 0;1 1]);
    check_value(any(masks,2),[false;true;true;true])
    check_value(all(masks,2),[false;false;false;true])
    check_value(~any(masks,2),all(~masks,2))
    check_value(~all(masks,2),any(~masks,2))
end

function test_position
    % 例 3.8 再固定第二项，移动第一项至下限，或让两项都越过上限。
    inputs = [0 256;256 256;-1 -1];
    expected = logical([1 1;0 0;0 0]);
    disp('【同一位置】v → [any(lo & hi)  any(lo) && any(hi)]')
    for k = 1:size(inputs,1)
        v = inputs(k,:).';
        lo = v >= 0;
        hi = v <= 255;
        row = [any(lo & hi) (any(lo) && any(hi))];
        check_value(row,expected(k,:))
        fprintf('%s → [%d %d]\n',mat2str(v),row)
    end
end

function test_practice
    A = [true true false];
    answers = [~any(A) ~all(A) any(~A) all(~A)];
    check_value(answers,[false true true false])
    fprintf('R1 [~any(A) ~all(A) any(~A) all(~A)] = [%d %d %d %d]\n',answers)
    M = [0 1 0] > 0;
    check_value(all(M),false)
    check_value(all(M,1),[false true false])
    check_value(all(M,2),false)
    fprintf('R2 all(M)=%d (1×1)，all(M,1)=[%d %d %d] (1×3)，all(M,2)=%d (1×1)\n', ...
        all(M),all(M,1),all(M,2))

    disp('P1')
    x = [0 2 NaN 4];
    ok = (x >= 0) & (x <= 4);
    seen = any(ok)
    pass = ~isempty(x) && all(ok)
    check_value(ok,[true true false true])
    check_value(seen,true)
    check_value(pass,false)
    for data = {[],0}
        x = data{1};
        ok = (x >= 0) & (x <= 4);
        check_value(any(ok),~isempty(x))
        check_value(~isempty(x) && all(ok),~isempty(x))
    end

    disp('P2')
    M = [0 1;0 0;1 1] > 0;
    channel = any(M,1)
    frame = all(M,2)
    silent = ~any(M,2)
    check_value(channel,[true true])
    check_value(frame,[false;false;true])
    check_value(silent,[false;true;false])

    disp('P3')
    A = [1 0;0 1] > 0;
    B = [0 1;0 1] > 0;
    both = A & B
    perFrame = any(both,2)
    every = all(perFrame)
    wrong = all(any(A,2) & any(B,2))
    check_value(both,logical([0 0;0 1]))
    check_value(perFrame,[false;true])
    check_value(every,false)
    check_value(wrong,true)
    B(1,1) = true;
    check_value(any(A & B,2),[true;true])
    check_value(all(any(A & B,2)),true)
    check_value(all(any(A,2) & any(B,2)),true)
end
