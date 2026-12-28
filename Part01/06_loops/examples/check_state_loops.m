% 复算 6.6。核对逐段和连续运行的回显、变量，以及改变输入或写入时刻后的状态。
% SPDX-License-Identifier: Apache-2.0
check_book_state_loops

function check_book_state_loops
    file = fullfile(fileparts(mfilename('fullpath')),'state_loops.m');
    [parts,labels] = loop_sections('state_loops.m');
    parts = strrep(parts,sprintf('\r\n'),newline);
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
    check_state(state,final,'6.6 整份脚本')
    assert(strcmp(whole,[outputs{:}]),'逐段和连续执行的回显或列对齐不同。')
    check_order(parts)
    check_short_examples(parts)
    check_observations(parts)
    check_readings(parts)
    check_groups(parts)
    disp('STATE_LOOPS_OK sections=25')
end

function [expected,displayed] = reference
    % 先按输入手算。所有同名变量以最后一段实际写入的值为准。
    a = [2 3 3]; b = [4 2 5];
    x = [3 2 4 3]; y = [3 3 3 2 3 3];
    A = [3 3 2 4 5 2 3;3 -1 3 3 2 3 2];
    z = zeros(1,0);
    expected = {
        struct('x',[2 4 1],'s',7,'h',[0 2 6],'k',3)
        struct('x',[2 4 1],'s',7,'h',[2 6 7],'k',3)
        struct('x',[2 4 1],'s',7,'old',6,'k',3)
        struct('x',z,'s',0,'h',z,'k',[])
        struct('x',x,'hits',3,'k',4)
        struct('x',x,'len',2,'k',4)
        struct('x',x,'len',1,'k',4)
        struct('x',[3 4 2 3],'inside',true,'ok',true,'enter',true,'leave',false,'k',4)
        struct('x',y,'len',2,'first',2,'seen',2,'k',2)
        struct('x',y,'len',2,'first',2,'k',6)
        struct('x',[3 3 3],'len',3,'first',3,'k',3)
        struct('x',[3 3 2 3 3],'len',2,'first',5,'k',5)
        struct('x',[3 -1 3],'len',2,'h',[1 0 2],'w',[1 0 1],'k',3)
        struct('x',[3 -1 3],'len',1,'h',[1 0 1],'w',[1 1 1],'k',3)
        struct('x',[-1 3 3],'id',[2 3],'keep',logical([0 1 1]),'y',[3 3])
        struct('x',[3 -1 3],'id',[1 3],'keep',logical([1 0 1]),'y',[3 3])
        struct('x',[3 3 2],'len',2,'h',[1 2 0],'w',[1 1 0],'k',2)
        struct('x',y,'len',2,'hits',5,'pairs',3,'runs',2,'k',6)
        struct('A',[a;b],'r',2,'k',3,'len',1)
        struct('a',a,'b',b,'len',1,'base',6,'k',3,'batch',2,'x',b)
        struct('a',a,'b',b,'len',1,'h',[3 0 1],'k',3,'batch',2,'x',b)
        struct('x',[1 4 2],'s',-2,'old',0,'k',3)
        struct('x',[2 4 5],'pos',3,'k',3)
        struct('x',[1 -1 0 1 1 2 0 1],'first',5,'len',2,'low',6,'k',8)
        struct('A',A,'r',2,'k',7,'len',0,'n',[2;1])
    };
    displayed = {
        [rows([0 2 6]) rows(7)]
        [rows([2 6 7]) rows(7)]
        rows([1 0 2 2;2 2 4 6;3 6 1 7])
        rows([0 1 0])
        rows([1 3 1;2 2 1;3 4 2;4 3 3])
        rows([1 3 1;2 2 0;3 4 1;4 3 2])
        rows([1 3 1;2 2 0;3 4 1;4 3 1])
        rows([1 1 0 1;2 0 0 1;3 0 1 0;4 1 0 1])
        rows([2 2 2])
        rows([1 1 0;2 2 2;3 3 2;4 0 2;5 1 2;6 2 2])
        rows([1 1 0;2 2 2;3 3 3])
        rows([1 1 0;2 2 2;3 0 2;4 1 2;5 2 5])
        rows([1 0 2;1 0 1])
        rows([1 0 1;1 1 1])
        rows([3 3;2 3;2 3])
        rows([3 3;1 3;3 2])
        [rows([1 2 0;1 1 0]) rows(2)]
        rows([1 1 1 0 0;2 2 2 1 1;3 3 3 2 1;4 0 3 2 1;5 1 4 2 1;6 2 5 3 2])
        rows([1 1 0;1 2 1;1 3 2;2 1 1;2 2 0;2 3 1])
        rows([1 1 1 0;1 2 2 1;1 3 3 2;2 1 4 3;2 2 5 0;2 3 6 1])
        rows([0 1 2;3 0 1])
        rows([1 5 4;2 4 0;3 0 -2])
        rows(3)
        rows([5 6])
        rows([2;1])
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

function code = input_line(code,name,x)
    original = extractBefore(code,newline);
    assert(startsWith(original,[name ' = ']))
    if isempty(x)
        text = sprintf('zeros(%d,%d)',size(x,1),size(x,2));
    else
        text = mat2str(x,17);
    end
    code = change(code,original,[name ' = ' text ';']);
end

function check_order(p)
    for c = {[2 4 1],[2 4 0],0,[2 -2],zeros(1,0)}
        x = c{1};
        a = loop_run(input_line(p{1},'x',x));
        b = loop_run(input_line(p{2},'x',x));
        assert(a.s==sum(x) && b.s==a.s)
        assert(isequal(b.h,cumsum(x)) && isequal(a.h,b.h-x))
        fprintf('变式 01、02　x = %s　前 %s　后 %s　和 %g\n',mat2str(x),mat2str(a.h),mat2str(b.h),a.s)
    end
    z = loop_run(p{4});
    fprintf('变式 04　size(h) = %s　size(k) = %s\n',mat2str(size(z.h)),mat2str(size(z.k)))
    bad = loop_run(change(p{3},sprintf('old = s;\n    s = s + x(k);'),sprintf('s = s + x(k);\n    old = s;')));
    assert(bad.old==7)
    fprintf('变式 03　更新后才复制　末轮 old = %d\n',bad.old)
    [~,out] = loop_run(change(p{8},'ok = x(k) >= 3;','ok = x(k) >= 3; inside = ok;'));
    assert(strcmp(out,rows([1 0 0 1;2 0 0 1;3 0 0 0;4 0 0 1])))
    fprintf('变式 08　提前写回 inside　四轮 enter 和 leave 全为零\n')
end

function [h,v] = by_position(x)
    % 独立按断点定位，按相邻对和段的两端验算，不使用待测的递推式。
    ok = x >= 3;
    h = zeros(size(x));
    for k = 1:numel(x)
        h(k) = k - max([0 find(~ok(1:k),1,'last')]);
    end
    second = find(ok(1:end-1) & ok(2:end)) + 1;
    first = 0;
    if ~isempty(second), first = second(1); end
    d = diff([0 ok 0]);
    v = [nnz(ok) numel(second) nnz(find(d==-1)-find(d==1)>=2) first];
end

function check_readings(p)
    cases = {zeros(1,0),3,[3 3],[3 3 3],[3 3 2],[3 3 2 3 3], ...
        [3 -1],[3 -1 3],[-1 3 3],[3 2 3],[3 3 -1 3 3],[0 5 3 2.9 3],[3 3 3 2 3 3]};
    for c = cases
        x = c{1};
        [h,v] = by_position(x);
        a = loop_run(input_line(p{5},'x',x));
        b = loop_run(input_line(p{6},'x',x));
        f = loop_run(input_line(p{9},'x',x));
        g = loop_run(input_line(p{10},'x',x));
        t = loop_run(input_line(p{14},'x',x));
        u = loop_run(input_line(p{18},'x',x));
        n = numel(x);
        stop = v(4);
        if stop==0, stop = n; end
        allLen = [0 h];
        assert(f.seen==stop && f.len==allLen(stop+1) && f.first==v(4))
        assert(a.hits==v(1) && b.len==allLen(end) && g.len==b.len && u.len==b.len)
        assert(isequal(t.h,h) && isequal(t.w,ones(size(x))))
        assert(isequal([u.hits u.pairs u.runs g.first],v))
        fprintf('变式 05、06、09、10、14、18　x = %s　长度 %s　[笔 对 段 首报] = %s　09 读取 %d 笔\n', ...
            mat2str(x),mat2str(h),mat2str(v),f.seen)
    end
    for c = {[3 3 3],[3 3 2 3 3]}
        x = c{1};
        a = loop_run(input_line(p{11},'x',x));
        b = loop_run(input_line(p{12},'x',x));
        assert(a.first==numel(x) && b.first==2+3*(numel(x)==5))
        fprintf('变式 11、12　x = %s　末次登记 %d、%d　正确首报 2\n',mat2str(x),a.first,b.first)
    end
    for c = {[3 -1],[3 -1 3],[3 3 2]}
        x = c{1};
        a = loop_run(input_line(p{13},'x',x));
        b = loop_run(input_line(p{14},'x',x));
        d = loop_run(input_line(p{17},'x',x));
        assert(isequal(a.w,double(x~=-1)))
        if x(2)==-1
            assert(a.len==numel(x)-1 && b.len==numel(x)-2)
            assert(isequal(a.h,b.h)==(numel(x)==2))
        else
            assert(isequal(b.h,d.h) && isequal(d.w,[1 1 0]) && d.len==2 && b.len==0)
        end
        for j = [13 14 17]
            t = loop_run(input_line(p{j},'x',x));
            fprintf('变式 %d　x = %s　h = %s　w = %s　len = %d\n',j,mat2str(x),mat2str(t.h),mat2str(t.w),t.len)
        end
    end
end

function check_groups(p)
    for c = {[3 3],[3 2],zeros(1,0)}
        x = c{1};
        code = change(p{20},'a = [2 3 3]; b = [4 2 5];',['a = ' mat2str(x) '; b = [3 3];']);
        [s,~] = loop_run(code);
        [h,~] = by_position([x 3 3]);
        assert(s.len==h(end) && s.base==numel(h))
        fprintf('变式 20　首批 %s　次批 [3 3]　[base len] = %s\n',mat2str(x),mat2str([s.base s.len]))
    end
    corrected = change(p{23},'if x(k) >= 4','if x(k) >= 4 && pos == 0');
    for c = {[2 4],[4 4],[2 4 5],2}
        x = c{1};
        a = loop_run(input_line(p{23},'x',x));
        b = loop_run(input_line(corrected,'x',x));
        idx = find(x>=4);
        if isempty(idx)
            assert(a.pos==0 && b.pos==0)
        else
            assert(a.pos==idx(end) && b.pos==idx(1))
        end
        fprintf('变式 23　x = %s　原式 %d　修正 %d\n',mat2str(x),a.pos,b.pos)
    end
    for c = {[0 0 0 0],[1 -1 1 1],[0 2 1 1 1],[0 1.9 0],[0 0 0 2 0 0 0],zeros(1,0)}
        x = c{1};
        a = loop_run(input_line(p{24},'x',x));
        low = x>=0 & x<2;
        idx = find(low(1:end-2) & low(2:end-1) & low(3:end),1);
        first = 0;
        if ~isempty(idx), first = idx+2; end
        assert(a.first==first && a.low==nnz(low))
        fprintf('变式 24　x = %s　[first low] = %s\n',mat2str(x),mat2str([a.first a.low]))
    end
    for c = {[2 3;3 2],[3 3 3;3 -1 3],zeros(2,0),zeros(0,3)}
        A = c{1};
        a = loop_run(input_line(p{25},'A',A));
        assert(isequal(size(a.n),[size(A,1) 1]))
        for r = 1:size(A,1)
            [~,v] = by_position(A(r,:));
            assert(a.n(r)==v(3))
        end
        fprintf('变式 25　输入尺寸 %s　A = %s　n = %s　输出尺寸 %s\n', ...
            mat2str(size(A)),mat2str(A),mat2str(a.n),mat2str(size(a.n)))
    end
end


function check_short_examples(p)
    % 正文的短例也独立执行。先单笔后连续，分开核对下标与读取值。
    x = [2 3 4];
    for sample = {x,[2 1]}
        x = sample{1};
        first = 0;
        for k = 1:numel(x)
            hit = x(k) >= 3;
            if hit
                first = k;
                break
            end
        end
        if first>0
            assert(first==2 && x(first)==3)
            fprintf('变式 09　单笔查找　x = %s　first = %d　读数 %g\n',mat2str(x),first,x(first))
        else
            assert(isequal(x,[2 1]))
            fprintf('变式 09　单笔查找　x = %s　first = 0　没有报警\n',mat2str(x))
        end
    end
    peak = change(p{6},sprintf('len = 0;\nfor'),sprintf('len = 0; longest = 0;\nfor'));
    peak = change(peak,'disp([k x(k) len])','longest = max(longest,len);');
    a = loop_run(input_line(peak,'x',[3 3 2]));
    assert(a.longest==2 && a.len==0)
    fprintf('变式 06　x = [3 3 2]　[len longest] = [0 2]\n')
    good = change(p{13},'if x(k) == -1, continue, end', ...
        'if x(k) == -1, len = 0; h(k) = len; w(k) = 1; continue, end');
    a = loop_run(good);
    assert(isequal(a.h,[1 0 1]) && isequal(a.w,[1 1 1]))
    fprintf('变式 13　先复位并写入再跳过　h = %s　w = %s\n',mat2str(a.h),mat2str(a.w))
    c = change(p{21},'disp(h)','if batch == 1, ha = h; else, hb = h; end');
    a = loop_run(c);
    assert(isequal(a.ha,[0 1 2]) && isequal(a.hb,[3 0 1]))
    fprintf('变式 21　ha = %s　hb = %s\n',mat2str(a.ha),mat2str(a.hb))
    [~,out] = loop_run(change(p{22},sprintf('old = s;\n    s = s - x(k);'),sprintf('s = s - x(k);\n    old = s;')));
    assert(strcmp(out,rows([1 4 4;2 0 0;3 -2 -2])))
    fprintf('变式 22　扣减后才复制　末行 [3 -2 -2]\n')
end


function check_observations(p)
    % 两条赋值的右侧是否读取旧值，决定第一条的结果是否参与运算。
    s = 2; s = s + 1; s = 2*s;
    assert(s==6)
    s = 2; s = s + 1; s = 0;
    assert(s==0)
    fprintf('变式 01　初值 2　加一后乘二得到 6，加一后覆盖为 0 得到 0\n')
    for c = {[2 4 0],[2 -2]}
        x = c{1};
        a = loop_run(input_line(p{1},'x',x));
        b = loop_run(input_line(p{2},'x',x));
        assert(sum(b.h)-sum(a.h)==sum(x))
        fprintf('变式 01、02　x = %s　两行记录各自求和 %g、%g\n',mat2str(x),sum(a.h),sum(b.h))
    end
    for c = {[3 3],[-1 3 4],[3 2]}
        x = c{1};
        a = loop_run(input_line(p{10},'x',x));
        first = a.first;
        if first>0
            idx = (first-1):first;
            assert(isequal(idx,numel(x)-1:numel(x)) && all(x(idx)>=3))
            fprintf('变式 10　x = %s　位置 %s　读数 %s\n',mat2str(x),mat2str(idx),mat2str(x(idx)))
        else
            assert(isequal(x,[3 2]))
            fprintf('变式 10　x = [3 2]　无首报，未索引\n')
        end
    end
    for c = {{13,-1},{13,[3 -1 3]},{14,[3 -1 3]},{17,[3 3 2]}}
        j = c{1}{1}; x = c{1}{2};
        % 把每轮第一次读取提到同一位置，随后直接用本笔值判断。
        original = input_line(p{j},'x',x);
        code = strrep(original,'x(k)','v');
        code = change(code,'for k = 1:numel(x)',sprintf([ ...
            'seen = zeros(size(x));\nfor k = 1:numel(x)\n    v = x(k); seen(k) = 1;']));
        [a,out] = loop_run(code);
        [b,originalOut] = loop_run(original);
        assert(strcmp(out,originalOut) && isequal(a.h,b.h) && isequal(a.w,b.w) && a.len==b.len)
        if j==17
            assert(isequal(a.seen,[1 1 0]) && isequal(a.w,a.seen))
        else
            assert(all(a.seen==1) && isequal(a.w,double(x~=-1 | j==14)))
        end
        fprintf('变式 %d　x = %s　seen = %s　w = %s\n',j,mat2str(x),mat2str(a.seen),mat2str(a.w))
    end
end
