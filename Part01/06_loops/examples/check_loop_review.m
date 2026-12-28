% 复算 第 6 章章末。核对逐段和连续运行的回显、变量，以及改变输入或写入时刻后的状态。
% SPDX-License-Identifier: Apache-2.0
check_book_loop_review

function check_book_loop_review
    file = fullfile(fileparts(mfilename('fullpath')),'loop_review.m');
    [parts,labels] = loop_sections('loop_review.m');
    parts = strrep(parts,sprintf('\r\n'),newline);
    [expected,displayed] = reference();
    assert(numel(parts)==18 && numel(parts)==numel(expected) && numel(parts)==numel(displayed))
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
    check_state(state,final,'第 6 章章末 整份脚本')
    assert(strcmp(whole,[outputs{:}]),'逐段和连续执行的回显或列对齐不同。')
    check_review(parts)
    check_debugging(parts)
    check_series(parts)
    check_channels(parts)
    check_loop_sequence
    disp('LOOP_REVIEW_OK sections=18')
end

function [expected,displayed] = reference
    % 按题意手算各段的最后状态与逐行回显。清单中的误写也保留实际结果。
    A = [3 2 4 3 4;4 3 3 -1 5;3 3 -1 -1 4];
    w = [1 1 0 0 0;1 1 0 0 0;1 0 0 0 0];
    B = [0 0;3 0];
    X = [0 8;3 0]; x = [2 -1 3 4]; Y = [3 2;4 5];
    h = [1 1.5 1.75 1.875];
    expected = {
        struct('A',zeros(0,3),'outer',3,'inner',0,'v',zeros(0,1),'k',[])
        struct('x',[4 2 3],'k',4,'s',9)
        struct('x',[2 9 3],'readings',[2 6 3],'k',3,'v',3)
        struct('x',[2 9 3],'readings',[2 9 3],'k',3)
        struct('A',[0 3 5;2 -1 4],'r',2,'c',2,'s',2,'v',-1)
        struct('x',[2 3 1],'s',6,'a',3,'b',2,'k',3)
        struct('A',X,'B',B,'w',[0 0;1 0],'r',2,'c',1)
        struct('A',X,'B',B,'w',[1 0;1 1],'r',2,'c',2)
        struct('x',x,'k',2,'n',4,'s',2,'v',-1)
        struct('x',x,'k',5,'n',4,'s',9,'v',4)
        struct('A',Y,'m',2,'out',[0;0],'ok',false,'r',2,'c',2)
        struct('A',Y,'m',2,'out',[0;1],'ok',true,'r',2,'c',2)
        struct('N',4,'term',1/16,'s',h(4),'h',h,'k',4)
        struct('N',4,'goal',1.75,'term',1/8,'s',h(3),'n',3,'h',h(1:3))
        struct('A',A,'hit',[2 2],'w',w,'k',2,'r',2,'v',3)
        struct('A',A,'w',ones(3,5),'f',[4;2;2],'n',[5;4;3],'r',3,'len',1,'k',5,'v',4)
        struct('f',[4;2;2],'hit',[2 2],'r',3,'k',2)
        struct('A',A,'len',[3;1;1],'cut',[0 1 5],'batch',2,'k',5,'r',3,'v',4)
    };
    displayed = {
        rows([3 0])
        rows([4 9])
        rows([2 6 3;2 9 3])
        rows([2 9 3;2 9 3])
        rows([1 3 8;2 2 2])
        rows([1 2 0 0;2 5 0 2;3 6 3 2])
        rows([B;0 0;1 0])
        rows([B;1 0;1 1])
        rows([1 1 2;2 2 -1;3 2 -1;4 2 -1;2 2 0])
        rows([1 1 2;2 2 -1;3 3 3;4 4 4;5 9 1])
        rows([0;0])
        rows([0;1])
        [decimal_row(h) decimal_row(h(4))]
        [decimal_row(h(1:3)) decimal_row([3 1.75 1])]
        [rows([2 2]) rows(w)]
        [rows([4 5;2 4;2 3]) rows(ones(3,5))]
        rows([2 2])
        rows([1 1 1 1;2 0 2 2;3 1 3 0;4 2 0 0;5 3 1 1])
    };
end

function text = decimal_row(x)
    text = [sprintf('%10.4f',x) newline];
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

function check_review(p)
    z = loop_run(input_line(p{1},'A',zeros(3,0)));
    assert(z.outer==0 && z.inner==0 && isempty(z.v) && ~isfield(z,'k'))
    fprintf('R1　zeros(3,0)　[outer inner] = [%d %d]，内层未到达，k 未创建。\n',z.outer,z.inner)
    for c = {[],[4 1 3],[1 2]}
        x = c{1};
        z = loop_run(input_line(p{2},'x',x));
        stop = find([x<2 true],1);
        assert(z.k==stop && z.s==sum(x(1:stop-1)))
        fprintf('R2　x = %s　[k s] = [%d %d]\n',mat2str(x),z.k,z.s)
    end
    % 只交换两个判断的位置，空输入在第一次检查就暴露越界。
    code = change(input_line(p{2},'x',[]),'k <= numel(x) && x(k) >= 2', ...
        'x(k) >= 2 && k <= numel(x)');
    caught = false;
    try
        loop_run(code);
    catch err
        caught = strcmp(err.identifier,'MATLAB:badsubscript');
        if ~caught, rethrow(err), end
        fprintf('R2　x = []　先读数再查范围，%s。\n',err.identifier)
    end
    assert(caught)
    for c = {2,[2 9],[2 6]}
        x = c{1};
        code = input_line(p{3},'x',x);
        if isscalar(x)
            % 新增第二项不会加长 for 的入口序列。原来上下拼接的两行不再等宽。
            caught = false;
            try
                loop_run(code);
            catch err
                caught = contains(err.identifier,'catenate') || contains(err.identifier,'dimagree');
                if ~caught, rethrow(err), end
                fprintf('R3　x = 2　原样拼接失败，%s。改用两次 disp。\n',err.identifier)
            end
            assert(caught)
            code = change(code,'disp([readings; x])','disp(readings); disp(x)');
        end
        a = loop_run(code);
        b = loop_run(input_line(p{4},'x',x));
        assert(isequal(a.readings,x) && isequal(b.readings,[2 9]) && isequal(a.x,b.x,[2 9]))
        fprintf('R3　x = %s　for 读到 %s　while 读到 %s　最终 x = %s\n', ...
            mat2str(x),mat2str(a.readings),mat2str(b.readings),mat2str(b.x))
    end
    [~,out] = loop_run(input_line(p{5},'A',[0 -1 4;2 0 3]));
    assert(strcmp(out,rows([1 2 0;2 3 5])))
    fprintf('R4　A = [0 -1 4;2 0 3]　逐行 [r c s]\n%s',out)
    [~,out] = loop_run(change(p{5},'break','continue'));
    assert(strcmp(out,rows([1 3 8;2 3 6])))
    fprintf('R4　将 break 换成 continue　逐行 [r c s]\n%s',out)
    z = loop_run(input_line(p{6},'x',[2 3]));
    assert(isequal([z.s z.a z.b],[5 0 2]))
    fprintf('R5　x = [2 3]　末轮 [s a b] = [%d %d %d]\n',z.s,z.a,z.b)
end

function check_debugging(p)
    for c = {7,[0 8;3 5]}
        A = c{1};
        a = loop_run(input_line(p{7},'A',A));
        b = loop_run(input_line(p{8},'A',A));
        assert(isequal(a.B,tril(A,-1)) && isequal(b.B,tril(A)))
        assert(isequal(a.w,tril(ones(size(A)),-1)) && isequal(b.w,tril(ones(size(A)))))
        fprintf('D1　A = %s　改前 B = %s　改后 B = %s\n',mat2str(A),mat2str(a.B),mat2str(b.B))
    end
    for c = {[-1 3],[-1 0],[2 1 3 4],[1 2 3 4 5],-1}
        x = c{1};
        for j = 9:10
            [z,out] = loop_run(input_line(p{j},'x',x));
            trace = reshape(sscanf(out,'%d'),3,[]).';
            idx = trace(1:end-1,2).';
            if j==9 && x(1)==-1
                assert(isequal(idx,[1 1 1 1]) && z.k==1 && z.s==0)
            else
                assert(isequal(idx,1:min(4,numel(x))) && z.k==numel(idx)+1)
                used = x(idx);
                assert(z.s==sum(used(used~=-1)))
            end
            assert(isequal(trace(end,:),[z.k z.s z.k>numel(x)]) && z.n==numel(idx))
            fprintf('D2　【%02d】x = %s　读到的下标 %s　[轮数 下标 和 下标越过末项] = %s\n', ...
                j,mat2str(x),mat2str(idx),mat2str([z.n trace(end,:)]))
        end
    end
    for c = {zeros(2,0),[2;3],[3;2]}
        A = c{1};
        a = loop_run(input_line(p{11},'A',A));
        b = loop_run(input_line(p{12},'A',A));
        ok = size(A,2)>0 & all(A>=3,2);
        assert(isequal(b.out,double(ok)) && isequal(a.out,cumprod(double(ok))))
        fprintf('D3　A = %s　尺寸 %s　改前 %s　改后 %s\n', ...
            mat2str(A),mat2str(size(A)),mat2str(a.out),mat2str(b.out))
    end
end

function check_series(p)
    % 用有限和公式独立验每一个位置。在第 0 项和第 N 项都要测试目标。
    for N = 0:20
        a = loop_run(input_line(p{13},'N',N));
        ref = [0 2*(1-2.^(-(1:N)))];
        assert(isequal(a.h,ref(2:end)) && a.s==ref(end) && a.term==2^(-N))
        for goal = [0 1 1.7 1.75 1.875 2]
            b = loop_run(change(p{14},'N = 4; goal = 1.75;',sprintf('N = %d; goal = %g;',N,goal)));
            reached = ref>=goal;
            n = find([reached true],1)-1;
            n = min(n,N);
            assert(b.n==n && b.s==ref(n+1) && b.term==2^(-n) && (b.s>=goal)==any(reached))
            assert(isequal(b.h,a.h(1:n)) && isequal(size(b.h),[1 n]))
            if N==0 || N==4 || (N==20 && goal==2)
                fprintf('P2　N = %d　goal = %g　[n s 达标] = %s　保存 %d 项。\n', ...
                    N,goal,mat2str([b.n b.s b.s>=goal],17),numel(b.h))
            end
        end
    end
    fprintf('P1、P2　N = 0 到 20，21 组有限和与 126 组停止结果均逐项一致。\n')
end

function check_channels(p)
    % 由相邻两帧独立找出每路首报。w 只标当前格，向前比较时不重复标记。
    A0 = [3 2 4 3 4;4 3 3 -1 5;3 3 -1 -1 4];
    A1 = A0;
    A1(2,2) = 2;
    for c = {A0,A1,[3 3 0],[3 -1 3],[3 3 -1],[3 4 3],[0 3;3 3;3 3],[3;3],zeros(3,0),zeros(0,3)}
        A = c{1};
        [m,t] = size(A);
        high = A>=3;
        pairs = high(:,1:end-1) & high(:,2:end);
        f = zeros(m,1);
        for r = 1:m
            j = find(pairs(r,:),1);
            if ~isempty(j), f(r) = j+1; end
        end
        [r,k] = find(pairs,1);
        hit = [0 0];
        w = ones(m,t);
        if ~isempty(r)
            hit = [k+1 r];
            w(k*m+r+1:end) = 0;
        end
        a = loop_run(input_line(p{15},'A',A));
        b = loop_run(input_line(p{16},'A',A));
        z = loop_run(input_line(p{17},'f',b.f));
        assert(isequal(a.hit,hit,z.hit) && isequal(a.w,w))
        assert(isequal(b.f,f) && isequal(b.n,sum(A~=-1,2)) && isequal(b.w,ones(m,t)))
        fprintf('P3、P4　A = %s　尺寸 %s　hit = %s　处理 %d/%d 格和 %d/%d 格　[f n] = %s\n', ...
            mat2str(A),mat2str([m t]),mat2str(hit),nnz(a.w),numel(A),nnz(b.w),numel(A),mat2str([b.f b.n]))
    end
    % 将输入改为一行一帧，保持 r 为路号、k 为帧号，覆盖标记随输入转置。
    for j = 15:16
        code = input_line(p{j},'A',A0.');
        code = strrep(strrep(strrep(code,'size(A,1)','m_tmp'),'size(A,2)','size(A,1)'),'m_tmp','size(A,2)');
        code = change(change(code,'A(r,k)','A(k,r)'),'w(r,k)','w(k,r)');
        if j==15, code = change(code,'A(r,k-1)','A(k-1,r)'); end
        a = loop_run(p{j});
        b = loop_run(code);
        assert(isequal(a.w,b.w.'))
        if j==15
            assert(isequal(a.hit,b.hit))
            fprintf('P3　输入转置为 5×3　hit = %s\n',mat2str(b.hit))
        else
            assert(isequal(a.f,b.f) && isequal(a.n,b.n))
            fprintf('P4　输入转置为 5×3　[f n] = %s\n',mat2str([b.f b.n]))
        end
    end
    % 为每帧找本路最近一次不达标的位置，独立核对跨批的连续长度。
    history = zeros(size(A0));
    for r = 1:size(A0,1)
        for k = 1:size(A0,2)
            last = find(A0(r,1:k)<3,1,'last');
            history(r,k) = k-max([0 last]);
        end
    end
    for cut = 0:size(A0,2)
        [~,out] = loop_run(change(p{18},'[0 1 size(A,2)]',sprintf('[0 %d size(A,2)]',cut)));
        assert(strcmp(out,rows([(1:size(A0,2)).' history.'])))
    end
    [~,out] = loop_run(change(p{18},'for batch = 1:2',sprintf('for batch = 1:2\n    len(:) = 0;')));
    bad = reshape(sscanf(out,'%d'),4,[]).';
    assert(isequal(bad(2,2:end),[0 1 1]))
    fprintf('P4　第一批 0 到 5 帧，逐帧连续长度相同。第 1 帧后若清零，第 2 帧由 %s 变为 %s。\n', ...
        mat2str(history(:,2).'),mat2str(bad(2,2:end)))
end
