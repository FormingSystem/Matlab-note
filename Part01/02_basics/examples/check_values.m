% 只复算本章随附的 values.m，逐节隔离，再与一次运行整份文件的回显核对。
% SPDX-License-Identifier: Apache-2.0
check_book_values

function check_book_values
    source = fullfile(fileparts(mfilename('fullpath')),'values.m');
    code = fileread(source,'Encoding','UTF-8');
    [labels, fragments] = regexp(code,'(?m)^%% [^\r\n]*\r?\n','match','split');
    assert(numel(labels)==14)
    trace = '';
    for index = 1:numel(labels)
        title = strtrim(labels{index}(4:end));
        assert(startsWith(title,sprintf('【%02d】',index)))
        out = one_section(index,fragments{index+1});
        fprintf('%s\n%s\n\n',title,strtrim(out))
        trace = [trace out]; %#ok<AGROW>
    end
    assert(strcmp(regexprep(trace,'\s+',''),regexprep(all_sections(source),'\s+','')))
    disp('【边界】赋值、除数为零、尺寸与参数、混合类型和非数')
    test_boundaries
    disp('【章末】预测与独立编程')
    test_practice
    disp('VALUES_OK sections=14')
end

function out = all_sections(source)
    format short
    format compact
    out = evalc('run(source)');
end

function out = one_section(index,code)
    format short
    format compact
    [out,vars] = run_section(code);
    switch index
        case 1
            assert(strcmp(regexprep(out,'\s+',''),'a=5c=7b=2c=10'))
            assert(isequal([vars.a vars.b vars.c],[5 5 10]))
        case 2
            assert(vars.step==2 && vars.Step==8 && vars.x==0.5 && vars.y==2)
        case 3
            assert(isequal([vars.a vars.b vars.p vars.q vars.r],[5 -5 2.5 2.5 0.4]))
        case 4
            assert(isequal([vars.p vars.q vars.u vars.v vars.w vars.z],[18 2 -4 4 64 512]))
        case 5
            assert(isequal(vars.r,[3 6 7]) && isequal(vars.c,[3;6;7]))
            assert(isequal(vars.t,[6 4 2]) && isequal(size(vars.blank),[1 0]))
        case 6
            assert(isequal(vars.v,[3;6;7]) && vars.x==6)
            assert(isequal(vars.last,[3 7]) && isequal(vars.part,[3;7]))
        case 7
            assert(isequal(vars.d,[3 2]) && isequal([vars.m vars.n vars.cols],[3 2 2]))
        case 8
            assert(isequal([vars.peak vars.k vars.original vars.pos],[5 3 -5 5]))
        case 9
            assert(isa(vars.late,'double') && vars.late==2 && vars.early==1.5)
            assert(strcmp(vars.kind,'uint8') && isequal(vars.mix,uint8([2 2])))
        case 10
            assert(isa(vars.step,'single') && vars.step==2 && isa(vars.lost,'single') && vars.lost==0)
            assert(isa(vars.kept,'double') && vars.kept==1)
        case 11
            assert(isstring(vars.s) && vars.s=="03" && ischar(vars.ch) && strcmp(vars.ch,'03'))
            assert(isequal(vars.a,[1 2]) && isequal(vars.b,[1 1]))
        case 12
            assert(isequaln(vars.n,[3 NaN]) && vars.id==3 && vars.label=="CH03")
            assert(isequal(vars.codes,[48 51]))
        case 13
            assert(vars.p==6 && vars.k==1 && vars.channel=="03" && vars.u==-1.5)
        case 14
            assert(vars.p==6 && vars.k==1 && vars.channel=="11" && vars.u==1.5)
    end
end

function [out,vars] = run_section(code)
    % 先在独立工作区执行，只取本节产生的变量。step 等名称可能同时是函数名。
    out = evalc(code);
    names = setdiff(who,{'out','code'});
    vars = struct();
    for i = 1:numel(names)
        vars.(names{i}) = eval(names{i});
    end
end

function test_boundaries
    ans = -1;
    2+3;
    explicit = 10;
    assert(ans==5 && explicit==10)
    fprintf('ans=%d, explicit=%d\n',ans,explicit)
    assert([2+3]*4==20 && (1e-200)^2==0)
    assert(isequal([1 - 2],-1) && isequal([1 -2],[1,-2]))
    division = [5/0 0\5 0/0]
    assert(isequaln(division,[Inf Inf NaN]))
    v = [3 6 7];
    saved = 99;
    try
        saved = v(4);
        error('check:NoError','越界读取未报错')
    catch err
        assert(~strcmp(err.identifier,'check:NoError') && saved==99)
        fprintf('v(4) 读取失败，saved=%d\n',saved)
    end
    assert(isequal(size([]),[0 0]) && isequal(size(3:2),[1 0]))
    [~,first] = max(abs([-5 5]));
    [~,second] = max([-5 5]);
    assert(first==1 && second==2)
    fprintf('[-5 5] 幅值位置=%d，原值位置=%d\n',first,second)
    assert(isequal(uint8([-1 0.5 254.5 256]),uint8([0 1 255 255])))
    assert(isequal([uint8(2) int16(-3)],uint8([2 0])))
    assert(isequal([int16(-3) uint8(1)],int16([-3 1])))
    assert(isa([single(2) 1.5],'single') && isa(single(2)+1.5,'single'))
    for other = {single(1.5),[1 2],int16(1)}
        try
            rejected = uint8(2)+other{1}; %#ok<NASGU>
            error('check:NoError','不兼容类型未报错')
        catch err
            assert(strcmp(err.identifier,'MATLAB:mixedClasses'))
            fprintf('uint8 + %s %s → %s\n',class(other{1}),mat2str(size(other{1})),err.identifier)
        end
    end
    v = int8([127 -128]);
    [~,rawPos] = max(abs(v));
    [~,floatPos] = max(abs(double(v)));
    assert(isequal(abs(v),int8([127 127])) && rawPos==1 && floatPos==2)
    fprintf('整数峰值对照 int8([127 -128])，直接取幅值选第 %d 项，先转 double 选第 %d 项\n',rawPos,floatPos)
    limit = realmax('single');
    assert(isfinite(eps(limit)) && isinf(limit+eps(limit)))
    assert(eps(single(2^24-1))==1 && eps(single(2^24))==2)
    parsed = str2double(["NaN" "ERR" "0"])
    assert(isequaln(parsed,[NaN NaN 0]))
end

function test_practice
    start = 9; saved = start; start = start-4;
    delta = saved-start
    duration = 12/3*2
    other = 12/(3*2)
    assert(delta==4 && duration==8 && other==2)
    A = [10 4;20 9;30 2];
    rows = A(1:2:end,2)
    [height,width] = size(rows)
    assert(isequal(rows,[4;2]) && height==2 && width==1)
    stamp = "007"; reading = "006";
    tag = "CH"+stamp
    half = str2double(reading)/2
    assert(tag=="CH007" && half==3)
    t = [0 2 5 9]; v = [8 -3 -11 7];
    [~,k] = max(abs(v));
    peakTime = t(k)
    peakValue = v(k)
    assert(peakTime==5 && peakValue==-11)
    u = uint8(2);
    x = (double(u)-3)*0.25
    assert(x==-0.25 && double(u-3)==0)
    codes = uint8([2 3 4]);
    assert(isequal((double(codes)-3)*0.25,[-0.25 0 0.25]))
    assert(isequal(double(codes-3)*0.25,[0 0 0.25]))
end
