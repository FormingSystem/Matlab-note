% 分别复算章末十二段清单，再核对整份回显、改错反例和时间窗边界。
% SPDX-License-Identifier: Apache-2.0
check_book_chapter3

function check_book_chapter3
    source = fullfile(fileparts(mfilename('fullpath')),'time_window.m');
    script = fileread(source,'Encoding','UTF-8');
    [labels,parts] = regexp(script,'(?m)^%% [^\r\n]*\r?\n','match','split');
    ids = {'R1','R2','R3','R4','R5','D1','D2','D3','D4','P1','P2','P3'};
    assert(numel(labels)==numel(ids) && isempty(strtrim(parts{1})))
    parts = parts(2:end);
    combined = '';
    for k = 1:numel(parts)
        title = strtrim(labels{k}(4:end));
        assert(startsWith(title,sprintf('【%02d】%s ',k,ids{k})))
        [s,transcript] = run_section(parts{k});
        switch k
            case 1
                assert(isequal(s.pairs,logical([1 0 1;0 0 1])))
                assert(isequal(s.test,true(1,3)) && isequal(s.known,logical([1 0 1])))
            case 2
                assert(s.a && s.b && s.either && ~s.one && ~s.check)
            case 3
                assert(isempty(s.x) && ~s.keep && s.stop)
            case 4
                assert(isequal(s.byColumn,true(1,3)) && isequal(s.byRow,[false;true]) && ~s.whole)
            case 5
                assert(s.cmd=="L" && s.x==3 && s.s==10)
            case 6
                assert(isequal(s.wrong,true(1,4)) && isequal(s.right,logical([0 1 1 0])))
            case 7
                assert(s.wrong && isequal(s.same,false(1,2)) && ~s.right)
            case 8
                assert(isequal(s.traceFlag,[1 1 0]) && islogical(s.alarmFlag))
            case 9
                assert(s.temp==70 && isequal(s.levels,[1 2]))
            case 10
                assert(isequal(s.inside,logical([0 1 1 0 0])) && s.hasPoint)
            case 11
                assert(isequal(s.inside,false(1,2)) && ~s.hasPoint && s.state==-1)
            case 12
                assert(isequal(s.hit,false(1,5)) && ~s.alarm)
        end
        fprintf('%s\n%s\n\n',title,strtrim(transcript))
        combined = [combined transcript]; %#ok<AGROW>
    end
    assert(strcmp(regexprep(combined,'\s+',''),regexprep(run_whole(source),'\s+','')))
    disp('【变式】')
    test_review(parts)
    test_corrections(parts)
    test_batches(parts)
    test_alarm(parts{12})
    check_chapter_sequence(fileparts(source))
    disp('CHAPTER3_OK sections=12')
end

function transcript = run_whole(source)
    format short
    format compact
    transcript = evalc('run(source)');
end

function [data,transcript] = run_section(block,probe) %#ok<INUSD>
    % 每次调用都有自己的工作区。只在需要计数的副本中传入 probe。
    format short
    format compact
    transcript = evalc(block);
    % 先一次取出清单里的变量，避免收集过程用循环下标覆盖示例中的 k。
    names = setdiff(who,{'block','probe','transcript'});
    assert(~ismember('names',names))
    data = cell2struct(eval(['{' strjoin(names,',') '}']),names,2);
end

function block = replace_input(block,name,value)
    % 变式只替换清单中的一行输入，保留原来的判断和赋值。
    pattern = ['(?m)^' name ' = [^\r\n]+;'];
    assert(numel(regexp(block,pattern))==1)
    block = regexprep(block,pattern,[name ' = ' mat2str(value) ';']);
end

function [s,calls] = count_right(block)
    calls = [0 0];
    block = strrep(block,'x(1) >= 3','probe(1,x(1) >= 3)');
    block = strrep(block,'x(1) < 3','probe(2,x(1) < 3)');
    s = run_section(block,@record);
    function value = record(index,value)
        calls(index) = calls(index) + 1;
    end
end

function test_review(parts)
    expected = [1 0 1;0 0 1];
    limits = [1.5 2];
    for k = 1:2
        s = run_section(replace_input(parts{1},'lo',limits(k)));
        assert(isequal(s.pairs,logical(expected(k,:))))
        fprintf('R1 lo=%g → pairs=%s，尺寸 1×3\n',s.lo,mat2str(double(s.pairs)))
    end
    for row = [0 0 0 0;0 1 1 1;1 0 1 1;1 1 1 0].'
        block = replace_input(parts{2},'a',logical(row(1)));
        s = run_section(replace_input(block,'b',logical(row(2))));
        assert(isequal([s.either;s.one;s.check],logical(row([3 4 4]))))
        fprintf('R2 a=%d，b=%d → either=%d，one=%d，xor=%d\n',s.a,s.b,s.either,s.one,s.check)
    end
    values = {[],2,3,NaN};
    results = [0 1;0 1;1 0;0 0];
    for k = 1:numel(values)
        block = replace_input(parts{3},'x',values{k});
        [s,calls] = count_right(block);
        assert(isequal([s.keep s.stop],logical(results(k,:))))
        assert(isequal(calls,[1 1]*(k~=1)))
        fprintf('R3 x=%s → keep=%d，stop=%d，&&、|| 的右项求值次数=%s\n', ...
            mat2str(s.x),s.keep,s.stop,mat2str(calls))
    end
    for k = 1:2
        inputs = {'[0 0 1] > 0','false(0,3)'};
        block = strrep(parts{4},'[0 0 1; 1 1 1] > 0',inputs{k});
        s = run_section(block);
        assert(isequal(s.byColumn,logical([0 0 k==1])))
        assert(isequal(s.byRow,false(2-k,1)) && s.whole==(k==2))
        assert(islogical(s.byRow) && islogical(s.byColumn) && islogical(s.whole))
        rowText = mat2str(double(s.byRow));
        if isempty(s.byRow)
            rowText = '空逻辑列';
        end
        fprintf('R4 A=%s → byColumn=%s，byRow=%s（%d×1），whole=%d\n', ...
            inputs{k},mat2str(double(s.byColumn)),rowText,size(s.byRow,1),s.whole)
    end
    commands = ["L" "L" "low" "l"];
    x = [3 4 4 4];
    expected = [10 11 11 9];
    for k = 1:numel(commands)
        block = strrep(parts{5},'cmd = "L"',sprintf('cmd = "%s"',commands(k)));
        block = replace_input(block,'x',x(k));
        block = strrep(block,'s = s + 10','before = s; s = s + 10');
        s = run_section(block);
        assert(s.s==expected(k) && s.before==s.s-10)
        fprintf('R5 cmd="%s"，x=%g → 离开 switch 时 s=%g，最后 s=%g\n',s.cmd,s.x,s.before,s.s)
    end
    % 交换两条 case 的顺序，保留分组里的重复候选，确认哪个分支先匹配。
    group = strfind(parts{5},'    case {"low","L"}');
    single = strfind(parts{5},'    case "L"');
    other = strfind(parts{5},'    otherwise');
    assert(isscalar(group) && isscalar(single) && isscalar(other) && group<single && single<other)
    block = parts{5};
    swapped = [block(1:group-1) block(single:other-1) block(group:single-1) block(other:end)];
    s = run_section(swapped);
    assert(s.s==12)
    fprintf('R5 独立 case 前移，组内仍含 "L" → 最后 s=%g\n',s.s)
end

function test_corrections(parts)
    s = run_section(parts{6});
    assert(isequal(s.n,[0 1 3 4]))
    fprintf('D1 n=%s → wrong=%s，right=%s\n',mat2str(s.n),mat2str(double(s.wrong)),mat2str(double(s.right)))
    for k = 1:2
        inputs = {'[0 1]','[1 0]'};
        s = run_section(strrep(parts{7},'[0 1]',inputs{k}));
        assert(s.wrong && s.right==(k==2) && isequal(s.same,logical([k==2 0])))
        fprintf('D2 a=%s，b=%s → wrong=%d，same=%s，right=%d\n', ...
            mat2str(double(s.a)),mat2str(double(s.b)),s.wrong,mat2str(double(s.same)),s.right)
    end
    for x = [7 8]
        repeat = sprintf('x = %d;\nalarmFlag = x >= 8;',x);
        fixed = run_section(repeat);
        assert(islogical(fixed.alarmFlag) && fixed.alarmFlag==(x==8))
        s = run_section(strrep(parts{8},'x = 7;',sprintf('x = %d;',x)));
        assert(isequal(s.traceFlag,[1 1 x==8]))
        fprintf('D3 独立重算 x=%d → alarmFlag=%d（logical）\n',x,fixed.alarmFlag)
        fprintf('D3 先输入 8，再输入 %d → traceFlag=%s\n',x,mat2str(s.traceFlag))
    end
    % 单独取第二轮的代码，读到 stale 这一行时应当还没有 alarmFlag。
    second = regexp(parts{8},'(?s)x = 7;.*?stale = alarmFlag;','match','once');
    assert(~isempty(second))
    check_missing_flag(second)
    for row = [49.9 0 0;50 1 1;50.1 1 1;69.9 1 1;70 1 2;70.1 1 2].'
        s = run_section(replace_input(parts{9},'temp',row(1)));
        assert(isequal(s.levels,row(2:3).'))
        fprintf('D4 temp=%g → levels=%s\n',s.temp,mat2str(s.levels))
    end
end

function check_missing_flag(second)
    try
        evalc(second);
    catch issue
        assert(ismember(issue.identifier,{'MATLAB:UndefinedFunction','MATLAB:refClearedVar'}))
        assert(x==7 && exist('alarmFlag','var')==0 && contains(issue.message,'alarmFlag'))
        message = regexprep(issue.message,'<a\s[^>]*>|</a>','');
        fprintf('D3 只输入 7，读取 alarmFlag\n%s\n%s\n',issue.identifier,strtrim(message))
        return
    end
    error('check:NoError','第二轮不应读到 alarmFlag 的旧值')
end

function test_batches(parts)
    % 输入、逐项标志和批次状态。空批次与非空但全未知的批次分开核对。
    cases = {
        [],                         [],             -2
        [NaN NaN],                  [0 0],          -1
        [1 5 NaN],                  [0 0 0],         0
        [1 2 3.5 5 NaN],           [0 1 1 0 0],     1
        [1.99 2 2.01 4.99 5 5.01], [0 1 1 1 0 0],   1
        [5 4 1],                    [0 1 0],         1
        2,                          1,               1
        5,                          0,               0
    };
    for k = 1:size(cases,1)
        t = cases{k,1};
        expected = logical(cases{k,2});
        state = cases{k,3};
        for j = 10:11
            s = run_section(replace_input(parts{j},'t',t));
            assert(isequaln(s.t,t) && isequal(size(s.inside),size(t)))
            assert(islogical(s.inside) && isequal(s.inside,expected))
            assert(islogical(s.hasPoint) && isequal(s.hasPoint,state==1))
        end
        assert(s.state==state)
        fprintf('P1/P2 t=%s（%d×%d）→ inside=%s，hasPoint=%d，state=%d\n', ...
            mat2str(t),size(t,1),size(t,2),mat2str(double(s.inside)),s.hasPoint,s.state)
    end
end

function test_alarm(block)
    t = [1 2 3.5 5 NaN];
    cases = {
        t,   [3.2 2.8 NaN 3.1 4], [0 0 0 0 0]
        t,   [3.2 3   NaN 3.1 4], [0 1 0 0 0]
        t,   [3.2 2.8 3   3.1 4], [0 0 1 0 0]
        [],  [],                  []
        2,   3,                   1
        NaN, 4,                   0
    };
    for k = 1:size(cases,1)
        input = replace_input(block,'t',cases{k,1});
        s = run_section(replace_input(input,'v',cases{k,2}));
        assert(isequaln(s.t,cases{k,1}) && isequaln(s.v,cases{k,2}))
        assert(islogical(s.hit) && isequal(s.hit,logical(cases{k,3})))
        assert(islogical(s.alarm) && isequal(s.alarm,any(cases{k,3})))
        fprintf('P3 t=%s，v=%s → hit=%s，alarm=%d\n', ...
            mat2str(s.t),mat2str(s.v),mat2str(double(s.hit)),s.alarm)
    end
end

function check_chapter_sequence(folder)
    % 单独运行各节，再依书中顺序在同一工作区执行。各节的旧变量不得改变后续回显。
    names = {'relations','truth_values','evaluation','grouping','reduce_flags', ...
             'choose_path','branch_order','select_range','time_window'};
    text = cell(size(names));
    expected = '';
    finalValues = struct();
    count = 0;
    for k = 1:numel(names)
        text{k} = fileread(fullfile(folder,[names{k} '.m']),'Encoding','UTF-8');
        count = count + numel(regexp(text{k},'(?m)^%% '));
        [values,output] = run_section(text{k});
        expected = [expected output]; %#ok<AGROW>
        fields = fieldnames(values);
        for j = 1:numel(fields)
            finalValues.(fields{j}) = values.(fields{j});
        end
    end
    [actual,output] = run_section(strjoin(text,newline));
    assert(strcmp(regexprep(expected,'\s+',''),regexprep(output,'\s+','')))
    assert(isequaln(actual,finalValues) && count==96)
    fprintf('CHAPTER3_SEQUENCE_OK scripts=%d sections=%d\n',numel(names),count)
end
