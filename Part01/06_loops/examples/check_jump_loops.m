% 复算 6.5。核对逐段和连续运行的回显、变量，以及改变跳转位置后的行为。
% SPDX-License-Identifier: Apache-2.0
check_book_jump_loops

function check_book_jump_loops
    file = fullfile(fileparts(mfilename('fullpath')),'jump_loops.m');
    [parts,labels] = loop_sections('jump_loops.m');
    [expected,displayed] = reference();
    assert(numel(parts)==25 && numel(parts)==numel(expected) && numel(parts)==numel(displayed))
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
    check_state(state,final,'6.5 整份脚本')
    assert(strcmp(whole,[outputs{:}]),'逐段和连续执行的回显或列对齐不同。')
    check_paths(parts)
    check_break(parts)
    check_continue(parts)
    check_progress(parts)
    check_nested(parts)
    check_exercises(parts)
    disp('JUMP_LOOPS_OK sections=25')
end

function [expected,displayed] = reference
    % 手算每次执行后的完整工作区。保留循环变量和最后一次实际读取的值。
    x = [2 0 5];
    y = [4 0 6];
    A = [2 6 8;9 4 7];
    expected = {
        struct('x',x,'k',3,'v',5,'n',3,'s',7)
        struct('x',x,'k',2,'v',0,'n',1,'s',2)
        struct('x',x,'k',3,'v',5,'n',2,'s',7)
        struct('x',x,'k',3,'v',5,'n',3,'s',7)
        struct('x',[5 8 9],'k',2,'pos',2)
        struct('k',3,'s',3)
        struct('s',4,'v',0)
        struct('v',2.5,'n',3)
        struct('A',[3 -1 5;2 9 1],'v',[5;1],'s',11)
        struct('x',[3 7 -1],'used',2,'k',3)
        struct('x',[3 7 -1],'used',2,'k',3)
        struct('x',[4 -1 6 0 9],'s',10,'v',0)
        struct('x',y,'k',2,'n',4,'s',4,'v',0)
        struct('x',y,'k',4,'n',3,'s',10,'v',6)
        struct('x',y,'k',4,'n',3,'s',10,'v',6)
        struct('x',[4 0 6 0],'k',5,'n',4,'s',10,'v',0)
        struct('A',A,'m',2,'n',3,'pos',[2;1],'r',2,'c',1)
        struct('A',A,'m',2,'n',3,'pos',[3;3],'r',2,'c',3)
        struct('A',A,'m',2,'n',3,'hit',[2 1],'r',2,'c',1)
        struct('A',A,'m',2,'n',3,'hit',[1 2],'r',1,'c',2)
        struct('x',[0 5 0 8 4],'s',13,'k',4)
        struct('x',[1 4 2],'k',3,'pos',3)
        struct('x',[0 -1 4 -9 7],'n',2,'s',4,'v',-9)
        struct('A',[-1 0 -2;3 7 -4;8 5 -6],'m',3,'n',3,'pos',[2 1 0],'r',3,'c',3)
        struct('p',[true;false],'a',1,'b',0,'k',1)
    };
    % 按每条 disp 的位置列出实际应显示的行，包括首行缩进和最后的换行。
    read = rows([1 2;2 0;3 5]);
    displayed = {
        [read rows([3 3 7])]
        [rows([1 2;2 0]) rows([2 1 2])]
        [read rows([3 2 7])]
        [read rows([3 3 7])]
        rows([2 2])
        rows([3 3 1])
        [rows(4) rows([0 4])]
        [rows([1 10;2 5]) sprintf('    3.0000    2.5000\n   1\n')]
        [rows([3 2;-1 9;5 1]) rows(11)]
        [rows([1;2;3]) rows([3 2])]
        [rows([1;2;3]) rows([3 2])]
        rows([4 4;6 10;0 10])
        rows([1 1 4;2 2 0;3 2 0;4 2 0;2 4 0])
        rows([1 1 4;2 2 0;3 3 6;4 10 1])
        rows([1 1 4;2 2 0;3 3 6;4 10 1])
        rows([1 1 4;2 2 0;3 3 6;4 4 0;5 10 1])
        [rows([1 2;2 1]) rows([2;1])]
        [rows([1 1;2 2]) rows([3;3])]
        [rows([1 1 2;2 2 1]) rows([2 1])]
        rows([1 2])
        rows([2 5;4 13])
        rows(3)
        rows([2 4])
        rows([2 1 0])
        rows([1 0])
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

function trace = observe(code)
    % 只包裹要检查的表达式。每个表达式真正被求值时，才把 k 记下来。
    trace = {[],[],[]};
    execute(code,@probe)
    function value = probe(index,k,value)
        trace{index}(end+1) = k;
        assert(numel(trace{index})<=8,'检查次数超过本组有限样例的上界。')
    end
end

function execute(code,probe) %#ok<INUSD>
    % 把清单变量与记录用的变量分隔开。
    evalc(code);
end

function check_paths(parts)
    % 加零与跳过加法的结果相同。把读数、计数和加法各自发生的下标记录下来。
    indices = {1:3,1:3,1:3; 1:2,1,1; 1:3,[1 3],[1 3]; 1:3,1:3,[1 3]};
    for j = 1:4
        code = change(parts{j},'v = x(k);','v = probe(1,k,x(k));');
        code = change(code,'n = n + 1;','n = probe(2,k,n + 1);');
        trace = observe(change(code,'s = s + v;','s = probe(3,k,s + v);'));
        assert(isequal(trace,indices(j,:)))
        fprintf('变式 %02d　x = [2 0 5]　读取下标 %s　计数下标 %s　累加下标 %s\n', ...
            j,mat2str(trace{1}),mat2str(trace{2}),mat2str(trace{3}))
    end
    for data = {'[2 5 0]','[0 2 5]'}
        out = zeros(4,3);
        for j = 1:4
            r = loop_run(change(parts{j},'[2 0 5]',data{1}));
            out(j,:) = [r.k r.n r.s];
        end
        stop = find(r.x==0,1);
        assert(isequal(out,[3 3 7;stop stop-1 sum(r.x(1:stop-1));3 2 7;3 3 7]))
        fprintf('变式 01～04　x = %s　按清单顺序，每行 [k n s] = %s\n',data{1},mat2str(out))
    end
    for item = {'[8 5 9]',1,1; '[5 4 9]',3,3; '[5 4 5]',3,0; '[]',[],0}.'
        [r,displayed] = loop_run(change(parts{5},'[5 8 9]',item{1}));
        assert(isequal(r.k,item{2}) && r.pos==item{3} && strcmp(displayed,rows([item{2} item{3}])))
        assert((r.pos==0 && all(r.x<=5)) || (r.x(r.pos)>5 && all(r.x(1:r.pos-1)<=5)))
        fprintf('变式 05　x = %s　k = %s　pos = %d　disp([k pos]) 显示%s', ...
            item{1},mat2str(r.k),r.pos,displayed)
    end
end

function check_break(parts)
    % 两种写法都会停在 k = 3，检查第三次是否已经进入循环体。
    for item = {'k <= 4',1:3; 'k < 3',1:2}.'
        code = change(parts{6},'while k <= 4',['while ' item{1}]);
        r = loop_run(code);
        code = change(code,['while ' item{1}],['while probe(1,k,' item{1} ')']);
        trace = observe(change(code,'if k == 3','if probe(2,k,k == 3)'));
        assert(isequal([r.k r.s],[3 3]) && isequal(trace{1},1:3) && isequal(trace{2},item{2}))
        fprintf('变式 06　while %s　入口检查 k = %s　进入循环体的 k = %s　[k s] = %s\n', ...
            item{1},mat2str(trace{1}),mat2str(trace{2}),mat2str([r.k r.s]))
    end
    [r,displayed] = loop_run(change(parts{7},'break',''));
    assert(isequal([r.v r.s],[7 11]) && strcmp(displayed,[rows([4;0;7]) rows([7 11])]))
    fprintf('变式 07　删掉 break　循环内依次显示 4、0、7　循环后 [v s] = %s\n',mat2str([r.v r.s]))
    [q,displayed] = loop_run(change(parts{7},'break','continue'));
    assert(isequal(q,r) && strcmp(displayed,[rows([4;7]) rows([7 11])]))
    fprintf('变式 07　改为 continue　循环内依次显示 4、7　循环后 [v s] = %s\n',mat2str([q.v q.s]))
    % 只去掉 break 时，若误以为分支贯穿，给 s 加零也察觉不到。
    code = change(parts{7},'[4 0 7]','[4 2 7]');
    code = change(code,'case 0','case 2');
    [r,displayed] = loop_run(change(code,'break',''));
    assert(isequal([r.v r.s],[7 11]) && strcmp(displayed,[rows([4;2;7]) rows([7 11])]))
    fprintf('变式 07　删掉 break 并改为 [4 2 7] 与 case 2　循环内显示 4、2、7　[v s] = %s\n',mat2str([r.v r.s]))
    for item = [2 48 64;1 4 4;1 3 4;1 1 0]
        code = change(parts{8},'v = 20;',sprintf('v = %d;',item(1)));
        r = loop_run(code);
        trace = observe(change(code,'if v <= 3 || n >= 4','if probe(1,n,v <= 3) || probe(2,n,n >= 4)'));
        result = [r.n r.v r.v<=3];
        assert(isequal(result,item(2:4).'))
        assert(isequal(trace{1},1:r.n) && isequal(trace{2}(:),(1:r.n-item(4)).'))
        fprintf('变式 08　起始 v = %d　[n v 达标] = %s　右项 n >= 4 检查 %d 次\n', ...
            item(1),mat2str(result),numel(trace{2}))
    end
end

function check_continue(parts)
    for item = {'[3 -1 -5; 2 9 1]',5; '[-3 -1 -5; 2 9 1]',0}.'
        r = loop_run(change(parts{9},'[3 -1 5; 2 9 1]',item{1}));
        assert(isequal(r.v,[-5;1]) && r.s==item{2})
        fprintf('变式 09　A = %s　最后 v = %s　s = %d\n',item{1},mat2str(r.v),r.s)
    end
    for item = {'[-3 -7 -1]',0; '[3 7 0]',3}.'
        p = loop_run(change(parts{10},'[3 7 -1]',item{1}));
        q = loop_run(change(parts{11},'[3 7 -1]',item{1}));
        assert(isequal(p,q) && p.k==3 && p.used==item{2})
        fprintf('变式 10、11　x = %s　两段 [k used] = %s\n',mat2str(p.x),mat2str([p.k p.used]))
    end
    % NaN 与零比较时，< 和 >= 都为假。要保留跳过的条件，应对原判断整体取反。
    p = loop_run(change(parts{10},'[3 7 -1]','[3 NaN]'));
    code = change(parts{11},'[3 7 -1]','[3 NaN]');
    q = loop_run(code);
    r = loop_run(change(code,'if x(k) >= 0','if ~(x(k) < 0)'));
    assert(isequal([p.used q.used r.used],[2 1 2]) && isequaln(p,r))
    fprintf('变式 10、11　x = [3 NaN]　10 的 used = %d　11 的 used = %d　11 改用 ~(x(k) < 0) 后 used = %d\n', ...
        p.used,q.used,r.used)
    % 先作整体判断再取反，混合真值和空列也要与含 continue 的路径一致。
    for item = {'true',[0 0]; 'false',[1 1]; '[true;false]',[1 0]; 'false(0,1)',[1 0]}.'
        code = change(parts{25},'[true; false]',item{1});
        r = loop_run(code);
        assert(isequal([r.a r.b],item{2}))
        code = change(code,'if ~p','if ~(~isempty(p) && all(p(:)))');
        t = loop_run(code);
        assert(t.a==r.a && t.a==t.b)
        fprintf('变式 25　p = %s　[a b] = %s　整体判断后再取反 = %s\n', ...
            item{1},mat2str([r.a r.b]),mat2str([t.a t.b]))
    end
    r = loop_run(change(parts{12},'[4 -1 6 0 9]','NaN'));
    assert(isnan(r.v) && isnan(r.s))
    fprintf('变式 12　x = NaN　[v s] = %s\n',mat2str([r.v r.s]))
    wrong = change(parts{12},'if v < 0','if v <= 0');
    r = loop_run(skip_first(wrong,'v == 0','v <= 0'));
    assert(r.v==9 && r.s==19)
    fprintf('变式 12　先对 v <= 0 执行 continue，再对零执行 break　[v s] = %s\n',mat2str([r.v r.s]))
end

function code = skip_first(code,stop,skip)
    % 交换两个完整的 if 块。提早跳过时，本轮再也到不了停止检查。
    block = sprintf('if %s\n        break\n    end',stop);
    next = sprintf('if %s\n        continue\n    end',skip);
    gap = [newline '    '];
    code = change(strrep(code,sprintf('\r\n'),newline),[block gap next],[next gap block]);
end

function check_progress(parts)
    % 左项、右项和实际读数分别计数。分别核对读过哪些项与下标是否越过末项。
    for data = {'[4 0 6]','[4 0 6 0]','[4 0 6 0 8]','[0 0 0]','[0]','[]'}
        for j = 13:16
            input = '[4 0 6]';
            if j==16
                input = '[4 0 6 0]';
            end
            code = change(parts{j},input,data{1});
            r = loop_run(code);
            code = change(code,'while k <= numel(x) && n < 4', ...
                'while probe(1,k,k <= numel(x)) && probe(2,k,n < 4)');
            trace = observe(change(code,'v = x(k);','v = probe(3,k,x(k));'));
            n = min(numel(r.x),4);
            read = 1:n;
            next = n+1;
            first = find(r.x(1:n)==0,1);
            if j==13 && ~isempty(first)
                next = first;
                read = min(1:4,next);
            end
            checks = [read next];
            assert(isequal(trace{1},checks) && isequal(trace{2},checks(checks<=numel(r.x))))
            assert(isequal(trace{3}(:),read(:)) && r.n==numel(read) && r.k==next && r.s==sum(r.x(read)))
            assert(isfield(r,'v')==~isempty(read) && (isempty(read) || r.v==r.x(read(end))))
            if j==13 && strcmp(data{1},'[4 0 6 0]')
                continue
            elseif isempty(r.x) && j==13
                label = '13～16';
            elseif j==13
                label = '13';
            elseif j==14 && ~isempty(r.x)
                label = '14～16';
            else
                assert(isequal(r,previous))
                continue
            end
            previous = r;
            fprintf('变式 %s　x = %s　左项 %d 次　右项 %d 次　读取下标 %s　[k s 下标越过末项] = %s\n', ...
                label,data{1},numel(trace{1}),numel(trace{2}),mat2str(trace{3}), ...
                mat2str([r.k r.s r.k>numel(r.x)]))
        end
    end
end

function check_nested(parts)
    % 记录每次读取的行列号。最后只对调循环头，下标的含义不变。
    perRow = [1 1;1 2;2 1];
    order = {perRow,[1 1;1 2;1 3;2 1;2 2;2 3],perRow,[1 1;1 2]};
    for j = 17:20
        body = change(parts{j},'if A(r,c) > 5', ...
            sprintf('visits = [visits; r c];\n        if A(r,c) > 5'));
        code = ['visits = zeros(0,2);' newline body];
        observed = loop_run(code);
        assert(isequal(observed.visits,order{j-16}))
        fprintf('变式 %02d　依次检查的 [r c] = %s\n',j,mat2str(observed.visits))
    end
    byFrame = change(code,sprintf('for r = 1:m\n    for c = 1:n'), ...
        sprintf('for c = 1:n\n    for r = 1:m'));
    r = loop_run(byFrame);
    assert(isequal(r.visits,[1 1;2 1]) && isequal(r.hit,[2 1]))
    fprintf('变式 20　先逐帧　依次检查的 [r c] = %s　hit = %s\n',mat2str(r.visits),mat2str(r.hit))
    % 在外层判停语句两侧各记录一次，分清已进入的通道与完成收尾的通道。
    stop = 'if hit(1) > 0, break, end';
    body = change(parts{20},stop,['before(end+1) = r; ' stop '; after(end+1) = r;']);
    code = ['before = []; after = [];' newline body];
    for item = {'[2 6 8; 9 4 7]',1,[]; '[2 5 4; 9 4 7]',[1 2],1; '[2 5 4; 1 4 5]',[1 2],[1 2]}.'
        r = loop_run(strrep(code,'[2 6 8; 9 4 7]',item{1}));
        assert(isequal(r.before,item{2}) && isequal(r.after,item{3}))
        fprintf('变式 20　A = %s　判停前的通道号 %s　判停后的通道号 %s\n', ...
            item{1},mat2str(r.before),mat2str(r.after))
    end
    % 四段使用相同输入，分别核对每一行和全表的命中位置。
    cases = {
        '[5 4 3;1 2 0]',[0;0],[0;0],[0 0],[0 0]
        '[8 2 6;1 2 7]',[1;3],[3;3],[2 3],[1 1]
        '[5 4 3;1 2 7]',[0;3],[0;3],[2 3],[2 3]
        'zeros(0,3)',zeros(0,1),zeros(0,1),[0 0],[0 0]
        'zeros(2,0)',[0;0],[0;0],[0 0],[0 0]
    };
    values = cell(1,4);
    for item = cases.'
        for j = 17:20
            r = loop_run(change(parts{j},'[2 6 8; 9 4 7]',item{1}));
            if j<19
                answer = r.pos;
            else
                answer = r.hit;
            end
            assert(isequal(answer,item{j-15}))
            if r.m==0
                assert(isequal(r.r,[]) && ~isfield(r,'c'))
            elseif r.n==0
                assert(r.r==2 && isequal(r.c,[]))
            end
            values{j-16} = mat2str(answer);
        end
        fprintf('变式 17～20　A = %s　17、18 的 pos 各为 %s、%s　19、20 的 hit 各为 %s、%s\n', ...
            item{1},values{:})
    end
end

function check_exercises(parts)
    for item = {'[0 5 0 5 4]',[2 5;4 10];'[0 5 0 4 0]',[2 5;4 9;5 9]}.'
        [r,out] = loop_run(change(parts{21},'[0 5 0 8 4]',item{1}));
        assert(strcmp(out,rows(item{2})) && isequal([r.k r.s],item{2}(end,:)))
        fprintf('R1　x = %s　循环内显示 %s　循环后 [k s] = %s\n', ...
            item{1},mat2str(item{2}(1:end-1,:)),mat2str([r.k r.s]))
    end
    for item = {'[1]',1,1; '[1 2]',2,1; '[3 4]',0,0}.'
        code = change(parts{22},'[1 4 2]',item{1});
        p = loop_run(code);
        q = loop_run(change(code,'break',''));
        assert(p.pos==item{2} && q.pos==item{3})
        fprintf('R2　x = %s　保留 break 时 pos = %d　漏写时 pos = %d\n',item{1},p.pos,q.pos)
    end
    for item = {'[-9 7]',[0 0]; '[0 4 -9]',[2 4]; '[-1 -2]',[0 0]; '[0 -1 4]',[2 4]}.'
        code = change(parts{23},'[0 -1 4 -9 7]',item{1});
        p = loop_run(code);
        assert(isequal([p.n p.s],item{2}))
        fprintf('P1　x = %s　[n s] = %s　最后 v = %d\n',item{1},mat2str([p.n p.s]),p.v)
        if p.x(1)==-9
            q = loop_run(skip_first(code,'v == -9','v < 0'));
            assert(q.n==1 && q.s==7)
            fprintf('P1　x = %s　先跳过负数时 [n s] = %s　最后 v = %d\n',item{1},mat2str([q.n q.s]),q.v)
        end
    end
    % 空行没有首项，单独检查原有初值。再验两条判断互换后的原题。
    [p,out] = loop_run(change(parts{23},'[0 -1 4 -9 7]','zeros(1,0)'));
    assert(isequal([p.n p.s],[0 0]) && strcmp(out,rows([0 0])))
    fprintf('P1　x = zeros(1,0)　[n s] = %s\n',mat2str([p.n p.s]))
    q = loop_run(skip_first(parts{23},'v == -9','v < 0'));
    assert(q.n==3 && q.s==11 && q.v==7)
    fprintf('P1　原例先跳过负数　[n s] = %s　最后 v = %d\n',mat2str([q.n q.s]),q.v)
    for item = {'[0 -1;1 0]',[1 2]; 'zeros(0,3)',[0 0 0]; 'zeros(2,0)',zeros(1,0)}.'
        r = loop_run(change(parts{24},'[-1 0 -2; 3 7 -4; 8 5 -6]',item{1}));
        assert(isequal(r.pos,item{2}) && isequal(size(r.pos),[1 r.n]))
        fprintf('P2　A = %s　pos = %s　size(pos) = %s\n',item{1},mat2str(r.pos),mat2str(size(r.pos)))
    end
end
