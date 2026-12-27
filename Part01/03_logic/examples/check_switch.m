% 逐节复算 select_range.m，检查候选的求值、未匹配路径和块外换算。
% SPDX-License-Identifier: Apache-2.0
check_book_switch

function check_book_switch
    source = fullfile(fileparts(mfilename('fullpath')),'select_range.m');
    script = fileread(source,'Encoding','UTF-8');
    [labels,parts] = regexp(script,'(?m)^%% [^\r\n]*\r?\n','match','split');
    assert(numel(labels)==12 && isempty(strtrim(parts{1})))
    parts = parts(2:end);
    combined = '';
    for k = 1:numel(parts)
        title = strtrim(labels{k}(4:end));
        assert(startsWith(title,sprintf('【%02d】',k)))
        [s,transcript] = run_section(parts{k});
        switch k
            case 1
                assert(s.band=="low" && s.scaleV==2)
            case 2
                assert(s.hits==1)
            case 3
                assert(s.a==8 && s.key==2 && s.out==20)
            case 4
                assert(s.key==1 && s.out==0)
            case 5
                assert(s.key==1 && s.out==7)
            case 6
                assert(s.band=="HIGH" && isnan(s.scaleV))
            case 7
                assert(s.band=="HIGH" && s.after==1 && s.scaleV==2)
            case 8
                assert(s.modeID==9 && isnan(s.scaleV))
            case {9,10}
                assert(s.raw==250 && s.valid==(k==10))
            case 11
                assert(s.cmd=="read" && s.raw==1001 && s.status==-1)
            case 12
                assert(s.band=="high" && s.raw==250 && s.scaleV==10 && s.voltageV==2.5)
        end
        fprintf('%s\n%s\n\n',title,strtrim(transcript))
        combined = [combined transcript]; %#ok<AGROW>
    end
    assert(strcmp(regexprep(combined,'\s+',''),regexprep(run_whole(source),'\s+','')))
    disp('【变式】')
    test_matching(parts)
    test_missing(parts)
    test_ranges(parts)
    disp('【练习】')
    test_practice
    disp('SWITCH_OK sections=12')
end

function transcript = run_whole(source)
    format short
    format compact
    transcript = evalc('run(source)');
end

function [s,transcript] = run_section(block,probe) %#ok<INUSD>
    % 每次在独立工作区复算。清单本身用 out 作变量名，回显另存。
    format short
    format compact
    transcript = evalc(block);
    names = setdiff(who,{'block','probe','transcript'});
    s = struct();
    for k = 1:numel(names)
        s.(names{k}) = eval(names{k});
    end
end

function [s,count] = count_calls(block)
    % 仅在变式副本中用 probe 包住待查表达式，原值按原类型返回。
    count = 0;
    s = run_section(block,@record);
    function value = record(value)
        count = count + 1;
    end
end

function test_matching(parts)
    for band = ["low" "high" "HIGH"]
        s = run_section(strrep(parts{1},'band = "low"',sprintf('band = "%s"',band)));
        assert(s.band==band && isequaln(s.scaleV,expected_scale(band)))
        fprintf('【01】band="%s" → scaleV=%g\n',band,s.scaleV)
    end
    % 两块一起交换。再让第一项不匹配，检查依次比较两项时选择式计算几次。
    swapped = regexprep(parts{2},'(?s)(    case 1\+1.*?)(    case 2.*?)(?=end)','$2$1');
    s = run_section(swapped);
    assert(s.hits==10)
    fprintf('【02】交换整块 → hits=%d\n',s.hits)
    two = strrep(strrep(parts{2},'switch 2','switch probe(2)'),'case 1+1','case 3');
    [s,calls] = count_calls(two);
    assert(calls==1 && s.hits==10)
    fprintf('【02】先查 3 再查 2 → 选择表达式求值 %d 次，hits=%d\n',calls,s.hits)
    expect_error(3,strrep(parts{3},'key = 2','key = 3'),{'MATLAB:badsubscript'})
    expected = [0 7;7 7;-1 -1];
    for key = 1:3
        a = run_section(strrep(parts{4},'key = 1',sprintf('key = %d',key)));
        b = run_section(strrep(parts{5},'key = 1',sprintf('key = %d',key)));
        assert(isequal([a.out b.out],expected(key,:)))
        fprintf('key=%d → 【04】out=%d，【05】out=%d\n',key,a.out,b.out)
    end
    % 记录本版对误写的实际处理，不把未规定的格式当成跨版本保证。
    malformed = strrep(parts{5},'{1,2}','[1 2]');
    for key = 1:2
        try
            s = run_section(strrep(malformed,'key = 1',sprintf('key = %d',key)));
            result = sprintf('out=%g',s.out);
        catch issue
            result = issue.identifier;
        end
        fprintf('【05】误写 case [1 2]，key=%d → %s\n',key,result)
    end
    group = strrep(parts{5},'{1,2}','{"low","L"}');
    for key = ["low" "L" "l"]
        s = run_section(strrep(group,'key = 1',sprintf('key = "%s"',key)));
        assert(s.key==key && s.out==7-8*(key=="l"))
        fprintf('【05】case {"low","L"}，key="%s" → out=%d\n',key,s.out)
    end
end

function test_missing(parts)
    high = regexprep(parts{7},'^scaleV = 2;\r?\n','');
    expect_error(7,high,{'MATLAB:UndefinedFunction','MATLAB:refClearedVar'})
    low = strrep(high,'"HIGH"','"low"');
    s = run_section([low newline 'first = scaleV;' newline high]);
    assert(s.first==2 && s.band=="HIGH" && s.after==1 && s.scaleV==2)
    fprintf('【07】连续运行 "low"、"HIGH" → scaleV 依次为 %g、%g\n',s.first,s.scaleV)
    for pair = [1 2;2 10;9 NaN].'
        s = run_section(strrep(parts{8},'modeID = 9',sprintf('modeID = %d',pair(1))));
        assert(s.modeID==pair(1) && isequaln(s.scaleV,pair(2)))
        fprintf('【08】modeID=%d → scaleV=%g\n',s.modeID,s.scaleV)
    end
end

function expect_error(k,block,expected)
    try
        evalc(block);
    catch issue
        assert(ismember(issue.identifier,expected),'实际错误标识为 %s',issue.identifier)
        if k==3
            assert(key==3 && exist('out','var')==0)
            disp('【03】key=3，求值 a(2)')
        else
            assert(after==1 && exist('scaleV','var')==0)
            fprintf('【07】无旧值，after=%d，读取 scaleV\n',after)
        end
        message = regexprep(issue.message,'<a\s[^>]*>|</a>','');
        fprintf('%s\n%s\n',issue.identifier,strtrim(message))
        return
    end
    error('check:NoError','【%02d】没有触发预期错误',k)
end

function value = expected_scale(band)
    if band=="low"
        value = 2;
    elseif band=="high"
        value = 10;
    else
        value = NaN;
    end
end

function test_ranges(parts)
    for raw = [-1 0 1 250 1000 1001 NaN]
        inputLine = sprintf('raw = %g;',raw);
        a = run_section(strrep(parts{9},'raw = 250;',inputLine));
        b = run_section(strrep(parts{10},'raw = 250;',inputLine));
        valid = raw>=0 && raw<=1000;
        assert(isequaln(a.raw,raw) && isequaln(b.raw,raw))
        assert(a.valid==(raw==1) && b.valid==valid)
        fprintf('raw=%g → 【09】候选值=%d，valid=%d；【10】valid=%d\n',raw,valid,a.valid,b.valid)
    end
    commands = ["read" "read" "read" "reset" "READ"];
    readings = [0 1000 1001 1001 1001];
    expected = [1 1 -1 0 -2];
    for j = 1:numel(commands)
        block = strrep(parts{11},'cmd = "read"',sprintf('cmd = "%s"',commands(j)));
        block = strrep(block,'raw = 1001',sprintf('raw = %g',readings(j)));
        expr = 'raw >= 0 && raw <= 1000';
        [s,calls] = count_calls(strrep(block,expr,['probe(' expr ')']));
        assert(s.status==expected(j) && calls==(commands(j)=="read"))
        fprintf('【11】cmd="%s"，raw=%g → 内层条件求值 %d 次，status=%d\n',s.cmd,s.raw,calls,s.status)
    end
    for band = ["low" "high" "HIGH"]
        scale = expected_scale(band);
        for raw = [-1 0 250 1000 1001]
            block = strrep(parts{12},'band = "high"',sprintf('band = "%s"',band));
            s = run_section(strrep(block,'raw = 250',sprintf('raw = %g',raw)));
            expectedV = NaN;
            if raw>=0 && raw<=1000
                expectedV = (raw/1000)*scale;
            end
            assert(s.band==band && s.raw==raw && isequaln(s.scaleV,scale) && isequaln(s.voltageV,expectedV))
            fprintf('【12】band="%s"，raw=%g → scaleV=%g，voltageV=%g\n',band,raw,s.scaleV,s.voltageV)
        end
    end
    % 以整型数据代入同一条换算式，检查应当在哪一步转为 double。
    stored = run_section(strrep(parts{12},'raw = 250','raw = uint8(250)'));
    converted = run_section(strrep(parts{12},'raw = 250','raw = double(uint8(250))'));
    assert(isa(stored.voltageV,'uint8') && stored.voltageV==0 && converted.voltageV==2.5)
    fprintf('【12】高档，uint8(250) 直接换算得到 %g，先转 double 得到 %g V\n', ...
        stored.voltageV,converted.voltageV)
    reading = uint8(2);
    factor = 1000;
    late = double(reading * factor);
    early = double(reading) * factor;
    assert(late==255 && early==2000)
    fprintf('【P2 类型对照】uint8(2) 乘 1000，乘后转 double 得 %g，乘前转得 %g mV\n',late,early)
end

function test_practice
    disp('R1')
    for id = [3 2 1]
        s = 0;
        switch id
            case {1,3}
                s = s + 2;
            case 3
                s = s + 8;
            otherwise
                s = -1;
        end
        before = s;
        s = s + 1;
        assert(s==3*(id~=2))
        fprintf('id=%d → 块内结束时 s=%d，最终 s=%d\n',id,before,s)
    end
    disp('R2')
    unit = "mV";
    for initial = [1 1000]
        factor = initial;
        switch unit
            case "V"
                factor = 1000;
            case "mv"
                factor = 1;
        end
        value = 2 * factor;
        assert(factor==initial && value==2*initial)
        fprintf('unit="%s"，原 factor=%d → factor=%d，value=%d\n',unit,initial,factor,value)
    end
    disp('P1')
    for pair = [1 20;2 50;4 20;9 NaN].'
        modeID = pair(1);
        switch modeID
            case {1,4}
                periodMs = 20;
            case 2
                periodMs = 50;
            otherwise
                periodMs = NaN;
        end
        assert(isequaln(periodMs,pair(2)))
        fprintf('modeID=%d → periodMs=%g\n',modeID,periodMs)
    end
    disp('P2')
    units = ["V" "mV" "mv"];
    expected = [2000 2 NaN];
    for j = 1:numel(units)
        unit = units(j);
        reading = 2;
        switch unit
            case "V"
                factor = 1000;
            case "mV"
                factor = 1;
            otherwise
                factor = NaN;
        end
        value = reading * factor;
        assert(isequaln(value,expected(j)))
        fprintf('unit="%s"，reading=%g → factor=%g，value=%g\n',unit,reading,factor,value)
    end
    disp('P3')
    commands = ["set" "set" "set" "set" "off" "SET"];
    levels = [-1 0 100 101 101 101];
    expected = [-1 0 100 -1 0 -2];
    for j = 1:numel(commands)
        cmd = commands(j);
        level = levels(j);
        switch cmd
            case "set"
                if level >= 0 && level <= 100
                    result = level;
                else
                    result = -1;
                end
            case "off"
                result = 0;
            otherwise
                result = -2;
        end
        assert(result==expected(j))
        fprintf('cmd="%s"，level=%g → result=%g\n',cmd,level,result)
    end
end
