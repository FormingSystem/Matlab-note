% 独立复算 6.1 的 22 段清单，核对逐轮回显、退出后的工作区和改写结果。
% SPDX-License-Identifier: Apache-2.0
check_book_for_loops

function check_book_for_loops
    file = fullfile(fileparts(mfilename('fullpath')),'for_loops.m');
    [parts,labels] = loop_sections('for_loops.m');
    assert(numel(parts)==22)
    expected = reference();
    outputs = cell(size(parts));
    final = struct();
    for j = 1:numel(parts)
        [state,outputs{j}] = loop_run(parts{j});
        check_state(state,expected{j},labels{j})
        fprintf('%s\n%s\n\n',labels{j},regexprep(outputs{j},'[\r\n]+$',''))
        % 旧值在后续清单不写入时仍保留。检查程序的 j 不会混入示例工作区。
        for key = fieldnames(expected{j}).'
            final.(key{1}) = expected{j}.(key{1});
        end
    end
    [state,whole] = loop_run('',file);
    check_state(state,final,'6.1 整份脚本')
    assert(strcmp(whole,[outputs{:}]),'逐段与连续执行的回显或列对齐不同。')
    check_entry
    check_shapes(parts)
    check_exit(parts{18})
    check_exercises(parts)
    disp('FOR_LOOPS_OK sections=22')
end

function expected = reference
    % 手算每段的末值和尺寸。循环变量在零轮后也要检查。
    x = [2 4 6];
    A = [2 4 6;3 5 7];
    expected = {
        struct('s',12,'v',6,'total',12)
        struct('s',12,'v',6,'total',12)
        struct('s',12,'v',6,'doubled',24,'result',25)
        struct('up',[1 2 3 4],'skip',[1 3 5],'down',[6 4 2],'s',12,'k',2)
        struct('n',1,'k',5,'first',0,'second',1,'zeroStep',zeros(1,0))
        struct('t',[0 0.3 0.6 0.9],'a',[0 1/3 2/3 1],'n',4,'v',0.9,'count',4,'lastTime',0.9)
        struct('n',4,'v',4)
        struct('A',x,'n',3,'v',6,'rounds',3,'shape',[1 1])
        struct('A',x.','n',1,'v',x.','rounds',1,'shape',[3 1])
        struct('A',A,'n',3,'v',[6;7],'last',[6;7])
        struct('a',0,'b',3,'rounds',[0 3],'v',zeros(0,1))
        struct('A',cat(3,[1 3 5;2 4 6],[7 9 11;8 10 12]), ...
            'n',6,'v',[11;12],'C',{{[2 4],6}},'box',{{6}})
        struct('x',x.','y',[4;8;12],'k',1,'ok',true)
        struct('A',A,'byFrame',[12;15],'byChannel',[5 9 13],'k',3)
        struct('A',A,'Y',[4 8 12;6 10 14],'W',logical([1 1 0;1 0 0]),'k',6)
        struct('a',[2 4 9],'v',6,'last',6)
        struct('stop',1,'k',15,'before',5,'after',15)
        struct('k',[],'sample',88,'n',0,'rounds',0,'shape',[0 0],'kept',88)
        struct('s',7,'v',6,'after',[6 7])
        struct('A',[1 0;2 3],'n',1,'v',[0;3],'whole',1,'each',3)
        struct('A',[6 4;5 5;3 7],'d',[2;0;-4],'k',3,'ok',true)
        struct('x',[4 0 -2 4],'y',[6 2 2 4],'s',6,'k',1,'v',4)
    };
end

function check_state(actual,expected,title)
    names = fieldnames(expected);
    assert(isequal(sort(fieldnames(actual)),sort(names)),'%s 的变量名不符。',title)
    for j = 1:numel(names)
        key = names{j};
        x = actual.(key);
        y = expected.(key);
        assert(strcmp(class(x),class(y)) && isequal(size(x),size(y)), ...
            '%s 的 %s 类型或尺寸不符。',title,key)
        if isnumeric(y) && any(y(:)~=fix(y(:)))
            % 【06】的十进制时间和三等分点，允许 1 附近一个浮点间隔的误差。
            assert(all(abs(x(:)-y(:))<=eps(1)),'%s 的 %s 数值偏差过大。',title,key)
        else
            assert(isequaln(x,y),'%s 的 %s 值不符。',title,key)
        end
        if iscell(y)
            assert(all(cellfun(@(v) isa(v,'double'),x)),'%s 的元胞内容类型不符。',title)
        end
    end
end

function check_entry
    calls = 0;
    n = 0;
    s = 0;
    for v = sequence()
        n = n + 1;
        s = s + v;
    end
    assert(calls==1 && n==3 && s==12)
    fprintf('变式 01　右端求值 %d 次　循环体执行 %d 次　s = %d\n',calls,n,s)

    function values = sequence
        calls = calls + 1;
        values = [2 4 6];
    end
end

function changed = change(part,old,new)
    assert(count(part,old)==1,'清单中应有唯一一处 %s。',old)
    changed = strrep(part,old,new);
end

function check_shapes(parts)
    seq = {5:2,5:-2:5,1:0:3,zeros(0,1),[]};
    rounds = zeros(1,numel(seq));
    for j = 1:numel(seq)
        for v = seq{j}
            rounds(j) = rounds(j)+1;
            if j==4
                assert(isequal(size(v),[0 1]))
            end
        end
    end
    assert(isequal(rounds,[0 1 0 1 0]))
    fprintf('变式 05　5:2、5:-2:5、1:0:3 的轮数　%s\n',mat2str(rounds(1:3)))
    fprintf('变式 11　zeros(0,1)、[] 的轮数　%s\n',mat2str(rounds(4:5)))

    r = loop_run(change(parts{13},'[2;4;6]','[2 4 6]'));
    assert(r.ok && isequal(r.y,[4 8 12]))
    fprintf('变式 13　改用行向量　y = %s\n',mat2str(r.y))

    % 截在修正前，避免把第二个循环补写的数当作第一个循环的结果。
    first = extractBefore(parts{15},'for k = 1:numel(A)');
    r = loop_run(first);
    assert(isequal(r.Y,[4 8 0;6 0 0]) && isequal(find(~r.W),[4;5;6]))
    r = loop_run(change(first,'[2 4 6;3 5 7]','[2 4 0;3 0 0]'));
    same = isequal(r.Y,2*r.A);
    missing = find(~r.W);
    assert(same && isequal(missing,[4;5;6]))
    fprintf('变式 15　漏写处输入为零　数值相同 = %d　未写的线性下标 = %s\n',same,mat2str(missing))
end

function check_exit(part)
    body = extractBefore(extractAfter(part,'sample = 88;'),'kept = sample');
    r = loop_run(body);
    assert(r.n==0 && isequal(r.k,[]) && ~isfield(r,'sample'))
    fprintf('变式 18　未预设变量　size(k) = %s　sample 存在 = %d\n', ...
        mat2str(size(r.k)),isfield(r,'sample'))

    % 右端的取数错误中断赋值，保留进入循环前的两个值。
    z = [];
    k = 99;
    sample = 88;
    id = '';
    try
        for k = z(1)
            sample = k;
        end
    catch problem
        id = problem.identifier;
    end
    assert(strcmp(id,'MATLAB:badsubscript') && k==99 && sample==88)
    fprintf('变式 18　z = [] 时取 z(1)　%s　k = %d　sample = %d\n',id,k,sample)
end

function check_exercises(parts)
    r = loop_run(change(parts{19},'[3 1 3]','zeros(0,1)'));
    assert(isequal(size(r.v),[0 1]) && isequal(size(r.s),[0 1]) && isequal(size(r.after),[0 2]))
    fprintf('R1　改用零行一列　size(v) = %s　size(after) = %s\n',mat2str(size(r.v)),mat2str(size(r.after)))
    r = loop_run(change(parts{20},'[1 0;2 3]','[1 0 2 3]'));
    assert(r.whole==3 && r.each==3)
    fprintf('R2　改用行向量　whole = %d　each = %d\n',r.whole,r.each)

    r = loop_run(change(parts{21},'[6 4;5 5;3 7]','[3 7]'));
    assert(r.ok && isequal(r.d,-4))
    fprintf('P1　只留最后一帧　d = %d\n',r.d)
    r = loop_run(change(parts{21},'[6 4;5 5;3 7]','zeros(0,2)'));
    assert(r.ok && isequal(size(r.d),[0 1]))
    fprintf('P1　零行两列　size(d) = %s\n',mat2str(size(r.d)))

    % P2 的显示语句也要复用读数。再读一次 x(k) 不改变总和，需单独查。
    assert(numel(regexp(parts{22},'\<x\s*\('))==1 && contains(parts{22},'v = x(k);'), ...
        'P2 每轮只能按下标读取一次原数组。')
    for data = {'[4 0 -2 4]','[4;0;-2;4]','zeros(0,1)'}
        r = loop_run(change(parts{22},'[4 0 -2 4]',data{1}));
        assert(isequal(size(r.y),size(r.x)) && r.s==sum(r.x))
        for k = 1:numel(r.x)
            assert(r.y(k)==sum(r.x(k:end)))
        end
        fprintf('P2　x = %s　y = %s　size(y) = %s　s = %d\n', ...
            data{1},mat2str(r.y),mat2str(size(r.y)),r.s)
    end
end
