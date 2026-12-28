% 逐节复算随书的 truth_values.m，核对类型、尺寸和取值，再与整份运行对照。
% SPDX-License-Identifier: Apache-2.0
check_book_truth

function check_book_truth
    source = fullfile(fileparts(mfilename('fullpath')),'truth_values.m');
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
    disp('【边界】逐项运算、标量真值与短路')
    test_boundaries
    disp('【练习】否定范围、量程、按位与和两列状态')
    test_practice
    disp('TRUTH_OK sections=8')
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
    for k = 1:numel(names)
        vars.(names{k}) = eval(names{k});
    end
end

function check_flags(actual,expected)
    % 数字 1 和逻辑真显示相似，除了逐项比值还必须查类型。
    assert(islogical(actual) && isequal(actual,logical(expected)))
end

function check_section(k,s)
    switch k
        case 1
            check_flags(s.high,0)
            check_flags(s.notHigh,1)
            check_flags(s.first,0)
            check_flags(s.flags,[0 1 0])
        case 2
            check_flags(s.different,[1 0 0])
            check_flags(s.negated,[1 0 0])
            assert(isa(s.k,'double') && isequal(s.k,2))
            assert(isa(s.z,'double') && isscalar(s.z) && isnan(s.z))
            check_flags(s.missingTest,[1 0])
        case 3
            check_flags(s.A,1)
            check_flags(s.B,1)
            check_flags(s.both,1)
            check_flags(s.either,1)
            check_flags(s.one,0)
            check_flags(s.plain,[1 1])
        case 4
            % 依次为两个输入、非、与、或、异或。
            check_flags(s.truth,[0 0 1 0 0 0; 0 1 1 0 1 1; ...
                                 1 0 0 0 1 1; 1 1 0 1 1 0])
        case 5
            check_flags(s.both,1)
            assert(isa(s.bits,'uint8') && isequal(s.bits,0) && strcmp(s.kind,'uint8'))
            check_flags(s.checks,[0 1])
        case 6
            check_flags(s.left,[1;1;1;0])
            check_flags(s.right,[1;1;1;0])
            check_flags(s.neither,[1;0;0;0])
            check_flags(s.check,[0 0 1 1 1; 0 1 1 1 0; 1 0 1 1 0; 1 1 0 0 0])
        case 7
            check_flags(s.left,[1;0;0;0])
            check_flags(s.right,[1;0;0;0])
            check_flags(s.check,[0 0 1 1; 0 1 0 0; 1 0 0 0; 1 1 0 0])
        case 8
            check_flags(s.A,[0 1 1 0])
            check_flags(s.B,[1 1 0 0])
            check_flags(s.inside,[0 1 0 0])
            check_flags(s.notInside,[1 0 1 1])
            check_flags(s.outside,[1 0 1 0])
            check_flags(s.bad,[0 0 0 1])
    end
end

function test_boundaries
    A = logical([0;0;1;1]);
    B = logical([0;1;0;1]);
    element = [(A & B) (A | B) xor(A,B)];
    check_flags(element,[0 0 0; 0 1 1; 0 1 1; 1 1 0])
    for k = 1:4
        scalar = [(A(k) && B(k)), (A(k) || B(k)), xor(A(k),B(k))];
        check_flags(scalar,element(k,:))
    end
    fprintf('逐项与标量逐行相同，[与 或 异或] → %s\n',mat2str(double(element)))

    % 逻辑运算扩展标量，不会改写 B 的尺寸。原表中直接拼 B 仍会失败。
    B = true;
    combined = [(A & B) (A | B) xor(A,B)];
    check_flags(combined,[0 1 1; 0 1 1; 1 1 0; 1 1 0])
    assert(isscalar(B) && isequal(size(A),[4 1]))
    fprintf('B=true，单独取三列逻辑结果 → %s\n',mat2str(double(combined)))
    try
        truth = [A B ~A (A & B) (A | B) xor(A,B)]; %#ok<NASGU>
        error('check:NoError','应拒绝行数不一致的横向拼接')
    catch issue
        assert(strcmp(issue.identifier,'MATLAB:catenate:dimensionMismatch'))
        fprintf('横拼 4×1 的 A 和 1×1 的 B → %s\n',issue.identifier)
    end

    % 右项在当前工作区和搜索路径中都无定义，访问它就会报错。
    assert(isempty(which('probe')),'请检查是否有名为 probe 的函数或脚本')
    leftFalse = false && probe;
    leftTrue = true || probe;
    check_flags(leftFalse,0)
    check_flags(leftTrue,1)
    fprintf('false && probe → %d\ntrue || probe → %d\n',leftFalse,leftTrue)
    try
        result = true && probe; %#ok<NASGU>
        error('check:NoError','短路与没有访问右项')
    catch issue
        assert(strcmp(issue.identifier,'MATLAB:UndefinedFunction'))
        fprintf('true && probe → %s\n',issue.identifier)
    end
    try
        result = false || probe; %#ok<NASGU>
        error('check:NoError','短路或没有访问右项')
    catch issue
        assert(strcmp(issue.identifier,'MATLAB:UndefinedFunction'))
        fprintf('false || probe → %s\n',issue.identifier)
    end
end

function test_practice
    x = 0;
    pair = [~x < 1, ~(x < 1)];
    check_flags(pair,[0 0])
    fprintf('R1 x=0, [~x < 1, ~(x < 1)] → %s\n',mat2str(double(pair)))
    x = -1;
    pair = [~x < 1, ~(x < 1)];
    check_flags(pair,[1 0])
    fprintf('R1 x=-1, [~x < 1, ~(x < 1)] → %s\n',mat2str(double(pair)))
    A = true; B = false;
    pair = [~(A & B), (~A) & (~B)];
    check_flags(pair,[1 0])
    fprintf('R2 A=1, B=0, [~(A & B), (~A) & (~B)] → %s\n',mat2str(double(pair)))
    B = true;
    pair = [A | B, xor(A,B)];
    check_flags(pair,[1 0])
    fprintf('R2 A=1, B=1, [A | B, xor(A,B)] → %s\n',mat2str(double(pair)))

    disp('P1')
    v = [1 2 3 4 NaN];
    A = v >= 2; B = v <= 3;
    pass = A & B
    fail = ~pass
    outside = (v < 2) | (v > 3)
    check_flags(pass,[0 1 1 0 0])
    check_flags(fail,[1 0 0 1 1])
    check_flags(outside,[1 0 0 1 0])

    a = uint8(4);
    for b = uint8([5 2])
        fprintf('P2 a=4, b=%d\n',b)
        common = bitand(a,b)
        active = a & b
        onlyOne = xor(a,b)
        different = a ~= b
        assert(isa(common,'uint8') && isequal(common,4*(b==5)))
        check_flags(active,1)
        check_flags(onlyOne,0)
        check_flags(different,1)
    end

    disp('P3')
    p = logical([0;1;1]); q = logical([1;0;1]);
    either = p | q
    one = xor(p,q)
    both = p & q
    alternative = (p | q) & ~(p & q)
    check_flags(either,[1;1;1])
    check_flags(one,[1;1;0])
    check_flags(both,[0;0;1])
    check_flags(alternative,one)
end
