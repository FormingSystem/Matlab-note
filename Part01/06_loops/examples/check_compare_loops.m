% 独立复算 6.3。核对逐轮回显、退出状态和两种循环改写后的边界。
% SPDX-License-Identifier: Apache-2.0
check_book_compare_loops

function check_book_compare_loops
    file = fullfile(fileparts(mfilename('fullpath')),'compare_loops.m');
    [parts,labels] = loop_sections('compare_loops.m');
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
    check_state(state,final,'6.3 整份脚本')
    assert(strcmp(whole,[outputs{:}]),'逐段与连续执行的回显或列对齐不同。')
    check_bounds(parts)
    check_columns(parts)
    check_positions(parts)
    check_index_class()
    check_capacity(parts)
    check_exercises(parts)
    disp('COMPARE_LOOPS_OK sections=24')
end

function [expected,displayed] = reference
    % 手算各段末值。小数序列单列出 R2026b 的存储值，避免用待验表达式作答案。
    A = [6 2 6;1 8 1];
    seq = [0 0.1 0.19999999999999998 0.3];
    expected = {
        struct('s',9,'n',3,'k',5,'after',[5 9])
        struct('s',9,'n',3,'k',7,'after',[7 9])
        struct('s',9,'last',5,'k',7,'nextSum',14)
        struct('s',15,'k',7,'total',15)
        struct('a',7,'h',-3,'b',1,'k',-2,'n',3,'last',1)
        struct('a',7,'h',-3,'b',2,'k',1,'n',2,'last',4)
        struct('u',[],'n',0,'k',2,'last',[])
        struct('k',4,'n',1,'last',2,'hasData',true)
        struct('A',zeros(2,3),'seq',A,'j',4,'v',[6;1])
        struct('n',1,'v',[],'seq',zeros(2,0),'j',1)
        struct('seq',seq,'x',0.30000000000000004,'n',3)
        struct('seq',seq,'j',5,'x',0.3)
        struct('x',[4 -1 3],'y',[4 3 6],'s',6,'j',4)
        struct('x',[4 -1 3],'y',[4 3 6],'s',6,'j',4,'i',3)
        struct('x',[5 0 0],'b',1,'s',5,'j',2)
        struct('x',[5 0 0],'b',1,'s',5,'j',4,'i',3)
        struct('cap',16,'need',10,'limit',24,'n',4,'ok',true)
        struct('cap',8,'need',10,'limit',12,'n',3,'ok',false)
        struct('cap',16,'need',12,'n',3,'ok',true)
        struct('cap',32,'need',14,'n',4,'ok',true,'k',4)
        struct('s',14,'u',5,'k',1,'t',14)
        struct('x',[7 0],'b',1,'s',7,'i',2)
        struct('A',zeros(2,3),'seq',[3 1 4;2 6 8],'y',[12 7 5],'j',4,'v',[4;8])
        struct('cap',12,'need',13,'n',2,'ok',false,'used',true)
    };
    % 单独验证每轮次序、重复读数及首行缩进，避免两种执行方式同时漏印。
    odd = rows([1 1 1;2 3 4;3 5 9]);
    growth = rows([1 4 8;2 8 10;3 16 12]);
    prefix = [rows([4 3 6]) rows([6 4])];
    displayed = {
        [odd 'after =' newline rows([5 9])]
        [odd 'after =' newline rows([7 9])]
        [rows([5 7 9]) 'nextSum =' newline rows(14)]
        [rows([3 3;5 8;7 15]) 'total =' newline rows(15)]
        rows([7 4 1;3 1 -2])
        [rows([7 4]) rows([2 4 1])]
        [rows([0 2]) rows([0 0 0 0])]
        [flag('hasData',true) rows([1 2 4])]
        [rows([1 6 1;2 2 8;3 6 1;0 0 0;0 0 0]) rows(4)]
        rows([1 0 1;0 0 0])
        [rows([4 3]) sprintf('%.17g\n',0.3,0.30000000000000004)]
        [sprintf('%d  %.17g\n',[1:4;seq]) rows([4 5])]
        prefix
        prefix
        rows([5 1 2])
        rows([5 3 4])
        [rows([1 2;2 4;3 8;4 16]) flag('ok',true)]
        [rows([3 8 16]) flag('ok',false)]
        [growth flag('ok',true)]
        [growth rows([4 32 14]) flag('ok',true)]
        rows([14 14 5 1])
        rows([7 2 1])
        rows([12 7 5;12 7 5;1 3 4])
        [rows([1 6 10;2 12 13]) flag('ok',false) flag('used',true)]
    };
end

function text = rows(values)
    text = sprintf([repmat('%6d',1,size(values,2)) newline],values.');
end

function text = flag(name,value)
    text = sprintf('%s =\n  logical\n   %d\n',name,value);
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

function check_bounds(parts)
    assert(strcmp(change(parts{5},'b = 1;','b = 2;'),parts{6}))
    for j = 5:6
        r = loop_run(parts{j});
        seq = r.a:r.h:r.b;
        assert(r.n==numel(seq) && r.last==seq(end) && r.k==r.last+r.h && r.k<r.b)
        fprintf('变式 %02d　b = %d　序列 %s　[n last k] = %s\n', ...
            j,r.b,mat2str(seq),mat2str([r.n r.last r.k]))
    end
    for b = [1 2]
        code = change(parts{7},'2:2:1',sprintf('2:2:%d',b));
        r = loop_run(change(code,'k <= 1',sprintf('k <= %d',b)));
        q = loop_run(change(parts{8},'k <= 2',sprintf('k <= %d',b)));
        assert(r.n==b-1 && r.n==q.n && r.k==q.k && q.hasData==(r.n>0))
        assert(isequal(r.u,r.last,q.last) && numel(r.u)==r.n)
        fprintf('变式 07、08　上界 %d　u = %s　last = %s　[n k hasData] = %s\n', ...
            b,mat2str(r.u),mat2str(r.last),mat2str([r.n q.k q.hasData]))
    end
end

function check_columns(parts)
    % 用同一条写零语句，分辨读取入口值和重新读取已被改写的矩阵。
    code = change(parts{9},'disp([j v.''])','seen(:,j) = v;');
    snap = loop_run(code);
    live = loop_run(change(code,'seq(:,j)','A(:,j)'));
    direct = loop_run(['A = [6 2 6;1 8 1]; j = 1; for v = A, ' ...
        'seen(:,j) = v; A(:) = 0; j = j+1; end']);
    assert(isequal(direct.seen,snap.seen,snap.seq) && isequal(live.seen,[6 0 0;1 0 0]))
    fprintf('变式 09　for 与读取 seq 得 %s　改读 A 得 %s\n',mat2str(snap.seen),mat2str(live.seen))
    for dims = [0 0 2 1 3;1 3 0 3 1]
        input = sprintf('zeros(%d,%d)',dims);
        code = change(parts{10},'for v = zeros(0,1)',['for v = ' input]);
        code = change(code,'seq = zeros(2,0)',['seq = ' input]);
        [r,out] = loop_run(code);
        shape = [dims(1) 1]*(dims(2)>0);
        assert(r.n==dims(2) && r.j==r.n+1 && isequal(size(r.v),shape))
        assert(strcmp(out,rows(repmat([r.n shape],2,1))))
        fprintf('变式 10　%s　两种写法都做 %d 轮　size(v) = %s\n',input,r.n,mat2str(shape))
    end
    r = loop_run(change(parts{11},'x = x + 0.1;', ...
        'seen(n) = x; x = x + 0.1;'));
    assert(r.seen(3)>r.seq(3) && r.x>r.seq(end))
    fprintf('变式 11　第三项　冒号 %.17g　重复相加 %.17g\n',r.seq(3),r.seen(3))
end

function check_positions(parts)
    for x = {'zeros(1,0)','4','[4 -1 3]'}
        a = loop_run(change(parts{13},'[4 -1 3]',x{1}));
        b = loop_run(change(parts{14},'[4 -1 3]',x{1}));
        assert(isequal(a.y,b.y,cumsum(a.x)) && isequal(size(a.y),size(a.x)))
        assert(a.j==b.j && b.j==numel(b.x)+1 && a.s==b.s && b.s==sum(b.x))
        assert(isempty(b.i)==isempty(b.x) && (isempty(b.i) || b.i==b.j-1))
        fprintf('变式 13、14　x = %s　size(y) = %s　[s j] = %s　i = %s\n', ...
            x{1},mat2str(size(a.y)),mat2str([a.s a.j]),mat2str(b.i))
    end
    for x = {'[5 0 0]','[5 2 0]'}
        a = loop_run(change(parts{15},'[5 0 0]',x{1}));
        b = loop_run(change(parts{16},'[5 0 0]',x{1}));
        assert(a.s==5 && b.s==sum(a.x) && a.j==2 && b.j==4)
        fprintf('变式 15、16　x = %s　[s 轮数 j]　while %s　for %s\n', ...
            x{1},mat2str([a.s a.j-1 a.j]),mat2str([b.s b.j-1 b.j]))
    end
end

function check_index_class
    % 用同一上界检验条件循环和两种冒号写法的下一位置及其类型。
    for m = uint8([254 255])
        j = 1;
        while j <= m
            j = j + 1;
        end
        next = j;
        for i = 1:m
            j = i + 1;
        end
        limited = j;
        for i = 1:double(m)
            j = i + 1;
        end
        assert(isequal(next,double(m)+1,j) && isa(next,'double') && isa(j,'double'))
        assert(isa(limited,'uint8') && limited==255)
        fprintf('下标类型　m = uint8(%d)　while %s %d　1:m %s %d　1:double(m) %s %d\n', ...
            m,class(next),next,class(limited),limited,class(j),j)
    end
end

function check_capacity(parts)
    for test = [10 1 1;24 16 15;0 4 3;10 16 8;1 1 0]
        code = change(parts{17},'cap = 1;',sprintf('cap = %d;',test(1)));
        r = loop_run(change(code,'limit = 24;',sprintf('limit = %d;',test(2))));
        assert(isequal([r.n;r.cap;r.ok],test(3:end)))
        fprintf('变式 17　初始 cap = %d　limit = %d　[n cap ok] = %s\n', ...
            test(1),r.limit,mat2str([r.n r.cap r.ok]))
    end
    % 零容量只用于有独立轮数上限的清单。
    r = loop_run(change(parts{19},'cap = 2;','cap = 0;'));
    assert(r.n==4 && r.cap==0 && r.need==14 && ~r.ok)
    fprintf('变式 19　初始 cap = 0　[n cap need ok] = %s\n',mat2str([r.n r.cap r.need r.ok]))
end

function check_exercises(parts)
    code = change(parts{21},'9:-4:2','9:-4:1');
    r = loop_run(change(code,'k >= 2','k >= 1'));
    assert(isequal([r.s r.t r.u r.k],[15 15 1 -3]))
    fprintf('R1　下界 1　[s t u k] = %s\n',mat2str([r.s r.t r.u r.k]))
    for x = {'[7 0]','[7 4]'}
        code = change(parts{22},'[7 0]',x{1});
        a = loop_run(code);
        code = change(code,'for i = 1:b','i = 1; while i <= b');
        b = loop_run(change(code,'b = 1;','b = 1; i = i + 1;'));
        assert(a.i==2 && a.s==sum(a.x) && b.i==2 && b.s==7)
        fprintf('R2　x = %s　[和 笔数]　for %s　while %s\n', ...
            x{1},mat2str([a.s a.i]),mat2str([b.s b.i-1]))
    end
    for data = {'zeros(2,0)','[3;2]','[3 1 4; 2 6 8]'}
        r = loop_run(change(parts{23},'[3 1 4; 2 6 8]',data{1}));
        assert(isequal(r.y,fliplr(sum(r.seq,1))) && isequal(r.A,zeros(size(r.seq))))
        assert(isequal(size(r.y),[1 size(r.seq,2)]) && r.j==size(r.seq,2)+1)
        fprintf('P1　A 原为 %s　y = %s　size(y) = %s　j = %d\n', ...
            data{1},mat2str(r.y),mat2str(size(r.y)),r.j)
    end
    for initial = [3 6 7]
        r = loop_run(change(parts{24},'need = 7;',sprintf('need = %d;',initial)));
        cap = [3 6 12];
        demand = initial + [0 3 6];
        first = find(cap>=demand,1);
        assert(r.ok==~isempty(first) && r.used==(r.n==2))
        assert((r.ok && r.n==first-1) || (~r.ok && r.used))
        assert(r.cap==cap(r.n+1) && r.need==demand(r.n+1))
        fprintf('P2　初始 need = %d　[n cap need ok used] = %s\n', ...
            initial,mat2str([r.n r.cap r.need r.ok r.used]))
    end
end
