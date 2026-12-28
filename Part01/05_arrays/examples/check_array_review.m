% 逐题复算第 5 章章末清单，检查改写、反例和同一工作区内的连续查询。
% SPDX-License-Identifier: Apache-2.0
check_book_array_review

function check_book_array_review
    source = fullfile(fileparts(mfilename('fullpath')),'array_review.m');
    [parts,titles] = index_sections('array_review.m');
    assert(numel(parts)==12 && numel(titles)==12)
    outputs = cell(size(parts));
    finalValues = struct();
    for k = 1:numel(parts)
        title = titles{k};
        assert(startsWith(title,sprintf('【%02d】',k)))
        [state,outputs{k}] = index_run(parts{k});
        expected = reference(k);
        check_state(state,expected,title)
        % disp 的首行有列对齐所需的空格。只去掉回显末尾的换行。
        fprintf('%s\n%s\n\n',title,regexprep(outputs{k},'[\r\n]+$',''))
        names = fieldnames(expected);
        for j = 1:numel(names)
            key = names{j};
            finalValues.(key) = expected.(key);
        end
    end
    [actual,whole] = index_run('',source);
    check_state(actual,finalValues,'章末整份脚本')
    assert(strcmp(regexprep([outputs{:}],'\s+',' '),regexprep(whole,'\s+',' ')), ...
        '章末整份脚本与逐段复算的回显不同。')
    check_summary_example
    review_variants(parts)
    debug_variants(parts)
    program_variants(parts)
    check_array_sequence
    disp('ARRAY_REVIEW_OK sections=12')
end

function check_summary_example
    % 小结插图是独立的读图示例，不计入章末 12 道题。
    fprintf('【本章小结】从结果的一格走回原表\n')
    A = [2 7;4 5;6 8];
    F = [42;13;50];
    H = [11 22];
    r = [1 3]; p = [2 1];
    B = A(r,p) %#ok<NOPRT>
    source = [r(2) p(1)] %#ok<NOPRT>
    record = [F(r(2)) H(p(1)) B(2,1)] %#ok<NOPRT>
    assert(isequal(B,[7 2;8 6]) && isequal(source,[3 2]) && isequal(record,[50 22 8]))
    fprintf('\n')
end

function check_state(actual,expected,title)
    names = fieldnames(expected);
    assert(isequal(sort(fieldnames(actual)),sort(names)),'%s 的变量名不符。',title)
    for k = 1:numel(names)
        key = names{k};
        x = actual.(key);
        y = expected.(key);
        assert(strcmp(class(x),class(y)) && isequal(size(x),size(y)) && isequaln(x,y), ...
            '%s 的 %s 类型、尺寸或值不符。',title,key)
    end
    if isfield(actual,'S')
        assert(all(cellfun(@(v) isa(v,'double'),{actual.S.v})) && ...
            all(cellfun(@(v) isa(v,'double'),actual.C)))
    end
end

function s = reference(k)
    % 手工列出期望的行列、帧号、掩码与中间值，不用待验程序生成答案。
    A = [12 20;99 99;10 NaN;14 22;12 22];
    W = [true;false;true;true;true];
    Y = [0 0;NaN NaN;-4 NaN;4 1;0 1];
    switch k
        case 1
            s = struct('v',uint16([0 3 0 0]),'W',[false true false true], ...
                'k',[4 2 4],'counts',[3 2 1],'kind','uint16');
        case 2
            s = struct('A',[8 2 4;5 1 7],'r',[2 1],'c',[1 3], ...
                'block',[5 7;8 4],'k',[2 5],'pair',[5 4]);
        case 3
            s = struct('A',cat(3,[1 3 5;2 4 6],[7 9 11;8 10 12]), ...
                'B',cat(3,[1 2;3 4;5 6],[7 8;9 10;11 12]), ...
                'C',cat(3,[1 4;2 5;3 6],[7 10;8 11;9 12]), ...
                'pageB',[7 8;9 10;11 12],'pageC',[7 10;8 11;9 12],'sample',[9 8]);
        case 4
            s = struct('A',[2 1;1 3],'b',[5;5],'x',[2;1],'check',[5;5], ...
                'each',[2.5 5;5 5/3]);
        case 5
            records = struct('v',{[3 8],[],6});
            s = struct('S',records,'C',{{[3 8],[],6}},'v',[3 8 6], ...
                'shape',[1 3],'middle',true,'last',6);
        case 6
            s = struct('A',[4;0;0],'W',[true;true;false], ...
                'wrong',4,'v',[4;0],'avg',2);
        case 7
            s = struct('A',[2 3;4 5],'G',[1 0;0 2],'g',[1 2], ...
                'wrong',[2 0;0 10],'right',[2 6;4 10],'scaled',[2 6;4 10]);
        case 8
            s = struct('A',[4 8;6 2;2 5],'W',[false;true;false], ...
                'B',[6 2],'wrong',4,'avg',[6 2],'shape',[1 2]);
        case 9
            s = struct('v',[12 20 10 NaN 14 22 12 22],'r',[1 3 4 5],'A',A,'W',W);
        case 10
            s = struct('A',A,'W',W,'z',[12 20],'g',[2 0.5], ...
                'good',logical([1 1;0 0;1 0;1 1;1 1]),'Y',Y);
        case 11
            s = struct('Y',Y,'H',[31 7],'p',[2 1],'n',[4 3],'m',[0 2/3], ...
                'report',[7 31;3 4;2/3 0]);
        case 12
            s = struct('A',A,'F',[41;66;18;52;13],'H',[31 7],'W',W, ...
                'id',7,'z',[12 20],'g',[2 0.5],'p',[2 1], ...
                'B',[20 12;99 99;NaN 10;22 14;22 12],'j',1,'k',2, ...
                'r',[1;4;5],'y',[0;1;1],'hit',[false;true;true], ...
                'out',[4 52 1;5 13 1]);
    end
end

function changed = change(block,old,new)
    assert(count(block,old)==1,'变式没有唯一的替换位置。请核对 %s。',old)
    changed = strrep(block,old,new);
end

function review_variants(parts)
    s = index_run(change(parts{1},'[6 3 0]','[0 3 6]'));
    assert(isa(s.v,'uint16') && isequal(s.v,[0 3 0 6]) && isequal(s.counts,[3 2 2]))
    fprintf('R1　末次写 6　v = %s　counts = %s\n',mat2str(s.v),mat2str(s.counts))

    s = index_run(change(parts{2},'r = [2 1]; c = [1 3]','r = [1 2]; c = [3 1]'));
    assert(isequal(s.block,[4 8;7 5]) && isequal(s.k,[5 2]) && isequal(s.pair,[4 5]))
    fprintf('R2　两对位置倒序　block = %s　k = %s　pair = %s\n', ...
        mat2str(s.block),mat2str(s.k),mat2str(s.pair))

    block = strrep(parts{3},'(:,:,2)','(:,:,1)');
    s = index_run(strrep(block,'(2,1,2)','(2,1,1)'));
    assert(isequal(s.pageB,[1 2;3 4;5 6]) && isequal(s.pageC,[1 4;2 5;3 6]) && ...
        isequal(s.sample,[3 2]))
    fprintf('R3　第 1 页　pageB = %s　pageC = %s　sample = %s\n', ...
        mat2str(s.pageB),mat2str(s.pageC),mat2str(s.sample))

    s = index_run(change(parts{4},'[5;5]','[4;7]'));
    assert(isequal(s.x,[1;2]) && isequal(s.check,[4;7]) && isequal(s.each,[2 4;7 7/3]))
    fprintf('R4　b = %s　x = %s　回代 %s　each = %s\n', ...
        mat2str(s.b),mat2str(s.x),mat2str(s.check),mat2str(s.each))

    s = index_run(change(parts{5},'{[3 8],[],6}','{[3 8],[],[]}'));
    lengths = cellfun(@numel,s.C);
    assert(isequal(lengths,[2 0 0]) && isequal(s.v,[3 8]) && s.middle && isempty(s.last))
    fprintf('R5　后两批为空　各批长度 %s　v = %s　shape = %s\n', ...
        mat2str(lengths),mat2str(s.v),mat2str(s.shape))
end

function debug_variants(parts)
    s = index_run(change(parts{6},'[4;0;0]','[4;2;0]'));
    assert(isequal(s.v,[4;2]) && isequal(s.wrong,s.v) && s.avg==3)
    print_selection(s)
    s = index_run(change(parts{6},'[4;0;0]','[4;0;9]'));
    assert(isequal(s.v,[4;0]) && isequal(s.wrong,[4;9]) && s.avg==2)
    print_selection(s)

    s = index_run(change(parts{7},'[2 3;4 5]','[2 0;0 5]'));
    assert(isequal(s.right,[2 0;0 10]) && isequal(s.wrong,s.right) && isequal(s.scaled,s.right))
    print_products(s)
    s = index_run(change(parts{7},'[2 3;4 5]','[2 3;0 5]'));
    assert(isequal(s.wrong,[2 0;0 10]) && isequal(s.right,[2 6;0 10]) && isequal(s.scaled,s.right))
    print_products(s)
    block = change(parts{7},'[2 3;4 5]','[2 3;4 5;6 7]');
    try
        index_run(block);
        error('非方阵与增益矩阵按格相乘时应当报错。')
    catch problem
        assert(strcmp(problem.identifier,'MATLAB:sizeDimensionsMustMatch'))
    end
    s = index_run(change(block,'wrong = A.*G',''));
    assert(isequal(s.right,[2 6;4 10;6 14]) && isequal(s.scaled,s.right))
    fprintf('D2　3 × 2　A.*G 报 %s　right = %s　scaled = %s\n', ...
        problem.identifier,mat2str(s.right),mat2str(s.scaled))

    s = index_run(change(parts{8},'[false;true;false]','true(3,1)'));
    assert(isequal(s.wrong,[4 5]) && isequal(s.avg,[4 5]))
    print_means(s)
    s = index_run(change(parts{8},'[false;true;false]','false(3,1)'));
    assert(isequal(size(s.B),[0 2]) && isequaln(s.wrong,NaN(1,2)) && isequaln(s.avg,NaN(1,2)))
    print_means(s)
end

function print_selection(s)
    fprintf('D1　A = %s　wrong = %s　v = %s　avg = %g\n', ...
        mat2str(s.A),mat2str(s.wrong),mat2str(s.v),s.avg)
end

function print_products(s)
    fprintf('D2　A = %s　wrong = %s　right = %s　scaled = %s\n', ...
        mat2str(s.A),mat2str(s.wrong),mat2str(s.right),mat2str(s.scaled))
end

function print_means(s)
    fprintf('D3　保留 %d 帧　wrong = %s　avg = %s　shape = %s\n', ...
        size(s.B,1),mat2str(s.wrong),mat2str(s.avg),mat2str(s.shape))
end

function program_variants(parts)
    s = index_run(change(parts{9},'[1 3 4 5]','[5 3 4 1]'));
    assert(isequaln(s.A,[12 22;99 99;10 NaN;14 22;12 20]) && ...
        isequal(s.W,[true;false;true;true;true]))
    fprintf('P1　r = %s　A = %s　W = %s\n',mat2str(s.r),mat2str(s.A),mat2str(double(s.W)))

    s = index_run(change(parts{10},'good =','A(1,1) = Inf; good ='));
    assert(isequal(s.good,logical([0 1;0 0;1 0;1 1;1 1])) && ...
        isequaln(s.Y,[NaN 0;NaN NaN;-4 NaN;4 1;0 1]))
    fprintf('P2　A(1,1) = Inf　有效格数 %s　Y = %s\n',mat2str(sum(s.good,1)),mat2str(s.Y))

    s = index_run(change(parts{11},'n = sum','Y(:,2) = NaN; n = sum'));
    assert(isequal(s.n,[4 0]) && isequaln(s.m,[0 NaN]) && isequaln(s.report,[7 31;0 4;NaN 0]))
    fprintf('P3　第 2 列全缺测　report = %s\n',mat2str(s.report))

    block = parts{12};
    s = index_run(change(block,'p = [2 1]','p = [1 2]'));
    assert(s.j==2 && s.k==2 && isequal(s.out,[4 52 1;5 13 1]))
    print_peaks('保持原列序',s)
    s = index_run(change(block,'k = p(j)','k = j'));
    assert(s.j==1 && s.k==1 && isequal(s.y,[16;20;20]) && isequal(s.out,[4 52 20;5 13 20]))
    print_peaks('误用 k = j',s)
    s = index_run(change(block,'B = A(:,p)','A(:,2) = [16;99;NaN;18;14]; B = A(:,p)'));
    assert(isequal(s.y,[-2;-1;-3]) && isequal(s.out,[4 52 -1]))
    print_peaks('有效读数全负',s)
    s = index_run(change(block,'id = 7','id = 31'));
    assert(s.j==2 && s.k==1 && isequal(s.y,[0;-4;4;0]) && isequal(s.out,[4 52 4]))
    print_peaks('改查 31',s)

    % 同一工作区内仅改变写入标记，沿用原输入，再执行相同的查询语句。
    query = extractAfter(block,'p = [2 1];');
    s = index_run([block newline 'firstOut = out; W = false(5,1);' newline query]);
    assert(isequal(s.firstOut,[4 52 1;5 13 1]) && isequal(size(s.r),[0 1]) && ...
        isequal(size(s.out),[0 3]))
    fprintf('P4　连续查询 7　上轮 out = %s　全未写入后 out 为 %d × %d\n', ...
        mat2str(s.firstOut),size(s.out,1),size(s.out,2))
end

function print_peaks(label,s)
    fprintf('P4　%s　j = %d　k = %d　原行 %s　标定值 %s　out = %s\n', ...
        label,s.j,s.k,mat2str(s.r),mat2str(s.y),mat2str(s.out))
end
