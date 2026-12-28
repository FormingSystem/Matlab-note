% 独立复算 6.2。逐段与整份脚本核对工作区、回显和检查次数。
% SPDX-License-Identifier: Apache-2.0
check_book_while_loops

function check_book_while_loops
    file = fullfile(fileparts(mfilename('fullpath')),'while_loops.m');
    [parts,labels] = loop_sections('while_loops.m');
    expected = reference();
    assert(numel(parts)==24 && numel(parts)==numel(expected))
    outputs = cell(size(parts));
    final = struct();
    for j = 1:numel(parts)
        [state,outputs{j}] = loop_run(parts{j});
        check_state(state,expected{j},labels{j})
        fprintf('%s\n%s\n\n',labels{j},regexprep(outputs{j},'[\r\n]+$',''))
        for key = fieldnames(expected{j}).'
            final.(key{1}) = expected{j}.(key{1});
        end
    end
    [state,whole] = loop_run('',file);
    check_state(state,final,'6.2 整份脚本')
    assert(strcmp(whole,[outputs{:}]),'逐段与连续执行的回显或列对齐不同。')
    assert(strcmp(outputs{1},outputs{2}),'单行与多行回显应相同。')
    % 【04】最后一次加零不改变总和。直接查回显才能看出本轮是否走到末句。
    assert(isequal(sscanf(outputs{4},'%f'),[1;1;0;1]))
    check_entry(parts)
    check_conditions(parts)
    check_guards(parts)
    check_limits(parts)
    check_exercises(parts)
    disp('WHILE_LOOPS_OK sections=24')
end

function expected = reference
    % 手算各段末值。所有分数都可在 double 中精确表示。
    expected = {
        struct('k',0,'left',0)
        struct('k',0,'left',0)
        struct('a',1,'b',0)
        struct('k',0,'s',1,'result',11)
        struct('e',2,'n',2,'after',[2 2])
        struct('e',2,'n',0,'before',99)
        struct('e',1,'n',2,'after',[2 1])
        struct('e',1.5,'n',2,'after',[2 1.5])
        struct('v',[],'n',1,'after',1)
        struct('e',[4 2],'n',1,'ok',false)
        struct('e',[2 1],'n',2,'ok',true)
        struct('A',[0 5;0 1],'byColumn',logical([0 1]),'hasHigh',true, ...
            'x',[],'emptyOK',true,'ok',false)
        struct('x',[8 5 2 7],'k',3,'found',true,'value',2)
        struct('x',[8 5],'k',3,'found',false,'position',3)
        struct('d',-1.5,'n',2,'after',[2 -1.5])
        struct('x',1,'n',1)
        struct('e',8,'n',3,'ok',false)
        struct('e',1,'n',3,'needAdjust',true,'stillHigh',false)
        struct('e',2,'n',2,'limit',2,'ok',true,'atLimit',true)
        struct('k',9,'n',4,'x',1,'step',eps(1)/4,'stuck',true)
        struct('k',1,'s',4,'after',[1 4])
        struct('e',2,'n',1)
        struct('v',[1 2 4 1],'k',3,'s',3,'count',2)
        struct('d',-1.125,'n',3,'limit',3,'ok',true)
    };
end

function check_state(actual,expected,title)
    names = fieldnames(expected);
    assert(isequal(sort(fieldnames(actual)),sort(names)),'%s 的变量名不符。',title)
    for j = 1:numel(names)
        key = names{j};
        x = actual.(key);
        y = expected.(key);
        assert(strcmp(class(x),class(y)) && isequal(size(x),size(y)) && isequal(x,y), ...
            '%s 的 %s 类型、尺寸或值不符。',title,key)
    end
end

function code = change(code,old,new)
    assert(count(code,old)==1,'清单中应有唯一一处 %s。',old)
    code = strrep(code,old,new);
end

function id = failure(code,expected)
    id = '';
    try
        loop_run(code);
    catch problem
        id = problem.identifier;
    end
    assert(strcmp(id,expected),'预期 %s，实得 %s。',expected,id)
end

function hits = count_tests(code)
    % 只把需要计数的条件包进函数。短路跳过右项时，第二个计数器不动。
    hits = [0 0];
    observe(code,@probe)
    function value = probe(side,value)
        hits(side) = hits(side)+1;
        assert(hits(side)<=20,'检查次数超过本组有限样例的上界。')
    end
end

function observe(code,probe)
    % 在普通函数工作区运行，避免示例的变量进入计数器的工作区。
    evalc(code);
end

function check_entry(parts)
    for initial = [2 4 8]
        code = change(parts{5},'e = 8;',sprintf('e = %d;',initial));
        r = loop_run(code);
        hits = count_tests(change(code,'while e > 2','while probe(1,e > 2)'));
        assert(r.e==2 && r.n==log2(initial/2) && hits(1)==r.n+1)
        fprintf('变式 05　初始 e = %d　检查 %d 次　循环体 %d 轮　退出 e = %d\n', ...
            initial,hits(1),r.n,r.e)
    end
    % 去掉初值后停在显示之前，先查变量是否存在，再单独验证读取失败。
    code = change(parts{6},'before = 99;','');
    r = loop_run(extractBefore(code,'disp('));
    assert(r.n==0 && ~isfield(r,'before'))
    id = failure(code,'MATLAB:UndefinedFunction');
    fprintf('变式 06　未预设 before　n = %d　before 存在 = %d　读取时 %s\n', ...
        r.n,isfield(r,'before'),id)
end

function check_conditions(parts)
    % 即使未如预期报错，测试体也会把输入改为零。
    for pair = {'NaN','1+2i'; 'MATLAB:nologicalnan','MATLAB:nologicalcomplex'}
        code = change(parts{9},'[-2 3]',pair{1});
        fprintf('变式 09　直接判断 %s　%s\n',pair{1},failure(code,pair{2}))
    end
    r = loop_run(parts{12});
    assert(~all(r.byColumn) && r.hasHigh && r.emptyOK && ~r.ok)
    fprintf('变式 12　按列 = %s　全表有超限 = %d　空输入 all = %d　要求非空时 = %d\n', ...
        mat2str(double(r.byColumn)),r.hasHigh,r.emptyOK,r.ok)
end

function check_guards(parts)
    % 四列分别为左项检查、右项检查、循环体执行次数及是否命中。
    expected = [1 0 0 0;1 1 0 1;3 3 2 1;3 2 2 0];
    cases = {'[]','[2 8]','[8 5 2]','[8 5]'};
    for j = 1:numel(cases)
        code = change(parts{13},'[8 5 2 7]',cases{j});
        r = loop_run(code);
        hits = count_tests(change(code,'while k <= numel(x) && x(k) > 2', ...
            'while probe(1,k <= numel(x)) && probe(2,x(k) > 2)'));
        assert(isequal([hits r.k-1 r.found],expected(j,:)))
        assert(isfield(r,'value')==r.found && (~r.found || r.value==2))
        fprintf('变式 13　x = %s　左项 %d 次　右项 %d 次　循环体 %d 轮　k = %d　found = %d\n', ...
            cases{j},hits(1),hits(2),r.k-1,r.k,r.found)
    end
    id = failure(change(parts{14},'k <= numel(x) && x(k) > 2', ...
        'x(k) > 2 && k <= numel(x)'),'MATLAB:badsubscript');
    fprintf('变式 14　先读取再检查边界　%s\n',id)
    for initial = [-6 6]
        code = change(parts{15},'d = -6;',sprintf('d = %d;',initial));
        r = loop_run(code);
        hits = count_tests(change(code,'(d < -2) || (d > 2)', ...
            'probe(1,d < -2) || probe(2,d > 2)'));
        assert(r.n==2 && r.d==initial/4 && isequal(hits,[3 1+2*(initial>0)]))
        fprintf('变式 15　初始 d = %d　左项 %d 次　右项 %d 次　循环体 %d 轮\n', ...
            initial,hits(1),hits(2),r.n)
    end
    for expr = {'~isempty(x) & (x(1) > 2)','isempty(x) | (x(1) > 2)'}
        assert(contains(parts{16},['while ' expr{1}]))
        id = failure(['x = []; flag = ' expr{1} ';'],'MATLAB:badsubscript');
        fprintf('变式 16　x = []　先赋值 flag = %s　%s\n',expr{1},id)
    end
end

function check_limits(parts)
    expected = [0 2 1 0;2 2 1 1;2 3 0 1];
    values = [2 8 12];
    for j = 1:numel(values)
        r = loop_run(change(parts{19},'e = 8;',sprintf('e = %d;',values(j))));
        result = [r.n r.e r.ok r.atLimit];
        assert(isequal(result,expected(j,:)))
        fprintf('变式 19　初始 e = %d　[n e ok atLimit] = %s\n',values(j),mat2str(result))
    end
end

function check_exercises(parts)
    expected = [0 1 0 1;1 2 2 1;2 1.5 2 1.5];
    values = [1 4 6];
    for j = 1:numel(values)
        code = change(parts{22},'e = 4;',sprintf('e = %d;',values(j)));
        a = loop_run(code);
        b = loop_run(change(code,'e > 2','e >= 2'));
        assert(isequal([a.n a.e b.n b.e],expected(j,:)))
        fprintf('R2　初始 e = %d　> 的 [n e] = %s　>= 的 [n e] = %s\n', ...
            values(j),mat2str([a.n a.e]),mat2str([b.n b.e]))
    end
    for data = {'[]','[4 1]','[1 2 0]','[1;2;4;1]'}
        r = loop_run(change(parts{23},'[1 2 4 1]',data{1}));
        stop = find(r.v>2,1);
        if isempty(stop)
            stop = numel(r.v)+1;
        end
        assert(r.k==stop && r.count==stop-1 && r.s==sum(r.v(1:stop-1)))
        fprintf('P1　v = %s　[count s] = %s　k = %d\n',data{1},mat2str([r.count r.s]),r.k)
    end
    for initial = [-9 16 20 2]
        r = loop_run(change(parts{24},'d = -9;',sprintf('d = %d;',initial)));
        seq = initial./2.^(0:3);
        first = find(abs(seq)<=2,1);
        assert(r.ok==~isempty(first) && r.d==seq(r.n+1))
        assert((r.ok && r.n==first-1) || (~r.ok && r.n==r.limit))
        fprintf('P2　初始 d = %d　[n d ok] = %s\n',initial,mat2str([r.n r.d r.ok]))
    end
end
