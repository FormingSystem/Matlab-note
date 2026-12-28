% 复算 6.4。单独检查每段的变量、逐轮回显、整份脚本和相邻输入。
% SPDX-License-Identifier: Apache-2.0
check_book_nested_loops

function check_book_nested_loops
    file = fullfile(fileparts(mfilename('fullpath')),'nested_loops.m');
    [parts,labels] = loop_sections('nested_loops.m');
    [expected,displayed] = reference();
    assert(numel(parts)==24 && numel(parts)==numel(expected) && numel(parts)==numel(displayed))
    outputs = cell(size(parts));
    final = struct();
    for j = 1:numel(parts)
        [state,outputs{j}] = loop_run(parts{j});
        check_state(state,expected{j},labels{j})
        assert(strcmp(outputs{j},displayed{j}),'%s 的回显或列对齐不符。',labels{j})
        fprintf('%s\n%s\n',labels{j},outputs{j})
        for key = fieldnames(expected{j}).'
            final.(key{1}) = expected{j}.(key{1});
        end
    end
    [state,whole] = loop_run('',file);
    check_state(state,final,'6.4 整份脚本')
    assert(strcmp(whole,[outputs{:}]),'逐段和连续执行的回显或列对齐不同。')
    check_order(parts)
    check_ranges(parts)
    check_restart(parts)
    check_writes(parts)
    check_exercises(parts)
    disp('NESTED_LOOPS_OK sections=24')
end

function [expected,displayed] = reference
    % 独立列出手算结果。空值 [] 与零行或零列的矩阵要分开比较。
    A = [4 7 3;8 2 6];
    X = [4 0 3;8 2 0];
    D = [0 3 2 7;0 0 -1 4;0 0 0 5;0 0 0 0];
    expected = {
        struct('a',2,'b',3)
        struct('a',2,'b',3,'n',6)
        struct('a',2,'b',3,'n',5)
        struct('k',8,'entry',3)
        struct('A',A,'r',2,'c',3)
        struct('A',A,'r',2,'c',3)
        struct('A',A,'r',2,'c',3,'m',2,'n',3,'y',[12 9 9],'s',9)
        struct('A',A,'r',2,'c',3,'m',2,'n',3,'y',[12 21 30],'s',30)
        struct('a',3,'b',[],'last',[2 1],'n',3)
        struct('m',1,'a',2,'b',1)
        struct('A',zeros(0,3),'r',[],'c',3,'out',3,'hits',0)
        struct('A',zeros(2,0),'r',90,'c',[],'out',0,'hits',0)
        struct('A',X,'m',2,'n',3,'r',2,'c',3,'count',[2 0 1])
        struct('A',X,'m',2,'n',3,'r',3,'c',3,'count',[2 2 2])
        struct('A',X,'m',2,'n',3,'r',2,'c',4,'count',[2 0 1])
        struct('A',X,'m',2,'n',3,'r',2,'c',4,'count',[2 1 1])
        struct('A',A,'m',2,'n',3,'r',2,'c',3,'B',[8 14 6;16 4 12],'ok',true)
        struct('A',A,'m',2,'n',3,'r',2,'c',3,'t',6,'v',[4 7 3 8 2 6])
        struct('A',A,'m',2,'n',3,'r',2,'c',3,'B',[4 19 24;12 21 30],'s',30)
        struct('A',A,'m',2,'n',3,'r',2,'c',3,'B',[4 11 14;22 24 30],'s',30)
        struct('a',3,'b',[],'n',3)
        struct('A',[6 1;3 9],'s',[7;0],'c',3,'r',2)
        struct('A',[6 5 3;7 2 9],'m',2,'n',3,'r',2,'c',3,'y',[1;2])
        struct('x',[2 5 4 9],'d',D,'n',4,'a',4,'b',[],'t',6)
    };
    % 每次 disp 读出一行。保留首行空格，特别核对内层前后的输出位置。
    displayed = {
        [rows([1 1;1 2;1 3;2 1;2 2;2 3]) 'done' newline]
        ['start' newline rows([1 1 1;1 2 2;1 3 3]) 'finish' newline ...
         'start' newline rows([2 1 4;2 2 5;2 3 6]) 'finish' newline rows(6)]
        rows([1;2;1;2;3;5])
        [rows([1 7;1 8]) rows(8) rows([2 7;2 8]) rows(8) rows([3 7;3 8]) rows(8)]
        rows([1 1 4;2 1 8;1 2 7;2 2 2;1 3 3;2 3 6])
        rows([1 1 4;1 2 7;1 3 3;2 1 8;2 2 2;2 3 6])
        rows([12 9 9;12 9 9])
        rows([12 21 30;12 9 9])
        [rows([1 1;1 2]) rows([1 2 1]) rows([2 1]) rows([2 3 1;3 3 0]) rows([2 1])]
        rows([1 1 3;1 2 1;1 3 1;2 1 1])
        [rows([3 0 3]) rows([0 0])]
        [rows([0 0 90]) rows([0 0])]
        rows([1 3 2;2 1 0;3 2 1])
        rows([1 3 2;2 3 2;3 3 2])
        rows([2 0 1])
        rows([2 1 1])
        [rows([8 14 6;16 4 12]) sprintf('ok =\n  logical\n   1\n')]
        rows([4 7 3 8 2 6;4 8 7 2 3 6])
        [rows([4 19 24;12 21 30]) rows(30)]
        [rows([4 11 14;22 24 30]) rows(30)]
        rows([1 1;1 2;2 2;3 0])
        rows([7;0;7;12])
        rows([1;2;1;2])
        [rows(D) rows(6)]
    };
end

function text = rows(values)
    text = sprintf([repmat('%6d',1,size(values,2)) newline],values.');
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

function check_order(parts)
    % 不依靠 n 反推分组次数，另数两端的标记和内层实际执行次数。
    for dims = [0 2 2;3 0 3]
        code = change(parts{2},'1:2',sprintf('1:%d',dims(1)));
        [r,out] = loop_run(change(code,'1:3',sprintf('1:%d',dims(2))));
        counts = [count(out,'start') r.n count(out,'finish')];
        assert(isequal(counts,[dims(1) prod(dims) dims(1)]))
        fprintf('变式 02　外层 %d 轮，每次内层 %d 轮　[开始 内层体 结束] = %s\n', ...
            dims(1),dims(2),mat2str(counts))
    end
    code = change(parts{4},'for k = 7:8','for j = 7:8');
    code = change(code,'[entry k]','[entry j]');
    q = loop_run(change(code,'disp(k)','seen(k) = k;'));
    assert(isequal(q.seen,1:3) && q.j==8)
    fprintf('变式 04　内层改用 j　每次内层结束后的 k = %s　最后 j = %d\n',mat2str(q.seen),q.j)
    for data = {'[4 7 3]','zeros(0,3)','zeros(2,0)'}
        r = loop_run(change(parts{7},'[4 7 3; 8 2 6]',data{1}));
        assert(isequal(r.y,sum(r.A,1)) && isequal(size(r.y),[1 r.n]))
        fprintf('变式 07　A = %s　y = %s　size(y) = %s\n',data{1},mat2str(r.y),mat2str(size(r.y)))
    end
end

function check_ranges(parts)
    for bound = [1 2 3 4]
        code = change(parts{9},'3-a',sprintf('%d-a',bound));
        code = change(code,'n = n + 1;','n = n + 1; hits(a) = hits(a) + 1;');
        r = loop_run(['hits = [0 0 0];' newline code]);
        expected = max(0,bound-(1:3));
        assert(isequal(r.hits,expected) && r.n==sum(expected))
        assert(numel(r.b)==(bound>3))
        fprintf('变式 09　上界 %d-a　各组次数 %s　最后 b = %s　last = %s\n', ...
            bound,mat2str(r.hits),mat2str(r.b),mat2str(r.last))
    end
    for bound = [0 1 2]
        code = change(parts{10},'m = 1;',sprintf('m = %d;',bound));
        code = change(code,'disp([a b m])','hits(a) = hits(a) + 1;');
        r = loop_run(['hits = [0 0];' newline code]);
        assert(isequal(r.hits,[3 bound]))
        fprintf('变式 10　体内把 m 改成 %d　各组次数 %s\n',bound,mat2str(r.hits))
    end
    for data = {'zeros(0,3)','zeros(2,0)'}
        p = loop_run(change(parts{11},'zeros(0,3)',data{1}));
        q = loop_run(change(parts{12},'zeros(2,0)',data{1}));
        assert(isequal(p,q) && p.hits==0 && p.out==size(p.A,2))
        v = loop_run(['n = 0; for col = ' data{1} ', n = n + 1; end']);
        assert(v.n==p.out)
        if p.out==0
            assert(isequal(p.c,[]) && p.r==90 && isequal(v.col,[]))
        else
            assert(p.c==3 && isequal(p.r,[]) && isequal(size(v.col),[0 1]))
        end
        fprintf('变式 11、12　%s　[外层 内层体] = %s　r = %s　c = %s　按列 %d 轮\n', ...
            data{1},mat2str([p.out p.hits]),mat2str(p.r),mat2str(p.c),v.n)
    end
end

function check_restart(parts)
    % 忘记复位会让 r-1 显示上次的结果。直接在循环体中计数。
    for j = 13:14
        code = change(parts{j},'r = r + 1;','hits(c) = hits(c) + 1; r = r + 1;');
        r = loop_run(['hits = [0 0 0];' newline code]);
        if j==13
            assert(isequal(r.hits,[2 0 1],r.count))
        else
            assert(isequal(r.hits,[2 0 0]) && isequal(r.count,[2 2 2]))
        end
        fprintf('变式 %02d　实际内层体次数 %s　记录的 count = %s\n',j,mat2str(r.hits),mat2str(r.count))
    end
    for data = {'zeros(0,3)','zeros(2,0)'}
        for j = 13:16
            r = loop_run(change(parts{j},'[4 0 3; 8 2 0]',data{1}));
            assert(isequal(r.count,zeros(1,r.n)))
            if j<=14
                assert(isequal(r.c,last_index(r.n)))
            else
                assert(r.c==r.n+1)
            end
        end
        fprintf('变式 13～16　%s　四段均得到 count = %s　size(count) = %s\n', ...
            data{1},mat2str(r.count),mat2str(size(r.count)))
    end
end

function k = last_index(n)
    if n>0
        k = n;
    else
        k = [];
    end
end

function check_writes(parts)
    for j = 17:18
        r = loop_run(parts{j});
        swapped = change(parts{j},sprintf('for r = 1:m\n    for c = 1:n'), ...
            sprintf('for c = 1:n\n    for r = 1:m'));
        q = loop_run(swapped);
        if j==17
            assert(r.ok && q.ok && isequal(r.B,q.B,2*r.A))
            fprintf('变式 17　交换内外层后 B = %s　逐格一致\n',mat2str(q.B))
        else
            assert(isequal(q.v,q.A(:).') && isequal(r.v,reshape(r.A.',1,[])))
            assert(q.t==r.t && r.t==numel(r.A) && ~isequal(r.v,q.v))
            fprintf('变式 18　按行 %s　按列 %s　两次各写 %d 项\n',mat2str(r.v),mat2str(q.v),q.t)
        end
    end
    for data = {'[4 7 3; 8 2 6]','[4 7 3]','[0 1; 1 0]'}
        r = loop_run(change(parts{19},'[4 7 3; 8 2 6]',data{1}));
        q = loop_run(change(parts{20},'[4 7 3; 8 2 6]',data{1}));
        assert(isequal(r.B(:),cumsum(r.A(:))) && isequal(reshape(q.B.',[],1),cumsum(reshape(q.A.',[],1))))
        assert(r.s==q.s && r.s==sum(r.A(:)))
        fprintf('变式 19、20　A = %s　按帧 B = %s　按通道 B = %s　两者 s = %d\n', ...
            data{1},mat2str(r.B),mat2str(q.B),r.s)
    end
end

function check_exercises(parts)
    for upper = 1:3
        r = loop_run(change(parts{21},'a:2',sprintf('a:%d',upper)));
        assert(r.n==upper*(upper+1)/2 && numel(r.b)==(upper==3))
        fprintf('R1　内层 a:%d　n = %d　退出 b = %s\n',upper,r.n,mat2str(r.b))
    end
    for data = {'[6 1; 0 0]','[0 0; 3 9]','[6 1; 3 9]'}
        code = change(parts{22},'[6 1; 3 9]',data{1});
        r = loop_run(code);
        fixed = change(code,sprintf('c = 1;\nfor r = 1:2'),sprintf('for r = 1:2\n    c = 1;'));
        q = loop_run(fixed);
        assert(isequal(r.s,[sum(r.A(1,:));0]) && isequal(q.s,sum(q.A,2)))
        fprintf('R2　A = %s　外面设 c 得 %s　每行重设得 %s\n',data{1},mat2str(r.s),mat2str(q.s))
    end
    for data = {'[6 5 3]','[5;6]','zeros(0,3)','zeros(2,0)'}
        r = loop_run(change(parts{23},'[6 5 3; 7 2 9]',data{1}));
        assert(isequal(size(r.y),[r.m 1]) && isequal(r.y,sum(r.A>5,2)))
        fprintf('P1　A = %s　y = %s　size(y) = %s\n',data{1},mat2str(r.y),mat2str(size(r.y)))
    end
    for data = {'zeros(1,0)','2','[2 2]','[2 5 4 9]'}
        r = loop_run(change(parts{24},'[2 5 4 9]',data{1}));
        assert(isequal(r.d,triu(r.x-r.x.',1)) && r.t==r.n*(r.n-1)/2)
        fprintf('P2　x = %s　t = %d　非零差值 %d　size(d) = %s\n', ...
            data{1},r.t,nnz(r.d),mat2str(size(r.d)))
    end
end
