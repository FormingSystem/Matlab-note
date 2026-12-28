% 逐段运行 7.7，核对正常输出、出错时留下的值，以及整份脚本的行为。
% SPDX-License-Identifier: Apache-2.0
check_guards()

function check_guards()
    home = fileparts(mfilename('fullpath'));
    items = guard_cases();
    [ok,id] = reference();
    assert(numel(items)==32 && nnz(~cellfun(@isempty,id))==24)
    disp('逐段运行。未处理的错误只列标识，保留出错前的显示。【16】在示例中处理了错误。')
    for j = 1:32
        item = items(j);
        [~,fn] = fileparts(item.file);
        assert(strcmp(which(fn),fullfile(home,item.file)))
        assert(contains(item.call,[fn '(']) && contains(item.source,[fn '(']))
        [txt,err,state] = function_run(item.call);
        expected = strjoin(nonempty({ok{j},id{j}}),newline);
        assert(strcmp(err,id{j}) && strcmp(txt,expected),'%s 的回显或标识不符。',item.label)
        check_state(state,j)
        fprintf('\n%s\n%s\n',item.label,txt)
    end
    [txt,err,allVars] = function_run('run(''guard_calls.m'')');
    assert(isempty(err) && strcmp(txt,strjoin(nonempty(ok),newline)))
    check_state(allVars,0)
    fprintf('\n整份运行跳过 24 行试错语句。【14】分段失败后和整份运行结束时 r 都是 %g。\n',allVars.r)
    check_edges()
    fprintf('GUARD_CALLS_OK sections=%d\n',numel(items))
end

function parts = nonempty(parts)
    parts = parts(~cellfun(@isempty,parts));
end

function check_state(s,j)
    expected = struct();
    if j==4, expected.x = [4 5]; end
    if j==0 || j==6
        expected.x = single([2;5]);
        expected.p = [2 5];
    end
    if j==0 || j==14, expected.r = 3; end
    if j==18, expected.M = [0 4;1 8;2 5;2 3;1 2]; end
    if j==0 || j==22, expected.M = [0 4;1 8;2 5;3 3;1 2]; end
    assert(isequal(sort(fieldnames(s)),sort(fieldnames(expected))))
    for name = fieldnames(expected).'
        v = expected.(name{1});
        a = s.(name{1});
        assert(strcmp(class(v),class(a)) && isequal(v,a))
    end
end

function [ok,id] = reference()
    % 每一行对应一个清单。左列把调用成功或报错前的显示逐字保留下来。
    multi = @(varargin) strjoin(varargin,newline);
    sizeId = 'MATLAB:validation:IncompatibleSize';
    stepId = 'Time:Step';
    table = {
        multi('     8','    12'), ''
        '', sizeId
        '', 'MATLAB:validators:mustBePositive'
        '', 'MATLAB:badsubscript'
        multi('     7     7','     1     2'), ''
        multi('single','double','     2     5'), ''
        '    65    66', ''
        '', sizeId
        '   0', 'MATLAB:validators:mustBeFinite'
        multi('     7','     1     0','     1     2     3'), ''
        '', 'MATLAB:validators:mustBeRow'
        '', 'MATLAB:validators:mustBeA'
        '     2     5', 'MATLAB:incorrectSize'
        '     3', 'Time:Order'
        '     2', 'ADC:Range'
        multi('     2','ADC:Range','第 2 笔码值为 8。','    42'), ''
        '', 'MATLAB:expectedFinite'
        '     1     1     0    -1', stepId
        '     0', stepId
        '     0', stepId
        multi('     0','     1','     2'), stepId
        '     1     1     1    -2', stepId
        '     3', 'MATLAB:validators:mustBeA'
        '     0', 'Move:Order'
        '     4', 'MATLAB:expectedScalar'
        '   0', 'MATLAB:invalidType'
        '   1', 'Move:Diff'
        multi('        1000','     1'), ''
        multi('     0','     3'), sizeId
        multi('     6     6','     6     6'), ''
        multi('    -2','    3.3000'), 'ADC:Voltage'
        '     2', stepId
    };
    ok = table(:,1);
    id = table(:,2);
end

function check_edges()
    converted = inspect77(single([2;5]));
    codes = inspect77('AB');
    assert(isa(converted,'double') && isequal(converted,[2 5]))
    assert(isa(codes,'double') && isequal(codes,[65 66]))
    fprintf('R2　%s %s，%s %s\n',class(converted),mat2str(converted),class(codes),mat2str(codes))
    % 保留尺寸声明，只去掉类型转换。先看形状，再用原题的验证函数。
    col = single([2;5]);
    row = size_only(col);
    assert(isa(row,'single') && isequal(row,single([2 5])))
    expect(@() no_cast(col),'MATLAB:validators:mustBeA');
    expect(@() no_cast('AB'),'MATLAB:validators:mustBeA');
    fprintf('R2　只保留尺寸时为 %s %s，两组加回验证均报 MATLAB:validators:mustBeA\n',class(row),mat2str(row))
    assert(isequal(pair77([1i 2]),[1i 2]))
    assert(isequal(pair77('12'),[49 50]))
    assert(isequal(row77(zeros(1,0)),zeros(1,0)))
    expect(@() row77([]),'MATLAB:validators:mustBeRow');
    expect(@() strict77(single(6)),'MATLAB:invalidType');
    expect(@() strict77(6),'MATLAB:incorrectSize');
    expect(@() strict77(single([6 6])),'MATLAB:invalidType');
    disp('D1　只改尺寸 MATLAB:incorrectSize，只改类型 MATLAB:invalidType')
    assert(isequal(strict77([6 6]),[6 6]))
    expect(@() row77([1i Inf]),'MATLAB:validators:mustBeReal');
    expect(@() strict77([2;5]),'MATLAB:incorrectSize');
    expect(@() strict77(single([2 5])),'MATLAB:invalidType');
    expect(@() gain77(4,Inf),'MATLAB:validators:mustBeFinite');
    expect(@() assert([true true]),'MATLAB:assertion:LogicalScalar');
    expect(@() assert([]),'MATLAB:assertion:LogicalScalar');
    assert(all([]))
    % 只比较实部会漏过纯虚数。空、非实和负值各自触发断言。
    assert(1i >= 0)
    check_values([0 3 7])
    expect(@() check_values([]),'ADC:Input');
    expect(@() check_values(1i),'ADC:Input');
    expect(@() check_values([0 -1]),'ADC:Input');
    check_values(Inf)
    disp('非负检查　1i >= 0 为真。加实数检查后 []、1i、[0 -1] 报 ADC:Input，[0 3 7] 和 Inf 通过。')
    expect(@() codes77([]),'MATLAB:expectedNonempty');
    expect(@() ticks77([]),'MATLAB:incorrectNumcols');
    expect(@() report77([1 NaN]),'MATLAB:expectedFinite');
    % 区分同标识的不同相邻对。修掉第一对后，原包末尾还有一次倒退。
    m = [0 4;1 8;2 5;2 3;1 2];
    first = expect(@() ticks77(m),'Time:Step');
    m(4,1) = 3;
    next = expect(@() ticks77(m),'Time:Step');
    assert(contains(first,'3、4') && contains(next,'4、5'))
    m(5,1) = 4;
    assert(ticks77(m)==5)
    fprintf('原包　%s\n改第一处后　%s\n两处都改后　%d 帧\n',first,next,ticks77(m))
    % 第一次求值失败必须立即停下，不能先求两个位置再验证。
    calls = [];
    expect(@() checked77(@bad,1,2),'MATLAB:expectedFinite');
    assert(isequal(calls,1))
    calls = [];
    expect(@() checked77(@bad,2,1),'Move:Order');
    assert(isempty(calls))
    expect(@() checked77(@(t) t.^2,single(1),2),'MATLAB:invalidType');
    assert(checked77(@(t) 4-t,1,2)==-1 && checked77(@(t) t.^2,0,2)==4)
    assert(travel75([0 1 4],1,2)==1 && travel75([0 1],1,2)==1)
    expect(@() readings77(single([1 2])),'MATLAB:invalidType');
    expect(@() readings77([1;2]),'MATLAB:incorrectSize');
    expect(@() readings77([-eps 0]),'ADC:Voltage');
    expect(@() readings77([0 3.3+eps(3.3)]),'ADC:Voltage');
    assert(readings77([3.3 0])==-3.3)
    expect(@() ticks77([5 0;6 2;6 9;8 7]),'Time:Step');
    assert(ticks77([5 0;6 2;7 9;8 7])==4)
    disp('首端返回 NaN 时只调用一次，端点逆序时不调用。相邻边界与练习复验通过。')

    function x = bad(t)
        calls(end+1) = t;
        x = NaN;
    end
end

function y = size_only(x)
    arguments
        x (1,2)
    end
    y = x;
end

function y = no_cast(x)
    arguments
        x (1,2) {mustBeA(x,'double'),mustBeRow}
    end
    y = x;
end

function check_values(c)
    ok = ~isempty(c) && isreal(c) && all(c(:) >= 0);
    assert(ok,'ADC:Input','请提供至少一笔读数，且每笔都须为非负实数。')
end

function msg = expect(action,id)
    try
        action();
    catch ME
        assert(strcmp(ME.identifier,id),'预期 %s，实际 %s。',id,ME.identifier)
        msg = ME.message;
        return
    end
    error('Book:ExpectedError','没有出现预期的错误 %s。',id)
end
