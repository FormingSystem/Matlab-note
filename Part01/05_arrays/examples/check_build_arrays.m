% 逐段复算 5.1，再连跑整份脚本，核对回显及工作区各变量的类型、尺寸和值。
% SPDX-License-Identifier: Apache-2.0
check_book_build_arrays

function check_book_build_arrays
    source = fullfile(fileparts(mfilename('fullpath')),'build_arrays.m');
    script = fileread(source,'Encoding','UTF-8');
    [labels,parts] = regexp(script,'(?m)^%% [^\r\n]*\r?\n','match','split');
    assert(numel(labels)==15 && isempty(strtrim(parts{1})))
    combined = '';
    finalValues = struct();
    for k = 1:numel(labels)
        title = strtrim(labels{k}(4:end));
        assert(startsWith(title,sprintf('【%02d】',k)))
        block = parts{k+1};
        [s,transcript] = run_section(block);
        check_values(k,s,block)
        fprintf('%s\n%s\n',title,strtrim(transcript))
        if k==2
            % 整份运行会跳过注释，试错输出只写入本段日志。
            check_bad_row(block)
        end
        fprintf('\n')
        combined = [combined transcript]; %#ok<AGROW>
        % 同名变量取最后一次写入的值，其他变量保持不变。
        names = fieldnames(s);
        for j = 1:numel(names)
            finalValues.(names{j}) = s.(names{j});
        end
    end
    [actual,output] = run_section('',source);
    names = sort(fieldnames(finalValues));
    assert(isequal(sort(fieldnames(actual)),names))
    for j = 1:numel(names)
        same(actual.(names{j}),finalValues.(names{j}))
    end
    assert(strcmp(regexprep(combined,'\s+',' '),regexprep(output,'\s+',' ')))
    disp('BUILD_ARRAYS_OK sections=15')
end

function [state,transcript] = run_section(block,source)
    format short
    format compact
    if nargin==2
        transcript = evalc('run(source)');
    else
        transcript = evalc(block);
    end
    % 先一次性收集清单变量，避免遍历下标污染工作区。
    names = setdiff(who,{'block','source','transcript'});
    state = cell2struct(eval(['{' strjoin(names,',') '}']),names,2);
end

function check_bad_row(block)
    line = regexp(block,'(?m)^% (bad = [^\r\n]+)','tokens','once');
    assert(~isempty(line))
    try
        run_section(line{1});
    catch issue
        assert(strcmp(issue.identifier,'MATLAB:catenate:dimensionMismatch'))
        fprintf('%s\n%s\n',issue.identifier,issue.message)
        return
    end
    error('行宽不等的构造式没有触发预期错误。')
end

function same(actual,expected)
    % 仅比较数值会放过同值的逻辑量、整数和浮点数。
    assert(strcmp(class(actual),class(expected)))
    assert(isequal(size(actual),size(expected)) && isequaln(actual,expected))
end

function check_values(k,s,block)
    switch k
        case 1
            same(s.A,[10 24;11 28;12 31])
            same(s.B,s.A(:,[2 1]))
            same(s.pair,[11 28])
        case 2
            same(s.A,[4,-2;7,-3])
            same(s.B,[2;4])
            same(s.count,[4 2])
        case 3
            same(s.A,[10 24;11 28;12 31])
            same(s.B,[10 24])
            same(s.m,3)
            same(s.n,2)
            same(s.many,[3 2 6 3])
            same(s.one,[1 2 2 2])
        case 4
            same(s.A,[])
            same(s.B,zeros(0,2))
            same(s.C,zeros(3,0))
            same(s.a,[0 0 0 0 1])
            same(s.b,[0 2 0 0 1])
            same(s.c,[3 0 0 0 1])
        case 5
            same(s.step,[0 2 4])
            same(s.fixed,[0 2.5 5])
            same(s.back,[5 3 1])
            same(s.points,100)
        case 6
            same(s.up,zeros(1,0))
            same(s.zeroStep,zeros(1,0))
            same(s.none,zeros(1,0))
            same(s.shapes,[1 0;1 0;1 0])
            same(s.first,0)
            same(s.last,5)
        case 7
            same(s.square,zeros(3,3))
            same(s.column,[0;0;0])
            same(s.row,[1 1 1])
            same(s.id,[1 0 0;0 1 0])
        case 8
            same(s.raw,[NaN NaN NaN])
            same(s.seen,logical([0 0 0]))
            same(s.ready,logical([1 1 1]))
            same(s.kind,'logical')
        case 9
            same(s.p,uint16([8 6 4]))
            same(s.x,[0 0 0])
            same(s.y,uint16([0;0]))
            same(s.z,single([0;0]))
            same(s.dims,[1 3;2 1;2 1])
            same(s.types,'double uint16 single')
        case 10
            same(s.before,[8 6;0 0;0 0])
            same(s.after,s.before)
            same(s.A,s.after)
            same(s.used,2)
            same(s.counts,[3 2])
            first = run_section(extractBefore(block,'before = A'));
            same(first.A,s.before)
            same(first.used,1)
        case 11
            same(s.A,[8 6;0 0;0 0])
            same(s.seen,logical([1;0;1]))
            same(s.used,2)
            % 只取前 used 行会把第二行算进去，却漏掉第三行。
            assert(~all(s.seen(1:s.used)) && any(s.seen(s.used+1:end)))
        case 12
            same(s.x,6)
            same(s.y,2)
            same(s.A,[6,-2;2,-6])
            same(s.B,[4;-4])
            same(s.check,[2 2 2;2 1 2])
        case 13
            same(s.A,zeros(0,4))
            same(s.B,zeros(4,0))
            same(s.a,[0 4 0 0])
            same(s.b,[4 0 0 0])
            same(s.ok,logical([1 0]))
        case 14
            same(s.t,[9 7 5 3])
            assert(isa(s.s,'double') && isequal(size(s.s),[1 4]))
            same(s.s([1 end]),[9 2])
            % 内点的精确分数不能用二进制浮点数精确表示。
            assert(all(abs(s.s(2:3)-[20/3 13/3])<=4*eps(9)))
            same(s.data,NaN(4,2))
            same(s.dims,[4 2])
            same(s.singlePoint,2)
        case 15
            same(s.p,uint16([6 2 9]))
            same(s.n,3)
            same(s.A,uint16([0 0 0;6 2 9;0 0 0]))
            same(s.seen,logical([1;1;0]))
            same(s.used,2)
            % 改把全零帧写到第三行，数据表和笔数相同，已写位置却不同。
            other = run_section(strrep(strrep(block,'A(1,:)','A(3,:)'),'seen(1)','seen(3)'));
            same(other.A,s.A)
            same(other.used,s.used)
            same(other.seen,logical([0;1;1]))
    end
end
