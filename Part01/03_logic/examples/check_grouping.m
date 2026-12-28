% 分段复算 grouping.m，对照整份回显，另查短路路径和区间边界。
% SPDX-License-Identifier: Apache-2.0
check_book_grouping

function check_book_grouping
    source = fullfile(fileparts(mfilename('fullpath')),'grouping.m');
    code = fileread(source,'Encoding','UTF-8');
    [labels,parts] = regexp(code,'(?m)^%% [^\r\n]*\r?\n','match','split');
    assert(numel(labels)==9)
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
    test_empty_index
    test_reads(1)
    test_reads(0)
    test_permission
    test_limits
    disp('【练习】分组、区间与首项访问')
    test_practice
    disp('GROUPING_OK sections=9')
end

function out = run_whole(source)
    format short
    format compact
    out = evalc('run(source)');
end

function [out,vars] = run_section(code)
    % 每段从独立工作区开始，特别防止同名的 v、x、plain 和 inRange 沿用旧值。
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
    switch k
        case 1
            check_value(s.v,[2 3])
            check_value(s.marked,[true false])
            check_value(s.plain,s.marked)
        case 2
            check_value(s.a,1)
            check_value(s.b,false)
            check_value(s.typeA,'double')
            check_value(s.typeB,'logical')
        case 3
            check_value(s.x,[79 80])
            check_value(s.wrong,[false false])
            check_value(s.below,[true false])
            check_value(s.left,true)
            check_value(s.right,false)
        case 4
            check_value(s.plain,false)
            check_value(s.grouped,true)
            check_value(s.v,[])
            check_value(s.skipped,false)
        case 5
            check_value(s.manual,true)
            check_value(s.timed,false)
            check_value(s.permit,false)
            check_value(s.oneMode,true)
            check_value(s.bothModes,false)
        case 6
            check_value(s.x,[-1 0 1 2 3 4])
            check_value(s.closed,logical([0 1 1 1 1 0]))
            check_value(s.openEnds,logical([0 0 1 1 0 0]))
            check_value(s.leftClosed,logical([0 1 1 1 0 0]))
            check_value(s.rightClosed,logical([0 0 1 1 1 0]))
        case 7
            check_value(s.x,256)
            check_value(s.first,true)
            check_value(s.chained,true)
            check_value(s.inside,false)
        case 8
            check_value(s.towardZero,[-2 2])
            check_value(s.x,[-1 0 2.5 255 256 NaN])
            check_value(s.inRange,logical([0 1 1 1 0 0]))
            check_value(s.whole,logical([1 1 0 1 1 0]))
            check_value(s.valid,logical([0 1 0 1 0 0]))
        case 9
            check_value(s.x,[-1 0 2.5 255 256 NaN])
            check_value(s.inRange,logical([0 1 1 1 0 0]))
            check_value(s.notInRange,logical([1 0 0 0 1 1]))
            check_value(s.outside,logical([1 0 0 0 1 0]))
            check_value(s.missing,logical([0 0 0 0 0 1]))
            check_value(s.rejected,logical([1 0 1 0 1 1]))
    end
end

function test_empty_index
    code = 'v = []; r = (false && true) | (v(1) > 0)';
    try
        evalc(code);
    catch issue
        assert(strcmp(issue.identifier,'MATLAB:badsubscript'), ...
            '空数组首项访问的实际错误标识为 %s',issue.identifier)
        message = regexprep(issue.message,'<a\s[^>]*>|</a>','');
        fprintf('【错误】%s\n%s\n%s\n\n',code,issue.identifier,strtrim(message))
        return
    end
    error('check:NoError','读取空数组首项没有触发预期错误')
end

function test_reads(v)
    fprintf('【对照】v = %d，直接访问首项\n',v)
    plain = false && true | (v(1) > 0)
    grouped = (false && true) | (v(1) > 0)
    check_value(plain,false)
    check_value(grouped,v > 0)

    fprintf('【计数】v = %d，用 readFirst 读取首项\n',v)
    reads = 0;
    first = false && true | (readFirst(v) > 0);
    plainReads = reads;
    reads = 0;
    second = (false && true) | (readFirst(v) > 0);
    check_value(first,plain)
    check_value(second,grouped)
    assert(plainReads == 0 && reads == 1)
    fprintf('false && true | (readFirst(v) > 0) → %d，读取 %d 次\n',first,plainReads)
    fprintf('(false && true) | (readFirst(v) > 0) → %d，读取 %d 次\n\n',second,reads)

    function x = readFirst(values)
        x = values(1);
        reads = reads + 1;
    end
end

function test_permission
    disp('【许可】[manual timed permit] → [oneMode bothModes]')
    expected = logical([0 0; 0 0; 0 0; 1 1; 1 0; 1 1; 1 0; 1 1]);
    row = 0;
    for manual = [false true]
        for timed = [false true]
            for permit = [false true]
                row = row + 1;
                oneMode = manual || timed && permit;
                bothModes = (manual || timed) && permit;
                check_value([oneMode bothModes],expected(row,:))
                fprintf('[%d %d %d] → [%d %d]\n',manual,timed,permit,oneMode,bothModes)
            end
        end
    end
    assert(row == size(expected,1))
end

function test_limits
    disp('【边界】先取整再查范围会误收哪些值')
    x = [-0.5 255.5 NaN -Inf Inf]
    rounded = fix(x)
    afterFix = (rounded >= 0) & (rounded <= 255)
    whole = x == fix(x)
    valid = (x >= 0) & (x <= 255) & whole
    check_value(rounded,[0 255 NaN -Inf Inf])
    check_value(afterFix,logical([1 1 0 0 0]))
    check_value(whole,logical([0 0 0 1 1]))
    check_value(valid,false(1,5))
end

function test_practice
    for x = 0:1
        a = ~x + 2;
        b = ~(x + 2);
        check_value(a,3-x)
        check_value(b,false)
        fprintf('R1 x=%d → a=%d (%s)，b=%d (%s)\n',x,a,class(a),b,class(b))
    end
    a = true; b = false; c = false;
    u = a | b & c;
    w = (a | b) & c;
    check_value(u,true)
    check_value(w,false)
    fprintf('R2 u=%d (%s)，w=%d (%s)\n',u,class(u),w,class(w))

    disp('P1')
    t = [19 20 21 24 25 NaN];
    low = (t >= 20) & (t < 21)
    high = (t >= 21) & (t <= 24)
    check_value(low,logical([0 1 0 0 0 0]))
    check_value(high,logical([0 0 1 1 0 0]))

    disp('P2')
    x = [-4 -3 -1.5 0 3 4 NaN];
    valid = (x >= -3) & (x <= 3) & (x == fix(x))
    outside = (x < -3) | (x > 3)
    check_value(valid,logical([0 1 0 1 1 0 0]))
    check_value(outside,logical([1 0 0 0 0 1 0]))

    disp('P3')
    inputs = {[],2,3};
    for enabled = [false true]
        for k = 1:numel(inputs)
            v = inputs{k};
            ok = enabled && ~isempty(v) && (v(1) >= 3);
            check_value(ok,enabled && k == 3)
            fprintf('enabled=%d，v=%s → ok=%d\n',enabled,mat2str(v),ok)
        end
    end
end
