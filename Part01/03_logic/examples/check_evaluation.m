% 逐节复算随书的 evaluation.m，核对类型、尺寸和取值，再与整份运行对照。
% SPDX-License-Identifier: Apache-2.0
check_book_evaluation

function check_book_evaluation
    source = fullfile(fileparts(mfilename('fullpath')),'evaluation.m');
    code = fileread(source,'Encoding','UTF-8');
    [labels,parts] = regexp(code,'(?m)^%% [^\r\n]*\r?\n','match','split');
    assert(numel(labels)==8)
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
    test_failures
    disp('【边界】空列的尺寸与首项访问次数')
    test_boundaries
    disp('【练习】求值路径、逐项配对与下标保护')
    test_practice
    disp('EVALUATION_OK sections=8')
end

function out = run_whole(source)
    format short
    format compact
    out = evalc('run(source)');
end

function [out,vars] = run_section(code)
    % 每次调用使用独立工作区，避免从上一节读到同名旧值。
    format short
    format compact
    out = evalc(code);
    names = setdiff(who,{'out','code'});
    vars = struct();
    for index = 1:numel(names)
        vars.(names{index}) = eval(names{index});
    end
end

function check_flags(actual,expected)
    % 数字 1 和逻辑真显示相似，除了逐项比值还必须查类型。
    assert(islogical(actual) && isequal(actual,logical(expected)))
end

function check_section(k,s)
    switch k
        case 1
            check_flags(s.A,[0;1;0;1])
            check_flags(s.B,[0;0;1;1])
            check_flags(s.flags,[0 0 1 0 0 0; 1 0 0 0 1 1; ...
                                 0 1 1 0 1 1; 1 1 0 1 1 0])
            assert(isequal(s.dims,[4 6]))
        case 2
            assert(isequal(s.row,[1 0]))
            check_flags(s.paired,[1;1])
            check_flags(s.pairs,[1 0;0 1])
            check_flags(s.off,0)
            check_flags(s.fixed,s.paired)
        case 3
            check_flags(s.both,[0;1])
            check_flags(s.e,false(0,1))
            check_flags(s.z,false(0,3))
            assert(isequal(s.dims,[0 3]) && strcmp(s.kind,'logical'))
        case 4
            check_flags(s.a,0)
            check_flags(s.b,1)
        case 5
            check_flags(s.eachAnd,[0 1])
            check_flags(s.eachOr,[0 1])
            check_flags(s.second,1)
            check_flags(s.first,0)
        case 6
            check_flags(s.emptyCase,[0 1])
            check_flags(s.lowCase,[0 1])
            check_flags(s.edgeCase,[1 0])
        case 7
            check_flags(s.emptyFlags,[1 0 0])
            check_flags(s.hit,0)
            check_flags(s.retry,0)
            check_flags(s.absent,1)
        case 8
            assert(isequal(s.k,2))
            check_flags(s.hitWithOne,0)
            check_flags(s.hitWithTwo,1)
            assert(isequal(s.count,2))
    end
end

function test_failures
    % 每条错误语句单独执行，后续清单不依赖错误现场的工作区。
    badIndex = 'MATLAB:badsubscript';
    scalarError = 'MATLAB:nonLogicalConditional';
    expect_error('错误甲','a = true && [0 1]',scalarError)
    expect_error('错误乙','b = false || [0 1]',scalarError)
    expect_error('错误丙','v = []; hit = (v(1) >= 3) && ~isempty(v)',badIndex)
    expect_error('列长不兼容','z = [0;1] & [1;0;1]','MATLAB:sizeDimensionsMustMatch')
    expect_error('普通赋值中的与','v = []; hit = ~isempty(v) & (v(1) >= 3)',badIndex)
    expect_error('普通赋值中的或','v = []; retry = isempty(v) | (v(1) < 3)',badIndex)
    expect_error('提前读取','v = []; first = v(1); hit = ~isempty(v) && (first >= 3)',badIndex)
    expect_error('短路或换序','v = []; retry = (v(1) < 3) || isempty(v)',badIndex)
end

function expect_error(label,code,expected)
    try
        evalc(code);
    catch issue
        assert(strcmp(issue.identifier,expected), ...
            '%s 实际错误标识为 %s，预期为 %s',label,issue.identifier,expected)
        message = regexprep(issue.message,'<a\s[^>]*>|</a>','');
        fprintf('【%s】%s\n%s\n%s\n\n',label,code,issue.identifier,strtrim(message))
        return
    end
    error('check:NoError','%s 没有触发预期错误',label)
end

function test_boundaries
    e = false(0,1);
    check_flags(e & true,false(0,1))
    fprintf('0×1 与 1×1 逐项做与，结果尺寸为 %s\n',mat2str(size(e & true)))
    disp('v → [hit retry]，两式各自读取首项的次数')
    inputs = {[],2,3,NaN};
    expected = [0 1;0 1;1 0;0 0];
    for i = 1:numel(inputs)
        v = inputs{i};
        reads = 0;
        hit = ~isempty(v) && (read_first(v) >= 3);
        hitReads = reads;
        reads = 0;
        retry = isempty(v) || (read_first(v) < 3);
        check_flags([hit retry],expected(i,:))
        assert(hitReads == ~isempty(v) && reads == ~isempty(v))
        fprintf('%s → [%d %d]，[%d %d]\n',mat2str(v),hit,retry,hitReads,reads)
    end

    function x = read_first(values)
        % 只有进入右侧并实际读取首项，计数才加一。
        x = values(1);
        reads = reads + 1;
    end
end

function test_practice
    for x = 0:2
        result = (x > 0) && ((x == 1) || (x > 3));
        check_flags(result,x==1)
        fprintf('R1 x=%d → %d\n',x,result)
    end
    samples = {0,[],NaN};
    for i = 1:numel(samples)
        v = samples{i};
        check_flags(isempty(v),i==2)
        if isempty(v)
            fprintf('R2 v=[]，isempty=1，没有首项\n')
        else
            fprintf('R2 v=%s，isempty=0，v(1)=%g\n',mat2str(v),v(1))
        end
    end

    disp('P1')
    A = [1;0;1]; B = [0 1 1];
    crossed = A & B
    aligned = A & B.'
    check_flags(crossed,[0 1 1;0 0 0;0 1 1])
    check_flags(aligned,[0;0;1])

    k = 2;
    inputs = {[5],[5 2],[5 3],[5 NaN]};
    expected = [1 1 0 1];
    for i = 1:numel(inputs)
        v = inputs{i};
        fprintf('P2 v=%s\n',mat2str(v))
        retry = (numel(v)<k) || isnan(v(k)) || (v(k)<3)
        check_flags(retry,expected(i))
    end

    inputs = {[],9,[3 1],[3 3]};
    expected = [0 0 1 0];
    for i = 1:numel(inputs)
        v = inputs{i};
        fprintf('P3 v=%s\n',mat2str(v))
        ok = (numel(v)>=2) && (v(1)>v(2))
        check_flags(ok,expected(i))
    end
end
