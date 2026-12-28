% 逐段核对 5.3 的输入、位置、读数和诊断，再检查整份脚本的回显与最终工作区。
% SPDX-License-Identifier: Apache-2.0
check_book_mask_arrays

function check_book_mask_arrays
    source = fullfile(fileparts(mfilename('fullpath')),'mask_arrays.m');
    [parts,labels] = index_sections('mask_arrays.m');
    assert(numel(parts)==22 && numel(labels)==22)
    finalValues = struct();
    outputs = cell(size(parts));
    for n = 1:numel(parts)
        assert(startsWith(labels{n},sprintf('【%02d】',n)))
        [state,output,issues] = index_run(parts{n});
        [expected,errors] = reference(n);
        check_state(state,expected,labels{n})
        check_before_overwrite(n,parts{n})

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
        outputs{n} = output;
        % 同名变量保留最后一次写入的状态。试错语句在原脚本中是注释。
        names = fieldnames(expected);
        for j = 1:numel(names)
            finalValues.(names{j}) = expected.(names{j});
        end
    end
    [actual,whole] = index_run('',source);
    check_state(actual,finalValues,'整份脚本')
    assert(strcmp(regexprep([outputs{:}],'\s+',' '),regexprep(whole,'\s+',' ')), ...
        '逐段运行与整份运行的回显不一致。')
    check_report_columns(parts{11})
    check_calibration
    check_exercises(parts)
    disp('MASK_ARRAYS_OK sections=22')
end

function check_report_columns(code)
    % 只留首帧，两个通道都命中。原式中两组下标横排，帧号和时刻却竖排。
    one = strrep(strrep(code,'F ~= 24','F == 21'),'B >= 6','B >= 0');
    [s,~,issues] = index_run(strrep(one,'report = ','% 试错：report = '));
    assert(isequal(s.i,[1 1]) && isequal(s.c,[1 2]) && isequal(s.r,[1 1]))
    assert(isequal(s.F(s.r),[21;21]) && isequal(s.t(s.r),[0;0]) && isequal(s.v,[0 8]))
    assert(numel(issues)==1 && strcmp(issues.identifier,'MATLAB:catenate:dimensionMismatch'))
    fprintf('单行对照　【11】帧 21，门槛 0 mV，原式 %s\n%s\n%s\n', ...
        issues.line,issues.identifier,issues.message)

    % 在回查原行之前统一方向。改选帧 28，筛后行号与原行号就不同了。
    fixed = strrep(code,'r = origin(i);',['i = i(:); c = c(:);' newline 'r = origin(i);']);
    check_state(index_run(fixed),reference(11),'【11】坐标转列，恢复三帧')
    trials = {
        21, 0, [1 1 21 0 1 0;1 1 21 0 2 8]
        21, 6, [1 1 21 0 2 8]
        21, 10, zeros(0,6)
        28, 0, [1 3 28 3 1 3;1 3 28 3 2 9]
    };
    for n = 1:size(trials,1)
        [frame,limit,expected] = trials{n,:};
        trial = strrep(fixed,'F ~= 24',sprintf('F == %d',frame));
        trial = strrep(trial,'B >= 6',sprintf('B >= %d',limit));
        [s,echo] = index_run(trial);
        assert(isequal(s.i,expected(:,1)) && isequal(s.c,expected(:,5)))
        assert(isequal(s.report,expected))
        fprintf('单行对照　【11】帧 %d，门槛 %d mV，坐标转列　报告 %d × %d\n%s\n', ...
            frame,limit,size(s.report),strtrim(echo))
    end
end

function check_exercises(parts)
    % 同一张表，列序报告、最早一帧和所有达标帧有不同的查询方式。
    limits = [6 8 9];
    ids = {[48;51],48,zeros(0,1)};
    order = {[51;48],48,zeros(0,1)};
    for k = 1:numel(limits)
        limit = limits(k);
        trial = strrep(parts{21},'B >= 6',sprintf('B >= %d',limit));
        trial = strrep(trial,'A>=6',sprintf('A>=%d',limit));
        s = index_run(trial);
        rows = s.R & any(s.A >= limit,2);
        firstID = s.F(s.early);
        allIDs = s.F(rows);
        assert(isequal(allIDs,ids{k}) && isequal(firstID,ids{k}(1:min(1,end))))
        assert(size(s.report,2)==5 && isequal(s.report(:,2),order{k}))
        fprintf('P1　门槛 %d　最早 %s　全部 %s　报告 %d × %d\n', ...
            limit,mat2str(firstID),mat2str(allIDs),size(s.report))
    end

    % 从头运行才会重新复制原表。只改 W 重算分组将留下旧值。
    edge = index_run(strrep(parts{22},'5.5','5.25'));
    assert(edge.pass && isempty(edge.bad) && edge.E(3)==5.25)
    fresh = index_run(strrep(parts{22},'W = [false;true;true;true];','W = false(4,1);'));
    stale = index_run([parts{22} newline 'W(:) = false;' newline extractAfter(parts{22},'B = A;')]);
    assert(~any(fresh.W) && ~fresh.pass && isempty(fresh.bad) && isequal(fresh.B,fresh.A))
    assert(~any(stale.W) && ~stale.pass && isempty(stale.bad) && ~stale.kept)
    assert(isequal(stale.B(:,2),[0;2;5;6]))
    fprintf('P2　参考 5.25　bad = %s　pass = %d\n',mat2str(edge.bad),edge.pass)
    fprintf('P2　全假，从头运行　乙列 %s　kept = %d　pass = %d\n', ...
        mat2str(fresh.B(:,2)),fresh.kept,fresh.pass)
    fprintf('P2　全假，沿用旧表　乙列 %s　kept = %d　pass = %d\n', ...
        mat2str(stale.B(:,2)),stale.kept,stale.pass)
end

function check_state(actual,expected,label)
    names = fieldnames(expected);
    assert(isequal(sort(fieldnames(actual)),sort(names)),'%s 变量名不符。',label)
    for j = 1:numel(names)
        key = names{j};
        a = actual.(key);
        b = expected.(key);
        assert(strcmp(class(a),class(b)) && isequal(size(a),size(b)) && isequaln(a,b), ...
            '%s 中 %s 的类型、尺寸或值不符。',label,key)
    end
end

function check_before_overwrite(n,part)
    % 最终工作区中看不见的中间输入和分组结果，停在覆盖它们的语句之前核对。
    switch n
        case 12
            before = index_run(extractBefore(part,'part(:) = 5'));
            assert(isequal(before.part,[8;9]) && isequal(before.A,[0 8;7 2;3 9;6 1]))
        case 14
            before = index_run(extractBefore(part,'C(high) ='));
            assert(isequal(before.C,[4 7 7]))
        case 15
            before = index_run(extractBefore(part,'G = G('));
            assert(isequal(before.G,[21;24;28;33]))
        case 18
            before = index_run(extractBefore(part,'E = [4;0;1.25;NaN]'));
            assert(isequal(before.E,[4;0;1.5;8]))
            before = index_run(extractBefore(part,'W(:) = false'));
            assert(isequal(before.W,[true;false;true;true]))
    end
end

function [s,errors] = reference(n)
    % 依据题面的行列逐格手算。判定标记、筛后位置、原位置和原值分别给出。
    frames = [21;24;28;33];
    readings = [1 7;2 8;3 9;4 6];
    data = [0 8;7 2;3 9;6 1];
    atSix = [false true;true false;false true;true false];
    atEight = [false true;false false;false true;false false];
    written = [true;false;true;true];
    raw = [4 3;0 0;0 0;5 7];
    calibrated = [4 4;0 0;0 1;5 8];
    errors = cell(0,2);
    switch n
        case 1
            s = struct('F',frames,'A',readings,'M',[false;true;false;false], ...
                'kind','logical','v',[7;8;9;6],'value',8);
        case 2
            s = struct('A',[4 0 9],'p',[1 1],'byNumber',[4 4], ...
                'byFlag',[4 0],'flags',[false true true]);
            errors = {'A([1 0 1])','MATLAB:badsubscript'
                      'logical(NaN)','MATLAB:nologicalnan'};
        case 3
            s = struct('A',data,'M',atSix,'values',[7;6;8;9], ...
                'v',[7 2 8],'along',[7 8],'emptySize',[0 1]);
        case 4
            s = struct('A',[4 0 9],'S',[true false],'L',[false true true false], ...
                'short',4,'longer',[0 9],'dims',[1 3;1 4]);
            errors = {'A([false false false true])','MATLAB:badsubscript'};
        case 5
            s = struct('F',frames,'A',readings,'R',[false;true;false;false], ...
                'C',[false true],'one',2,'row',[2 8],'col',[7;8;9;6],'both',8);
        case 6
            s = struct('A',data,'M',atEight,'R',[true;false;true;false], ...
                'C',[false true],'rows',[0 8;3 9],'cols',[8;2;9;1], ...
                'block',[8;9],'none',[0 2]);
        case 7
            s = struct('A',data,'C',[false true],'wrong',[7 2],'right',[8;2;9;1], ...
                'R',[false;false;true;false],'chosen',[3 9]);
            errors = {'A(:,1)>0 && A(:,2)>=8','MATLAB:nonLogicalConditional'};
        case 8
            s = struct('A',[0 -1 NaN 5],'nz',[2 3 4],'ok',[true false false true], ...
                'k',[1 4],'values',[0 5],'emptySize',[1 0]);
        case 9
            s = struct('A',data,'M',atSix,'k',[2;4;5;7],'r',[2;4;1;3], ...
                'c',[1;1;2;2],'flag',true(4,1),'v',[7;6;8;9], ...
                'pairs',[2 2 1 7;4 4 1 6;5 1 2 8;7 3 2 9], ...
                'kind','logical','dims',[4 4]);
        case 10
            s = struct('A',data,'M',atSix,'head',2,'tail',[5;7], ...
                'firstRow',1,'p',zeros(0,1),'hit',[],'missing',true);
            errors = {'p(1)','MATLAB:badsubscript'};
        case 11
            s = struct('A',data,'F',frames,'t',[0;1;3;4],'R',written, ...
                'origin',[1;3;4],'B',[0 8;3 9;6 1],'i',[3;1;2], ...
                'c',[1;2;2],'r',[4;1;3],'v',[6;8;9], ...
                'report',[3 4 33 4 1 6;1 1 21 0 2 8;2 3 28 3 2 9]);
        case 12
            s = struct('A',[0 0;7 2;3 0;6 1],'M',atEight,'part',[5;5], ...
                'still',[8;9],'B',[0 5;7 2;3 5;6 1],'after',[0;0]);
        case 13
            s = struct('A',data,'M',atSix,'B',[0 30;10 2;3 40;20 1], ...
                'R',[true;false;true;false],'C',[10 20;7 2;30 40;6 1]);
            errors = {'A(M) = [10 20 30]','MATLAB:matrix:singleSubscriptNumelMismatch'
                      'A(R,:) = 10:10:40','MATLAB:subsassigndimmismatch'};
        case 14
            s = struct('A',[1 4 7],'low',[true true false],'B',[4 7 6], ...
                'C',[4 6 6],'high',[false true true],'current',[2 3]);
        case 15
            s = struct('F',frames,'G',[21;28;24;33],'A',raw,'W',written, ...
                'E',[4;0;1.25;8],'shape',true,'same',true,'moved',[2;3], ...
                'wrongSize',[3 1]);
        case 16
            s = struct('F',frames,'A',raw,'W',written,'B',calibrated,'r',[1;3;4], ...
                'report',[1 21 3 4;3 28 0 1;4 33 7 8],'unchanged',true,'idle',true);
        case 17
            s = struct('A',raw,'W',written,'B',calibrated,'E',[4;0;1.25;8], ...
                'tol',0.25,'x',[4;0;1;8],'d',[0;0;0.25;0],'ok',true(4,1), ...
                'bad',zeros(0,1),'kept',true,'err',[0;0.25;0],'pass',true);
        case 18
            s = struct('W',false(4,1),'x',[4;0;1;8],'tol',0.25,'E',[4;0;1.25;NaN], ...
                'bad1',3,'naive',zeros(0,1),'ok',[true;true;true;false], ...
                'bad2',4,'miss',true,'hasData',false);
        case 19
            s = struct('A',[12 4 0 6],'p',[1 1 1],'x',[12 12 12], ...
                'y',[12 4 0],'z',[4 6]);
            errors = {'A([0 1 0 1])','MATLAB:badsubscript'};
        case 20
            s = struct('A',[1 5;8 0;5 7],'M',[false true;true false;true true], ...
                'k',[4;6],'r',[1;3],'c',[2;2],'v',true(2,1), ...
                'points',[1 2 1 5;3 2 1 7],'first',1);
        case 21
            s = struct('F',[41;43;48;51],'t',[0;2;2;5],'A',[1 0;-1 8;2 8;6 3], ...
                'R',written,'origin',[1;3;4],'B',[1 0;2 8;6 3], ...
                'i',[3;2],'c',[1;2],'r',[4;3],'v',[6;8], ...
                'report',[4 51 5 1 6;3 48 2 2 8],'early',3);
        case 22
            s = struct('A',[0 0;0 0;4 3;6 7],'W',[false;true;true;true], ...
                'x',[0;0;3;7],'B',[0 0;0 2;4 5;6 6], ...
                'lo',[false;true;true;false],'hi',[false;false;false;true], ...
                'E',[0;2;5.5;6],'y',[0;2;5;6],'ok',true(4,1), ...
                'bad',3,'values',[2;5;6],'kept',true,'pass',false);
        otherwise
            error('缺少清单 %d 的检验值。',n)
    end
end

function check_calibration
    source = fullfile(fileparts(mfilename('fullpath')),'calibrate_frames.m');
    [s,echo] = index_run('',source);
    expected = [4 4;0 0;0 1;5 8];
    assert(s.paired && s.pass && isempty(s.bad) && isequal(s.B,expected))
    fprintf('例 5.1　整批复核\n%s\n',strtrim(echo))
    code = fileread(source,'Encoding','UTF-8');
    % 分别只改一条输入。逐项核对是否可配对、失败行与整批结论。
    trials = {
        '参考缺行','E = E(1:3);',false,[]
        '帧序错位','G = G([1 3 2 4]);',false,[]
        '超出容差','E(3) = 1.5;',true,3
        '参考缺失','E(4) = NaN;',true,4
        '已写读数非有限','A(1,2) = Inf;',true,1
        '没有已写行','W(:) = false;',true,[]
        '读数多一页','A = cat(3,A,A+100);',false,[]
        '帧号多一页','F = cat(3,F,F);',false,[]
        '写入标记多一页','W = cat(3,W,W);',false,[]
        '参考帧号多一页','G = cat(3,G,G);',false,[]
        '参考读数多一页','E = cat(3,E,E);',false,[]
    };
    for i = 1:size(trials,1)
        text = strrep(code,'tol = 0.25;',[trials{i,2} newline 'tol = 0.25;']);
        assert(~strcmp(code,text))
        t = index_run(text);
        assert(t.paired==trials{i,3} && ~t.pass)
        assert(isequal(t.bad(:),trials{i,4}(:)))
        if ~t.paired || ~any(t.W)
            assert(isequaln(t.A,t.B))
        end
        fprintf('%s　paired = %d　bad = %s　pass = %d\n', ...
            trials{i,1},t.paired,mat2str(t.bad),t.pass)
    end
end
