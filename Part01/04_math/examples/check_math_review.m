% 独立复算第 4 章章末十二题，与连续运行的回显和最终工作区对照。
% SPDX-License-Identifier: Apache-2.0
check_book_math_review

function check_book_math_review
    source = fullfile(fileparts(mfilename('fullpath')),'math_review.m');
    script = fileread(source,'Encoding','UTF-8');
    [labels,parts] = regexp(script,'(?m)^%% [^\r\n]*\r?\n','match','split');
    assert(numel(labels)==12 && isempty(strtrim(parts{1})))
    combined = '';
    finalValues = struct();
    for k = 1:numel(labels)
        title = strtrim(labels{k}(4:end));
        assert(startsWith(title,sprintf('【%02d】',k)))
        [s,transcript] = run_section(parts{k+1});
        check_values(k,s,parts{k+1})
        fprintf('%s\n%s\n\n',title,strtrim(transcript))
        combined = [combined transcript]; %#ok<AGROW>
        % 重名变量以最后一次赋值为准，其余变量应保留原值。
        names = fieldnames(s);
        for j = 1:numel(names)
            finalValues.(names{j}) = s.(names{j});
        end
    end
    [actual,output] = run_section('',source);
    assert(isequaln(orderfields(actual),orderfields(finalValues)))
    assert(strcmp(regexprep(combined,'\s+',' '),regexprep(output,'\s+',' ')))
    check_repeated_inputs(parts{13})
    check_sequence
    disp('MATH_REVIEW_OK sections=12')
end

function [data,transcript] = run_section(block,source)
    format short
    format compact
    if nargin==2
        transcript = evalc('run(source)');
    else
        transcript = evalc(block);
    end
    % 一次性读出变量，避免采集过程向清单工作区写入新变量。
    names = setdiff(who,{'block','source','transcript'});
    data = cell2struct(eval(['{' strjoin(names,',') '}']),names,2);
    assert(all(structfun(@(v) isa(v,'double') || islogical(v),data)))
end

function check_values(k,s,block)
    switch k
        case 1
            assert(s.a==5.5 && s.b==1 && s.c==3.8)
            t = run_section(strrep(block,'y = 4','y = 0'));
            assert(t.b==t.c && t.a~=t.b)
        case 2
            assert(isequal(s.n,[0 1 2]) && isequal(s.back,[2 20 200]))
            assert(max(abs(s.m-[0 log(10) 2*log(10)]))<1e-12)
            assert(log10(0)==-Inf && ~isreal(log10(-1)))
        case 3
            assert(s.len==5 && abs(s.deg-126.869897645844)<1e-11)
            assert(abs(s.phi*180/pi-s.deg)<1e-12 && max(abs(s.xy-[-3 4]))<1e-12)
            t = run_section(strrep(block,'-3 + 4i','3 - 4i'));
            assert(t.len==s.len && max(abs(t.xy+s.xy))<1e-12)
        case 4
            assert(isequal(s.k,[-2 -3 -3]) && isequal(s.left,s.k))
            assert(isequal(s.slot,[2 1 1]) && isequal(s.idx,[3 2 2]))
            assert(round(-2.5,TieBreaker="even")==-2)
        case 5
            assert(abs(s.hit-3*log(2))<1e-14 && isequal(s.t,[2 4]))
            assert(isequal(s.met,logical([0 1])) && ~any(s.kept & s.met))
            assert(s.v(1)>6 && s.v(2)<6)
        case 6
            assert(s.good(1)==s.bad(1) && s.bad(2)<0)
            assert(max(abs(s.good-[8 4 0]))<1e-12 && max(abs(s.good-s.again))<1e-12)
        case 7
            assert(isequal(s.same,[1 4;13 19]) && isequal(s.good,[1 4;3 9]))
            assert(isequal(s.bad,[1 -6;13 9]))
            assert(isequal(s.same,s.raw-[10;10]))
        case 8
            assert(isequal(s.d,[1 1.25 1.5 1.75]))
            assert(isequal(s.bad,logical([1 1 1 0])) && isequal(s.good,logical([1 0 0 0])))
        case 9
            assert(s.v==4 && s.back==25 && s.delta==16 && s.test==1)
            t = run_section(strrep(block,'raw = 25','raw = 9'));
            assert(t.v==0)
        case 10
            assert(isequal(s.shape,[2 3]) && isequal(s.v,[0 2 4;0 2 3]) && s.one==s.v(2,3))
            assert(isequal(s.delta,[0 8 16;0 16 24]))
        case 11
            assert(isequal(s.tol,[0.25 0.25 0.5;0.25 0.25 0.5]))
            assert(isequal(s.ok,logical([1 1 1;1 1 0])) && ~s.pass)
            t = run_section(strrep(block,'0 2 3','0 2 3.5'));
            assert(t.pass)
        case 12
            assert(~s.ready && isempty(s.ok) && ~s.pass && isempty(s.tol))
            % 在成功的一轮之后换输入，不能留下上一轮标记。
            good = strrep(block,'v = [0; 2]','v = [0 2.25]');
            t = run_section(good);
            assert(t.ready && t.pass && isequal(t.ok,true(1,2)))
            for x = {'[0; 2]','[0 NaN]','[Inf 2]','[1i 2]','[]'}
                bad = strrep(block,'v = [0; 2]',['v = ' x{1}]);
                t = run_section([good newline bad]);
                assert(~t.ready && ~t.pass && isempty(t.ok) && isempty(t.tol))
            end
            t = run_section(strrep(good,'[0 2.25]','[0 2.5]'));
            assert(t.ready && ~t.pass && isequal(t.ok,logical([1 0])))
            t = run_section(strrep(good,'ref = [0 2]','ref = [0 Inf]'));
            assert(~t.ready && isempty(t.ok))
    end
end

function check_repeated_inputs(block)
    % 使用清单【12】本身连续判断，保留每轮结束时的变量。
    disp('P4 连续复验')
    inputs = {'[0 2.25]','[0; 2]','[0 2.5]','[0 NaN]','[0 2]','[]'};
    expected = {true(1,2),[],logical([1 0]),[],true(1,2),[]};
    for j = 1:numel(inputs)
        code = strrep(block,'v = [0; 2]',['v = ' inputs{j}]);
        fprintf('v = %s\n',inputs{j})
        eval(code)
        assert(isequal(ok,expected{j}) && ready==~isempty(expected{j}))
        assert(pass==ismember(j,[1 5]))
    end
    % 小结图 A 的同形配对与行列扩展。
    I = [2 5];
    assert(isequal(I .* [1 3],[2 15]))
    assert(isequal(I .* [1;3],[2 5;6 15]))
end

function check_sequence
    % 每段清单在空工作区执行一次，再按书中顺序在同一工作区连跑九份脚本。
    folder = fileparts(mfilename('fullpath'));
    scripts = {'write_formula.m','roots_logs.m','trig_angles.m','complex_numbers.m', ...
               'element_ops.m','result_checks.m','rounding.m','rc_response.m','math_review.m'};
    paths = fullfile(folder,scripts);
    expected = '';
    finalValues = struct();
    count = 0;
    for k = 1:numel(paths)
        code = fileread(paths{k},'Encoding','UTF-8');
        parts = regexp(code,'(?m)^%% [^\r\n]*\r?\n','split');
        assert(numel(parts)>1 && isempty(strtrim(parts{1})))
        for j = 2:numel(parts)
            [values,output] = sequence_snapshot(parts{j});
            expected = [expected output]; %#ok<AGROW>
            % 不同清单可以给同名变量赋值，预期保留最后一次写入。
            fields = fieldnames(values);
            for n = 1:numel(fields)
                key = fields{n};
                finalValues.(key) = values.(key);
            end
            count = count + 1;
        end
    end
    [actual,output] = sequence_snapshot(paths);
    assert(strcmp(regexprep(expected,'\s+',' '),regexprep(output,'\s+',' ')), ...
        '整章连跑的回显与分段复算不一致')
    fields = sort(fieldnames(finalValues));
    assert(isequal(sort(fieldnames(actual)),fields),'整章连跑后变量名不一致')
    for n = 1:numel(fields)
        key = fields{n};
        x = actual.(key);
        y = finalValues.(key);
        assert(strcmp(class(x),class(y)) && isreal(x)==isreal(y) && isequaln(x,y), ...
            '整章连跑后变量 %s 的类型、尺寸或值不一致',key)
    end
    fprintf('MATH_SEQUENCE_OK scripts=%d sections=%d\n',numel(paths),count)
end

function [seqData,seqTranscript] = sequence_snapshot(seqInput)
    format short
    format compact
    if iscell(seqInput)
        seqTranscript = '';
        for seqFile = seqInput
            seqTranscript = [seqTranscript evalc('run(seqFile{1})')]; %#ok<AGROW>
        end
    else
        seqTranscript = evalc(seqInput);
    end
    % 一次性取值，避免用循环变量覆盖清单中的 k、i 或 j。
    seqNames = setdiff(who,{'seqInput','seqFile','seqTranscript'});
    seqData = cell2struct(eval(['{' strjoin(seqNames,',') '}']),seqNames,2);
end
