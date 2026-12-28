% 逐段核对 5.6 的统计量、原帧位置和诊断，再与整份脚本的回显和工作区对照。
% SPDX-License-Identifier: Apache-2.0
check_book_summary_arrays

function check_book_summary_arrays
    source = fullfile(fileparts(mfilename('fullpath')),'summary_arrays.m');
    [parts,labels] = index_sections('summary_arrays.m');
    assert(numel(parts)==20 && numel(labels)==20)
    finalValues = struct();
    outputs = cell(size(parts));
    states = cell(size(parts));
    for n = 1:numel(parts)
        assert(startsWith(labels{n},sprintf('【%02d】',n)))
        [state,output,issues] = index_run(parts{n});
        [expected,errors] = reference(n);
        check_state(state,expected,labels{n})

        fprintf('%s\n%s\n',labels{n},strtrim(output))
        assert(numel(issues)==size(errors,1),'%s 的试错次数不符。',labels{n})
        for j = 1:numel(issues)
            issue = issues(j);
            assert(strcmp(issue.line,errors{j,1}) && ...
                strcmp(issue.identifier,errors{j,2}) && ~isempty(issue.message), ...
                '%s 的第 %d 条试错语句或诊断不符。',labels{n},j)
            fprintf('试错　%s\n%s\n%s\n',issue.line,issue.identifier,issue.message)
        end
        fprintf('\n')
        % 连跑时同名变量只保留最后一次写入的值。试错语句在脚本中是注释。
        states{n} = state;
        outputs{n} = output;
        names = fieldnames(expected);
        for j = 1:numel(names)
            finalValues.(names{j}) = expected.(names{j});
        end
    end
    [actual,whole] = index_run('',source);
    check_state(actual,finalValues,'整份脚本')
    assert(strcmp(regexprep([outputs{:}],'\s+',' '),regexprep(whole,'\s+',' ')), ...
        '逐段运行与整份运行的回显不一致。')
    check_variants(parts,states)
    disp('SUMMARY_ARRAYS_OK sections=20')
end

function check_variants(parts,states)
    % 两格读数恰好相同时，直接把行号当线性下标也能取到一样的数。
    e = reference(9);
    e.A(1,2) = 1;
    e.hi = [4 1];
    e.index(1,:) = [4 1];
    e.picked = [4 1];
    s = index_run(strrep(parts{9},'[1 2;3 0;4 1]',mat2str(e.A)));
    check_state(s,e,'【09】第一行两个 1')
    fprintf('下标对照　【09】A(1,2) = 1　k = %s　r = %s　picked = %s　wrong = %s\n', ...
        mat2str(s.k),mat2str(s.r),mat2str(s.picked),mat2str(s.wrong))

    % 两个峰都在主对角线上时，拆开取最小行号和最小列号会碰巧命中。
    s = index_run(strrep(parts{10},'[0 9;9 0]','[9 0;0 9]'));
    e = reference(10);
    e.A = [9 0;0 9];
    e.k = 1;
    e.first = [9 1];
    e.r = [1;2];
    e.pairs = [1 1;2 2];
    e.mixed = 9;
    check_state(s,e,'【10】主对角线并列')
    fprintf('坐标对照　【10】主对角线　pairs = %s　mixed = %d　原表 mixed = %d\n', ...
        mat2str(s.pairs),s.mixed,states{10}.mixed)

    % 只写入第 4 行，读数为 NaN。没有首峰，也没有最早的并列帧。
    s = index_run(strrep(parts{14},'[1;0;1;1;1]','[0;0;0;1;0]'));
    e = reference(14);
    e.W = logical([0;0;0;1;0]);
    for key = {'origin','y','m','k','r','rows','j','early'}
        e.(key{1}) = zeros(0,1);
    end
    e.first = zeros(0,5);
    e.ties = zeros(0,3);
    check_state(s,e,'【14】没有有效读数')
    fprintf('空组对照　【14】只写第 4 行（帧号 59）　k = %s　first 为 %d × %d　ties 为 %d × %d　early = %s\n', ...
        mat2str(s.k),size(s.first),size(s.ties),mat2str(s.early))

    check_labels(states{15},states{16})
    check_frame_direction(parts{16})
    check_batches(parts{19})
    check_peaks(parts{20})
end

function check_labels(rows,cols)
    % 逐路按标签还原四张表，再查峰值和帧号。沿用旧标签会把两路的峰值互换。
    for label = [11 22]
        a = rows.A(rows.C==label,:);
        b = rows.B(rows.D==label,:);
        c = cols.A(:,cols.C==label).';
        d = cols.B(:,cols.D==label).';
        assert(isequaln(a,b,c,d),'通道 %d 换位后读数不符。',label)
        byRow = rows.report(rows.report(:,1)==label,:);
        byCol = cols.report(:,cols.report(1,:)==label).';
        wrong = rows.wrong(rows.wrong(:,1)==label,:);
        assert(isequal(byRow,byCol) && ~isequal(byRow,wrong))
        fprintf('标签对照　【15】【16】通道 %d　读数 = %s　[编号 峰值 帧号] = %s　旧标签误报 %s\n', ...
            label,mat2str(a),mat2str(byRow),mat2str(wrong))
    end
end

function check_frame_direction(code)
    % 帧号为整数时，拼接前统一为能保留编号和小数读数的类型。
    f = uint8(41);
    raw = [f 2.6];
    pair = [double(f) 2.6];
    assert(isa(raw,'uint8') && isequal(raw,uint8([41 3])))
    assert(isa(pair,'double') && isequal(pair,[41 2.6]))
    fprintf('类型对照　帧号与电压　%s %s　先转换后 %s %s\n', ...
        class(raw),mat2str(raw),class(pair),mat2str(pair))

    % 同一对通道，分别用首帧和原来的四帧。只改变写入标记。
    one = strrep(code,'[1;0;1;1;1]','[1;0;0;0;0]');
    original = 'report = [D;hi;frames(k).'']';
    assert(contains(one,original) && ~strcmp(code,one))
    before = extractBefore(one,original);
    [s,~,issues] = index_run([before '% 试错：' original]);
    assert(isequal(s.frames,41) && isequal(s.k,[1 1]))
    assert(numel(issues)==1 && strcmp(issues.identifier,'MATLAB:catenate:dimensionMismatch'))
    fprintf('单帧对照　【16】只写首帧，原式 %s\n%s\n%s\n', ...
        issues.line,issues.identifier,issues.message)

    % 先把帧号排成一列，再转成一行。两种输入都要得到三行两列。
    reportCode = ['id = frames(k);' newline 'dims = [size(id);size(id.'')]' ...
        newline 'report = [D;hi;id(:).'']'];
    [s,echo] = index_run([before reportCode]);
    assert(isequal(s.id,[41 41]) && isequal(s.dims,[1 2;2 1]))
    assert(isequal(s.report,[11 22;3 0;41 41]))
    fprintf('单帧对照　【16】只写首帧，固定行向\n%s\n',strtrim(echo))
    [s,echo] = index_run([extractBefore(code,original) reportCode]);
    assert(isequal(s.id,[59;52]) && isequal(s.dims,[2 1;1 2]))
    assert(isequal(s.report,[11 22;6 8;59 52]))
    fprintf('单帧对照　【16】恢复四帧，固定行向\n%s\n',strtrim(echo))
end

function check_batches(code)
    % 已写项全部无效与从未写入都没有有效读数，检查时保留不同的输入。
    samples = [0 4 99;8 NaN Inf];
    trials = {
        '第二批只写 8', [1 1 0;1 0 0], samples, [2;1], [2;8], 4, true
        '第二批未写', [1 1 0;0 0 0], samples, [2;0], [2;NaN], 2, false
        '全表无效', [1 1 0;1 1 1], [NaN -Inf 99;Inf NaN Inf], [0;0], [NaN;NaN], NaN, false
        '两批均未写', [0 0 0;0 0 0], samples, [0;0], [NaN;NaN], NaN, false
    };
    for j = 1:size(trials,1)
        e = reference(19);
        [label,W,A,e.n,e.batch,e.pool,e.ok] = trials{j,:};
        text = strrep(code,mat2str(e.A),mat2str(A));
        text = strrep(text,'[1 1 0;1 1 1]',mat2str(W));
        e.A = A;
        e.W = logical(W);
        if isequal(e.n,[2;0])
            e.good(2,:) = false;
            e.B(2,:) = NaN;
        elseif isequal(e.n,[0;0])
            e.good = false(2,3);
            e.B = NaN(2,3);
        end
        s = index_run(text);
        check_state(s,e,['【19】' label])
        fprintf('P1　%s　A = %s　W = %s　n = %s　batch = %s　pool = %g　ok = %d\n', ...
            label,mat2str(A),mat2str(W),mat2str(s.n),mat2str(s.batch),s.pool,s.ok)
    end
end

function check_peaks(code)
    for j = 1:3
        e = reference(20);
        switch j
            case 1
                label = '全部未写';
                text = strrep(code,'[1;0;1;1]','[0;0;0;0]');
                e.W = false(4,1);
            case 2
                label = '乙全为 NaN';
                e.A(:,2) = NaN;
                e.B(:,1) = NaN;
                e.v = NaN(4,1);
                text = strrep(code,'[1 0;9 NaN;3 4;5 4]',mat2str(e.A));
            case 3
                label = '保持原列序';
                text = strrep(code,'p = [2 1]','p = [1 2]');
                e.p = [1 2];
                e.B = e.A;
                e.D = [11 22];
        end
        if j<3
            e.hit = zeros(0,1);
            e.r = zeros(0,1);
            e.out = zeros(0,2);
        end
        s = index_run(text);
        check_state(s,e,['【20】' label])
        % 先得到两行峰值，再在同一工作区改输入，行号和结果表都须重新生成。
        again = index_run([code newline text]);
        check_state(again,e,['【20】连续运行，' label])
        fprintf('P2　连续运行，%s　p = %s　r = %s　hit = %s　out 为 %d × %d　out = %s\n', ...
            label,mat2str(again.p),mat2str(again.r),mat2str(again.hit),size(again.out),mat2str(again.out))
    end
end

function check_state(actual,expected,label)
    names = fieldnames(expected);
    assert(isequal(sort(fieldnames(actual)),sort(names)),'%s 变量名不符。',label)
    for j = 1:numel(names)
        key = names{j};
        a = actual.(key);
        b = expected.(key);
        assert(strcmp(class(a),class(b)) && isequal(size(a),size(b)) && ...
            isreal(a)==isreal(b) && isequaln(a,b), ...
            '%s 中 %s 的类型、尺寸或值不符。',label,key)
    end
end

function [s,errors] = reference(n)
    % 按原表逐笔计数、相加和查位置，不调用待检的统计函数生成答案。
    readings = [1 2;3 0;4 1];
    frames = [41;44;52;59;63];
    written = logical([1;0;1;1;1]);
    errors = cell(0,2);
    switch n
        case 1
            s = struct('A',readings,'byChannel',[8 3],'byFrame',[3;3;5], ...
                'total',11,'defaultSum',[8 3]);
            errors = {'sum(A,0)','MATLAB:getdimarg:invalidDim'};
        case 2
            s = struct('A',[4 1],'B',[4;1],'row',5,'column',5, ...
                'keepRow',[4 1],'keepCol',[4;1]);
        case 3
            X = readings;
            X(:,:,2) = [3 4;5 2;6 3];
            s = struct('A',readings,'X',X,'pages',[4 6;8 2;10 4], ...
                's',[22 12],'dims',[1 2],'same',true);
            errors = {'sum(X,[1 1])','MATLAB:getdimarg:vecDimsMustBeUniquePositiveIntegers'};
        case 4
            s = struct('A',readings,'u',[8/3 1],'v',[3/2;3/2;5/2], ...
                'm',11/6,'check',8/3);
        case 5
            s = struct('A',[1 3],'B',[5 7 9],'equalBatch',9/2,'equalPoint',5, ...
                'n',[2 3],'again',5);
        case 6
            s = struct('A',readings,'hit',logical([0 1;1 0;1 0]), ...
                'count',[2 1],'share',[2/3 1/3],'rowCount',[1;1;1]);
        case 7
            s = struct('A',readings,'hi',[4 2],'r',[3 1],'lo',[1 0], ...
                'j',[1 2],'point',[4 2]);
        case 8
            s = struct('A',readings,'floor2',[2 2;3 2;4 2],'hi',[2;3;4],'c',[2;1;1]);
            errors = {'[p,q] = max(A,2)','MATLAB:max:TwoInTwoOutCaseNotSupported'};
        case 9
            s = struct('A',readings,'hi',[4 2],'r',[3 1],'k',[3 4], ...
                'index',[4 2;3 1;3 4],'picked',[4 2],'wrong',[4 1]);
        case 10
            s = struct('A',[0 9;9 0],'m',9,'k',2,'first',[9 2], ...
                'r',[2;1],'c',[1;2],'pairs',[2 1;1 2],'mixed',0);
        case 11
            s = struct('A',[0 NaN 6],'base',[NaN NaN 0 6],'s',6,'u',3, ...
                'omit',[6 3],'b',NaN,'top',Inf);
        case 12
            s = struct('A',zeros(0,2),'B',NaN(2,2),'s',[0 0],'u',[NaN NaN], ...
                'm',zeros(0,2),'k',zeros(0,2),'empty',[0 0;NaN NaN], ...
                'dims',[0 2;0 2],'v',[0 0],'w',[NaN NaN],'h',[NaN NaN], ...
                'i',[1 1],'missing',[0 0;NaN NaN;NaN NaN;1 1]);
        case 13
            s = struct('A',[0 NaN;9 7;4 Inf],'W',[true;false;true], ...
                'good',logical([1 0;0 0;1 0]),'n',[2 0], ...
                'B',[0 NaN;NaN NaN;4 NaN],'u',[2 NaN],'ok',false);
        case 14
            s = struct('v',[0;99;8;NaN;8],'F',frames,'t',[0;1;4;5;2],'W',written, ...
                'origin',[1;3;5],'y',[0;8;8],'m',8,'k',2,'r',3,'first',[8 2 3 52 4], ...
                'rows',[3;5],'ties',[3 52 4;5 63 2],'j',2,'early',63);
        case 15
            s = struct('A',[3 90 1 6 2;0 99 8 NaN 8],'C',[11;22],'F',frames.', ...
                'W',written.','p',[2 1],'B',[0 99 8 NaN 8;3 90 1 6 2],'D',[22;11], ...
                'hi',[8;6],'k',[2;3],'frames',[41 52 59 63],'id',[52 59], ...
                'report',[22 8 52;11 6 59],'wrong',[11 8 52;22 6 59]);
        case 16
            s = struct('A',[0 3;99 90;8 1;NaN 6;8 2],'C',[22 11],'F',frames, ...
                'W',written,'p',[2 1],'B',[3 0;90 99;1 8;6 NaN;2 8],'D',[11 22], ...
                'hi',[6 8],'k',[3 2],'frames',[41;52;59;63], ...
                'report',[11 22;6 8;59 52],'beta',8);
        case 17
            s = struct('A',[2 6 7],'auto',5,'each',[2 6 7],'total',15);
        case 18
            s = struct('A',[3 1;0 4;5 5],'cap',[2 1;0 2;2 2],'lo',[1;0;5],'c',[2;1;1]);
        case 19
            s = struct('A',[0 4 99;8 NaN Inf],'W',logical([1 1 0;1 1 1]), ...
                'good',logical([1 1 0;1 0 0]),'n',[2;1],'B',[0 4 NaN;8 NaN NaN], ...
                'batch',[2;8],'pool',4,'ok',false);
        case 20
            s = struct('A',[1 0;9 NaN;3 4;5 4],'C',[11 22],'p',[2 1], ...
                'F',[21;25;31;38],'W',logical([1;0;1;1]),'B',[0 1;NaN 9;4 3;4 5], ...
                'D',[22 11],'v',[0;NaN;4;4],'r',[1;3;4],'hit',[3;4],'out',[31 4;38 4]);
        otherwise
            error('缺少清单 %d 的检验值。',n)
    end
end
